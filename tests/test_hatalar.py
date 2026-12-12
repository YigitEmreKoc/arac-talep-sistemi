"""Hata ve sınır durumu testleri: yetkisiz erişim, bozuk/eksik/aşırı girdiler, SQL enjeksiyonu,
XSS, açık yönlendirme, tekrarlanan işlemler. Hiçbir istek 500 (sunucu hatası) vermemeli."""
from ortak import q1, kontrol, giris, metin, bitir, uyg

sunucu_hatalari = []


def istek(c, yol, veri=None, **kw):
    r = c.post(yol, data=veri, **kw) if veri is not None else c.get(yol, **kw)
    if r.status_code >= 500:
        sunucu_hatalari.append(yol)
    return r


def nul_reddi(r):
    """NUL karakterli istek: 400 ve Türkçe 'geçersiz karakter' mesajı beklenir."""
    return r.status_code == 400 and "geçersiz karakter" in metin(r)


def talep_sayisi():
    return q1("SELECT count(*) FROM talep")[0]


def yeni_talep(**degis):
    v = {"garaj_id": 1, "tip_id": 1, "cikis_yeri": "Hata A", "varis_yeri": "Hata B",
         "gidis_zamani": "2027-05-10T09:00", "donus_zamani": "2027-05-10T12:00", "yolcu_sayisi": 2,
         "amac": "Hata testi"}
    v.update(degis)
    return {k: x for k, x in v.items() if x is not None}


p1, _ = giris("personel1")
p2, _ = giris("personel2")
b, _ = giris("balgat")
bt, _ = giris("batikent")
a, _ = giris("admin")
s1, _ = giris("sofor1")
am1, _ = giris("amir1")
anonim = uyg.app.test_client()
uid_p1 = q1("SELECT kullanici_id FROM kullanici WHERE kullanici_adi='personel1'")[0]
uid_p2 = q1("SELECT kullanici_id FROM kullanici WHERE kullanici_adi='personel2'")[0]

# ---------------------------------------------------------------- 1) Giriş yapmadan erişim
for yol in ["/talepler", "/talep/yeni", "/talep/1", "/garaj", "/admin", "/amir", "/sofor", "/rapor",
            "/bildirimler", "/disa-aktar/talepler.csv", "/yazdir/1", "/admin/denetim", "/sifre"]:
    r = istek(anonim, yol)
    kontrol(f"girişsiz {yol} -> giriş sayfası", r.status_code == 302 and "/giris" in r.location, r.status_code)
r = istek(anonim, "/talep/yeni", yeni_talep(amac="anonim"))
kontrol("girişsiz POST talep oluşturamaz", r.status_code in (302, 400)
        and q1("SELECT count(*) FROM talep WHERE amac='anonim'")[0] == 0, r.status_code)

# ---------------------------------------------------------------- 2) Giriş formu hataları
c = uyg.app.test_client()
c.get("/giris")
with c.session_transaction() as s:
    kod = s["captcha"]
r = istek(c, "/giris", {"kullanici_adi": "", "sifre": "", "captcha": kod})
with c.session_transaction() as s_:
    kontrol("boş kullanıcı adı/şifre reddedildi", r.status_code == 200 and "uid" not in s_)
r = istek(c, "/giris", {"kullanici_adi": "personel1", "sifre": "Sifre123", "captcha": kod})
kontrol("aynı captcha ikinci kez kullanılamaz", r.status_code == 200 and "Robot doğrulaması hatalı" in metin(r))
c.get("/giris")
with c.session_transaction() as s:
    kod = s["captcha"]
r = istek(c, "/giris", {"kullanici_adi": "x" * 5000, "sifre": "y" * 5000, "captcha": kod})
kontrol("çok uzun kullanıcı adı 500 vermez", r.status_code == 200)
c.get("/giris")
with c.session_transaction() as s:
    kod = s["captcha"]
