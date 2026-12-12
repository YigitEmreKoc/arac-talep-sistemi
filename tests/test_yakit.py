"""Görev kapatma ekranı ve yakıt fişi testleri: soru zorunlu, fiş doğrulama, yakıt türü uyumu, mükerrer fiş."""
from datetime import date, datetime, timedelta
from ortak import q1, kontrol, giris, metin, bitir

b, _ = giris("balgat")
bt, _ = giris("batikent")


def gorev_hazirla(plaka):
    """Balgat'ta yarın için bir talep açar (rutin, tek gün) ve verilen araçla onaylar. talep_id döner."""
    gun = date.today() + timedelta(days=1)
    b.post("/rutin", data={"cikis_yeri": "Test A", "varis_yeri": "Test B " + plaka,
                           "baslangic": gun.isoformat(), "bitis": gun.isoformat(), "gidis_saati": "09:00",
                           "yolcu_sayisi": "1", "amac": "Yakıt testi " + plaka})
    tid = q1("SELECT max(talep_id) FROM talep WHERE amac = %s", "Yakıt testi " + plaka)[0]
    arac = q1("SELECT arac_id FROM arac WHERE plaka = %s", plaka)[0]
    sofor = q1("""SELECT sofor_id FROM sofor WHERE garaj_id = 1 AND durum = 'MUSAIT' AND ehliyet_sinifi IN ('B','D')
                   AND NOT EXISTS (SELECT 1 FROM gorevlendirme g JOIN talep t USING (talep_id)
                                    WHERE g.sofor_id = sofor.sofor_id AND t.durum = 'ONAYLANDI')
                   ORDER BY sofor_id LIMIT 1""")[0]
    r = b.post(f"/garaj/onay/{tid}", data={"arac_id": arac, "sofor_id": sofor})
    kontrol(f"{plaka} ile görev onaylandı", r.status_code == 302, metin(b.get("/garaj"))[:200] if r.status_code != 302 else "")
    return tid


def fis(**d):
    v = {"yakit_turu": "MOTORIN", "miktar": "40", "fatura_no": "A-55501"}
    v.update(d)
    return v


def masraf_sayisi(tid):
    return q1("SELECT count(*) FROM masraf m JOIN gorevlendirme g USING (gorev_id) WHERE g.talep_id = %s", tid)[0]


t_dizel = gorev_hazirla("06 BLG 105")
km = q1("SELECT km FROM arac WHERE plaka = '06 BLG 105'")[0]

r = b.get(f"/garaj/kapat/{t_dizel}")
kontrol("kapatma ekranı açılıyor", r.status_code == 200 and "yakıt alındı mı" in metin(r))
kontrol("aracın yakıt türü gösteriliyor", "Motorin (dizel) (aracın yakıtı)" in metin(r))
kontrol("garaj ekranında Kapat bağlantısı", f"/garaj/kapat/{t_dizel}" in metin(b.get("/garaj?durum=ONAYLANDI")))
kontrol("başka garaj kapatma ekranını açamaz", bt.get(f"/garaj/kapat/{t_dizel}").status_code == 403)

def kapat(veri):
    return b.post(f"/garaj/kapat/{t_dizel}", data=veri, follow_redirects=True)

hatalar = [
    ("soru yanıtsız", {"donus_km": km + 100}, "yakıt alınıp alınmadığını"),
    ("km boş", {"donus_km": "", "yakit_alindi": "hayir"}, "Dönüş KM"),
    ("evet ama fiş yok", {"donus_km": km + 100, "yakit_alindi": "evet"}, "En az bir yakıt fişi"),
    ("fiş no yok", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(fatura_no="")}, "Fatura / fiş numarası"),
    ("fiş no kısa", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(fatura_no="A1")}, "Fatura / fiş numarası"),
    ("miktar yok", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(miktar="")}, "sayı olarak"),
    ("miktar negatif", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(miktar="-5")}, "sıfırdan büyük"),
    ("miktar çok büyük", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(miktar="5000")}, "sıfırdan büyük"),
    ("miktar nan", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(miktar="nan")}, "sayı olarak"),
    ("geçersiz tür", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(yakit_turu="KEROSEN")}, "Yakıt türünü"),
    ("yanlış yakıt türü", {"donus_km": km + 100, "yakit_alindi": "evet", **fis(yakit_turu="ELEKTRIK")},
     "Bu araç Motorin ile çalışır"),
]
for ad, veri, mesaj in hatalar:
    r = kapat(veri)
    kontrol(f"red: {ad}", mesaj in metin(r) and q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_dizel)[0] == "ONAYLANDI"
            and masraf_sayisi(t_dizel) == 0, metin(r)[:250])
