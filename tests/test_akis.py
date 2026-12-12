"""Uçtan uca iş akışı testleri: amir onayı, çakışma, şoför, bakım, CSV, rapor, şifre, CSRF, kilit, bildirim."""
import re
from ortak import *  # noqa: F401,F403
from ortak import DB, q1, kontrol, giris, metin, bitir, uyg, _ham_ac  # noqa: F401
# --- rollerin sayfaları açılıyor mu
sayfalar = {"admin": ["/admin", "/garaj", "/istatistik/arac?garaj=2", "/istatistik/sofor?garaj=3", "/amir", "/rapor", "/admin/denetim", "/admin/masraf", "/admin/bakim",
                      "/admin/masraf/form", "/admin/bakim/form", "/admin/kullanici", "/admin/arac/form/1",
                      "/admin?durum=IPTAL&bas=2020-01-01&bit=2030-01-01&gf=2", "/admin/denetim?tablo=arac&islem=UPDATE"],
            "balgat": ["/garaj", "/rapor", "/istatistik/arac", "/istatistik/sofor", "/garaj?durum=ONAYLANDI&bas=hatali&q=Gölbaşı", "/talep/1"],
            "amir1": ["/amir", "/amir?durum=", "/talep/1"],
            "personel1": ["/talepler", "/talepler?bas=2020-01-01", "/talep/yeni"],
            "sofor1": ["/sofor"]}
istemci = {}
for kadi, liste in sayfalar.items():
    c, r = giris(kadi)
    istemci[kadi] = c
    kontrol(f"{kadi} giriş", r.status_code == 302, r.status_code)
    for s in liste:
        r = c.get(s)
        kontrol(f"{kadi} GET {s}", r.status_code == 200, r.status_code)

# --- yetki: amir2 başka birimin talebini göremez, personel /amir açamaz
kontrol("personel /amir yasak", istemci["personel1"].get("/amir").status_code == 403)
c2, _ = giris("amir2")
kontrol("amir2 birim1 talebini göremez", c2.get("/talep/1").status_code == 403)
kontrol("amir /garaj yasak", c2.get("/garaj").status_code == 403)

# --- 1) Birim amiri akışı
p1 = istemci["personel1"]
r = p1.post("/talep/yeni", data={"garaj_id": 1, "tip_id": 1, "cikis_yeri": "Test A", "varis_yeri": "Test B",
                                 "gidis_zamani": "2027-03-10T09:00", "donus_zamani": "2027-03-10T12:00",
                                 "yolcu_sayisi": 2, "amac": "Test amir akışı"}, follow_redirects=True)
kontrol("yeni talep amire gitti", "birim amirinizin onayına" in metin(r))
tid = q1("SELECT talep_id FROM talep WHERE amac='Test amir akışı'")[0]
kontrol("durum AMIR_BEKLIYOR", q1("SELECT durum::text FROM talep WHERE talep_id=%s", tid)[0] == "AMIR_BEKLIYOR")
kontrol("garaj listesinde görünmüyor", "Test amir akışı" not in metin(istemci["balgat"].get("/garaj")))
kontrol("amir1 listesinde görünüyor", "Test amir akışı" in metin(istemci["amir1"].get("/amir")))
r = c2.post(f"/amir/karar/{tid}", data={"karar": "onay"})
kontrol("amir2 karar veremez", r.status_code == 403)
r = istemci["amir1"].post(f"/amir/karar/{tid}", data={"karar": "onay"}, follow_redirects=True)
kontrol("amir1 onayladı", "garaja iletildi" in metin(r))
kontrol("durum BEKLIYOR", q1("SELECT durum::text FROM talep WHERE talep_id=%s", tid)[0] == "BEKLIYOR")
r = p1.get(f"/talep/{tid}/duzenle", follow_redirects=True)
kontrol("amir onayından sonra düzenlenemez", "düzenlenemez" in metin(r))
hareket = [h[0] for h in DB.execute("SELECT aciklama FROM talep_hareket WHERE talep_id=%s ORDER BY sira_no", (tid,))]
kontrol("hareket geçmişi", hareket == ["Talep oluşturuldu, birim amiri onayı bekleniyor",
                                       "Birim amiri onayladı, garaja iletildi"], hareket)