r = istek(c, "/giris", {"kullanici_adi": "admin' --", "sifre": "' OR '1'='1", "captcha": kod})
kontrol("SQL enjeksiyonu ile giriş yapılamaz", r.status_code == 200 and "hatalı" in metin(r))
c.get("/giris")
with c.session_transaction() as s:
    kod = s["captcha"]
r = istek(c, "/giris", {"kullanici_adi": "admin\x00", "sifre": "Sifre123", "captcha": kod})
kontrol("NUL karakterli kullanıcı adı reddedildi (400)", nul_reddi(r), r.status_code)
r = istek(c, "/giris", {"kullanici_adi": "personel1"})
kontrol("eksik alanlı giriş 500 vermez", r.status_code == 200)

# ---------------------------------------------------------------- 3) Açık yönlendirme (open redirect)
for hedef in ["//kotu.com", "/\\kotu.com", "https://kotu.com", "/\\/kotu.com", "/%5Ckotu.com"]:
    c = uyg.app.test_client()
    c.get("/giris")
    with c.session_transaction() as s:
        kod = s["captcha"]
    r = c.post("/giris?next=" + hedef.replace("\\", "%5C") if "%" not in hedef else "/giris?next=" + hedef,
               data={"kullanici_adi": "personel3", "sifre": "Sifre123", "captcha": kod})
    yer = r.location or ""
    kontrol(f"next={hedef} dış siteye yönlendirmez", "kotu.com" not in yer, yer)

# ---------------------------------------------------------------- 4) Yetki: başkasının kaydı
t_p1 = q1("SELECT talep_id FROM talep WHERE talep_eden_id=%s ORDER BY talep_id LIMIT 1", uid_p1)[0]
kontrol("personel2 personel1'in talebini göremez", istek(p2, f"/talep/{t_p1}").status_code == 403)
kontrol("personel2 başkasının talebini düzenleyemez", istek(p2, f"/talep/{t_p1}/duzenle").status_code == 403)
durum_once = q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_p1)[0]
kontrol("personel2 başkasının talebini iptal edemez",
        istek(p2, f"/talep/{t_p1}/iptal", {"neden": "x"}).status_code == 403
        and q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_p1)[0] == durum_once)
kontrol("personel2 başkasının çıktısını alamaz", istek(p2, f"/yazdir/{t_p1}").status_code == 403)
for yol in ["/garaj", "/admin", "/amir", "/rapor", "/admin/kullanici", "/admin/denetim", "/istatistik/arac", "/istatistik/sofor"]:
    kontrol(f"şoför {yol} açamaz", istek(s1, yol).status_code == 403)
kontrol("personel admin formu POST edemez",
        istek(p1, "/admin/garaj/form", {"garaj_adi": "Sahte"}).status_code == 403
        and q1("SELECT count(*) FROM garaj WHERE garaj_adi='Sahte'")[0] == 0)
kontrol("personel kullanıcı silemez", istek(p1, f"/admin/kullanici/sil/{uid_p2}", {}).status_code == 403)
kontrol("personel şifre sıfırlayamaz", istek(p1, f"/admin/kullanici/{uid_p2}/sifre-sifirla", {}).status_code == 403)
t_btk = q1("SELECT talep_id FROM talep WHERE garaj_id=3 ORDER BY 1 LIMIT 1")
if t_btk:
    kontrol("balgat garajı batıkent talebini onaylayamaz",
            istek(b, f"/garaj/onay/{t_btk[0]}", {"arac_id": 1, "sofor_id": 1, "cikis_km": 1}).status_code == 403)
    kontrol("balgat garajı batıkent talebini kapatamaz",
            istek(b, f"/garaj/kapat/{t_btk[0]}", {"donus_km": 1}).status_code == 403)
kontrol("admin kendini silemez", "Kendi hesabınızı silemezsiniz" in metin(
    istek(a, f"/admin/kullanici/sil/{q1('SELECT kullanici_id FROM kullanici WHERE kullanici_adi=%s', 'admin')[0]}",
          {}, follow_redirects=True)))
kontrol("GET ile silme yapılamaz", istek(a, f"/admin/garaj/sil/1").status_code == 405)

