-- =====================================================================
--  İLK VERİLERİN YÜKLENMESİ
--  Tüm deneme kullanıcılarının şifresi: Sifre123
--  Şifreler pgcrypto (bcrypt) ile hash'lenir.
--  Her garajda 10 araç (Fiat Egea, Renault Master, Togg T10X) ve 15 şoför,
--  10 talep eden personel ve her birimde 1 birim amiri bulunur.
-- =====================================================================
CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO rol (rol_kodu, rol_adi) VALUES
 ('ADMIN', 'Sistem Yöneticisi'),
 ('GARAJ', 'Garaj Yetkilisi (Şoför Yönlendirme)'),
 ('AMIR',  'Birim Amiri (Talep Ön Onayı)'),
 ('TALEP', 'Talep Eden Personel'),
 ('SOFOR', 'Şoför');

INSERT INTO garaj (garaj_adi, adres, telefon, kapasite) VALUES
 ('BALGAT GARAJ', 'Balgat, Çankaya / ANKARA',     '0312 000 00 01', 40),
 ('MİTHATPAŞA',   'Mithatpaşa Cd., Çankaya / ANKARA', '0312 000 00 02', 30),
 ('BATIKENT',     'Batıkent, Yenimahalle / ANKARA', '0312 000 00 03', 35);

INSERT INTO birim (birim_adi) VALUES
 ('Bilgi İşlem Daire Başkanlığı'), ('İnsan Kaynakları'), ('Fen İşleri'), ('Destek Hizmetleri');

-- Yalnızca filodaki araçlara karşılık gelen tipler
INSERT INTO arac_tipi (tip_adi, kapasite, ehliyet_sinifi) VALUES
 ('Binek', 4, 'B'),       -- Fiat Egea, Togg T10X
 ('Minibüs', 15, 'D1');   -- Renault Master (15 yolcu: D1 sınıfı ehliyet gerekir)

-- Kullanıcılar (id sırası: 1 admin, 2-4 garaj, 5-14 personel, 15-16 şoför)
INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, eposta, rol_id, garaj_id, birim_id) VALUES
 ('admin',      crypt('Sifre123', gen_salt('bf')), 'Tuncay Er', 'admin@ornek.local',
     (SELECT rol_id FROM rol WHERE rol_kodu='ADMIN'), NULL, NULL),
 ('balgat',     crypt('Sifre123', gen_salt('bf')), 'Serdar Kaplan', 'balgat@ornek.local',
     (SELECT rol_id FROM rol WHERE rol_kodu='GARAJ'), 1, NULL),
 ('mithatpasa', crypt('Sifre123', gen_salt('bf')), 'Gülay Ekinci', 'mithatpasa@ornek.local',
     (SELECT rol_id FROM rol WHERE rol_kodu='GARAJ'), 2, NULL),
 ('batikent',   crypt('Sifre123', gen_salt('bf')), 'Orhan Demirtaş', 'batikent@ornek.local',
     (SELECT rol_id FROM rol WHERE rol_kodu='GARAJ'), 3, NULL);

INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, eposta, rol_id, birim_id)
SELECT v.kadi, crypt('Sifre123', gen_salt('bf')), v.ad, v.eposta,
       (SELECT rol_id FROM rol WHERE rol_kodu='TALEP'), v.birim
FROM (VALUES
 (1,  'personel1',  'Ayşe Yılmaz',    'ayse@ornek.local',    1),
 (2,  'personel2',  'Mehmet Demir',   'mehmet@ornek.local',  3),
 (3,  'personel3',  'Zeynep Kara',    'zeynep@ornek.local',  2),
 (4,  'personel4',  'Emre Şimşek',    'emre@ornek.local',    4),
 (5,  'personel5',  'Elif Aydemir',   'elif@ornek.local',    1),
 (6,  'personel6',  'Can Özdemir',    'can@ornek.local',     3),
 (7,  'personel7',  'Fatma Koç',      'fatma@ornek.local',   2),
 (8,  'personel8',  'Murat Ateş',     'murat@ornek.local',   4),
 (9,  'personel9',  'Selin Güneş',    'selin@ornek.local',   1),
 (10, 'personel10', 'Hakan Bulut',    'hakan@ornek.local',   3)
) AS v(sira, kadi, ad, eposta, birim)
ORDER BY v.sira;

INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, eposta, rol_id, garaj_id) VALUES
 ('sofor1', crypt('Sifre123', gen_salt('bf')), 'Ali Kaya', NULL,
     (SELECT rol_id FROM rol WHERE rol_kodu='SOFOR'), 1),
 ('sofor2', crypt('Sifre123', gen_salt('bf')), 'Hasan Çelik', NULL,
     (SELECT rol_id FROM rol WHERE rol_kodu='SOFOR'), 3);

-- Araçlar: her garajda 10 adet (4 Egea, 3 Togg, 3 Master)
INSERT INTO arac (plaka, marka, model, model_yili, tip_id, garaj_id, km, durum) VALUES
 ('06 BLG 101', 'Fiat',    'Egea',   2022, 1, 1, 45210, 'MUSAIT'),
 ('06 BLG 102', 'Fiat',    'Egea',   2023, 1, 1, 21050, 'MUSAIT'),
 ('06 BLG 103', 'Togg',    'T10X',   2024, 1, 1, 12400, 'MUSAIT'),
 ('06 BLG 104', 'Togg',    'T10X',   2025, 1, 1,  6300, 'BAKIMDA'),
 ('06 BLG 201', 'Renault', 'Master', 2021, 2, 1, 88400, 'MUSAIT'),
 ('06 MTP 101', 'Togg',    'T10X',   2024, 1, 2, 15000, 'MUSAIT'),
 ('06 MTP 102', 'Fiat',    'Egea',   2022, 1, 2, 30500, 'MUSAIT'),
 ('06 MTP 103', 'Fiat',    'Egea',   2023, 1, 2, 18700, 'MUSAIT'),
 ('06 MTP 104', 'Togg',    'T10X',   2025, 1, 2,  4100, 'MUSAIT'),
 ('06 MTP 201', 'Renault', 'Master', 2020, 2, 2, 120000,'MUSAIT'),
 ('06 BTK 101', 'Fiat',    'Egea',   2021, 1, 3, 61000, 'MUSAIT'),
 ('06 BTK 102', 'Fiat',    'Egea',   2023, 1, 3, 23900, 'MUSAIT'),
 ('06 BTK 103', 'Togg',    'T10X',   2024, 1, 3,  9800, 'MUSAIT'),
 ('06 BTK 104', 'Togg',    'T10X',   2025, 1, 3,  2500, 'MUSAIT'),
 ('06 BTK 201', 'Renault', 'Master', 2022, 2, 3, 54000, 'MUSAIT'),
 ('06 BLG 105', 'Fiat'    , 'Egea'  , 2024, 1, 1, 9800, 'MUSAIT'),
 ('06 BLG 106', 'Togg'    , 'T10X'  , 2025, 1, 1, 3100, 'MUSAIT'),
 ('06 BLG 107', 'Fiat'    , 'Egea'  , 2021, 1, 1, 52400, 'MUSAIT'),
 ('06 BLG 202', 'Renault' , 'Master', 2023, 2, 1, 41700, 'MUSAIT'),
 ('06 BLG 203', 'Renault' , 'Master', 2024, 2, 1, 17300, 'MUSAIT'),
 ('06 MTP 105', 'Fiat'    , 'Egea'  , 2023, 1, 2, 26800, 'MUSAIT'),
 ('06 MTP 106', 'Togg'    , 'T10X'  , 2024, 1, 2, 11200, 'MUSAIT'),
 ('06 MTP 107', 'Fiat'    , 'Egea'  , 2022, 1, 2, 38900, 'MUSAIT'),
 ('06 MTP 202', 'Renault' , 'Master', 2022, 2, 2, 67500, 'MUSAIT'),
 ('06 MTP 203', 'Renault' , 'Master', 2025, 2, 2, 5600, 'MUSAIT'),
 ('06 BTK 105', 'Fiat'    , 'Egea'  , 2024, 1, 3, 14300, 'MUSAIT'),
 ('06 BTK 106', 'Togg'    , 'T10X'  , 2025, 1, 3, 1900, 'MUSAIT'),
 ('06 BTK 107', 'Fiat'    , 'Egea'  , 2020, 1, 3, 74100, 'MUSAIT'),
 ('06 BTK 202', 'Renault' , 'Master', 2021, 2, 3, 82600, 'MUSAIT'),
 ('06 BTK 203', 'Renault' , 'Master', 2024, 2, 3, 23800, 'MUSAIT');