# red
p1.post("/talep/yeni", data={"garaj_id": 1, "tip_id": 1, "cikis_yeri": "X", "varis_yeri": "Y",
                             "gidis_zamani": "2027-03-11T09:00", "yolcu_sayisi": 1, "amac": "Test red"})
tid_red = q1("SELECT talep_id FROM talep WHERE amac='Test red'")[0]
istemci["amir1"].post(f"/amir/karar/{tid_red}", data={"karar": "red", "neden": "Bütçe yok"})
kontrol("amir reddi IPTAL", q1("SELECT durum::text, iptal_nedeni FROM talep WHERE talep_id=%s", tid_red)
        == ("IPTAL", "Birim amiri reddetti: Bütçe yok"))

# --- 2) Rezervasyon çakışma kontrolü (araç 1 = 06 BLG 101, şoför 1 = Ali Kaya)
b = istemci["balgat"]
r = b.post(f"/garaj/onay/{tid}", data={"arac_id": 1, "sofor_id": 1})
kontrol("talep onaylandı", r.status_code == 302 and "/yazdir/" in r.location, r.location)
p1.post("/talep/yeni", data={"garaj_id": 1, "tip_id": 1, "cikis_yeri": "C", "varis_yeri": "D",
                             "gidis_zamani": "2027-03-10T10:00", "donus_zamani": "2027-03-10T11:00",
                             "yolcu_sayisi": 1, "amac": "Test çakışan"})
tid2 = q1("SELECT talep_id FROM talep WHERE amac='Test çakışan'")[0]
istemci["amir1"].post(f"/amir/karar/{tid2}", data={"karar": "onay"})
sayfa = metin(b.get(f"/garaj/onay/{tid2}"))
kontrol("onay ekranında araç dolu gösteriliyor", "bu saatlerde dolu" in sayfa and "bu saatlerde görevde" in sayfa)
r = b.post(f"/garaj/onay/{tid2}", data={"arac_id": 1, "sofor_id": 2}, follow_redirects=True)
kontrol("çakışan araç reddedildi", "bu saatlerde" in metin(r) and "ayrılmış" in metin(r))
r = b.post(f"/garaj/onay/{tid2}", data={"arac_id": 2, "sofor_id": 1}, follow_redirects=True)
kontrol("çakışan şoför reddedildi", "görevli" in metin(r))
r = b.post(f"/garaj/onay/{tid2}", data={"arac_id": 2, "sofor_id": 2})
kontrol("uygun kaynakla onay", r.status_code == 302)
# ileri tarihli ikinci rezervasyon: araç 1 GOREVDE ama talep 2 (2 gün sonra) saatleri boş
gid2 = 2
kontrol("talep2 BEKLIYOR", q1("SELECT durum::text FROM talep WHERE talep_id=2")[0] == "BEKLIYOR")
r = b.post("/garaj/onay/2", data={"arac_id": 5, "sofor_id": 1})   # Master (kapasite 15), Ali Kaya
kontrol("GOREVDE araç/şoför ileri tarihe atanabildi", r.status_code == 302,
        metin(b.get("/garaj")) if r.status_code != 302 else "")
b.post(f"/garaj/kapat/{tid}", data={"donus_km": 45300, "yakit_alindi": "hayir"})
kontrol("kapanış sonrası şoför GOREVDE kalır (başka görevi var)",
        q1("SELECT durum::text FROM sofor WHERE sofor_id=1")[0] == "GOREVDE")
kontrol("araç 1 MUSAIT oldu", q1("SELECT durum::text, km FROM arac WHERE arac_id=1") == ("MUSAIT", 45300))

# --- 3) Şoför paneli: yola çık, masraf, dön  (talep 2: araç 5 = 06 BLG 201, bakıma 1600 km)
s1 = istemci["sofor1"]
kontrol("talep no 4 haneli", q1("SELECT talep_no FROM talep WHERE talep_id=2")[0] == "0002")
kontrol("şoför görevi görüyor", "Yola çıktım" in metin(s1.get("/sofor")))
cikis = q1("SELECT cikis_km FROM gorevlendirme WHERE talep_id=2")[0]
ok_km = False
try:
    DB.execute("UPDATE gorevlendirme SET cikis_km = cikis_km + 10 WHERE talep_id=2")