# ---------------------------------------------------------------- 5) Geçersiz adresler
for yol in ["/talep/0", "/talep/999999", "/talep/99999999999999999999", "/talep/abc", "/yazdir/999999",
            "/bildirim/999999", "/admin/yok", "/admin/yok/form", "/admin/arac/form/999999", "/olmayan-sayfa",
            "/garaj/onay/999999", "/talep/-1"]:
    r = istek(a, yol)
    kontrol(f"{yol} -> 404", r.status_code == 404, r.status_code)
kontrol("404 sayfası Türkçe", "Sayfa bulunamadı" in metin(istek(a, "/olmayan-sayfa")))

# ---------------------------------------------------------------- 6) Liste filtrelerinde bozuk parametreler
for yol in ["/talepler?sayfa=abc", "/talepler?sayfa=-5", "/talepler?sayfa=999999", "/talepler?bas=2027-13-45",
            "/talepler?bas=abc&bit=%00", "/talepler?durum=OLMAYAN", "/talepler?q=%25%25%25", "/talepler?q=_",
            "/talepler?q=' OR 1=1 --", "/talepler?q=%00", "/talepler?q=" + "a" * 3000, "/talepler?gf=abc",
            "/talepler?durum=ONAYLANDI'%3B DROP TABLE talep%3B--"]:
    r = istek(p1, yol)
    kontrol(f"personel GET {yol[:45]} hatasız", r.status_code == 200 or ("%00" in yol and nul_reddi(r)), yol)
for yol in ["/garaj?garaj=abc", "/garaj?q=%00", "/rapor?garaj=abc", "/rapor?garaj=999", "/admin/denetim?tablo=%00",
            "/admin/denetim?sayfa=-1&islem=XYZ", "/admin/arac?q=%00", "/admin/kullanici?sayfa=abc",
            "/disa-aktar/talepler.csv?q=%00", "/amir?durum=XYZ&q=%00"]:
    c_ = a if not yol.startswith("/amir") else am1
    r = istek(c_, yol)
    kontrol(f"GET {yol[:45]} hatasız", r.status_code == 200 or ("%00" in yol and nul_reddi(r)), yol)
kontrol("SQL enjeksiyonu tabloyu silmedi", talep_sayisi() > 0)
kontrol("q=' OR 1=1 -- başkalarının talebini göstermez",
        "Hata testi" not in metin(istek(p2, "/talepler?q=' OR 1=1 --")))

# ---------------------------------------------------------------- 7) Talep formu: bozuk girdiler
once = talep_sayisi()
hatali = {
    "garaj yok": yeni_talep(garaj_id=None),
    "garaj metin": yeni_talep(garaj_id="abc"),
    "garaj olmayan": yeni_talep(garaj_id=999),
    "tip olmayan": yeni_talep(tip_id=999),
    "garaj çok büyük": yeni_talep(garaj_id="99999999999999"),
    "yolcu negatif": yeni_talep(yolcu_sayisi=-3),
    "yolcu sıfır": yeni_talep(yolcu_sayisi=0),
    "yolcu metin": yeni_talep(yolcu_sayisi="iki"),
    "yolcu çok büyük": yeni_talep(yolcu_sayisi="99999999999"),
    "gidiş bozuk": yeni_talep(gidis_zamani="abc"),
    "gidiş yok": yeni_talep(gidis_zamani=None),
    "gidiş boş": yeni_talep(gidis_zamani=""),
    "gidiş imkânsız tarih": yeni_talep(gidis_zamani="2027-02-30T10:00"),
    "dönüş gidişten önce": yeni_talep(donus_zamani="2027-05-10T08:00"),
    "çıkış yeri boşluk": yeni_talep(cikis_yeri="   "),
    "varış yeri yok": yeni_talep(varis_yeri=None),
    "amaç boş": yeni_talep(amac=""),
    "amaç çok uzun": yeni_talep(amac="x" * 20000),
    "çıkış yeri çok uzun": yeni_talep(cikis_yeri="y" * 5000),
    "NUL karakter": yeni_talep(amac="a\x00b"),
    "geçmiş tarih": yeni_talep(gidis_zamani="2020-01-01T09:00", donus_zamani="2020-01-01T10:00"),
}
for ad, veri in hatali.items():
    r = istek(p1, "/talep/yeni", veri, follow_redirects=True)
    kontrol(f"talep formu: {ad} -> hata mesajı", nul_reddi(r) or r.status_code == 200 and 'class="mesaj hata"' in metin(r)
            or "hata" in metin(r).lower() and "Talebiniz" not in metin(r), r.status_code)