-- Şoförler: her garajda 5 kişi
INSERT INTO sofor (ad_soyad, telefon, ehliyet_sinifi, garaj_id, kullanici_id, durum) VALUES
 ('Ali Kaya',      '0555 000 00 01', 'D', 1, (SELECT kullanici_id FROM kullanici WHERE kullanici_adi='sofor1'), 'MUSAIT'),
 ('Veli Şahin',    '0555 000 00 02', 'B', 1, NULL, 'MUSAIT'),
 ('Murat Aydın',   '0555 000 00 03', 'D', 1, NULL, 'IZINLI'),
 ('Serkan Yıldız', '0555 000 00 08', 'D', 1, NULL, 'MUSAIT'),
 ('Burak Polat',   '0555 000 00 09', 'B', 1, NULL, 'MUSAIT'),
 ('Kemal Öztürk',  '0555 000 00 04', 'B', 2, NULL, 'MUSAIT'),
 ('Osman Arslan',  '0555 000 00 05', 'D', 2, NULL, 'MUSAIT'),
 ('Mustafa Erdem', '0555 000 00 10', 'D', 2, NULL, 'MUSAIT'),
 ('İbrahim Kurt',  '0555 000 00 11', 'B', 2, NULL, 'MUSAIT'),
 ('Yusuf Aksoy',   '0555 000 00 12', 'B', 2, NULL, 'MUSAIT'),
 ('Hasan Çelik',   '0555 000 00 06', 'C', 3, (SELECT kullanici_id FROM kullanici WHERE kullanici_adi='sofor2'), 'MUSAIT'),
 ('Emre Koç',      '0555 000 00 07', 'B', 3, NULL, 'MUSAIT'),
 ('Ahmet Doğan',   '0555 000 00 13', 'D', 3, NULL, 'MUSAIT'),
 ('Cem Kılıç',     '0555 000 00 14', 'B', 3, NULL, 'MUSAIT'),
 ('Okan Uçar',     '0555 000 00 15', 'D', 3, NULL, 'MUSAIT');

-- Örnek talepler (personel1 = id 5, personel2 = id 6)
INSERT INTO talep (talep_eden_id, garaj_id, tip_id, cikis_yeri, varis_yeri, gidis_zamani, donus_zamani, yolcu_sayisi, amac) VALUES
 (5, 1, 1, 'Genel Müdürlük', 'Ankara Adliyesi',      now() + interval '1 day',  now() + interval '1 day 4 hour', 2, 'Dosya teslimi'),
 (5, 1, 2, 'Genel Müdürlük', 'Gölbaşı Kampüsü',      now() + interval '2 day',  now() + interval '2 day 6 hour', 9, 'Eğitim katılımı'),
 (6, 3, 1, 'Fen İşleri Deposu','Sincan Şantiyesi',   now() + interval '3 hour', now() + interval '8 hour',       2, 'Malzeme taşıma'),
 (6, 2, 1, 'Fen İşleri',      'Esenboğa Havalimanı', now() - interval '2 day',  now() - interval '2 day' + interval '3 hour', 1, 'Misafir karşılama'),
 (5, 2, 1, 'Genel Müdürlük',  'Kızılay',             now() - interval '1 day',  NULL,                           1, 'Toplantı');