r = kapat({"donus_km": km + 100, "yakit_alindi": "evet", **fis(miktar="-1")})
kontrol("hatada girilen değerler korunuyor", 'value="A-55501"' in metin(r) and 'value="-1"' in metin(r))
kontrol("kaldırılan alanlar formda yok", all(x not in metin(r) for x in ("birim_fiyat", "istasyon", "odeme_sekli", "alim_km", "alim_zamani", 'name="tutar"')))

# İki fişle kapatma
veri = {"donus_km": km + 320, "yakit_alindi": "evet",
        "yakit_turu": ["MOTORIN", "MOTORIN"], "miktar": ["40", "20,5"], "fatura_no": ["a-55501", "B 7781"]}
r = kapat(veri)
kontrol("iki fişle kapatıldı", "Görev kapatıldı" in metin(r) and "2 yakıt fişi kaydedildi" in metin(r), metin(r)[:300])
kontrol("talep KAPATILDI", q1("SELECT durum::text FROM talep WHERE talep_id=%s", t_dizel)[0] == "KAPATILDI")
kontrol("2 yakıt kaydı", masraf_sayisi(t_dizel) == 2)
kontrol("fiş bilgileri saklandı", q1("""SELECT yakit_turu, litre, fatura_no, tutar
                                        FROM masraf m JOIN gorevlendirme g USING (gorev_id)
                                       WHERE g.talep_id=%s ORDER BY masraf_id LIMIT 1""", t_dizel)
        == ("MOTORIN", 40, "A-55501", None))
r = metin(b.get(f"/talep/{t_dizel}"))
kontrol("detayda fiş bilgisi görünüyor", "Fiş A-55501" in r and "Fiş B 7781" in r and "20.50 L" in r)

# Kapatıldıktan sonra fiş ekleme ve mükerrer fiş
r = b.post(f"/talep/{t_dizel}/yakit", data=fis(fatura_no="A-55501"), follow_redirects=True)
kontrol("aynı fiş numarası reddedildi", "daha önce girilmiş" in metin(r) and masraf_sayisi(t_dizel) == 2, metin(r)[:200])
r = b.post(f"/talep/{t_dizel}/yakit", data=fis(fatura_no="A-55502"), follow_redirects=True)
kontrol("sonradan fiş eklendi", "1 yakıt fişi kaydedildi" in metin(r) and masraf_sayisi(t_dizel) == 3)
r = b.post(f"/talep/{t_dizel}/yakit", data={k: [v, v] for k, v in fis(fatura_no="C-100").items()}, follow_redirects=True)
kontrol("formda aynı fiş iki kez reddedildi", "iki kez" in metin(r))
kontrol("başka garaj fiş ekleyemez", bt.post(f"/talep/{t_dizel}/yakit", data=fis(fatura_no="Z-100")).status_code == 403)

# Elektrikli araç: şarj (kWh), yakıt alınmadan kapatma
t_elk = gorev_hazirla("06 BLG 106")
r = b.get(f"/garaj/kapat/{t_elk}")
kontrol("elektrikli araçta kWh birimi", "kWh" in metin(r) and "Elektrik (şarj) (aracın yakıtı)" in metin(r))
r = b.post(f"/garaj/kapat/{t_elk}", data={"donus_km": q1("SELECT km FROM arac WHERE plaka='06 BLG 106'")[0] + 60,
                                          "yakit_alindi": "hayir", **fis()}, follow_redirects=True)
kontrol("yakıt alınmadan kapatıldı (Hayır seçilince fiş alanları yok sayılır)",
        "Görev kapatıldı" in metin(r) and "yakıt fişi" not in metin(r).split("Görev kapatıldı")[1][:60] and masraf_sayisi(t_elk) == 0,
        metin(r)[:300])
r = b.post(f"/talep/{t_elk}/yakit", data=fis(yakit_turu="ELEKTRIK", miktar="45", fatura_no="ZES-1"), follow_redirects=True)
kontrol("elektrikli araca şarj fişi girildi", "1 yakıt fişi kaydedildi" in metin(r), metin(r)[:200])
kontrol("kapalı talep yeniden kapatılamaz", "Yalnızca onaylanmış" in metin(b.get(f"/garaj/kapat/{t_elk}", follow_redirects=True)))
bitir()