kontrol("bozuk girdilerle hiç talep oluşmadı", talep_sayisi() == once, talep_sayisi() - once)
r = istek(p1, "/talep/yeni", yeni_talep(amac="<script>alert(1)</script>"), follow_redirects=True)
xss_id = q1("SELECT talep_id FROM talep WHERE amac='<script>alert(1)</script>'")
kontrol("XSS içerikli talep kaydedildi", xss_id is not None)
if xss_id:
    for c_, yol in [(p1, f"/talep/{xss_id[0]}"), (p1, "/talepler"), (am1, "/amir"), (p1, f"/yazdir/{xss_id[0]}")]:
        kontrol(f"XSS kaçışlı: {yol}", "<script>alert(1)</script>" not in metin(istek(c_, yol)))

# ---------------------------------------------------------------- 8) Onay / kapatma: bozuk girdi ve tekrar
t_bek = q1("SELECT talep_id FROM talep WHERE garaj_id=1 AND durum='BEKLIYOR' ORDER BY 1 LIMIT 1")[0]
for ad, veri in {"araç yok": {"sofor_id": 1, "cikis_km": 1}, "araç metin": {"arac_id": "x", "sofor_id": 1},
                 "başka garajın aracı": {"arac_id": q1("SELECT arac_id FROM arac WHERE garaj_id=3 LIMIT 1")[0],
                                         "sofor_id": 1},
                 "başka garajın şoförü": {"arac_id": 1,
                                          "sofor_id": q1("SELECT sofor_id FROM sofor WHERE garaj_id=3 LIMIT 1")[0]},
                 "olmayan araç": {"arac_id": 999999, "sofor_id": 1}}.items():
    r = istek(b, f"/garaj/onay/{t_bek}", veri, follow_redirects=True)
    kontrol(f"onay: {ad} reddedildi", r.status_code == 200
            and q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_bek)[0] == "BEKLIYOR", r.status_code)

# ehliyet: B sınıfı şoför minibüs (D1 gerekir) süremez
master = q1("SELECT a.arac_id FROM arac a JOIN arac_tipi t USING (tip_id) WHERE a.garaj_id=1 AND t.ehliyet_sinifi='D1' "
            "AND a.durum='MUSAIT' LIMIT 1")[0]
b_sofor = q1("SELECT sofor_id FROM sofor WHERE garaj_id=1 AND ehliyet_sinifi='B' AND durum='MUSAIT' LIMIT 1")[0]
r = istek(b, f"/garaj/onay/{t_bek}", {"arac_id": master, "sofor_id": b_sofor}, follow_redirects=True)
kontrol("B ehliyetli şoför minibüse atanamaz", "sınıfı ehliyet gerekir" in metin(r)
        and q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_bek)[0] == "BEKLIYOR")
sayfa = metin(istek(b, f"/garaj/onay/{t_bek}"))
kontrol("onay ekranında çıkış km alanı yok", 'name="cikis_km"' not in sayfa)
kontrol("onay ekranında araç ehliyet bilgisi", "D1 ehliyet" in sayfa and "data-surebildigi" in sayfa)
kontrol("geçersiz ehliyet sınıfı kaydedilemez", "mesaj hata" in metin(istek(
    a, f"/admin/sofor/form/{b_sofor}", {"ad_soyad": "X", "ehliyet_sinifi": "Z", "garaj_id": 1, "durum": "MUSAIT"},
    follow_redirects=True)))

