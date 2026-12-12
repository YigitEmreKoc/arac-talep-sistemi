-- =====================================================================
--  FİLO GÜNCELLEMESİ (mevcut veriyi koruyarak)
--  Eski kurulumu 03_seed.sql'deki yeni duruma getirir:
--    * her garajda 5 araç: yalnızca Fiat Egea, Renault Master, Togg T10X
--    * her garajda 5 şoför
--    * 10 talep eden personel
--    * Otobüs / Kamyonet tipleri kaldırılır
--  Talepler, görevlendirmeler ve hareket geçmişi silinmez.
--  Tekrar çalıştırılması zararsızdır.
-- =====================================================================
BEGIN;

-- 1) Araç tipleri: eski Otobüs/Kamyonet taleplerini yeni tiplere taşı
--    (onaylanmış taleplerin düzenlenmesini engelleyen trigger bu işlem süresince kapatılır)
ALTER TABLE talep DISABLE TRIGGER trg_talep_durum_kontrol;
UPDATE talep SET tip_id = (SELECT tip_id FROM arac_tipi WHERE tip_adi = 'Minibüs')
 WHERE tip_id = (SELECT tip_id FROM arac_tipi WHERE tip_adi = 'Otobüs');
UPDATE talep SET tip_id = (SELECT tip_id FROM arac_tipi WHERE tip_adi = 'Binek')
 WHERE tip_id = (SELECT tip_id FROM arac_tipi WHERE tip_adi = 'Kamyonet');
ALTER TABLE talep ENABLE TRIGGER trg_talep_durum_kontrol;

-- 2) Mevcut araçları yeni modellere çevir (durum ve km korunur)
CREATE TEMP TABLE arac_hedef (eski_plaka TEXT, plaka TEXT, marka TEXT, model TEXT, yil INT, tip TEXT, garaj INT, km INT, durum kaynak_durum)
ON COMMIT DROP;
INSERT INTO arac_hedef VALUES
 ('06 BLG 101', '06 BLG 101', 'Fiat',    'Egea',   2022, 'Binek',   1, 45210, 'MUSAIT'),
 ('06 BLG 102', '06 BLG 102', 'Fiat',    'Egea',   2023, 'Binek',   1, 21050, 'MUSAIT'),
 (NULL,         '06 BLG 103', 'Togg',    'T10X',   2024, 'Binek',   1, 12400, 'MUSAIT'),
 ('06 BLG 301', '06 BLG 104', 'Togg',    'T10X',   2025, 'Binek',   1,  6300, 'BAKIMDA'),
 ('06 BLG 201', '06 BLG 201', 'Renault', 'Master', 2021, 'Minibüs', 1, 88400, 'MUSAIT'),
 ('06 MTP 101', '06 MTP 101', 'Togg',    'T10X',   2024, 'Binek',   2, 15000, 'MUSAIT'),
 ('06 MTP 102', '06 MTP 102', 'Fiat',    'Egea',   2022, 'Binek',   2, 30500, 'MUSAIT'),
 (NULL,         '06 MTP 103', 'Fiat',    'Egea',   2023, 'Binek',   2, 18700, 'MUSAIT'),
 (NULL,         '06 MTP 104', 'Togg',    'T10X',   2025, 'Binek',   2,  4100, 'MUSAIT'),
 ('06 MTP 201', '06 MTP 201', 'Renault', 'Master', 2020, 'Minibüs', 2, 120000,'MUSAIT'),
 ('06 BTK 101', '06 BTK 101', 'Fiat',    'Egea',   2021, 'Binek',   3, 61000, 'MUSAIT'),
 (NULL,         '06 BTK 102', 'Fiat',    'Egea',   2023, 'Binek',   3, 23900, 'MUSAIT'),
 ('06 BTK 401', '06 BTK 103', 'Togg',    'T10X',   2024, 'Binek',   3,  9800, 'MUSAIT'),
 (NULL,         '06 BTK 104', 'Togg',    'T10X',   2025, 'Binek',   3,  2500, 'MUSAIT'),
 ('06 BTK 201', '06 BTK 201', 'Renault', 'Master', 2022, 'Minibüs', 3, 54000, 'MUSAIT');

UPDATE arac a
   SET plaka = h.plaka, marka = h.marka, model = h.model, model_yili = h.yil,
       tip_id = (SELECT tip_id FROM arac_tipi WHERE tip_adi = h.tip)
  FROM arac_hedef h
 WHERE a.plaka = h.eski_plaka;

INSERT INTO arac (plaka, marka, model, model_yili, tip_id, garaj_id, km, durum)
SELECT h.plaka, h.marka, h.model, h.yil, (SELECT tip_id FROM arac_tipi WHERE tip_adi = h.tip), h.garaj, h.km, h.durum
  FROM arac_hedef h
 WHERE NOT EXISTS (SELECT 1 FROM arac a WHERE a.plaka = h.plaka);

-- 3) Kullanılmayan araç tiplerini kaldır
DELETE FROM arac_tipi
 WHERE tip_adi IN ('Otobüs', 'Kamyonet')
   AND NOT EXISTS (SELECT 1 FROM arac a WHERE a.tip_id = arac_tipi.tip_id)
   AND NOT EXISTS (SELECT 1 FROM talep t WHERE t.tip_id = arac_tipi.tip_id);

-- 4) Şoförler: her garajda 5 kişi
INSERT INTO sofor (ad_soyad, telefon, ehliyet_sinifi, garaj_id, durum)
SELECT v.ad, v.tel, v.ehliyet, v.garaj, 'MUSAIT'
FROM (VALUES
 ('Serkan Yıldız', '0555 000 00 08', 'D', 1),
 ('Burak Polat',   '0555 000 00 09', 'B', 1),
 ('Mustafa Erdem', '0555 000 00 10', 'D', 2),
 ('İbrahim Kurt',  '0555 000 00 11', 'B', 2),
 ('Yusuf Aksoy',   '0555 000 00 12', 'B', 2),
 ('Ahmet Doğan',   '0555 000 00 13', 'D', 3),
 ('Cem Kılıç',     '0555 000 00 14', 'B', 3),
 ('Okan Uçar',     '0555 000 00 15', 'D', 3)
) AS v(ad, tel, ehliyet, garaj)
WHERE NOT EXISTS (SELECT 1 FROM sofor s WHERE s.ad_soyad = v.ad);

-- 5) Personel: 10 kişi (şifre: Sifre123)
INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, eposta, rol_id, birim_id)
SELECT v.kadi, crypt('Sifre123', gen_salt('bf')), v.ad, v.eposta,
       (SELECT rol_id FROM rol WHERE rol_kodu = 'TALEP'), v.birim
FROM (VALUES
 (3,  'personel3',  'Zeynep Kara',  'zeynep@ornek.local', 2),
 (4,  'personel4',  'Emre Şimşek',  'emre@ornek.local',   4),
 (5,  'personel5',  'Elif Aydemir', 'elif@ornek.local',   1),
 (6,  'personel6',  'Can Özdemir',  'can@ornek.local',    3),
 (7,  'personel7',  'Fatma Koç',    'fatma@ornek.local',  2),
 (8,  'personel8',  'Murat Ateş',   'murat@ornek.local',  4),
 (9,  'personel9',  'Selin Güneş',  'selin@ornek.local',  1),
 (10, 'personel10', 'Hakan Bulut',  'hakan@ornek.local',  3)
) AS v(sira, kadi, ad, eposta, birim)
WHERE NOT EXISTS (SELECT 1 FROM kullanici k WHERE k.kullanici_adi = v.kadi)
ORDER BY v.sira;

COMMIT;
