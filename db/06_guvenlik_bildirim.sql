-- =====================================================================
--  GÜVENLİK ve BİLDİRİM GÜNCELLEMESİ (mevcut veriyi koruyarak)
--    * Hesap bazlı giriş kilidi (hatali_giris, kilit_bitis)
--    * Uygulama içi bildirim tablosu
--    * Tüm şoförlere giriş hesabı (sofor3 ... sofor15, şifre Sifre123)
--  Ardından 02_triggers_procedures.sql yeniden çalıştırılır (db/guncelle.py).
--  Tekrar çalıştırılabilir.
-- =====================================================================
BEGIN;

ALTER TABLE kullanici ADD COLUMN IF NOT EXISTS hatali_giris SMALLINT NOT NULL DEFAULT 0,
                      ADD COLUMN IF NOT EXISTS kilit_bitis  TIMESTAMP;

CREATE TABLE IF NOT EXISTS bildirim (
    bildirim_id  SERIAL PRIMARY KEY,
    kullanici_id INT NOT NULL REFERENCES kullanici(kullanici_id) ON DELETE CASCADE,
    talep_id     INT REFERENCES talep(talep_id) ON DELETE CASCADE,
    mesaj        VARCHAR(300) NOT NULL,
    okundu       BOOLEAN NOT NULL DEFAULT FALSE,
    zaman        TIMESTAMP NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_bildirim_kullanici ON bildirim(kullanici_id, okundu);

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

COMMIT;