t_kap = q1("SELECT talep_id FROM talep WHERE durum='KAPATILDI' LIMIT 1")
if t_kap:
    r = istek(a, f"/garaj/kapat/{t_kap[0]}", {"donus_km": 1}, follow_redirects=True)
    kontrol("kapalı talep tekrar kapatılamaz", r.status_code == 200 and 'mesaj hata' in metin(r))
    r = istek(a, f"/talep/{t_kap[0]}/iptal", {"neden": "x"}, follow_redirects=True)
    kontrol("kapalı talep iptal edilemez", r.status_code in (200, 403))
    r = istek(a, f"/garaj/onay/{t_kap[0]}", {"arac_id": 1, "sofor_id": 1}, follow_redirects=True)
    kontrol("kapalı talep yeniden onaylanamaz",
            q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_kap[0])[0] == "KAPATILDI")

# amir: karar verilmiş talebe tekrar karar
t_amir = q1("SELECT talep_id FROM talep WHERE durum='AMIR_BEKLIYOR' AND talep_eden_id IN "
            "(SELECT kullanici_id FROM kullanici WHERE birim_id=(SELECT birim_id FROM kullanici "
            "WHERE kullanici_adi='amir1')) LIMIT 1")
if t_amir:
    istek(am1, f"/amir/karar/{t_amir[0]}", {"karar": "onay"})
    r = istek(am1, f"/amir/karar/{t_amir[0]}", {"karar": "red", "neden": "x"}, follow_redirects=True)
    kontrol("amir aynı talebe iki kez karar veremez", r.status_code == 200
            and q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_amir[0])[0] == "BEKLIYOR")
    r = istek(am1, f"/amir/karar/{t_amir[0]}", {"karar": "bilinmeyen"}, follow_redirects=True)
    kontrol("amir bilinmeyen karar 500 vermez", r.status_code == 200)

# ---------------------------------------------------------------- 9) Masraf ve bakım tutarları
GARAJ_KULLANICI = {1: "balgat", 2: "mithatpasa", 3: "batikent"}
t_gorev, g_gorev = q1("SELECT t.talep_id, t.garaj_id FROM talep t JOIN gorevlendirme g USING (talep_id) "
                      "WHERE t.durum IN ('ONAYLANDI','KAPATILDI') ORDER BY t.talep_id LIMIT 1")
bg, _ = giris(GARAJ_KULLANICI[g_gorev])
m_once = q1("SELECT count(*) FROM masraf")[0]
for tutar in ["nan", "NaN", "inf", "-inf", "Infinity", "-5", "0", "abc", "", "1e400", "99999999999999999"]:
    r = istek(bg, f"/talep/{t_gorev}/masraf", {"tur": "OTOPARK", "tutar": tutar}, follow_redirects=True)
    kontrol(f"masraf tutar={tutar!r} reddedildi", r.status_code == 200 and 'mesaj hata' in metin(r), r.status_code)
for ad, veri in {"tür geçersiz": {"tur": "HEDIYE", "tutar": "10"}, "tür yok": {"tutar": "10"},
                 "litre negatif": {"tur": "YAKIT", "tutar": "10", "litre": "-4"},
                 "litre nan": {"tur": "YAKIT", "tutar": "10", "litre": "nan"},
                 "litre metin": {"tur": "YAKIT", "tutar": "10", "litre": "on"}}.items():
    r = istek(bg, f"/talep/{t_gorev}/masraf", veri, follow_redirects=True)
    kontrol(f"masraf {ad} reddedildi", r.status_code == 200 and 'mesaj hata' in metin(r), r.status_code)
kontrol("geçersiz masrafların hiçbiri kaydedilmedi", q1("SELECT count(*) FROM masraf")[0] == m_once,
        q1("SELECT count(*) FROM masraf")[0] - m_once)
kontrol("NaN/sonsuz tutar veritabanında yok",
        q1("SELECT count(*) FROM masraf WHERE tutar = 'NaN'::numeric OR tutar IN ('Infinity','-Infinity')")[0] == 0)