-- Talep edenlerin telefonları (onaydan önce: onaylı talep düzenlenemez)
UPDATE talep SET iletisim_tel = '0532 410 00 ' || lpad(talep_eden_id::text, 2, '0');

-- Örnek akış: procedure'ler üzerinden durum değişiklikleri
CALL sp_talep_onayla(3, 11, 11, 4);        -- Batıkent: 06 BTK 101 Egea + Hasan Çelik
CALL sp_talep_onayla(4, 6, 6, 3);          -- Mithatpaşa: 06 MTP 101 Togg + Kemal Öztürk ...
CALL sp_talep_kapat(4, 15180, 3);          -- ... ve kapat
CALL sp_talep_iptal(5, 'Toplantı ertelendi', 5);

-- Procedure'lerin oturuma yazdığı 'işlemi yapan' bilgisini temizle
-- (aşağıdaki kayıtlar sistem tarafından eklenmiş sayılır)
SELECT set_config('app.kullanici_id', '', true);

-- Bakım sayaçları: son bakım, km'nin 15.000'lik son katında yapılmış kabul edilir
UPDATE arac SET son_bakim_km = km - (km % 15000);

-- Birim amirleri (talepler bunlardan sonra amir onayına düşer)
INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, eposta, rol_id, birim_id)
SELECT v.kadi, crypt('Sifre123', gen_salt('bf')), v.ad, v.eposta,
       (SELECT rol_id FROM rol WHERE rol_kodu='AMIR'), v.birim
FROM (VALUES
 (1, 'amir1', 'Kerem Aksu',  'kerem@ornek.local',  1),
 (2, 'amir2', 'Derya Tan',   'derya@ornek.local',  2),
 (3, 'amir3', 'Levent Eren', 'levent@ornek.local', 3),
 (4, 'amir4', 'Nihan Yurt',  'nihan@ornek.local',  4)
) AS v(sira, kadi, ad, eposta, birim)
ORDER BY v.sira;

-- Amir onayı bekleyen örnek talepler (trigger durumu AMIR_BEKLIYOR yapar)
INSERT INTO talep (talep_eden_id, garaj_id, tip_id, cikis_yeri, varis_yeri, gidis_zamani, donus_zamani, yolcu_sayisi, amac, iletisim_tel)
SELECT k.kullanici_id, v.garaj, v.tip, v.cikis, v.varis, now() + v.gidis, now() + v.donus, v.yolcu, v.amac,
       '0532 410 00 ' || lpad(k.kullanici_id::text, 2, '0')
FROM (VALUES
 ('personel3', 2, 1, 'İnsan Kaynakları', 'Çankaya Belediyesi', interval '1 day 2 hour', interval '1 day 5 hour', 3, 'Saha denetimi ziyareti'),
 ('personel6', 3, 2, 'Fen İşleri',       'Etimesgut Şantiyesi', interval '2 day',        interval '2 day 8 hour', 8, 'Ekip sevkiyatı')
) AS v(kadi, garaj, tip, cikis, varis, gidis, donus, yolcu, amac)
JOIN kullanici k ON k.kullanici_adi = v.kadi;

-- Talep edenlerin telefonları ve diğer yolcular (ad soyad + birim)
INSERT INTO talep_yolcu (talep_id, sira, ad_soyad, birim_id)
SELECT t.talep_id, v.sira, v.ad, v.birim
FROM (VALUES
 ('Dosya teslimi',          1, 'Hakan Özkan',   1),
 ('Malzeme taşıma',         1, 'Sinan Yalçın',  3),
 ('Saha denetimi ziyareti', 1, 'Gamze Aydemir', 2),
 ('Saha denetimi ziyareti', 2, 'Tolga Karaca',  4)
) AS v(amac, sira, ad, birim)
JOIN talep t ON t.amac = v.amac;