except Exception as e:
    ok_km = "değiştirilemez" in str(e)
kontrol("çıkış km veritabanında değiştirilemez", ok_km)
r = s1.post("/sofor/basla/2", data={"cikis_km": 100}, follow_redirects=True)
kontrol("şoförün gönderdiği km yok sayıldı", q1("SELECT cikis_km FROM gorevlendirme WHERE talep_id=2")[0] == cikis)
kontrol("yola çıkış kaydedildi", "Çıkış kaydedildi" in metin(r))
kontrol("garaj ekranında YOLDA", "YOLDA" in metin(b.get("/garaj?durum=ONAYLANDI")))
from datetime import datetime as _dt
r = s1.post("/talep/2/yakit", data={"yakit_turu": "MOTORIN", "miktar": "35", "fatura_no": "B-1001"},
            follow_redirects=True)
kontrol("şoför yakıt fişi girdi", "1 yakıt fişi kaydedildi" in metin(r), metin(r)[:300])
r = s1.post("/talep/2/masraf", data={"tur": "YAKIT", "tutar": "100"}, follow_redirects=True)
kontrol("masraf formundan yakıt girilemez", "Yakıt fişi ekle" in metin(r) and "mesaj hata" in metin(r))
r = s1.post("/talep/2/masraf", data={"tur": "OTOPARK", "tutar": "50", "litre": "5"}, follow_redirects=True)
kontrol("otoparkta litre trigger ile silindi",
        q1("SELECT litre FROM masraf WHERE tur='OTOPARK' AND gorev_id=(SELECT gorev_id FROM gorevlendirme WHERE talep_id=2)")[0] is None)
kontrol("masraf aracı görevin aracı", q1("SELECT DISTINCT arac_id FROM masraf WHERE gorev_id=(SELECT gorev_id FROM gorevlendirme WHERE talep_id=2)")[0] == 5)
kontrol("başka şoför göremez", giris("sofor2")[0].get("/talep/2").status_code == 403)
r = s1.post("/sofor/bitir/2", data={"donus_km": 90500, "yakit_alindi": "hayir"}, follow_redirects=True)
kontrol("şoför dönüşü kapattı", "Görev kapatıldı" in metin(r), metin(r)[:300])

# --- 4) Bakım takibi: 90500 - 75000 >= 15000 → otomatik BAKIMDA
kontrol("bakım km aşıldı, araç BAKIMDA", q1("SELECT durum::text FROM arac WHERE arac_id=5")[0] == "BAKIMDA")
kontrol("şoför MUSAIT", q1("SELECT durum::text FROM sofor WHERE sofor_id=1")[0] == "MUSAIT")
r = b.post("/garaj/arac/5/bakim", data={"islem": "tamamla", "aciklama": "Test bakım", "tutar": "3200"},
           follow_redirects=True)
kontrol("bakım tamamlandı", "bakımı tamamlandı" in metin(r))
kontrol("sayaç sıfırlandı", q1("SELECT durum::text, son_bakim_km FROM arac WHERE arac_id=5") == ("MUSAIT", 90500))
kontrol("bakım kaydı", q1("SELECT count(*) FROM bakim WHERE aciklama='Test bakım'")[0] == 1)
r = b.post("/garaj/arac/2/bakim", data={"islem": "al"}, follow_redirects=True)
kontrol("GOREVDE araç bakıma alınamaz", "Sadece müsait" in metin(r))
r = b.post("/garaj/arac/3/bakim", data={"islem": "al"}, follow_redirects=True)
kontrol("müsait araç bakıma alındı", "bakıma alındı" in metin(r))
kontrol("başka garajın aracı yasak", b.post("/garaj/arac/11/bakim", data={"islem": "al"}).status_code == 403)

# --- 5) CSV
r = b.get("/disa-aktar/talepler.csv?durum=KAPATILDI")
csv_metin = r.data.decode("utf-8")
kontrol("CSV indirildi", r.status_code == 200 and csv_metin.startswith("﻿Talep No;Durum"), csv_metin[:60])
kontrol("CSV yalnız kendi garajı", "BATIKENT" not in csv_metin and "BALGAT GARAJ" in csv_metin)
kontrol("CSV masraf toplamı (yakıt fişinde tutar yok)", ";50,00" in csv_metin, csv_metin)
r = p1.get("/disa-aktar/talepler.csv")
kontrol("personel CSV sadece kendi", all(";Ayşe Yılmaz;" in l for l in r.data.decode("utf-8").splitlines()[1:]))