kontrol("başka garaj, görevin masrafını giremez",
        istek(b if g_gorev != 1 else bt, f"/talep/{t_gorev}/masraf", {"tur": "YAKIT", "tutar": "10"}).status_code == 403)
m_btk = q1("SELECT m.masraf_id FROM masraf m JOIN arac a USING (arac_id) WHERE a.garaj_id<>1 LIMIT 1")
if m_btk:
    kontrol("balgat başka garajın masrafını silemez", istek(b, f"/masraf/{m_btk[0]}/sil", {}).status_code == 403)

arac_musait = q1("SELECT arac_id FROM arac WHERE garaj_id=1 AND durum='MUSAIT' ORDER BY arac_id DESC LIMIT 1")[0]
istek(b, f"/garaj/arac/{arac_musait}/bakim", {"islem": "al"})
b_once = q1("SELECT count(*) FROM bakim")[0]
for tutar in ["nan", "inf", "-1", "abc", "1e400"]:
    r = istek(b, f"/garaj/arac/{arac_musait}/bakim", {"islem": "tamamla", "tutar": tutar, "aciklama": "x"},
              follow_redirects=True)
    kontrol(f"bakım tutar={tutar!r} reddedildi", r.status_code == 200 and 'mesaj hata' in metin(r), r.status_code)
kontrol("geçersiz bakımların hiçbiri kaydedilmedi", q1("SELECT count(*) FROM bakim")[0] == b_once)
kontrol("bakım: olmayan araç 404", istek(b, "/garaj/arac/999999/bakim", {"islem": "al"}).status_code == 404)
kontrol("bakım: başka garajın aracı 403",
        istek(b, f"/garaj/arac/{q1('SELECT arac_id FROM arac WHERE garaj_id=3 LIMIT 1')[0]}/bakim",
              {"islem": "al"}).status_code == 403)

# ---------------------------------------------------------------- 10) Şoför paneli
t_sofor = q1("SELECT talep_id FROM v_talep_detay WHERE sofor_kullanici_id=(SELECT kullanici_id FROM kullanici "
             "WHERE kullanici_adi='sofor1') AND durum='ONAYLANDI' AND yola_cikis IS NULL LIMIT 1")
if t_sofor:
    for km in ["abc", "-10", "", "99999999999"]:
        r = istek(s1, f"/sofor/basla/{t_sofor[0]}", {"cikis_km": km}, follow_redirects=True)
        kontrol(f"şoför çıkış km={km!r} reddedildi", r.status_code == 200 and "mesaj hata" in metin(r)
                and q1("SELECT yola_cikis FROM gorevlendirme WHERE talep_id=%s", t_sofor[0])[0] is None, r.status_code)
t_yabanci = q1("SELECT talep_id FROM v_talep_detay WHERE durum='ONAYLANDI' AND sofor_kullanici_id IS DISTINCT FROM "
               "(SELECT kullanici_id FROM kullanici WHERE kullanici_adi='sofor1') LIMIT 1")
if t_yabanci:
    r = istek(s1, f"/sofor/basla/{t_yabanci[0]}", {"cikis_km": 1}, follow_redirects=True)
    kontrol("şoför başkasının görevini başlatamaz", r.status_code in (200, 403)
            and q1("SELECT yola_cikis FROM gorevlendirme WHERE talep_id=%s", t_yabanci[0])[0] is None)
    r = istek(s1, f"/sofor/bitir/{t_yabanci[0]}", {"donus_km": 1}, follow_redirects=True)
    kontrol("şoför başkasının görevini bitiremez",
            q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_yabanci[0])[0] == "ONAYLANDI")

