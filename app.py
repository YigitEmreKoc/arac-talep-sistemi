"""
Araç Talep ve Garaj Yönetim Sistemi
BALGAT GARAJ / MİTHATPAŞA / BATIKENT

Roller:
  ADMIN  -> Admin paneli (tüm tablolar için ekle / sil / güncelle / listele / ara)
  GARAJ  -> Kendi garajına gelen talepleri onaylar, şoför + araç atar, yazdırır, kapatır,
            araç bakımlarını yönetir, rapor görür
  AMIR   -> Kendi birimindeki personelin taleplerini garaja gitmeden önce onaylar / reddeder
  TALEP  -> Araç talebi gönderir, kendi taleplerini izler / düzenler / iptal eder
  SOFOR  -> Kendisine atanan görevleri görür, yola çıkış / dönüş ve masraf girer
"""
import csv
import io
import math
import os
import random
import re
import secrets
import string
import time
from datetime import date, datetime, time as saat_tipi, timedelta
from functools import wraps
from pathlib import Path

import psycopg
from psycopg import sql
from psycopg.rows import dict_row
from dotenv import load_dotenv
from markupsafe import Markup
from flask import (Flask, Response, abort, flash, g, redirect, render_template,
                   request, session, url_for)

load_dotenv()

app = Flask(__name__)


def _gizli_anahtar():
    """Oturum imza anahtarı. .env'de yoksa / kısaysa güçlü bir anahtar üretip .env'e kalıcı yazar;
    böylece uygulama yeniden başlayınca kullanıcıların oturumu düşmez."""
    anahtar = os.getenv("SECRET_KEY", "")
    if len(anahtar) >= 32:
        return anahtar
    anahtar = secrets.token_hex(32)
    env = Path(__file__).with_name(".env")
    try:
        satirlar = [x for x in env.read_text(encoding="utf-8").splitlines()
                    if not x.startswith("SECRET_KEY=")] if env.exists() else []
        env.write_text("\n".join(satirlar + [f"SECRET_KEY={anahtar}"]) + "\n", encoding="utf-8")
    except OSError:
        pass
    return anahtar


app.secret_key = _gizli_anahtar()
app.config.update(SESSION_COOKIE_HTTPONLY=True, SESSION_COOKIE_SAMESITE="Lax")
GIRIS_HATA_SINIRI = 5          # art arda hatalı şifre
GIRIS_KILIT_DAKIKA = 5         # hesap kilit süresi
SAYFA_BOYU = 25
EHLIYET_SINIFLARI = ["B", "BE", "C1", "C1E", "C", "CE", "D1", "D1E", "D", "DE"]
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://postgres@localhost:5432/arac_talep")

DURUMLAR = {
    "AMIR_BEKLIYOR": "Amir Onayı Bekleyen",
    "BEKLIYOR": "Gelen Talepler",
    "ONAYLANDI": "Onaylanan Talepler",
    "KAPATILDI": "Kapatılan Talepler",
    "IPTAL": "İptal Edilen Talepler",
}
GARAJ_DURUMLAR = {k: v for k, v in DURUMLAR.items() if k != "AMIR_BEKLIYOR"}
ROL_ANA_SAYFA = {"ADMIN": "admin_panel", "GARAJ": "garaj_panel", "AMIR": "amir_panel",
                 "TALEP": "talep_listesi", "SOFOR": "sofor_panel"}
MASRAF_TURLERI = {"YAKIT": "Yakıt", "OTOYOL": "Otoyol / Köprü", "OTOPARK": "Otopark",
                  "YIKAMA": "Yıkama", "DIGER": "Diğer"}
YAKIT_TURLERI = {"BENZIN": "Benzin", "MOTORIN": "Motorin (dizel)", "LPG": "LPG", "ELEKTRIK": "Elektrik (şarj)"}
AYLAR = ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]


# ---------------------------------------------------------------------------
# Veritabanı yardımcıları
# ---------------------------------------------------------------------------
def db():
    if "db" not in g:
        g.db = psycopg.connect(DATABASE_URL, row_factory=dict_row, autocommit=False)
    return g.db


@app.teardown_appcontext
def db_kapat(_exc):
    conn = g.pop("db", None)
    if conn is not None:
        conn.close()


def _kullanici_ayarla(cur):
    """Trigger'ların 'işlemi yapan' bilgisini kaydedebilmesi için."""
    uid = session.get("uid")
    if uid:
        cur.execute("SELECT set_config('app.kullanici_id', %s, true)", (str(uid),))


def sorgu(q, params=None, tek=False):
    with db().cursor() as cur:
        cur.execute(q, params)
        sonuc = cur.fetchone() if tek else cur.fetchall()
    db().commit()
    return sonuc


def calistir(q, params=None, donen=False):
    """INSERT / UPDATE / DELETE / CALL — hata olursa rollback yapıp mesaj döndürür."""
    conn = db()
    try:
        with conn.cursor() as cur:
            _kullanici_ayarla(cur)
            cur.execute(q, params)
            sonuc = cur.fetchone() if donen else None
        conn.commit()
        return True, sonuc
    except psycopg.Error as e:
        conn.rollback()
        return False, _hata_mesaji(e)


def _hata_mesaji(e):
    """Veritabanı hatasını kullanıcıya gösterilecek Türkçe mesaja çevirir."""
    mesaj = e.diag.message_primary if e.diag and e.diag.message_primary else str(e)
    if e.sqlstate == "23503":      # foreign_key_violation
        mesaj = "Bu kayıt başka kayıtlarda kullanıldığı için silinemez / değiştirilemez (ör. talep geçmişi)."
    elif e.sqlstate == "23505" and e.diag.constraint_name == "ux_masraf_fatura":
        mesaj = "Bu fatura / fiş numarası daha önce girilmiş."
    elif e.sqlstate == "23505":    # unique_violation
        mesaj = "Bu değer zaten kayıtlı (benzersiz olmalı): " + (e.diag.constraint_name or "")
    elif e.sqlstate == "23514":    # check_violation
        mesaj = "Girilen değer kurala uymuyor: " + (e.diag.constraint_name or "")
    elif e.sqlstate == "22P02":    # invalid_text_representation
        mesaj = "Geçersiz değer girildi."
    return mesaj


# ---------------------------------------------------------------------------
# Yetki kontrolü
# ---------------------------------------------------------------------------
def giris_gerekli(*roller):
    def dekorator(f):
        @wraps(f)
        def sarici(*args, **kwargs):
            if "uid" not in session:
                return redirect(url_for("giris", next=request.path))
            if roller and session["rol"] not in roller and session["rol"] != "ADMIN":
                abort(403)
            return f(*args, **kwargs)
        return sarici
    return dekorator


@app.template_filter("tarih")
def tarih_filtre(d, saat=True):
    if not d:
        return "—"
    return d.strftime("%d.%m.%Y %H:%M" if saat else "%d.%m.%Y")


@app.template_filter("dt_input")
def dt_input(d):
    return d.strftime("%Y-%m-%dT%H:%M") if d else ""


@app.context_processor
def ortak():
    okunmamis = 0
    if session.get("uid") and not session.get("sifre_degismeli"):
        okunmamis = sorgu("SELECT COUNT(*) n FROM bildirim WHERE kullanici_id = %s AND NOT okundu",
                          (session["uid"],), tek=True)["n"]
    return {"DURUMLAR": DURUMLAR, "GARAJ_DURUMLAR": GARAJ_DURUMLAR, "MASRAF_TURLERI": MASRAF_TURLERI, "YAKIT_TURLERI": YAKIT_TURLERI,
            "simdi": datetime.now(), "okunmamis": okunmamis}


# ---------------------------------------------------------------------------
# CSRF koruması: her POST formu oturuma özel gizli bir anahtar taşımalıdır
# ---------------------------------------------------------------------------
def csrf_anahtari():
    if "csrf" not in session:
        session["csrf"] = secrets.token_urlsafe(32)
    return session["csrf"]


app.jinja_env.globals["csrf_input"] = lambda: Markup(
    f'<input type="hidden" name="csrf" value="{csrf_anahtari()}">')


@app.before_request
def csrf_kontrol():
    # NUL (\x00) karakteri PostgreSQL metin alanlarına yazılamaz: isteği baştan reddet
    for d in (request.args, request.form):
        for k, v in d.items(multi=True):
            if "\x00" in k or "\x00" in v:
                g.hata_mesaji = "Girilen bilgilerde geçersiz karakter var. Lütfen kontrol edip tekrar deneyin."
                abort(400)
    if request.method == "POST":
        beklenen = session.get("csrf", "")
        if not beklenen or not secrets.compare_digest(beklenen, request.form.get("csrf", "")):
            abort(400)


