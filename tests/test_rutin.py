"""Rutin (tekrarlayan) talep testleri: oluşturma, gün seçimi, doğrulama, yetki, durdurma."""
from datetime import date, timedelta
from ortak import q1, kontrol, giris, metin, bitir, uyg

b, _ = giris("balgat")
bt, _ = giris("batikent")
p1, _ = giris("personel1")
a, _ = giris("admin")

yarin = date.today() + timedelta(days=1)
# Yarından başlayan 14 günlük aralık: her gün için bir talep
bas = yarin + timedelta(days=(7 - yarin.weekday()) % 7)   # bir sonraki pazartesi
bit = bas + timedelta(days=13)


def form(**d):
    v = {"cikis_yeri": "Balgat Garajı", "varis_yeri": "Genel Müdürlük", "baslangic": bas.isoformat(), "bitis": bit.isoformat(), "gidis_saati": "08:00", "donus_saati": "17:30",
         "tip_id": "2", "yolcu_sayisi": "12", "amac": "Personel servisi"}
    v.update(d)
    return {k: x for k, x in v.items() if x is not None}


def rutin_sayisi():
    return q1("SELECT count(*) FROM rutin_talep")[0]


r = b.get("/rutin")
kontrol("garaj rutin sayfası açılıyor", r.status_code == 200 and "Yeni rutin talep" in metin(r))
kontrol("gün seçimi yok", 'name="gunler"' not in metin(r))
kontrol("menüde Rutin Talepler var", "Rutin Talepler" in metin(b.get("/garaj")))
kontrol("personel rutin sayfasına giremez", p1.get("/rutin").status_code in (302, 403))
kontrol("admin rutin sayfasını açar", a.get("/rutin?garaj=2").status_code == 200)

once = q1("SELECT count(*) FROM talep")[0]
r = b.post("/rutin", data=form(), follow_redirects=True)
kontrol("rutin talep oluşturuldu", "14 gün için talep oluşturuldu" in metin(r), metin(r)[:300])
rid = q1("SELECT max(rutin_id) FROM rutin_talep")[0]
kontrol("14 talep üretildi", q1("SELECT count(*) FROM talep WHERE rutin_id=%s", rid)[0] == 14)
kontrol("toplam talep 14 arttı", q1("SELECT count(*) FROM talep")[0] == once + 14)
kontrol("talepler garaja BEKLIYOR düştü",
        q1("SELECT count(*) FROM talep WHERE rutin_id=%s AND durum='BEKLIYOR' AND garaj_id=1", rid)[0] == 14)
kontrol("hafta sonu dahil her gün",
        q1("SELECT count(DISTINCT gidis_zamani::date) FROM talep WHERE rutin_id=%s", rid)[0] == 14)
kontrol("saatler doğru", q1("""SELECT bool_and(gidis_zamani::time = '08:00' AND donus_zamani::time = '17:30')
                                FROM talep WHERE rutin_id=%s""", rid)[0])
kontrol("talep numaraları verildi", q1("SELECT count(talep_no) FROM talep WHERE rutin_id=%s", rid)[0] == 14)
kontrol("gelen taleplerde Rutin etiketi", "Rutin" in metin(b.get("/garaj")))
kontrol("listede görünüyor", "Personel servisi" in metin(b.get("/rutin")))
kontrol("ikinci üretim tekrar eklemez", q1("SELECT fn_rutin_talep_uret(%s)", rid)[0] == 0)
kontrol("diğer garaj görmez", "Henüz rutin talep yok" in metin(bt.get("/rutin")))

# Doğrulama hataları: kayıt oluşmamalı, 500 olmamalı
for ad, veri, mesaj in [
    ("bitiş başlangıçtan önce", form(bitis=(bas - timedelta(days=1)).isoformat()), "Bitiş tarihi"),
    ("1 yıldan uzun", form(bitis=(bas + timedelta(days=400)).isoformat()), "1 yıllık"),
    ("dönüş gidişten önce", form(donus_saati="07:00"), "Dönüş saati"),
    ("bozuk saat", form(gidis_saati="25:99"), "geçersiz"),
    ("bozuk tarih", form(baslangic="abc"), "geçersiz"),
    ("boş güzergâh", form(cikis_yeri="  "), "boş bırakılamaz"),
    ("yolcu sınır dışı", form(yolcu_sayisi="200"), "1 ile 80"),
    ("geçmiş aralık", form(baslangic="2020-01-01", bitis="2020-02-01"), "ileri bir tarih yok"),
]:
    n = rutin_sayisi()
    r = b.post("/rutin", data=veri, follow_redirects=True)
    kontrol(f"red: {ad}", r.status_code == 200 and mesaj in metin(r) and rutin_sayisi() == n, metin(r)[:200])

# Durdurma: bekleyenler iptal, atanmış talep korunur
ilk = q1("SELECT talep_id FROM talep WHERE rutin_id=%s ORDER BY gidis_zamani LIMIT 1", rid)[0]
kontrol("başka garaj durduramaz", bt.post(f"/rutin/{rid}/durdur").status_code == 403)
kontrol("yok olan rutin 404", b.post("/rutin/999999/durdur").status_code == 404)
r = b.post(f"/rutin/{rid}/durdur", follow_redirects=True)
kontrol("durdurma mesajı", "bekleyen 14 talep iptal edildi" in metin(r), metin(r)[:300])
kontrol("rutin pasif", q1("SELECT aktif FROM rutin_talep WHERE rutin_id=%s", rid)[0] is False)
kontrol("bekleyen kalmadı", q1("SELECT count(*) FROM talep WHERE rutin_id=%s AND durum='BEKLIYOR'", rid)[0] == 0)
kontrol("iptal nedeni yazıldı", q1("SELECT iptal_nedeni FROM talep WHERE talep_id=%s", ilk)[0] == "Rutin talep durduruldu")
kontrol("durmuş rutin yeni talep üretmez", q1("SELECT fn_rutin_talep_uret(%s)", rid)[0] == 0)
kontrol("listede Durduruldu", "Durduruldu" in metin(b.get("/rutin")))

bitir()