# --- 6) Rapor ve denetim
r = metin(b.get("/rapor"))
kontrol("rapor araç km", "06 BLG 201" in r and "2.100" in r)
r = metin(istemci["admin"].get("/admin/denetim?tablo=arac"))
kontrol("denetim: balgat'ın araç değişiklikleri", "balgat" in r and "BAKIMDA" in r)

# --- 7) Admin şifre sıfırlama ve zorunlu değişim
a = istemci["admin"]
pid = q1("SELECT kullanici_id FROM kullanici WHERE kullanici_adi='personel2'")[0]
r = a.post(f"/admin/kullanici/{pid}/sifre-sifirla", follow_redirects=True)
m = re.search(r"geçici şifre: (\w+)", metin(r))
kontrol("geçici şifre üretildi", m)
kontrol("sifre_degismeli true", q1("SELECT sifre_degismeli FROM kullanici WHERE kullanici_id=%s", pid)[0] is True)
kontrol("eski şifre geçersiz", giris("personel2")[1].status_code == 200)
c, r = giris("personel2", m.group(1))
kontrol("geçici şifreyle giriş → şifre sayfası", r.status_code == 302 and r.location.endswith("/sifre"), r.location)
kontrol("başka sayfa engelli", c.get("/talepler").location.endswith("/sifre"))
r = c.post("/sifre", data={"eski": m.group(1), "yeni": m.group(1), "tekrar": m.group(1)}, follow_redirects=True)
kontrol("aynı şifre reddedildi", "aynı olamaz" in metin(r))
r = c.post("/sifre", data={"eski": m.group(1), "yeni": "Sifre123", "tekrar": "Sifre123"}, follow_redirects=True)
kontrol("şifre değişti", "güncellendi" in metin(r))
kontrol("artık serbest", c.get("/talepler").status_code == 200)
kontrol("sifre_degismeli false", q1("SELECT sifre_degismeli FROM kullanici WHERE kullanici_id=%s", pid)[0] is False)
r = metin(a.get("/admin/denetim?tablo=kullanici&islem=UPDATE"))
kontrol("denetimde şifre değişimi (hash görünmez)", "değiştirildi" in r and "$2a$" not in r)

# --- 8) Admin CRUD: masraf ekle / sil, bakım listesi
r = a.post("/admin/masraf/form", data={"arac_id": 7, "gorev_id": "", "tur": "YIKAMA", "tutar": "120,5",
                                       "litre": "", "aciklama": "Admin test"}, follow_redirects=True)
kontrol("admin masraf ekledi", "Kayıt eklendi" in metin(r))
mid = q1("SELECT masraf_id, tutar FROM masraf WHERE aciklama='Admin test'")
kontrol("tutar ondalık", float(mid[1]) == 120.5)
r = a.post(f"/admin/masraf/sil/{mid[0]}", follow_redirects=True)
kontrol("admin masraf sildi", "Kayıt silindi" in metin(r))
kontrol("denetimde DELETE", q1("SELECT count(*) FROM denetim_log WHERE tablo='masraf' AND islem='DELETE'")[0] == 1)
r = a.post("/admin/kullanici/form", data={"kullanici_adi": "yeni1", "sifre": "Gecici123", "ad_soyad": "Yeni Kişi",
                                          "eposta": "", "rol_id": 3, "garaj_id": "", "birim_id": 2, "aktif": "on"},
           follow_redirects=True)
kontrol("admin kullanıcı ekledi", "Kayıt eklendi" in metin(r))
kontrol("yeni kullanıcı şifre değiştirmeli", q1("SELECT sifre_degismeli FROM kullanici WHERE kullanici_adi='yeni1'")[0] is True)

# --- 9) CSRF
c, _ = giris("personel3")
r = _ham_ac(c, "/talep/yeni", method="POST", data={"garaj_id": 1, "cikis_yeri": "X", "varis_yeri": "Y",
                                                   "gidis_zamani": "2027-01-01T10:00", "amac": "csrf"})