def sayfala(q, params):
    """Sorgu sonucunu SAYFA_BOYU'luk sayfalara böler. (kayıtlar, sayfa bilgisi) döndürür."""
    toplam = sorgu(f"SELECT COUNT(*) n FROM ({q}) x", params, tek=True)["n"]
    sayfa_sayisi = max(1, -(-toplam // SAYFA_BOYU))
    sayfa = min(max(request.args.get("sayfa", 1, type=int), 1), sayfa_sayisi)
    kayitlar = sorgu(f"{q} LIMIT {SAYFA_BOYU} OFFSET {(sayfa - 1) * SAYFA_BOYU}", params)
    return kayitlar, {"sayfa": sayfa, "sayfa_sayisi": sayfa_sayisi, "toplam": toplam,
                      "bas": (sayfa - 1) * SAYFA_BOYU + 1 if toplam else 0,
                      "bit": min(sayfa * SAYFA_BOYU, toplam)}


def sayfa_url(n):
    arg = request.args.to_dict()
    arg["sayfa"] = n
    return url_for(request.endpoint, **(request.view_args or {}), **arg)


app.jinja_env.globals["sayfa_url"] = sayfa_url


@app.template_filter("para")
def para_filtre(d):
    return f"{float(d or 0):,.2f} ₺".replace(",", "X").replace(".", ",").replace("X", ".")


DURUM_ADLARI = {
    "BEKLIYOR": "Bekliyor", "AMIR_BEKLIYOR": "Amir onayında", "ONAYLANDI": "Onaylandı",
    "KAPATILDI": "Kapatıldı", "IPTAL": "İptal", "MUSAIT": "Müsait", "GOREVDE": "Görevde",
    "BAKIMDA": "Bakımda", "IZINLI": "İzinli", "YOLDA": "Yolda",
}


@app.template_filter("durum_adi")
def durum_adi(deger):
    return DURUM_ADLARI.get(deger, deger)


@app.template_filter("sayi")
def sayi_filtre(d):
    return f"{int(d or 0):,}".replace(",", ".")


@app.before_request
def sifre_zorunlu():
    """Şifresi admin tarafından atanmış kullanıcı önce şifresini değiştirmelidir."""
    if session.get("sifre_degismeli") and request.endpoint not in (
            "sifre_degistir", "cikis", "static", "captcha_svg", "giris"):
        return redirect(url_for("sifre_degistir"))


def _tarih_arg(ad):
    try:
        return datetime.strptime(request.args.get(ad, ""), "%Y-%m-%d").date().isoformat()
    except ValueError:
        return ""


def _talep_filtre(varsayilan_durum=""):
    """Listeleme ekranlarında ortak gelişmiş arama: metin, durum, tarih aralığı, garaj."""
    f = {"q": request.args.get("q", "").strip(), "durum": request.args.get("durum", varsayilan_durum),
         "bas": _tarih_arg("bas"), "bit": _tarih_arg("bit"),
         "gf": request.args.get("gf", "") if request.args.get("gf", "").isdigit() else ""}
    if f["durum"] not in DURUMLAR:
        f["durum"] = ""
    kosul = """(%(durum)s = '' OR durum::text = %(durum)s)
      AND (%(q)s = '' OR concat_ws(' ', talep_no, talep_eden, birim_adi, garaj_adi, cikis_yeri, varis_yeri,
                                   amac, plaka, sofor_adi) ILIKE '%%' || %(q)s || '%%')
      AND gidis_zamani >= COALESCE(NULLIF(%(bas)s, '')::date, '-infinity'::date)
      AND gidis_zamani <  COALESCE(NULLIF(%(bit)s, '')::date + 1, 'infinity'::date)
      AND (NULLIF(%(gf)s, '') IS NULL OR garaj_id = NULLIF(%(gf)s, '')::int)"""
    return kosul, f


# ---------------------------------------------------------------------------
# Robot testi (CAPTCHA) — sunucuda üretilen SVG, harici servis gerekmez
# ---------------------------------------------------------------------------
CAPTCHA_HARFLER = "ABCDEFGHJKMNPRSTUVYZ23456789"


def yeni_captcha():
    kod = "".join(random.choice(CAPTCHA_HARFLER) for _ in range(5))
    session["captcha"] = kod
    return kod


@app.route("/captcha.svg")
def captcha_svg():
    kod = yeni_captcha() if request.args.get("yeni") else (session.get("captcha") or yeni_captcha())
    w, h = 180, 56
    parcalar = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
                f'<rect width="{w}" height="{h}" rx="8" fill="#eef2f7"/>']
    for _ in range(6):  # gürültü çizgileri
        parcalar.append(
            f'<line x1="{random.randint(0, w)}" y1="{random.randint(0, h)}" '
            f'x2="{random.randint(0, w)}" y2="{random.randint(0, h)}" '
            f'stroke="hsl({random.randint(0, 360)},45%,60%)" stroke-width="{random.uniform(1, 2.2):.1f}"/>')
    for _ in range(40):  # gürültü noktaları
        parcalar.append(f'<circle cx="{random.randint(0, w)}" cy="{random.randint(0, h)}" r="1.2" '
                        f'fill="hsl({random.randint(0, 360)},40%,55%)"/>')
    for i, ch in enumerate(kod):
        x = 22 + i * 31 + random.randint(-4, 4)
        y = 38 + random.randint(-6, 6)
        aci = random.randint(-28, 28)
        parcalar.append(
            f'<text x="{x}" y="{y}" font-family="Georgia,serif" font-size="{random.randint(26, 32)}" '
            f'font-weight="bold" fill="hsl({random.randint(190, 260)},55%,{random.randint(22, 38)}%)" '
            f'transform="rotate({aci} {x} {y})">{ch}</text>')
    parcalar.append("</svg>")
    return Response("".join(parcalar), mimetype="image/svg+xml",
                    headers={"Cache-Control": "no-store"})


# ---------------------------------------------------------------------------
# Giriş / Çıkış / Şifre
# ---------------------------------------------------------------------------
@app.route("/giris", methods=["GET", "POST"])
def giris():
    if request.method == "POST":
        kilit = session.get("kilit_bitis", 0)
        if time.time() < kilit:
            flash(f"Çok fazla hatalı deneme. {int(kilit - time.time())} sn sonra tekrar deneyin.", "hata")
            yeni_captcha()
            return render_template("giris.html")

        beklenen = session.pop("captcha", None)
        girilen = request.form.get("captcha", "").strip().upper()
        if not beklenen or girilen != beklenen:
            flash("Robot doğrulaması hatalı. Resimdeki karakterleri tekrar girin.", "hata")
            yeni_captcha()
            return render_template("giris.html", kadi=request.form.get("kullanici_adi", ""))

        kadi = request.form.get("kullanici_adi", "").strip()
        hesap = sorgu("""SELECT kullanici_id, CEIL(EXTRACT(EPOCH FROM kilit_bitis - now()))::int kalan
                            FROM kullanici WHERE kullanici_adi = %s AND aktif""", (kadi,), tek=True)
        if hesap and (hesap["kalan"] or 0) > 0:
            flash(f"Bu hesap art arda hatalı şifre nedeniyle kilitli. {hesap['kalan']} sn sonra tekrar deneyin "
                  "veya yöneticiden şifre sıfırlamasını isteyin.", "hata")
            yeni_captcha()
            return render_template("giris.html", kadi=kadi)

        k = sorgu("""SELECT k.kullanici_id, k.kullanici_adi, k.ad_soyad, k.garaj_id, k.birim_id,
                            k.sifre_degismeli, r.rol_kodu, g.garaj_adi
                       FROM kullanici k
                       JOIN rol r ON r.rol_id = k.rol_id
                  LEFT JOIN garaj g ON g.garaj_id = k.garaj_id
                      WHERE k.kullanici_adi = %s AND k.aktif
                        AND k.sifre_hash = crypt(%s, k.sifre_hash)""",
                  (kadi, request.form.get("sifre", "")), tek=True)
        if not k:
            # Tarayıcı bazlı sınır (var olmayan kullanıcı adları için) ...
            hata = session.get("hata_sayisi", 0) + 1
            session["hata_sayisi"] = hata
            if hata >= GIRIS_HATA_SINIRI:
                session["kilit_bitis"] = time.time() + 60
                session["hata_sayisi"] = 0
            # ... ve veritabanında hesap bazlı kilit (çerez silinerek aşılamaz)
            kilitlendi = False
            if hesap:
                _ok, r = calistir("""UPDATE kullanici
                                         SET kilit_bitis = CASE WHEN hatali_giris + 1 >= %(sinir)s
                                                                THEN now() + make_interval(mins => %(dk)s) END,
                                             hatali_giris = CASE WHEN hatali_giris + 1 >= %(sinir)s THEN 0
                                                                 ELSE hatali_giris + 1 END
                                       WHERE kullanici_id = %(id)s RETURNING kilit_bitis IS NOT NULL AS kilit""",
                                  {"sinir": GIRIS_HATA_SINIRI, "dk": GIRIS_KILIT_DAKIKA, "id": hesap["kullanici_id"]},
                                  donen=True)
                kilitlendi = bool(r and r["kilit"])
            if kilitlendi:
                flash(f"{GIRIS_HATA_SINIRI} kez hatalı şifre girildi. Hesap {GIRIS_KILIT_DAKIKA} dakika kilitlendi.", "hata")
            else:
                flash("Kullanıcı adı veya şifre hatalı.", "hata")
            yeni_captcha()
            return render_template("giris.html", kadi=request.form.get("kullanici_adi", ""))

        session.clear()
        session.update(uid=k["kullanici_id"], kadi=k["kullanici_adi"], ad=k["ad_soyad"],
                       rol=k["rol_kodu"], garaj_id=k["garaj_id"], garaj_adi=k["garaj_adi"],
                       birim_id=k["birim_id"], sifre_degismeli=k["sifre_degismeli"])
        csrf_anahtari()  # oturum değişti: yeni CSRF anahtarı
        calistir("UPDATE kullanici SET son_giris = now(), hatali_giris = 0, kilit_bitis = NULL WHERE kullanici_id = %s",
                 (k["kullanici_id"],))
        if k["sifre_degismeli"]:
            flash("Şifreniz yönetici tarafından atanmış. Devam etmeden önce yeni bir şifre belirleyin.", "bilgi")
            return redirect(url_for("sifre_degistir"))
        hedef = request.args.get("next")
        if hedef and hedef.startswith("/") and not hedef.startswith("//") and "\\" not in hedef:
            return redirect(hedef)
        return redirect(url_for(ROL_ANA_SAYFA[k["rol_kodu"]]))

    yeni_captcha()
    return render_template("giris.html")


@app.route("/cikis")
def cikis():
    session.clear()
    flash("Oturum kapatıldı.", "bilgi")
    return redirect(url_for("giris"))


@app.route("/")
def ana_sayfa():
    if "uid" not in session:
        return redirect(url_for("giris"))
    return redirect(url_for(ROL_ANA_SAYFA[session["rol"]]))


@app.route("/sifre", methods=["GET", "POST"])
@giris_gerekli()
def sifre_degistir():
    if request.method == "POST":
        eski, yeni, tekrar = (request.form.get(x, "") for x in ("eski", "yeni", "tekrar"))
        if len(yeni) < 8 or not any(c.isdigit() for c in yeni) or not any(c.isalpha() for c in yeni):
            flash("Yeni şifre en az 8 karakter olmalı, harf ve rakam içermeli.", "hata")
        elif yeni != tekrar:
            flash("Yeni şifreler eşleşmiyor.", "hata")
        elif yeni == eski:
            flash("Yeni şifre mevcut şifreyle aynı olamaz.", "hata")
        else:
            ok, r = calistir("""UPDATE kullanici SET sifre_hash = crypt(%s, gen_salt('bf'))
                                 WHERE kullanici_id = %s AND sifre_hash = crypt(%s, sifre_hash)
                             RETURNING kullanici_id""", (yeni, session["uid"], eski), donen=True)
            if ok and r:
                session["sifre_degismeli"] = False
                flash("Şifreniz güncellendi.", "basari")
                return redirect(url_for("ana_sayfa"))
            flash("Mevcut şifre hatalı.", "hata")
    return render_template("sifre.html")


# ---------------------------------------------------------------------------
# TALEP EDEN PERSONEL
# ---------------------------------------------------------------------------
def _talep_formu_verisi():
    return {
        "garajlar": sorgu("SELECT garaj_id, garaj_adi FROM garaj ORDER BY garaj_id"),
        "tipler": sorgu("SELECT tip_id, tip_adi, kapasite FROM arac_tipi ORDER BY tip_id"),
        "birimler": sorgu("SELECT birim_id, birim_adi FROM birim ORDER BY birim_adi"),
    }


class FormHatasi(ValueError):
    """Kullanıcıya olduğu gibi gösterilecek form doğrulama hatası."""


def sayi_oku(metin):
    """'1.500,50' / '12,5' / '12.5' → sonlu float. NaN, sonsuz veya bozuk değerde ValueError."""
    metin = (metin or "").strip()
    if "," in metin:
        metin = metin.replace(".", "").replace(",", ".")
    deger = float(metin)
    if not math.isfinite(deger):
        raise ValueError("sayı sonlu olmalı")
    return deger


def telefon_duzenle(metin):
    """'05321234567', '532 123 45 67', '+90 (532) 123-45-67' → '0532 123 45 67'. Geçersizse None."""
    rakam = re.sub(r"\D", "", metin or "")
    if rakam.startswith("90") and len(rakam) == 12:
        rakam = rakam[2:]
    if len(rakam) == 10 and not rakam.startswith("0"):
        rakam = "0" + rakam
    if len(rakam) != 11 or not rakam.startswith("0") or rakam[1] == "0":
        return None
    return f"{rakam[:4]} {rakam[4:7]} {rakam[7:9]} {rakam[9:]}"


def _yolcu_formu():
    """Formdaki 'Diğer Yolcular' satırları: [{'ad_soyad': .., 'birim_id': ..}, ...] (boş satırlar atlanır)."""
    adlar = request.form.getlist("yolcu_ad")
    birimler = request.form.getlist("yolcu_birim")
    satirlar = []
    for i in range(max(len(adlar), len(birimler))):
        ad = " ".join((adlar[i] if i < len(adlar) else "").split())
        birim = birimler[i] if i < len(birimler) else ""
        if ad or birim:
            satirlar.append({"ad_soyad": ad, "birim_id": birim})
    return satirlar


def _talep_form_oku():
    f = request.form
    v = (int(f["garaj_id"]), int(f["tip_id"]) if f.get("tip_id") else None,
         f["cikis_yeri"].strip(), f["varis_yeri"].strip(), f["gidis_zamani"],
         f.get("donus_zamani") or None, int(f.get("yolcu_sayisi") or 1), f["amac"].strip())
    if not v[2] or not v[3] or not v[7]:
        raise FormHatasi("Çıkış yeri, varış yeri ve kullanım amacı boş bırakılamaz.")
    try:
        gidis = datetime.fromisoformat(v[4])
        if v[5]:
            datetime.fromisoformat(v[5])
    except ValueError:
        raise FormHatasi("Gidiş / dönüş zamanı geçersiz. Takvimden bir tarih ve saat seçin.") from None
    if gidis < datetime.now() - timedelta(minutes=5):
        raise FormHatasi("Gidiş zamanı geçmiş bir tarih olamaz.")
    tel = telefon_duzenle(f.get("iletisim_tel", ""))
    if not tel:
        raise FormHatasi("Telefon numarası geçersiz. Örnek: 0532 123 45 67")
    yolcular = _yolcu_formu()
    for i, y in enumerate(yolcular, 1):
        if not y["ad_soyad"] or not y["birim_id"].isdigit():
            raise FormHatasi(f"{i}. yolcunun adı soyadı ve birimi birlikte girilmelidir.")
        if len(y["ad_soyad"]) > 80:
            raise FormHatasi(f"{i}. yolcunun adı soyadı en fazla 80 karakter olabilir.")
    if 1 <= v[6] <= 80 and len(yolcular) != v[6] - 1:
        raise FormHatasi(f"Yolcu sayısı {v[6]}: sizin dışınızdaki {v[6] - 1} yolcunun adı soyadı ve birimi "
                         f"girilmelidir ({len(yolcular)} girildi).")
    return (*v, tel), yolcular


def _talep_kaydet(v, yolcular, talep_id=None):
    """Talebi ve diğer yolcuları tek işlemde (transaction) kaydeder. (ok, sonuç / hata mesajı) döner."""
    conn = db()
    try:
        with conn.cursor() as cur:
            _kullanici_ayarla(cur)
            if talep_id:
                cur.execute("""UPDATE talep SET garaj_id=%s, tip_id=%s, cikis_yeri=%s, varis_yeri=%s, gidis_zamani=%s,
                                      donus_zamani=%s, yolcu_sayisi=%s, amac=%s, iletisim_tel=%s
                                WHERE talep_id=%s""", (*v, talep_id))
                cur.execute("DELETE FROM talep_yolcu WHERE talep_id = %s", (talep_id,))
                sonuc = None
            else:
                cur.execute("""INSERT INTO talep (talep_eden_id, garaj_id, tip_id, cikis_yeri, varis_yeri, gidis_zamani,
                                                  donus_zamani, yolcu_sayisi, amac, iletisim_tel)
                               VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s) RETURNING talep_id, talep_no, durum::text""",
                            (session["uid"], *v))
                sonuc = cur.fetchone()
                talep_id = sonuc["talep_id"]
            for sira, y in enumerate(yolcular, 1):
                cur.execute("INSERT INTO talep_yolcu (talep_id, sira, ad_soyad, birim_id) VALUES (%s, %s, %s, %s)",
                            (talep_id, sira, y["ad_soyad"], int(y["birim_id"])))
        conn.commit()
        return True, sonuc
    except psycopg.Error as e:
        conn.rollback()
        return False, _hata_mesaji(e)


def yolcu_listesi(talep_id):
    return sorgu("""SELECT y.sira, y.ad_soyad, b.birim_adi FROM talep_yolcu y JOIN birim b USING (birim_id)
                     WHERE y.talep_id = %s ORDER BY y.sira""", (talep_id,))


app.jinja_env.globals["yolcu_listesi"] = yolcu_listesi


@app.route("/talepler")
@giris_gerekli("TALEP")
def talep_listesi():
    kosul, f = _talep_filtre()
    talepler = sorgu(f"SELECT * FROM v_talep_detay WHERE talep_eden_id = %(uid)s AND {kosul} ORDER BY talep_id DESC",
                     {**f, "uid": session["uid"]})
    sayilar = {r["durum"]: r["n"] for r in sorgu(
        "SELECT durum::text, COUNT(*) n FROM talep WHERE talep_eden_id = %s GROUP BY durum", (session["uid"],))}
    return render_template("talep_liste.html", talepler=talepler, f=f, q=f["q"], durum=f["durum"], sayilar=sayilar)


@app.route("/talep/yeni", methods=["GET", "POST"])
@giris_gerekli("TALEP")
def talep_yeni():
    if request.method == "POST":
        try:
            v, yolcular = _talep_form_oku()
        except (KeyError, ValueError) as e:
            flash(str(e) if isinstance(e, FormHatasi) else "Form eksik veya hatalı.", "hata")
            return render_template("talep_form.html", t=request.form, yolcular=_yolcu_formu(), **_talep_formu_verisi())
        ok, r = _talep_kaydet(v, yolcular)
        if ok:
            if r["durum"] == "AMIR_BEKLIYOR":
                flash(f"Talebiniz {r['talep_no']} numarasıyla birim amirinizin onayına gönderildi.", "basari")
            else:
                flash(f"Talebiniz {r['talep_no']} numarasıyla garaja iletildi.", "basari")
            return redirect(url_for("talep_listesi"))
        flash(r, "hata")
        return render_template("talep_form.html", t=request.form, yolcular=_yolcu_formu(), **_talep_formu_verisi())
    # Telefon, kişinin son talebinden otomatik doldurulur
    son = sorgu("""SELECT iletisim_tel FROM talep WHERE talep_eden_id = %s AND iletisim_tel IS NOT NULL
                    ORDER BY talep_id DESC LIMIT 1""", (session["uid"],), tek=True)
    return render_template("talep_form.html", t={"iletisim_tel": son["iletisim_tel"] if son else ""}, yolcular=[],
                           **_talep_formu_verisi())


def _talep_getir(talep_id):
    t = sorgu("SELECT * FROM v_talep_detay WHERE talep_id = %s", (talep_id,), tek=True)
    if not t:
        abort(404)
    rol = session["rol"]
    if rol == "TALEP" and t["talep_eden_id"] != session["uid"]:
        abort(403)
    if rol == "GARAJ" and t["garaj_id"] != session["garaj_id"]:
        abort(403)
    if rol == "SOFOR" and t["sofor_kullanici_id"] != session["uid"]:
        abort(403)
    if rol == "AMIR" and t["talep_eden_birim_id"] != session.get("birim_id"):
        abort(403)
    return t


def duzenlenebilir(t):
    """Talep sahibinin düzenleyebileceği durum: amir onayından / garaj onayından önce."""
    return t["durum"] == "AMIR_BEKLIYOR" or (t["durum"] == "BEKLIYOR" and not t["amir_onay_zamani"])


app.jinja_env.globals["duzenlenebilir"] = duzenlenebilir


@app.route("/talep/<int:talep_id>/duzenle", methods=["GET", "POST"])
@giris_gerekli("TALEP")
def talep_duzenle(talep_id):
    t = _talep_getir(talep_id)
    if not duzenlenebilir(t):
        flash("Onay sürecine girmiş talepler düzenlenemez.", "hata")
        return redirect(url_for("talep_detay", talep_id=talep_id))
    yolcular = sorgu("SELECT ad_soyad, birim_id FROM talep_yolcu WHERE talep_id = %s ORDER BY sira", (talep_id,))
    if request.method == "POST":
        try:
            v, yolcular = _talep_form_oku()
        except (KeyError, ValueError) as e:
            flash(str(e) if isinstance(e, FormHatasi) else "Form eksik veya hatalı.", "hata")
            return render_template("talep_form.html", t={**t, **request.form.to_dict()}, yolcular=_yolcu_formu(),
                                   duzenle=True, **_talep_formu_verisi())
        ok, r = _talep_kaydet(v, yolcular, talep_id)
        flash("Talep güncellendi." if ok else r, "basari" if ok else "hata")
        if ok:
            return redirect(url_for("talep_detay", talep_id=talep_id))
        t = {**t, **request.form.to_dict()}
    return render_template("talep_form.html", t=t, yolcular=yolcular, duzenle=True, **_talep_formu_verisi())


@app.route("/talep/<int:talep_id>")
@giris_gerekli()
def talep_detay(talep_id):
    t = _talep_getir(talep_id)
    hareketler = sorgu("""SELECT h.*, k.ad_soyad FROM talep_hareket h
                       LEFT JOIN kullanici k ON k.kullanici_id = h.islem_yapan
                           WHERE h.talep_id = %s ORDER BY h.sira_no""", (talep_id,))
    masraflar = sorgu("""SELECT m.*, k.ad_soyad FROM masraf m LEFT JOIN kullanici k ON k.kullanici_id = m.giren_id
                          WHERE m.gorev_id = %s ORDER BY m.tarih""", (t["gorev_id"],)) if t["gorev_id"] else []
    return render_template("talep_detay.html", t=t, hareketler=hareketler, masraflar=masraflar)


@app.route("/talep/<int:talep_id>/masraf", methods=["POST"])
@giris_gerekli("GARAJ", "SOFOR")
def masraf_ekle(talep_id):
    t = _talep_getir(talep_id)
    if not t["gorev_id"] or t["durum"] not in ("ONAYLANDI", "KAPATILDI"):
        flash("Masraf yalnızca onaylı veya kapatılmış görevlere girilebilir.", "hata")
    else:
        f = request.form
        try:
            tutar = sayi_oku(f.get("tutar", ""))
            litre = sayi_oku(f["litre"]) if f.get("litre") else None
        except ValueError:
            tutar, litre = None, None
        if f.get("tur") == "YAKIT":
            flash("Yakıt alımı fatura / fiş bilgileriyle birlikte 'Yakıt fişi ekle' ekranından girilir.", "hata")
        elif tutar is None or f.get("tur") not in MASRAF_TURLERI:
            flash("Masraf türü ve tutarı geçerli girilmelidir.", "hata")
        else:
            ok, r = calistir("""INSERT INTO masraf (arac_id, gorev_id, tur, tutar, litre, aciklama)
                                VALUES (%s, %s, %s, %s, %s, %s)""",
                             (t["arac_id"], t["gorev_id"], f["tur"], tutar, litre, f.get("aciklama", "").strip() or None))
            flash("Masraf kaydedildi." if ok else r, "basari" if ok else "hata")
    return redirect(url_for("talep_detay", talep_id=talep_id))


@app.route("/masraf/<int:masraf_id>/sil", methods=["POST"])
@giris_gerekli("GARAJ")
def masraf_sil(masraf_id):
    m = sorgu("""SELECT m.masraf_id, a.garaj_id, gr.talep_id FROM masraf m JOIN arac a USING (arac_id)
               LEFT JOIN gorevlendirme gr ON gr.gorev_id = m.gorev_id WHERE m.masraf_id = %s""", (masraf_id,), tek=True)
    if not m:
        abort(404)
    if session["rol"] == "GARAJ" and m["garaj_id"] != session["garaj_id"]:
        abort(403)
    ok, r = calistir("DELETE FROM masraf WHERE masraf_id = %s", (masraf_id,))
    flash("Masraf silindi." if ok else r, "basari" if ok else "hata")
    return redirect(url_for("talep_detay", talep_id=m["talep_id"]) if m["talep_id"] else url_for("ana_sayfa"))


@app.route("/talep/<int:talep_id>/iptal", methods=["POST"])
@giris_gerekli("TALEP", "GARAJ")
def talep_iptal(talep_id):
    _talep_getir(talep_id)
    ok, r = calistir("CALL sp_talep_iptal(%s, %s, %s)",
                     (talep_id, request.form.get("neden", ""), session["uid"]))
    flash("Talep iptal edildi." if ok else r, "basari" if ok else "hata")
    return redirect(request.referrer or url_for("ana_sayfa"))


# ---------------------------------------------------------------------------
# GARAJ YETKİLİSİ — şoför yönlendirme
# ---------------------------------------------------------------------------
def _aktif_garaj():
    if session["rol"] == "ADMIN":
        gid = request.args.get("garaj", type=int) or session.get("secili_garaj") or 1
        session["secili_garaj"] = gid
        return gid
    return session["garaj_id"]


@app.route("/garaj")
@giris_gerekli("GARAJ")
def garaj_panel():
    gid = _aktif_garaj()
    kosul, f = _talep_filtre("BEKLIYOR")
    if f["durum"] not in GARAJ_DURUMLAR:
        f["durum"] = "BEKLIYOR"
    durum, q = f["durum"], f["q"]
    talepler = sorgu(f"""SELECT * FROM v_talep_detay WHERE garaj_id = %(g)s AND {kosul}
                         ORDER BY CASE WHEN %(durum)s IN ('BEKLIYOR', 'ONAYLANDI') THEN gidis_zamani END ASC,
                                  talep_id DESC""", {**f, "g": gid})
    ozet = sorgu("SELECT * FROM fn_garaj_ozet() WHERE garaj_id = %s", (gid,), tek=True)
    garajlar = sorgu("SELECT garaj_id, garaj_adi FROM garaj ORDER BY garaj_id")
    return render_template("garaj_panel.html", talepler=talepler, durum=durum, q=q, f=f, ozet=ozet,
                           garajlar=garajlar, gid=gid)


def _rutin_form_oku():
    """Rutin talep formunu doğrular; INSERT parametrelerini döner. Hatalıysa FormHatasi."""
    f = request.form
    cikis, varis, amac = f.get("cikis_yeri", "").strip(), f.get("varis_yeri", "").strip(), f.get("amac", "").strip()
    if not cikis or not varis or not amac:
        raise FormHatasi("Çıkış yeri, varış yeri ve kullanım amacı boş bırakılamaz.")
    try:
        bas, bit = date.fromisoformat(f["baslangic"]), date.fromisoformat(f["bitis"])
        gidis = saat_tipi.fromisoformat(f["gidis_saati"])
        donus = saat_tipi.fromisoformat(f["donus_saati"]) if f.get("donus_saati") else None
    except (KeyError, ValueError):
        raise FormHatasi("Tarih veya saat geçersiz.") from None
    if bit < bas:
        raise FormHatasi("Bitiş tarihi başlangıçtan önce olamaz.")
    if (bit - bas).days > 365:
        raise FormHatasi("Rutin talep en fazla 1 yıllık olabilir.")
    if donus and donus <= gidis:
        raise FormHatasi("Dönüş saati gidiş saatinden sonra olmalıdır.")
    try:
        yolcu = int(f.get("yolcu_sayisi") or 1)
    except ValueError:
        raise FormHatasi("Yolcu sayısı geçersiz.") from None
    if not 1 <= yolcu <= 80:
        raise FormHatasi("Yolcu sayısı 1 ile 80 arasında olmalıdır.")
    tip = int(f["tip_id"]) if f.get("tip_id", "").isdigit() else None
    return (tip, cikis, varis, gidis, donus, bas, bit, yolcu, amac)


@app.route("/rutin", methods=["GET", "POST"])
@giris_gerekli("GARAJ")
def rutin_talepler():
    gid = _aktif_garaj()
    if request.method == "POST":
        try:
            v = _rutin_form_oku()
        except FormHatasi as e:
            flash(str(e), "hata")
        else:
            conn = db()
            try:
                with conn.cursor() as cur:
                    _kullanici_ayarla(cur)
                    cur.execute("""INSERT INTO rutin_talep (garaj_id, olusturan_id, tip_id, cikis_yeri, varis_yeri,
                                          gidis_saati, donus_saati, baslangic, bitis, yolcu_sayisi, amac)
                                   VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s) RETURNING rutin_id""",
                                (gid, session["uid"], *v))
                    rid = cur.fetchone()["rutin_id"]
                    cur.execute("SELECT fn_rutin_talep_uret(%s) n", (rid,))
                    n = cur.fetchone()["n"]
                    if n == 0:
                        raise FormHatasi("Seçilen tarih aralığında ileri bir tarih yok.")
                conn.commit()
                flash(f"Rutin talep kaydedildi; {n} gün için talep oluşturuldu ve Gelen Talepler'e eklendi.", "basari")
                return redirect(url_for("rutin_talepler"))
            except FormHatasi as e:
                conn.rollback()
                flash(str(e), "hata")
            except psycopg.Error as e:
                conn.rollback()
                flash(_hata_mesaji(e), "hata")
    rutinler = sorgu("""SELECT r.*, k.ad_soyad olusturan, at.tip_adi,
                               COUNT(t.talep_id) toplam,
                               COUNT(t.talep_id) FILTER (WHERE t.durum = 'BEKLIYOR') bekleyen,
                               COUNT(t.talep_id) FILTER (WHERE t.durum IN ('ONAYLANDI', 'KAPATILDI')) atanan,
                               MIN(t.gidis_zamani) FILTER (WHERE t.durum = 'BEKLIYOR') siradaki
                          FROM rutin_talep r
                          JOIN kullanici k ON k.kullanici_id = r.olusturan_id
                     LEFT JOIN arac_tipi at ON at.tip_id = r.tip_id
                     LEFT JOIN talep t ON t.rutin_id = r.rutin_id
                         WHERE r.garaj_id = %s
                      GROUP BY r.rutin_id, k.ad_soyad, at.tip_adi
                      ORDER BY r.aktif DESC, r.rutin_id DESC""", (gid,))
    bugun = date.today()
    return render_template("rutin.html", rutinler=rutinler, gid=gid, f=request.form if request.method == "POST" else {},
                           garajlar=sorgu("SELECT garaj_id, garaj_adi FROM garaj ORDER BY garaj_id"),
                           tipler=sorgu("SELECT tip_id, tip_adi, kapasite FROM arac_tipi ORDER BY tip_id"),
                           bugun=bugun.isoformat(), ay_sonra=(bugun + timedelta(days=30)).isoformat())


@app.route("/rutin/<int:rutin_id>/durdur", methods=["POST"])
@giris_gerekli("GARAJ")
def rutin_durdur(rutin_id):
    r = sorgu("SELECT garaj_id, aktif FROM rutin_talep WHERE rutin_id = %s", (rutin_id,), tek=True)
    if not r:
        abort(404)
    if r["garaj_id"] != _aktif_garaj() and session["rol"] != "ADMIN":
        abort(403)
    conn = db()
    try:
        with conn.cursor() as cur:
            _kullanici_ayarla(cur)
            cur.execute("UPDATE rutin_talep SET aktif = FALSE WHERE rutin_id = %s", (rutin_id,))
            cur.execute("""UPDATE talep SET durum = 'IPTAL', iptal_nedeni = 'Rutin talep durduruldu'
                            WHERE rutin_id = %s AND durum = 'BEKLIYOR'""", (rutin_id,))
            n = cur.rowcount
        conn.commit()
        flash(f"Rutin talep durduruldu; bekleyen {n} talep iptal edildi. Araç atanmış talepler korunur.", "basari")
    except psycopg.Error as e:
        conn.rollback()
        flash(_hata_mesaji(e), "hata")
    return redirect(url_for("rutin_talepler"))


@app.route("/istatistik/arac")
@giris_gerekli("GARAJ")
def arac_istatistik():
    gid = _aktif_garaj()
    araclar = sorgu("""SELECT k.*, a.km, a.model_yili, t.tip_adi, t.kapasite, t.ehliyet_sinifi,
                              (SELECT MAX(tl.gidis_zamani) FROM gorevlendirme gr JOIN talep tl USING (talep_id)
                                WHERE gr.arac_id = a.arac_id AND tl.durum IN ('ONAYLANDI', 'KAPATILDI')) son_gorev,
                              (SELECT tl.talep_no FROM gorevlendirme gr JOIN talep tl USING (talep_id)
                                WHERE gr.arac_id = a.arac_id AND tl.durum = 'ONAYLANDI'
                                ORDER BY tl.gidis_zamani LIMIT 1) aktif_talep
                         FROM fn_arac_kullanim(%s) k JOIN arac a USING (arac_id) JOIN arac_tipi t USING (tip_id)
                        ORDER BY a.durum, a.plaka""", (gid,))
    garajlar = sorgu("SELECT garaj_id, garaj_adi FROM garaj ORDER BY garaj_id")
    return render_template("arac_istatistik.html", araclar=araclar, garajlar=garajlar, gid=gid)


@app.route("/istatistik/sofor")
@giris_gerekli("GARAJ")
def sofor_istatistik():
    gid = _aktif_garaj()
    soforler = sorgu("""SELECT s.*,
                               COUNT(gr.gorev_id) FILTER (WHERE t.durum IN ('ONAYLANDI', 'KAPATILDI')) gorev_sayisi,
                               COUNT(gr.gorev_id) FILTER (WHERE t.durum = 'KAPATILDI') tamamlanan,
                               COALESCE(SUM(gr.donus_km - gr.cikis_km) FILTER (WHERE gr.donus_km IS NOT NULL), 0) toplam_km,
                               MAX(t.gidis_zamani) FILTER (WHERE t.durum IN ('ONAYLANDI', 'KAPATILDI')) son_gorev,
                               MIN(t.talep_no) FILTER (WHERE t.durum = 'ONAYLANDI') aktif_talep
                          FROM sofor s
                     LEFT JOIN gorevlendirme gr ON gr.sofor_id = s.sofor_id
                     LEFT JOIN talep t ON t.talep_id = gr.talep_id
                         WHERE s.garaj_id = %s
                      GROUP BY s.sofor_id ORDER BY s.durum, s.ad_soyad""", (gid,))
    garajlar = sorgu("SELECT garaj_id, garaj_adi FROM garaj ORDER BY garaj_id")
    return render_template("sofor_istatistik.html", soforler=soforler, garajlar=garajlar, gid=gid)


@app.route("/garaj/onay/<int:talep_id>", methods=["GET", "POST"])
@giris_gerekli("GARAJ")
def talep_onay(talep_id):
    t = _talep_getir(talep_id)
    if request.method == "POST":
        ok, r = calistir("CALL sp_talep_onayla(%s, %s, %s, %s, %s)",
                         (talep_id, request.form.get("arac_id", type=int), request.form.get("sofor_id", type=int),
                          session["uid"], None))  # çıkış km'si aracın kayıtlı km'sidir
        if ok:
            flash(f"{t['talep_no']} onaylandı. Görev formu yazıcıya gönderiliyor.", "basari")
            return redirect(url_for("yazdir", talep_id=talep_id, otomatik=1))
        flash(r, "hata")
    if t["durum"] != "BEKLIYOR":
        flash("Bu talep zaten işlem görmüş.", "hata")
        return redirect(url_for("talep_detay", talep_id=talep_id))
    p = {"gid": t["garaj_id"], "g": t["gidis_zamani"], "d": t["donus_zamani"], "tid": talep_id,
         "tip": t.get("tip_id") or 0}
    # Bakımda / izinli olmayan tüm kaynaklar; talebin saatlerinde başka görevi olanlar 'cakisma' ile işaretlenir
    araclar = sorgu("""SELECT * FROM (
                           SELECT a.*, t.tip_adi, t.kapasite, t.ehliyet_sinifi gerekli_ehliyet,
                                  fn_kaynak_cakisma(a.arac_id, NULL, %(g)s, fn_talep_bitis(%(g)s, %(d)s), %(tid)s) cakisma
                             FROM arac a JOIN arac_tipi t USING (tip_id)
                            WHERE a.garaj_id = %(gid)s AND a.durum NOT IN ('BAKIMDA', 'IZINLI')) x
                        ORDER BY (cakisma IS NULL) DESC, (tip_id = %(tip)s) DESC, kapasite, plaka""", p)
    soforler = sorgu("""SELECT * FROM (
                            SELECT s.*, fn_kaynak_cakisma(NULL, s.sofor_id, %(g)s, fn_talep_bitis(%(g)s, %(d)s), %(tid)s) cakisma,
                                   ARRAY(SELECT a.arac_id FROM arac a JOIN arac_tipi at USING (tip_id)
                                          WHERE a.garaj_id = %(gid)s
                                            AND fn_ehliyet_yeterli(s.ehliyet_sinifi, at.ehliyet_sinifi)) surebildigi
                              FROM sofor s WHERE s.garaj_id = %(gid)s AND s.durum NOT IN ('BAKIMDA', 'IZINLI')) x
                         ORDER BY (cakisma IS NULL) DESC, ad_soyad""", p)
    return render_template("talep_onay.html", t=t, araclar=araclar, soforler=soforler)


YAKIT_ALANLARI = ("yakit_turu", "miktar", "fatura_no")


def _yakit_formu():
    """Formdaki fiş satırlarını (aynı adlı alan listeleri) sözlük listesine çevirir; boş satırlar atlanır."""
    f = request.form
    listeler = {k: f.getlist(k) for k in YAKIT_ALANLARI}
    n = max((len(v) for v in listeler.values()), default=0)
    satirlar = [{k: (listeler[k][i].strip() if i < len(listeler[k]) else "") for k in YAKIT_ALANLARI} for i in range(n)]
    return [r for r in satirlar if r["miktar"] or r["fatura_no"]]


def _yakit_dogrula(satirlar):
    """Fiş satırlarını doğrular: (yakıt türü, miktar, fiş no) listesi döner. Hatalıysa FormHatasi."""
    if not satirlar:
        raise FormHatasi("En az bir yakıt fişi girin.")
    goruldu, sonuc = set(), []
    for i, r in enumerate(satirlar, 1):
        on = f"{i}. fiş: " if len(satirlar) > 1 else ""
        if r["yakit_turu"] not in YAKIT_TURLERI:
            raise FormHatasi(on + "Yakıt türünü seçin.")
        try:
            miktar = sayi_oku(r["miktar"])
        except ValueError:
            raise FormHatasi(on + "Miktar sayı olarak girilmelidir.") from None
        if not 0 < miktar <= 2000:
            raise FormHatasi(on + "Miktar sıfırdan büyük ve en fazla 2000 olmalıdır.")
        fno = r["fatura_no"].upper()
        if not re.fullmatch(r"[A-Z0-9ÇĞİÖŞÜ][A-Z0-9ÇĞİÖŞÜ ./-]{2,29}", fno):
            raise FormHatasi(on + "Fatura / fiş numarası 3-30 karakter olmalı (harf, rakam, - / .).")
        if fno in goruldu:
            raise FormHatasi(on + "Aynı fiş numarası iki kez girilmiş.")
        goruldu.add(fno)
        sonuc.append((r["yakit_turu"], miktar, fno))
    return sonuc


def _yakit_ekle(cur, t, fisler):
    for yt, miktar, fno in fisler:
        cur.execute("""INSERT INTO masraf (arac_id, gorev_id, tur, litre, yakit_turu, fatura_no, aciklama)
                       VALUES (%s, %s, 'YAKIT', %s, %s, %s, %s)""",
                    (t["arac_id"], t["gorev_id"], miktar, yt, fno, YAKIT_TURLERI[yt]))


def _arac_yakit(t):
    r = sorgu("SELECT yakit_turu FROM arac WHERE arac_id = %s", (t["arac_id"],), tek=True) if t["arac_id"] else None
    return r["yakit_turu"] if r else None


def _kapat_ekrani(talep_id, geri):
    """Görev kapatma: dönüş KM ve görevde yakıt alındıysa fiş bilgileri tek işlemde kaydedilir."""
    t = _talep_getir(talep_id)
    if t["durum"] != "ONAYLANDI" or not t["gorev_id"]:
        flash("Yalnızca onaylanmış ve araç atanmış talepler kapatılabilir.", "hata")
        return redirect(url_for(geri))
    if request.method == "POST":
        f = request.form
        try:
            km_metin = f.get("donus_km", "").strip()
            if not km_metin.isdigit():
                raise FormHatasi("Dönüş KM tam sayı olarak girilmelidir.")
            donus_km = int(km_metin)
            if f.get("yakit_alindi") not in ("evet", "hayir"):
                raise FormHatasi("Görev sırasında yakıt alınıp alınmadığını seçin.")
            fisler = _yakit_dogrula(_yakit_formu()) if f["yakit_alindi"] == "evet" else []
        except FormHatasi as e:
            flash(str(e), "hata")
        else:
            conn = db()
            try:
                with conn.cursor() as cur:
                    _kullanici_ayarla(cur)
                    _yakit_ekle(cur, t, fisler)
                    cur.execute("CALL sp_talep_kapat(%s, %s, %s)", (talep_id, donus_km, session["uid"]))
                conn.commit()
                ek = f" {len(fisler)} yakıt fişi kaydedildi." if fisler else ""
                flash("Görev kapatıldı, araç ve şoför müsait duruma alındı." + ek, "basari")
                return redirect(url_for(geri))
            except psycopg.Error as e:
                conn.rollback()
                flash(_hata_mesaji(e), "hata")
    return render_template("talep_kapat.html", t=t, f=request.form, arac_yakit=_arac_yakit(t),
                           fisler=_yakit_formu() if request.method == "POST" else [], kapatma=True,
                           geri=geri)


@app.route("/garaj/kapat/<int:talep_id>", methods=["GET", "POST"])
@giris_gerekli("GARAJ")
def talep_kapat(talep_id):
    return _kapat_ekrani(talep_id, "garaj_panel")


@app.route("/talep/<int:talep_id>/yakit", methods=["GET", "POST"])
@giris_gerekli("GARAJ", "SOFOR")
def yakit_fisi(talep_id):
    """Kapatmadan sonra (veya görev sürerken) yakıt fişi girme."""
    t = _talep_getir(talep_id)
    if not t["gorev_id"] or t["durum"] not in ("ONAYLANDI", "KAPATILDI"):
        flash("Yakıt fişi yalnızca onaylı veya kapatılmış görevlere girilebilir.", "hata")
        return redirect(url_for("talep_detay", talep_id=talep_id))
    if request.method == "POST":
        try:
            fisler = _yakit_dogrula(_yakit_formu())
        except FormHatasi as e:
            flash(str(e), "hata")
        else:
            conn = db()
            try:
                with conn.cursor() as cur:
                    _kullanici_ayarla(cur)
                    _yakit_ekle(cur, t, fisler)
                conn.commit()
                flash(f"{len(fisler)} yakıt fişi kaydedildi.", "basari")
                return redirect(url_for("talep_detay", talep_id=talep_id))
            except psycopg.Error as e:
                conn.rollback()
                flash(_hata_mesaji(e), "hata")
    return render_template("talep_kapat.html", t=t, f=request.form, arac_yakit=_arac_yakit(t),
                           fisler=_yakit_formu() if request.method == "POST" else [], kapatma=False,
                           geri="talep_detay")


@app.route("/yazdir/<int:talep_id>")
@giris_gerekli()
def yazdir(talep_id):
    """Araç görev formu (yazdırma). Yazdırma sayısı görevlendirmede tutulur."""
    t = _talep_getir(talep_id)
    if not t["gorev_id"]:
        flash("Onaylanmamış talep yazdırılamaz.", "hata")
        return redirect(url_for("talep_detay", talep_id=talep_id))
    calistir("UPDATE gorevlendirme SET yazdirma_sayisi = yazdirma_sayisi + 1 WHERE talep_id = %s", (talep_id,))
    return render_template("yazdir.html", t=t, simdi=datetime.now(),
                           otomatik=request.args.get("otomatik"))


# ---------------------------------------------------------------------------
# Bildirimler
# ---------------------------------------------------------------------------
@app.route("/bildirimler")
@giris_gerekli()
def bildirimler():
    kayitlar, sayfa = sayfala("""SELECT * FROM bildirim WHERE kullanici_id = %(uid)s
                                  ORDER BY okundu, zaman DESC, bildirim_id DESC""", {"uid": session["uid"]})
    return render_template("bildirimler.html", kayitlar=kayitlar, sayfa=sayfa)


@app.route("/bildirim/<int:bildirim_id>")
@giris_gerekli()
def bildirim_ac(bildirim_id):
    b = sorgu("SELECT * FROM bildirim WHERE bildirim_id = %s AND kullanici_id = %s",
              (bildirim_id, session["uid"]), tek=True)
    if not b:
        abort(404)
    calistir("UPDATE bildirim SET okundu = TRUE WHERE bildirim_id = %s", (bildirim_id,))
    if b["talep_id"]:
        return redirect(url_for("talep_detay", talep_id=b["talep_id"]))
    return redirect(url_for("bildirimler"))


@app.route("/bildirimler/okundu", methods=["POST"])
@giris_gerekli()
def bildirim_hepsi_okundu():
    calistir("UPDATE bildirim SET okundu = TRUE WHERE kullanici_id = %s AND NOT okundu", (session["uid"],))
    flash("Tüm bildirimler okundu olarak işaretlendi.", "basari")
    return redirect(url_for("bildirimler"))


# ---------------------------------------------------------------------------
# Şoför ekranı
# ---------------------------------------------------------------------------
@app.route("/sofor")
@giris_gerekli("SOFOR")
def sofor_panel():
    gorevler = sorgu("""SELECT * FROM v_talep_detay WHERE sofor_kullanici_id = %s
                         ORDER BY (durum = 'ONAYLANDI') DESC, gidis_zamani DESC""", (session["uid"],))
    return render_template("sofor_panel.html", gorevler=gorevler)


@app.route("/sofor/basla/<int:talep_id>", methods=["POST"])
@giris_gerekli("SOFOR")
def gorev_basla(talep_id):
    _talep_getir(talep_id)
    ok, r = calistir("CALL sp_gorev_basla(%s, NULL, %s)", (talep_id, session["uid"]))
    flash("İyi yolculuklar! Çıkış kaydedildi." if ok else r, "basari" if ok else "hata")
    return redirect(request.referrer or url_for("sofor_panel"))


@app.route("/sofor/bitir/<int:talep_id>", methods=["GET", "POST"])
@giris_gerekli("SOFOR")
def gorev_bitir(talep_id):
    return _kapat_ekrani(talep_id, "sofor_panel")


# ---------------------------------------------------------------------------
# BİRİM AMİRİ — talep ön onayı
# ---------------------------------------------------------------------------
@app.route("/amir")
@giris_gerekli("AMIR")
def amir_panel():
    kosul, f = _talep_filtre("AMIR_BEKLIYOR")
    if "durum" in request.args and request.args["durum"] == "":
        f["durum"] = ""
    kapsam = "talep_eden_birim_id = %(birim)s" if session["rol"] == "AMIR" else "TRUE"
    talepler = sorgu(f"""SELECT * FROM v_talep_detay WHERE {kapsam} AND {kosul}
                          ORDER BY CASE WHEN durum = 'AMIR_BEKLIYOR' THEN gidis_zamani END, talep_id DESC""",
                     {**f, "birim": session.get("birim_id")})
    sayilar = {r["durum"]: r["n"] for r in sorgu(
        f"""SELECT durum::text, COUNT(*) n FROM v_talep_detay WHERE {kapsam} GROUP BY durum""",
        {"birim": session.get("birim_id")})}
    birim = sorgu("SELECT birim_adi FROM birim WHERE birim_id = %s", (session.get("birim_id"),), tek=True)
    return render_template("amir_panel.html", talepler=talepler, f=f, sayilar=sayilar,
                           birim_adi=birim["birim_adi"] if birim else "Tüm Birimler")


@app.route("/amir/karar/<int:talep_id>", methods=["POST"])
@giris_gerekli("AMIR")
def amir_karar(talep_id):
    t = _talep_getir(talep_id)
    onay = request.form.get("karar") == "onay"
    ok, r = calistir("CALL sp_talep_amir_karar(%s, %s, %s, %s)",
                     (talep_id, session["uid"], onay, request.form.get("neden", "")))
    if ok:
        flash(f"{t['talep_no']} " + ("onaylandı ve garaja iletildi." if onay else "reddedildi."), "basari")
    else:
        flash(r, "hata")
    return redirect(request.referrer or url_for("amir_panel"))


# ---------------------------------------------------------------------------
# ARAÇ BAKIM TAKİBİ (garaj)
# ---------------------------------------------------------------------------
@app.route("/garaj/arac/<int:arac_id>/bakim", methods=["POST"])
@giris_gerekli("GARAJ")
def arac_bakim(arac_id):
    a = sorgu("SELECT arac_id, plaka, garaj_id FROM arac WHERE arac_id = %s", (arac_id,), tek=True)
    if not a:
        abort(404)
    if session["rol"] == "GARAJ" and a["garaj_id"] != session["garaj_id"]:
        abort(403)
    if request.form.get("islem") == "tamamla":
        try:
            tutar = sayi_oku(request.form.get("tutar", "") or "0")
        except ValueError:
            tutar = -1
        if tutar < 0:
            flash("Bakım tutarı geçersiz.", "hata")
            return redirect(request.referrer or url_for("garaj_panel"))
        ok, r = calistir("CALL sp_bakim_tamamla(%s, %s, %s::numeric, %s)",
                         (arac_id, request.form.get("aciklama", "").strip(), tutar, session["uid"]))
        mesaj = f"{a['plaka']} bakımı tamamlandı, araç müsait."
    else:
        ok, r = calistir("CALL sp_arac_bakima_al(%s, %s)", (arac_id, session["uid"]))
        mesaj = f"{a['plaka']} bakıma alındı."
    flash(mesaj if ok else r, "basari" if ok else "hata")
    return redirect(request.referrer or url_for("garaj_panel"))


# ---------------------------------------------------------------------------
# EXCEL / CSV DIŞA AKTARMA — her rol yalnızca görebildiği talepleri indirir
# ---------------------------------------------------------------------------
@app.route("/disa-aktar/talepler.csv")
@giris_gerekli()
def talep_csv():
    kosul, f = _talep_filtre()
    rol = session["rol"]
    kapsam = {"TALEP": "talep_eden_id = %(uid)s", "GARAJ": "garaj_id = %(garaj)s",
              "AMIR": "talep_eden_birim_id = %(birim)s", "SOFOR": "sofor_kullanici_id = %(uid)s"}.get(rol, "TRUE")
    satirlar = sorgu(f"SELECT * FROM v_talep_detay WHERE {kapsam} AND {kosul} ORDER BY talep_id",
                     {**f, "uid": session["uid"], "garaj": session.get("garaj_id"), "birim": session.get("birim_id")})
    tampon = io.StringIO()
    w = csv.writer(tampon, delimiter=";")
    w.writerow(["Talep No", "Durum", "Garaj", "Talep Eden", "Birim", "Çıkış Yeri", "Varış Yeri", "Gidiş",
                "Dönüş", "Yolcu", "Amaç", "Plaka", "Araç", "Şoför", "Çıkış KM", "Dönüş KM", "Masraf (TL)"])
    for t in satirlar:
        w.writerow([t["talep_no"], DURUMLAR.get(t["durum"], t["durum"]), t["garaj_adi"], t["talep_eden"],
                    t["birim_adi"] or "", t["cikis_yeri"], t["varis_yeri"], tarih_filtre(t["gidis_zamani"]),
                    tarih_filtre(t["donus_zamani"]) if t["donus_zamani"] else "", t["yolcu_sayisi"], t["amac"],
                    t["plaka"] or "", t["arac_bilgi"] or "", t["sofor_adi"] or "", t["cikis_km"] or "",
                    t["donus_km"] or "", str(t["masraf_toplam"]).replace(".", ",")])
    ad = f"talepler_{date.today():%Y%m%d}.csv"
    return Response("\ufeff" + tampon.getvalue(), mimetype="text/csv; charset=utf-8",
                    headers={"Content-Disposition": f"attachment; filename={ad}"})


# ---------------------------------------------------------------------------
# RAPORLAR
# ---------------------------------------------------------------------------
@app.route("/rapor")
@giris_gerekli("GARAJ")
def rapor():
    if session["rol"] == "ADMIN":
        gid = request.args.get("garaj", type=int)
    else:
        gid = session["garaj_id"]
    garajlar = sorgu("SELECT garaj_id, garaj_adi FROM garaj ORDER BY garaj_id")
    ozet = [o for o in sorgu("SELECT * FROM fn_garaj_ozet()") if gid is None or o["garaj_id"] == gid]
    aylik = sorgu("""SELECT ay, COUNT(t.talep_id) n
                        FROM generate_series(date_trunc('month', now()) - interval '5 month',
                                             date_trunc('month', now()), interval '1 month') ay
                   LEFT JOIN talep t ON date_trunc('month', t.olusturma) = ay
                                    AND (%(g)s::int IS NULL OR t.garaj_id = %(g)s::int)
                    GROUP BY ay ORDER BY ay""", {"g": gid})
    for a in aylik:
        a["etiket"] = f"{AYLAR[a['ay'].month - 1]} {a['ay']:%y}"
    birimler = sorgu("SELECT * FROM fn_birim_talep_ozet(%s)", (gid,))
    araclar = sorgu("SELECT * FROM fn_arac_kullanim(%s)", (gid,))
    masraflar = sorgu("""SELECT tur, COUNT(*) adet, COALESCE(SUM(tutar), 0) toplam, SUM(litre) litre FROM masraf m
                           JOIN arac a USING (arac_id) WHERE %(g)s::int IS NULL OR a.garaj_id = %(g)s::int
                          GROUP BY tur ORDER BY toplam DESC""", {"g": gid})
    bakim = sorgu("""SELECT COUNT(*) adet, COALESCE(SUM(tutar), 0) toplam FROM bakim b JOIN arac a USING (arac_id)
                       WHERE %(g)s::int IS NULL OR a.garaj_id = %(g)s::int""", {"g": gid}, tek=True)
    return render_template("rapor.html", gid=gid, garajlar=garajlar, ozet=ozet, aylik=aylik, birimler=birimler,
                           araclar=araclar, masraflar=masraflar, bakim=bakim)


# ---------------------------------------------------------------------------
# ADMIN PANELİ — tablo tanımlarıyla genel CRUD
# ---------------------------------------------------------------------------
# alan: (kolon, etiket, tip, seçenek_sorgusu / liste, zorunlu)
VARLIKLAR = {
    "garaj": {
        "baslik": "Garajlar", "tablo": "garaj", "pk": "garaj_id",
        "liste": """SELECT g.*, (SELECT COUNT(*) FROM arac a WHERE a.garaj_id=g.garaj_id) arac_sayisi,
                           (SELECT COUNT(*) FROM sofor s WHERE s.garaj_id=g.garaj_id) sofor_sayisi
                      FROM garaj g""",
        "ara": "concat_ws(' ', garaj_adi, adres, telefon)",
        "kolonlar": [("garaj_adi", "Garaj"), ("adres", "Adres"), ("telefon", "Telefon"),
                     ("kapasite", "Kapasite"), ("arac_sayisi", "Araç"), ("sofor_sayisi", "Şoför")],
        "alanlar": [("garaj_adi", "Garaj Adı", "text", None, True), ("adres", "Adres", "text", None, False),
                    ("telefon", "Telefon", "text", None, False), ("kapasite", "Kapasite", "number", None, True)],
    },
    "arac": {
        "baslik": "Araçlar", "tablo": "arac", "pk": "arac_id",
        "liste": """SELECT a.*, t.tip_adi, g.garaj_adi FROM arac a
                      JOIN arac_tipi t USING (tip_id) JOIN garaj g USING (garaj_id)""",
        "ara": "concat_ws(' ', plaka, marka, model, tip_adi, garaj_adi, durum::text)",
        "kolonlar": [("plaka", "Plaka"), ("marka", "Marka"), ("model", "Model"), ("model_yili", "Yıl"),
                     ("tip_adi", "Tip"), ("garaj_adi", "Garaj"), ("km", "KM"), ("durum", "Durum")],
        "alanlar": [("plaka", "Plaka (06 ABC 123)", "text", None, True), ("marka", "Marka", "text", None, True),
                    ("model", "Model", "text", None, True), ("model_yili", "Model Yılı", "number", None, False),
                    ("tip_id", "Araç Tipi", "select", "SELECT tip_id id, tip_adi ad FROM arac_tipi ORDER BY 1", True),
                    ("garaj_id", "Garaj", "select", "SELECT garaj_id id, garaj_adi ad FROM garaj ORDER BY 1", True),
                    ("km", "Kilometre", "number", None, True),
                    ("son_bakim_km", "Son Bakım KM (boş = 0)", "number", None, False),
                    ("bakim_araligi", "Bakım Aralığı km (boş = 15000)", "number", None, False),
                    ("yakit_turu", "Yakıt Türü", "enum", list(YAKIT_TURLERI), False),
                    ("durum", "Durum", "enum:kaynak_durum", ["MUSAIT", "GOREVDE", "BAKIMDA", "IZINLI"], True)],
    },
    "sofor": {
        "baslik": "Şoförler", "tablo": "sofor", "pk": "sofor_id",
        "liste": """SELECT s.*, g.garaj_adi, k.kullanici_adi FROM sofor s JOIN garaj g USING (garaj_id)
                 LEFT JOIN kullanici k ON k.kullanici_id = s.kullanici_id""",
        "ara": "concat_ws(' ', ad_soyad, telefon, ehliyet_sinifi, garaj_adi, kullanici_adi, durum::text)",
        "kolonlar": [("ad_soyad", "Ad Soyad"), ("telefon", "Telefon"), ("ehliyet_sinifi", "Ehliyet"),
                     ("garaj_adi", "Garaj"), ("kullanici_adi", "Kullanıcı"), ("durum", "Durum")],
        "alanlar": [("ad_soyad", "Ad Soyad", "text", None, True), ("telefon", "Telefon", "text", None, False),
                    ("ehliyet_sinifi", "Ehliyet Sınıfı", "enum", EHLIYET_SINIFLARI, True),
                    ("garaj_id", "Garaj", "select", "SELECT garaj_id id, garaj_adi ad FROM garaj ORDER BY 1", True),
                    ("kullanici_id", "Bağlı Kullanıcı (şoför girişi)", "select",
                     """SELECT kullanici_id id, kullanici_adi || ' - ' || ad_soyad ad FROM kullanici
                         WHERE rol_id = (SELECT rol_id FROM rol WHERE rol_kodu='SOFOR') ORDER BY 2""", False),
                    ("durum", "Durum", "enum:kaynak_durum", ["MUSAIT", "GOREVDE", "BAKIMDA", "IZINLI"], True)],
    },
    "kullanici": {
        "baslik": "Kullanıcılar", "tablo": "kullanici", "pk": "kullanici_id",
        "liste": """SELECT k.*, CASE WHEN k.kilit_bitis > now() THEN k.kilit_bitis END kilitli,
                           r.rol_adi, g.garaj_adi, b.birim_adi FROM kullanici k JOIN rol r USING (rol_id)
                 LEFT JOIN garaj g USING (garaj_id) LEFT JOIN birim b USING (birim_id)""",
        "ara": "concat_ws(' ', kullanici_adi, ad_soyad, eposta, rol_adi, garaj_adi, birim_adi)",
        "kolonlar": [("kullanici_adi", "Kullanıcı Adı"), ("ad_soyad", "Ad Soyad"), ("rol_adi", "Rol"),
                     ("garaj_adi", "Garaj"), ("birim_adi", "Birim"), ("aktif", "Aktif"),
                     ("sifre_degismeli", "Şifre Değişmeli"), ("kilitli", "Kilitli (bitiş)"), ("son_giris", "Son Giriş")],
        "alanlar": [("kullanici_adi", "Kullanıcı Adı", "text", None, True),
                    ("sifre", "Şifre (düzenlemede boş = değişmez)", "password", None, False),
                    ("ad_soyad", "Ad Soyad", "text", None, True), ("eposta", "E-posta", "text", None, False),
                    ("rol_id", "Rol / Yetki", "select", "SELECT rol_id id, rol_adi ad FROM rol ORDER BY 1", True),
                    ("garaj_id", "Garaj (garaj yetkilisi / şoför)", "select",
                     "SELECT garaj_id id, garaj_adi ad FROM garaj ORDER BY 1", False),
                    ("birim_id", "Birim (talep eden / birim amiri)", "select",
                     "SELECT birim_id id, birim_adi ad FROM birim ORDER BY 2", False),
                    ("aktif", "Aktif", "checkbox", None, False)],
    },
    "birim": {
        "baslik": "Birimler", "tablo": "birim", "pk": "birim_id",
        "liste": "SELECT * FROM birim", "ara": "birim_adi",
        "kolonlar": [("birim_adi", "Birim")],
        "alanlar": [("birim_adi", "Birim Adı", "text", None, True)],
    },
    "arac_tipi": {
        "baslik": "Araç Tipleri", "tablo": "arac_tipi", "pk": "tip_id",
        "liste": "SELECT * FROM arac_tipi", "ara": "tip_adi",
        "kolonlar": [("tip_adi", "Tip"), ("kapasite", "Kapasite"), ("ehliyet_sinifi", "Gereken Ehliyet")],
        "alanlar": [("tip_adi", "Tip Adı", "text", None, True), ("kapasite", "Yolcu Kapasitesi", "number", None, True),
                    ("ehliyet_sinifi", "Gereken Ehliyet Sınıfı", "enum", EHLIYET_SINIFLARI, True)],
    },
    "masraf": {
        "baslik": "Masraflar", "tablo": "masraf", "pk": "masraf_id",
        "liste": """SELECT m.*, a.plaka, g.garaj_adi, t.talep_no, k.ad_soyad giren FROM masraf m
                      JOIN arac a USING (arac_id) JOIN garaj g ON g.garaj_id = a.garaj_id
                 LEFT JOIN gorevlendirme gr ON gr.gorev_id = m.gorev_id LEFT JOIN talep t ON t.talep_id = gr.talep_id
                 LEFT JOIN kullanici k ON k.kullanici_id = m.giren_id""",
        "ara": "concat_ws(' ', plaka, garaj_adi, talep_no, tur, aciklama, giren, fatura_no)",
        "kolonlar": [("tarih", "Tarih"), ("plaka", "Araç"), ("garaj_adi", "Garaj"), ("talep_no", "Talep"),
                     ("tur", "Tür"), ("tutar", "Tutar (TL)"), ("litre", "Miktar"), ("fatura_no", "Fiş No"),
                     ("aciklama", "Açıklama"), ("giren", "Giren")],
        "alanlar": [("arac_id", "Araç", "select", "SELECT arac_id id, plaka || ' - ' || marka || ' ' || model ad FROM arac ORDER BY 2", True),
                    ("gorev_id", "Görev (talep)", "select",
                     """SELECT gr.gorev_id id, t.talep_no || ' - ' || t.cikis_yeri || ' > ' || t.varis_yeri ad
                          FROM gorevlendirme gr JOIN talep t USING (talep_id) ORDER BY 2 DESC""", False),
                    ("tur", "Masraf Türü", "enum", list(MASRAF_TURLERI), True),
                    ("tutar", "Tutar (TL, yakıtta boş)", "decimal", None, False),
                    ("litre", "Miktar (yakıt: litre / kWh)", "decimal", None, False),
                    ("yakit_turu", "Yakıt Türü (yakıtta zorunlu)", "enum", list(YAKIT_TURLERI), False),
                    ("fatura_no", "Fatura / Fiş No (yakıtta zorunlu)", "text", None, False),
                    ("aciklama", "Açıklama", "text", None, False)],
    },
    "bakim": {
        "baslik": "Bakım Kayıtları", "tablo": "bakim", "pk": "bakim_id",
        "liste": """SELECT b.*, a.plaka, g.garaj_adi, k.ad_soyad yapan FROM bakim b
                      JOIN arac a USING (arac_id) JOIN garaj g ON g.garaj_id = a.garaj_id
                 LEFT JOIN kullanici k ON k.kullanici_id = b.yapan_id""",
        "ara": "concat_ws(' ', plaka, garaj_adi, aciklama, yapan)",
        "kolonlar": [("tarih", "Tarih"), ("plaka", "Araç"), ("garaj_adi", "Garaj"), ("km", "KM"),
                     ("aciklama", "Açıklama"), ("tutar", "Tutar (TL)"), ("yapan", "Kaydeden")],
        "alanlar": [("arac_id", "Araç", "select", "SELECT arac_id id, plaka || ' - ' || marka || ' ' || model ad FROM arac ORDER BY 2", True),
                    ("km", "Bakım KM", "number", None, True), ("aciklama", "Açıklama", "text", None, True),
                    ("tutar", "Tutar (TL)", "decimal", None, True)],
    },
}


def _varlik(ad):
    v = VARLIKLAR.get(ad)
    if not v:
        abort(404)
    return v


@app.route("/admin")
@giris_gerekli("ADMIN")
def admin_panel():
    kosul, f = _talep_filtre()
    ozet = sorgu("SELECT * FROM fn_garaj_ozet()")
    talepler, sayfa = sayfala(f"SELECT * FROM v_talep_detay WHERE {kosul} ORDER BY talep_id DESC", f)
    sayac = sorgu("""SELECT (SELECT COUNT(*) FROM kullanici) kullanici, (SELECT COUNT(*) FROM arac) arac,
                            (SELECT COUNT(*) FROM sofor) sofor, (SELECT COUNT(*) FROM talep) talep,
                            (SELECT COUNT(*) FROM talep WHERE durum = 'AMIR_BEKLIYOR') amir_bekleyen,
                            (SELECT COUNT(*) FROM arac WHERE durum = 'BAKIMDA') bakimda""", tek=True)
    return render_template("admin_panel.html", ozet=ozet, talepler=talepler, f=f, sayac=sayac, sayfa=sayfa)


@app.route("/admin/<ad>")
@giris_gerekli("ADMIN")
def admin_liste(ad):
    v = _varlik(ad)
    q = request.args.get("q", "").strip()
    kayitlar, sayfa = sayfala(f"SELECT * FROM ({v['liste']}) x WHERE (%(q)s = '' OR {v['ara']} ILIKE '%%' || %(q)s || '%%') "
                              f"ORDER BY {v['pk']}", {"q": q})
    return render_template("admin_liste.html", v=v, ad=ad, kayitlar=kayitlar, q=q, sayfa=sayfa)


@app.route("/admin/<ad>/form", methods=["GET", "POST"])
@app.route("/admin/<ad>/form/<int:kid>", methods=["GET", "POST"])
@giris_gerekli("ADMIN")
def admin_form(ad, kid=None):
    v = _varlik(ad)
    secenekler = {a[0]: sorgu(a[3]) for a in v["alanlar"] if a[2] == "select"}
    kayit = {}
    if kid:
        kayit = sorgu(sql.SQL("SELECT * FROM {} WHERE {} = %s").format(
            sql.Identifier(v["tablo"]), sql.Identifier(v["pk"])), (kid,), tek=True) or abort(404)

    if request.method == "POST":
        kolonlar, degerler = [], []
        for kolon, etiket, tip, _sec, zorunlu in v["alanlar"]:
            deger = request.form.get(kolon, "").strip()
            if tip == "checkbox":
                kolonlar.append((kolon, None)); degerler.append(kolon in request.form); continue
            if tip == "password":
                if not deger:
                    if not kid:
                        flash("Yeni kullanıcı için şifre zorunlu.", "hata"); break
                    continue
                kolonlar.append(("sifre_hash", "crypt")); degerler.append(deger); continue
            if zorunlu and deger == "":
                flash(f"'{etiket}' alanı zorunlu.", "hata"); break
            if ad == "arac" and kolon == "plaka":
                deger = deger.upper()
            if tip == "decimal" and deger:
                try:
                    deger = str(sayi_oku(deger))
                except ValueError:
                    flash(f"'{etiket}' alanına geçerli bir sayı girin.", "hata"); break
            kolonlar.append((kolon, tip.split(":")[1] if tip.startswith("enum:") else None))
            degerler.append(deger if deger != "" else None)
        else:
            def yer_tutucu(cast):
                if cast == "crypt":
                    return sql.SQL("crypt(%s, gen_salt('bf'))")
                if cast:
                    return sql.SQL("%s::{}").format(sql.Identifier(cast))
                return sql.SQL("%s")

            tablo = sql.Identifier(v["tablo"])
            if kid:
                q = sql.SQL("UPDATE {} SET {} WHERE {} = %s").format(
                    tablo, sql.SQL(", ").join(sql.SQL("{} = ").format(sql.Identifier(k)) + yer_tutucu(c)
                                              for k, c in kolonlar), sql.Identifier(v["pk"]))
                ok, r = calistir(q, (*degerler, kid))
            else:
                # Boş bırakılan alanlar gönderilmez: veritabanındaki DEFAULT değer kullanılır
                secili = [(k, d) for k, d in zip(kolonlar, degerler) if d is not None]
                kolonlar, degerler = [k for k, _ in secili], [d for _, d in secili]
                q = sql.SQL("INSERT INTO {} ({}) VALUES ({})").format(
                    tablo, sql.SQL(", ").join(sql.Identifier(k) for k, _ in kolonlar),
                    sql.SQL(", ").join(yer_tutucu(c) for _, c in kolonlar))
                ok, r = calistir(q, degerler)
            if ok:
                flash("Kayıt güncellendi." if kid else "Kayıt eklendi.", "basari")
                return redirect(url_for("admin_liste", ad=ad))
            flash(r, "hata")
        kayit = {**kayit, **request.form.to_dict()}
        if v["tablo"] == "kullanici":
            kayit["aktif"] = "aktif" in request.form
    elif not kid and ad == "kullanici":
        kayit = {"aktif": True}
    return render_template("admin_form.html", v=v, ad=ad, kid=kid, kayit=kayit, secenekler=secenekler)


@app.route("/admin/<ad>/sil/<int:kid>", methods=["POST"])
@giris_gerekli("ADMIN")
def admin_sil(ad, kid):
    v = _varlik(ad)
    if ad == "kullanici" and kid == session["uid"]:
        flash("Kendi hesabınızı silemezsiniz.", "hata")
        return redirect(url_for("admin_liste", ad=ad))
    ok, r = calistir(sql.SQL("DELETE FROM {} WHERE {} = %s").format(
        sql.Identifier(v["tablo"]), sql.Identifier(v["pk"])), (kid,))
    flash("Kayıt silindi." if ok else r, "basari" if ok else "hata")
    return redirect(url_for("admin_liste", ad=ad))


@app.route("/admin/kullanici/<int:kid>/sifre-sifirla", methods=["POST"])
@giris_gerekli("ADMIN")
def sifre_sifirla(kid):
    harfler = string.ascii_letters.replace("l", "").replace("I", "").replace("O", "")
    gecici = ("".join(secrets.choice(harfler) for _ in range(6))
              + "".join(secrets.choice("23456789") for _ in range(3)))
    k = sorgu("SELECT kullanici_adi FROM kullanici WHERE kullanici_id = %s", (kid,), tek=True) or abort(404)
    ok, r = calistir("CALL sp_sifre_sifirla(%s, %s, %s)", (kid, gecici, session["uid"]))
    if ok:
        flash(f"{k['kullanici_adi']} için geçici şifre: {gecici} — kullanıcı ilk girişte değiştirmek zorunda.", "bilgi")
    else:
        flash(r, "hata")
    return redirect(url_for("admin_liste", ad="kullanici"))


@app.route("/admin/denetim")
@giris_gerekli("ADMIN")
def denetim():
    f = {"tablo": request.args.get("tablo", ""), "islem": request.args.get("islem", ""),
         "q": request.args.get("q", "").strip()}
    kayitlar, sayfa = sayfala("""SELECT d.*, k.kullanici_adi FROM denetim_log d
                    LEFT JOIN kullanici k ON k.kullanici_id = d.kullanici_id
                        WHERE (%(tablo)s = '' OR d.tablo = %(tablo)s) AND (%(islem)s = '' OR d.islem = %(islem)s)
                          AND (%(q)s = '' OR concat_ws(' ', k.kullanici_adi, d.eski::text, d.yeni::text)
                                              ILIKE '%%' || %(q)s || '%%')
                        ORDER BY d.log_id DESC""", f)
    gizli = {"sifre_degisim", "son_giris", "olusturma"}
    for d in kayitlar:
        eski, yeni = d["eski"] or {}, d["yeni"] or {}
        if d["islem"] == "UPDATE":
            d["degisim"] = [(k, eski.get(k), yeni.get(k)) for k in yeni
                            if eski.get(k) != yeni.get(k) and k not in ("son_giris", "olusturma", "sifre_degisim")]
            if eski.get("sifre_degisim") != yeni.get("sifre_degisim"):
                d["degisim"].append(("şifre", "•••", "değiştirildi"))
        else:
            kaynak = yeni or eski
            d["ozet"] = ", ".join(f"{k}={v}" for k, v in kaynak.items()
                                 if not k.endswith("_id") and k not in gizli and v not in (None, ""))[:220]
    tablolar = [r["tablo"] for r in sorgu("SELECT DISTINCT tablo FROM denetim_log ORDER BY 1")]
    return render_template("denetim.html", kayitlar=kayitlar, f=f, tablolar=tablolar, sayfa=sayfa)


@app.errorhandler(400)
def gecersiz_istek(_e):
    return render_template("hata.html", kod=400,
                           mesaj=g.get("hata_mesaji") or
                           "Güvenlik doğrulaması başarısız (oturum süresi dolmuş olabilir). "
                           "Sayfayı yenileyip işlemi tekrar deneyin."), 400


@app.errorhandler(500)
def sunucu_hatasi(_e):
    return render_template("hata.html", kod=500,
                           mesaj="Beklenmeyen bir hata oluştu. İşlem kaydedilmedi; lütfen tekrar deneyin."), 500


@app.errorhandler(403)
def yasak(_e):
    return render_template("hata.html", kod=403, mesaj="Bu sayfaya erişim yetkiniz yok."), 403


@app.errorhandler(404)
def bulunamadi(_e):
    return render_template("hata.html", kod=404, mesaj="Sayfa bulunamadı."), 404


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=int(os.getenv("PORT", 5000)), debug=os.getenv("FLASK_DEBUG") == "1")
