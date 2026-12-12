"""Temel testler: giriş, rol yetkileri, talep CRUD, onay/kapatma, admin tanımları."""
import re
from ortak import kontrol, metin, bitir, uyg

app = uyg.app


def login(c, u, p="Sifre123", cap=None):
    c.get("/giris")
    with c.session_transaction() as s:
        kod = s["captcha"]
    return c.post("/giris", data={"kullanici_adi": u, "sifre": p, "captcha": cap or kod})


def chk(r, label, code=200, contains=None):
    ok = r.status_code == code and (contains is None or contains in metin(r))
    kontrol(label, ok, r.status_code)
    if not ok:
        print(metin(r)[:800])


c = app.test_client()
r = login(c, "personel1", cap="XXXXX"); chk(r, "yanlis captcha", 200, "Robot doğrulaması hatalı")
r = login(c, "personel1", p="yanlis"); chk(r, "yanlis sifre", 200, "hatalı")
r = login(c, "personel1"); chk(r, "talep login redirect", 302); print("  ->", r.location)
chk(c.get("/talepler"), "talepler")
chk(c.get("/talepler?q=Adliye"), "talep arama", 200, "Ankara Adliyesi")
chk(c.get("/garaj"), "talep->garaj yasak", 403)
chk(c.get("/admin"), "talep->admin yasak", 403)
r = c.post("/talep/yeni", data={"garaj_id":"1","tip_id":"1","cikis_yeri":"A","varis_yeri":"B","gidis_zamani":"2027-12-10T09:00","donus_zamani":"","yolcu_sayisi":"3","amac":"Test"}, follow_redirects=True)
chk(r, "yeni talep", 200, "birim amirinizin onayına")
tid = int(re.search(r"Talebiniz 0*(\d+) numaras", r.get_data(as_text=True)).group(1)); print("  talep", tid)
chk(c.get(f"/talep/{tid}/duzenle"), "duzenle form")
r = c.post(f"/talep/{tid}/duzenle", data={"garaj_id":"1","tip_id":"1","cikis_yeri":"A2","varis_yeri":"B","gidis_zamani":"2027-12-10T09:00","donus_zamani":"2027-12-10T08:00","yolcu_sayisi":"3","amac":"Test"}, follow_redirects=True)
chk(r, "duzenle chk_tarih hatasi", 200, "kurala uymuyor")
ca = app.test_client(); login(ca, "amir1"); r = ca.post(f"/amir/karar/{tid}", data={"karar":"onay"}, follow_redirects=True); chk(r, "amir onayi", 200, "garaja iletildi")
c2 = app.test_client(); login(c2, "balgat")
chk(c2.get("/garaj"), "garaj panel", 200, "BALGAT")
chk(c2.get("/garaj?durum=ONAYLANDI"), "garaj onaylanan")
chk(c2.get("/talep/3"), "baska garaj talebi yasak", 403)
chk(c2.get(f"/garaj/onay/{tid}"), "onay ekrani", 200, "Araç Seçin")
r = c2.post(f"/garaj/onay/{tid}", data={"arac_id":"3","sofor_id":"1"}); chk(r, "onay -> yazdir", 302); print("  ->", r.location)
chk(c2.get(r.location), "yazdir sayfasi", 200, "ARAÇ GÖREV FORMU")
r = c2.post(f"/garaj/onay/{tid}", data={"arac_id":"3","sofor_id":"1"}, follow_redirects=True); chk(r, "tekrar onay hatasi", 200, "BEKLIYOR")
c3 = app.test_client(); login(c3, "sofor1")
chk(c3.get("/sofor"), "sofor panel", 200, "06 BLG 103")
r = c2.post(f"/garaj/kapat/{tid}", data={"donus_km":"88500","yakit_alindi":"hayir"}, headers={"Referer":"/garaj"}, follow_redirects=True); chk(r, "kapat", 200, "kapatıldı")
r = c.post(f"/talep/{tid}/iptal", data={"neden":"x"}, follow_redirects=True); chk(r, "kapali talep iptal edilemez", 200, "değiştirilemez")
chk(c.get(f"/talep/{tid}"), "detay hareket", 200, "ONAYLANDI → KAPATILDI")
a = app.test_client(); login(a, "admin")
chk(a.get("/admin"), "admin panel", 200, "fn_garaj_ozet")
for e in ["garaj","arac","sofor","kullanici","birim","arac_tipi"]:
    chk(a.get(f"/admin/{e}"), f"liste {e}"); chk(a.get(f"/admin/{e}/form"), f"form {e}"); chk(a.get(f"/admin/{e}/form/1"), f"form edit {e}")
chk(a.get("/admin/arac?q=Master"), "arac arama", 200, "06 BLG 201")
r = a.post("/admin/arac/form", data={"plaka":"06 abc 999","marka":"Test","model":"X","model_yili":"2024","tip_id":"1","garaj_id":"2","km":"0","durum":"MUSAIT"}, follow_redirects=True); chk(r, "arac ekle", 200, "Kayıt eklendi")
r = a.post("/admin/arac/form", data={"plaka":"BOZUK","marka":"Test","model":"X","tip_id":"1","garaj_id":"2","km":"0","durum":"MUSAIT"}, follow_redirects=True); chk(r, "arac plaka check", 200, "kurala uymuyor")
r = a.post("/admin/kullanici/form", data={"kullanici_adi":"yeni1","sifre":"Deneme123","ad_soyad":"Yeni K","rol_id":"3","birim_id":"1","aktif":"on"}, follow_redirects=True); chk(r, "kullanici ekle", 200, "Kayıt eklendi")
r = a.post("/admin/kullanici/form/5", data={"kullanici_adi":"personel1","sifre":"","ad_soyad":"Ayşe Yılmaz K.","rol_id":"3","birim_id":"1","aktif":"on"}, follow_redirects=True); chk(r, "kullanici guncelle (sifre degismez)", 200, "Ayşe Yılmaz K.")
chk(login(app.test_client(), "personel1"), "guncelleme sonrasi eski sifre calisir", 302)
chk(login(app.test_client(), "yeni1", p="Deneme123"), "yeni kullanici giris", 302)
r = a.post("/admin/garaj/sil/1", follow_redirects=True); chk(r, "FK sil hatasi", 200, "silinemez")
r = a.post("/admin/birim/form", data={"birim_adi":"Silinecek"}, follow_redirects=True)
bid = a.get("/admin/birim?q=Silinecek").get_data(as_text=True); bid = re.search(r"/admin/birim/sil/(\d+)", bid).group(1)
chk(a.post(f"/admin/birim/sil/{bid}", follow_redirects=True), "birim sil", 200, "Kayıt silindi")
chk(a.get("/garaj?garaj=3"), "admin garaj ekrani", 200, "BATIKENT")
r = c.post("/sifre", data={"eski":"Sifre123","yeni":"YeniSifre9","tekrar":"YeniSifre9"}, follow_redirects=True); chk(r, "sifre degistir", 200, "güncellendi")
chk(login(app.test_client(), "personel1", p="YeniSifre9"), "yeni sifreyle giris", 302)
bitir()