kontrol("CSRF anahtarı olmadan POST reddedildi (400)", r.status_code == 400, r.status_code)
r = _ham_ac(c, "/talep/yeni", method="POST", data={"csrf": "sahte", "garaj_id": 1})
kontrol("sahte CSRF anahtarı reddedildi", r.status_code == 400)
kontrol("CSRF'siz talep oluşmadı", q1("SELECT count(*) FROM talep WHERE amac='csrf'")[0] == 0)
kontrol("formlarda gizli CSRF alanı var", 'name="csrf"' in metin(c.get("/talep/yeni")))

# --- 10) Hesap kilidi (veritabanında, çerezden bağımsız)
for i in range(4):
    giris("personel5", "yanlis")
c, r = giris("personel5", "yanlis")
kontrol("5. hatada hesap kilitlendi", "dakika kilitlendi" in metin(r))
c, r = giris("personel5")
kontrol("doğru şifre de kilitte reddedildi", r.status_code == 200 and "kilitli" in metin(r))
kontrol("admin listesinde kilit görünüyor", "Kilitli" in metin(a.get("/admin/kullanici?q=personel5")))
pid5 = q1("SELECT kullanici_id FROM kullanici WHERE kullanici_adi='personel5'")[0]
a.post(f"/admin/kullanici/{pid5}/sifre-sifirla")
kontrol("şifre sıfırlama kilidi kaldırdı", q1("SELECT kilit_bitis, hatali_giris FROM kullanici WHERE kullanici_id=%s", pid5) == (None, 0))
giris("personel4", "yanlis"); giris("personel4", "yanlis"); giris("personel4")
kontrol("başarılı giriş sayacı sıfırladı", q1("SELECT hatali_giris FROM kullanici WHERE kullanici_adi='personel4'")[0] == 0)

# --- 11) Bildirimler
r = metin(p1.get("/bildirimler"))
kontrol("personele onay bildirimi", "onaylandı: araç ve şoför atandı" in r and "birim amirinizce onaylandı" in r)
kontrol("menüde okunmamış sayısı", 'class="zil-sayi"' in metin(p1.get("/talepler")))
bid = q1("SELECT bildirim_id FROM bildirim WHERE kullanici_id=5 AND NOT okundu ORDER BY 1 LIMIT 1")[0]
r = p1.get(f"/bildirim/{bid}")
kontrol("bildirim açılınca talebe gider ve okundu olur",
        r.status_code == 302 and q1("SELECT okundu FROM bildirim WHERE bildirim_id=%s", bid)[0] is True)
kontrol("başkasının bildirimi açılamaz", c2.get(f"/bildirim/{bid}").status_code == 404)
p1.post("/bildirimler/okundu")
kontrol("tümü okundu", q1("SELECT count(*) FROM bildirim WHERE kullanici_id=5 AND NOT okundu")[0] == 0)
kontrol("amire bildirim gitti", q1("SELECT count(*) FROM bildirim b JOIN kullanici k USING (kullanici_id) WHERE k.kullanici_adi='amir1'")[0] >= 3)
kontrol("şoföre görev bildirimi", q1("SELECT count(*) FROM bildirim b JOIN kullanici k USING (kullanici_id) WHERE k.kullanici_adi='sofor1' AND mesaj LIKE 'Yeni görev%%'")[0] >= 1)

# --- 12) Şoför hesapları, sayfalama, görev formu
c, r = giris("sofor7")
kontrol("sofor7 (Kemal Öztürk) girişi", r.status_code == 302 and c.get("/sofor").status_code == 200)
kontrol("45 şoförün hesabı var", q1("SELECT count(*) FROM sofor WHERE kullanici_id IS NOT NULL")[0] == 45)
r = metin(a.get("/admin/kullanici"))
kontrol("kullanıcı listesi sayfalı", "Sonraki" in r and "1–25 /" in r)
kontrol("2. sayfa", "26–" in metin(a.get("/admin/kullanici?sayfa=2")))
kontrol("denetim sayfalı", "Sonraki" in metin(a.get("/admin/denetim")))
r = metin(b.get("/yazdir/2"))
kontrol("görev formunda masraf yok, yola çıkış var", "MASRAFLAR" not in r and "Fiş B-1001" not in r and "Yola Çıkış" in r)

bitir()