-- Örnek masraf ve bakım kayıtları
UPDATE arac SET yakit_turu = CASE WHEN marka = 'Togg' THEN 'ELEKTRIK' ELSE 'MOTORIN' END;

INSERT INTO masraf (arac_id, gorev_id, tur, tutar, litre, aciklama, yakit_turu, fatura_no)
SELECT gr.arac_id, gr.gorev_id, v.tur, v.tutar, v.litre, v.aciklama, v.yt, v.fno
FROM gorevlendirme gr
CROSS JOIN (VALUES ('YAKIT', NULL::NUMERIC, 45.0, 'Havalimanı dönüşü şarj', 'ELEKTRIK', 'ZES-2026-118204'),
                   ('OTOYOL', 85.00, NULL, 'Esenboğa otoyolu', NULL, NULL))
     AS v(tur, tutar, litre, aciklama, yt, fno)
WHERE gr.talep_id = 4;

INSERT INTO bakim (arac_id, tarih, km, aciklama, tutar)
SELECT a.arac_id, now() - v.once, a.son_bakim_km, v.aciklama, v.tutar
FROM arac a
JOIN (VALUES ('06 MTP 201', interval '20 day', 'Periyodik bakım + fren balatası', 7800.00),
             ('06 BTK 101', interval '45 day', 'Periyodik bakım', 4200.00)) AS v(plaka, once, aciklama, tutar)
  ON v.plaka = a.plaka;

-- Her şoföre giriş hesabı (sofor1 ve sofor2 yukarıda oluşturuldu)
INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, rol_id, garaj_id)
SELECT v.kadi, crypt('Sifre123', gen_salt('bf')), s.ad_soyad,
       (SELECT rol_id FROM rol WHERE rol_kodu = 'SOFOR'), s.garaj_id
FROM (VALUES
 (3, 'sofor3', 'Veli Şahin'),     (4, 'sofor4', 'Murat Aydın'),    (5, 'sofor5', 'Serkan Yıldız'),
 (6, 'sofor6', 'Burak Polat'),    (7, 'sofor7', 'Kemal Öztürk'),   (8, 'sofor8', 'Osman Arslan'),
 (9, 'sofor9', 'Mustafa Erdem'),  (10, 'sofor10', 'İbrahim Kurt'), (11, 'sofor11', 'Yusuf Aksoy'),
 (12, 'sofor12', 'Emre Koç'),     (13, 'sofor13', 'Ahmet Doğan'),  (14, 'sofor14', 'Cem Kılıç'),
 (15, 'sofor15', 'Okan Uçar')
) AS v(sira, kadi, ad)
JOIN sofor s ON s.ad_soyad = v.ad
WHERE NOT EXISTS (SELECT 1 FROM kullanici k WHERE k.kullanici_adi = v.kadi)
ORDER BY v.sira;

UPDATE sofor s SET kullanici_id = k.kullanici_id
  FROM kullanici k
 WHERE k.ad_soyad = s.ad_soyad AND s.kullanici_id IS NULL
   AND k.rol_id = (SELECT rol_id FROM rol WHERE rol_kodu = 'SOFOR');

