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