# ---------------------------------------------------------------- 11) Admin tanım formları
for ad, yol, veri in [
        ("araç km metin", "/admin/arac/form", {"plaka": "06 HT 1", "garaj_id": 1, "tip_id": 1, "marka": "X",
                                               "model": "Y", "km": "abc", "durum": "MUSAIT"}),
        ("araç durum geçersiz", "/admin/arac/form", {"plaka": "06 HT 2", "garaj_id": 1, "tip_id": 1, "marka": "X",
                                                     "model": "Y", "km": "1", "durum": "UCUYOR"}),
        ("araç km çok büyük", "/admin/arac/form", {"plaka": "06 HT 3", "garaj_id": 1, "tip_id": 1, "marka": "X",
                                                   "model": "Y", "km": "99999999999", "durum": "MUSAIT"}),
        ("araç tekrar plaka", "/admin/arac/form", {"plaka": q1("SELECT plaka FROM arac LIMIT 1")[0], "garaj_id": 1,
                                                   "tip_id": 1, "marka": "X", "model": "Y", "km": "1",
                                                   "durum": "MUSAIT"}),
        ("garaj ad çok uzun", "/admin/garaj/form", {"garaj_adi": "G" * 5000}),
        ("garaj NUL", "/admin/garaj/form", {"garaj_adi": "G\x00"}),
        ("kullanıcı tekrar ad", "/admin/kullanici/form", {"kullanici_adi": "personel1", "ad_soyad": "X",
                                                          "rol_id": 1, "sifre": "Deneme123"}),
        ("masraf tutar nan", "/admin/masraf/form", {"arac_id": 1, "tur": "YAKIT", "tutar": "nan"}),
        ("masraf tutar inf", "/admin/masraf/form", {"arac_id": 1, "tur": "YAKIT", "tutar": "Infinity"}),
        ("bakım tutar metin", "/admin/bakim/form", {"arac_id": 1, "km": "1", "tutar": "çok"})]:
    r = istek(a, yol, veri, follow_redirects=True)
    kontrol(f"admin: {ad} reddedildi", nul_reddi(r) or r.status_code == 200 and "mesaj hata" in metin(r)
            and "Kayıt eklendi" not in metin(r), r.status_code)
kontrol("NaN masraf yok (admin)", q1("SELECT count(*) FROM masraf WHERE tutar='NaN'::numeric "
                                     "OR tutar IN ('Infinity','-Infinity')")[0] == 0)
kontrol("FK'li kayıt silinemez mesajı", "silinemez" in metin(istek(a, "/admin/arac_tipi/sil/1", {},
                                                                    follow_redirects=True)))
kontrol("olmayan kaydı silmek 500 vermez", istek(a, "/admin/garaj/sil/999999", {}).status_code in (302, 404))

# ---------------------------------------------------------------- 12) Şifre değiştirme
c, _ = giris("personel4")
for ad, veri in {"kısa": {"eski": "Sifre123", "yeni": "a1", "tekrar": "a1"},
                 "rakamsız": {"eski": "Sifre123", "yeni": "abcdefghij", "tekrar": "abcdefghij"},
                 "eşleşmiyor": {"eski": "Sifre123", "yeni": "Yenisifre1", "tekrar": "Yenisifre2"},
                 "eski yanlış": {"eski": "yanlis", "yeni": "Yenisifre1", "tekrar": "Yenisifre1"},
                 "alan yok": {}}.items():
    r = istek(c, "/sifre", veri, follow_redirects=True)
    kontrol(f"şifre {ad} reddedildi", r.status_code == 200 and "mesaj hata" in metin(r))
kontrol("eski şifre hâlâ geçerli", giris("personel4")[1].status_code == 302)

# ---------------------------------------------------------------- 13) Oturum
c, _ = giris("personel5")
c.get("/cikis")
kontrol("çıkıştan sonra sayfa açılmaz", c.get("/talepler").status_code == 302)
with c.session_transaction() as s:
    s["uid"], s["rol"] = 1, "ADMIN"  # imzasız oturum değil: test istemcisi gizli anahtarla imzalar
kontrol("gizli anahtarsız sahte çerez kabul edilmez",
        uyg.app.test_client().get("/admin", headers={"Cookie": "session=eyJ1aWQiOjEsInJvbCI6IkFETUlOIn0.sahte"})
        .status_code == 302)

# ---------------------------------------------------------------- Sonuç
kontrol("hiçbir istek 500 sunucu hatası vermedi", not sunucu_hatalari, sunucu_hatalari)
bitir()