BEGIN;
-- Her garaja 10 şoför daha (garaj başına 15) ve her birine giriş hesabı (sofor16 ... sofor45).
-- Tekrar çalıştırılırsa var olan şoför / hesap atlanır.
CREATE TEMP TABLE yeni_sofor (sira INT, kadi VARCHAR, ad VARCHAR, tel VARCHAR, sinif VARCHAR, garaj INT) ON COMMIT DROP;
INSERT INTO yeni_sofor VALUES
 (16, 'sofor16', 'Erkan Toprak', '0555 000 00 16', 'D', 1),
 (17, 'sofor17', 'Fikret Uslu', '0555 000 00 17', 'D', 1),
 (18, 'sofor18', 'Gökhan Sarı', '0555 000 00 18', 'B', 1),
 (19, 'sofor19', 'Halil Duman', '0555 000 00 19', 'D', 1),
 (20, 'sofor20', 'Kadir Bozkurt', '0555 000 00 20', 'B', 1),
 (21, 'sofor21', 'Lütfi Ay', '0555 000 00 21', 'B', 1),
 (22, 'sofor22', 'Mert Karakaya', '0555 000 00 22', 'D', 1),
 (23, 'sofor23', 'Nurettin Polater', '0555 000 00 23', 'B', 1),
 (24, 'sofor24', 'Recai Tunç', '0555 000 00 24', 'D1', 1),
 (25, 'sofor25', 'Taner Işık', '0555 000 00 25', 'B', 1),
 (26, 'sofor26', 'Sadık Yavuz', '0555 000 00 26', 'D', 2),
 (27, 'sofor27', 'Tarık Önal', '0555 000 00 27', 'B', 2),
 (28, 'sofor28', 'Umut Kalkan', '0555 000 00 28', 'D', 2),
 (29, 'sofor29', 'Volkan Sevim', '0555 000 00 29', 'B', 2),
 (30, 'sofor30', 'Yasin Akgül', '0555 000 00 30', 'D1', 2),
 (31, 'sofor31', 'Zafer Korkmaz', '0555 000 00 31', 'B', 2),
 (32, 'sofor32', 'Bülent Ergin', '0555 000 00 32', 'D', 2),
 (33, 'sofor33', 'Cengiz Turan', '0555 000 00 33', 'B', 2),
 (34, 'sofor34', 'Dursun Akın', '0555 000 00 34', 'D', 2),
 (35, 'sofor35', 'Ercan Baysal', '0555 000 00 35', 'B', 2),
 (36, 'sofor36', 'Ferhat Gül', '0555 000 00 36', 'D', 3),
 (37, 'sofor37', 'Gürsel Tekin', '0555 000 00 37', 'B', 3),
 (38, 'sofor38', 'Hüseyin Aslan', '0555 000 00 38', 'D', 3),
 (39, 'sofor39', 'İsmail Bayrak', '0555 000 00 39', 'B', 3),
 (40, 'sofor40', 'Kaan Yücel', '0555 000 00 40', 'D', 3),
 (41, 'sofor41', 'Melih Oral', '0555 000 00 41', 'C', 3),
 (42, 'sofor42', 'Necati Sezer', '0555 000 00 42', 'D', 3),
 (43, 'sofor43', 'Orçun Bilgin', '0555 000 00 43', 'B', 3),
 (44, 'sofor44', 'Rıza Coşkun', '0555 000 00 44', 'D', 3),
 (45, 'sofor45', 'Sinan Ertaş', '0555 000 00 45', 'B', 3);
INSERT INTO sofor (ad_soyad, telefon, ehliyet_sinifi, garaj_id, durum)
SELECT ad, tel, sinif, garaj, 'MUSAIT' FROM yeni_sofor v
 WHERE NOT EXISTS (SELECT 1 FROM sofor s WHERE s.ad_soyad = v.ad) ORDER BY sira;
INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, rol_id, garaj_id)
SELECT kadi, crypt('Sifre123', gen_salt('bf')), ad, (SELECT rol_id FROM rol WHERE rol_kodu = 'SOFOR'), garaj
  FROM yeni_sofor v
 WHERE NOT EXISTS (SELECT 1 FROM kullanici k WHERE k.kullanici_adi = v.kadi) ORDER BY sira;
UPDATE sofor s SET kullanici_id = k.kullanici_id
  FROM yeni_sofor v JOIN kullanici k ON k.kullanici_adi = v.kadi
 WHERE s.ad_soyad = v.ad AND s.kullanici_id IS NULL;
COMMIT;
