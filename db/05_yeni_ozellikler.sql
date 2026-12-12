-- =====================================================================
--  YENİ ÖZELLİKLER — mevcut veritabanını verileri silmeden günceller
--    * Birim amiri rolü ve talep ön onayı (AMIR_BEKLIYOR durumu)
--    * Bakım takibi (son_bakim_km, bakim_araligi, bakim tablosu)
--    * Yakıt / masraf kaydı (masraf tablosu)
--    * Denetim kaydı (denetim_log tablosu)
--    * Şoförün yola çıkış zamanı, şifre değiştirme zorunluluğu
--  Önce:  ALTER TYPE talep_durum ADD VALUE 'AMIR_BEKLIYOR' (ayrı işlemde)
--  Sonra: 02_triggers_procedures.sql yeniden çalıştırılır.
--  Bu sıra db/guncelle.py ile otomatik uygulanır. Tekrar çalıştırılabilir.
-- =====================================================================
BEGIN;

ALTER TABLE kullanici     ADD COLUMN IF NOT EXISTS sifre_degismeli BOOLEAN NOT NULL DEFAULT FALSE,
                          ADD COLUMN IF NOT EXISTS sifre_degisim   TIMESTAMP NOT NULL DEFAULT now();
ALTER TABLE arac          ADD COLUMN IF NOT EXISTS son_bakim_km  INT NOT NULL DEFAULT 0 CHECK (son_bakim_km >= 0),
                          ADD COLUMN IF NOT EXISTS bakim_araligi INT NOT NULL DEFAULT 15000
                                                   CHECK (bakim_araligi BETWEEN 1000 AND 100000);
ALTER TABLE talep         ADD COLUMN IF NOT EXISTS amir_onaylayan_id INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
                          ADD COLUMN IF NOT EXISTS amir_onay_zamani  TIMESTAMP;
ALTER TABLE gorevlendirme ADD COLUMN IF NOT EXISTS yola_cikis TIMESTAMP;

CREATE TABLE IF NOT EXISTS bakim (
    bakim_id   SERIAL PRIMARY KEY,
    arac_id    INT NOT NULL REFERENCES arac(arac_id) ON DELETE CASCADE,
    tarih      TIMESTAMP NOT NULL DEFAULT now(),
    km         INT NOT NULL CHECK (km >= 0),
    aciklama   VARCHAR(200) NOT NULL,
    tutar      NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (tutar >= 0),
    yapan_id   INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS masraf (
    masraf_id  SERIAL PRIMARY KEY,
    arac_id    INT NOT NULL REFERENCES arac(arac_id) ON DELETE CASCADE,
    gorev_id   INT REFERENCES gorevlendirme(gorev_id) ON DELETE SET NULL,
    tur        VARCHAR(10) NOT NULL CHECK (tur IN ('YAKIT', 'OTOYOL', 'OTOPARK', 'YIKAMA', 'DIGER')),
    tutar      NUMERIC(10,2) NOT NULL CHECK (tutar > 0),
    litre      NUMERIC(6,2) CHECK (litre > 0),
    tarih      TIMESTAMP NOT NULL DEFAULT now(),
    aciklama   VARCHAR(200),
    giren_id   INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
    CONSTRAINT chk_litre CHECK (litre IS NULL OR tur = 'YAKIT')
);

CREATE TABLE IF NOT EXISTS denetim_log (
    log_id       BIGSERIAL PRIMARY KEY,
    tablo        VARCHAR(40) NOT NULL,
    islem        VARCHAR(6)  NOT NULL CHECK (islem IN ('INSERT', 'UPDATE', 'DELETE')),
    kayit_id     INT,
    eski         JSONB,
    yeni         JSONB,
    kullanici_id INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
    zaman        TIMESTAMP NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_talep_gidis   ON talep(gidis_zamani);
CREATE INDEX IF NOT EXISTS idx_masraf_arac   ON masraf(arac_id);
CREATE INDEX IF NOT EXISTS idx_denetim_zaman ON denetim_log(tablo, zaman DESC);

-- ---------------------------------------------------------------------
-- Veriler
-- ---------------------------------------------------------------------
INSERT INTO rol (rol_kodu, rol_adi) VALUES ('AMIR', 'Birim Amiri (Talep Ön Onayı)')
ON CONFLICT (rol_kodu) DO NOTHING;

UPDATE arac SET son_bakim_km = km - (km % 15000) WHERE son_bakim_km = 0;

INSERT INTO kullanici (kullanici_adi, sifre_hash, ad_soyad, eposta, rol_id, birim_id)
SELECT v.kadi, crypt('Sifre123', gen_salt('bf')), v.ad, v.eposta,
       (SELECT rol_id FROM rol WHERE rol_kodu = 'AMIR'), v.birim
FROM (VALUES
 (1, 'amir1', 'Kerem Aksu',  'kerem@ornek.local',  1),
 (2, 'amir2', 'Derya Tan',   'derya@ornek.local',  2),
 (3, 'amir3', 'Levent Eren', 'levent@ornek.local', 3),
 (4, 'amir4', 'Nihan Yurt',  'nihan@ornek.local',  4)
) AS v(sira, kadi, ad, eposta, birim)
WHERE NOT EXISTS (SELECT 1 FROM kullanici k WHERE k.kullanici_adi = v.kadi)
ORDER BY v.sira;

INSERT INTO talep (talep_eden_id, garaj_id, tip_id, cikis_yeri, varis_yeri, gidis_zamani, donus_zamani,
                   yolcu_sayisi, amac, durum)
SELECT k.kullanici_id, v.garaj, v.tip, v.cikis, v.varis, now() + v.gidis, now() + v.donus, v.yolcu, v.amac,
       'AMIR_BEKLIYOR'
FROM (VALUES
 ('personel3', 2, 1, 'İnsan Kaynakları', 'Çankaya Belediyesi', interval '1 day 2 hour', interval '1 day 5 hour', 3, 'Saha denetimi ziyareti'),
 ('personel6', 3, 2, 'Fen İşleri',       'Etimesgut Şantiyesi', interval '2 day',        interval '2 day 8 hour', 8, 'Ekip sevkiyatı')
) AS v(kadi, garaj, tip, cikis, varis, gidis, donus, yolcu, amac)
JOIN kullanici k ON k.kullanici_adi = v.kadi
WHERE NOT EXISTS (SELECT 1 FROM talep t WHERE t.amac = v.amac);

INSERT INTO masraf (arac_id, gorev_id, tur, tutar, litre, aciklama)
SELECT gr.arac_id, gr.gorev_id, v.tur, v.tutar, v.litre, v.aciklama
FROM gorevlendirme gr
CROSS JOIN (VALUES ('YAKIT', 1250.00, 28.5, 'Havalimanı dönüşü yakıt'),
                   ('OTOYOL', 85.00, NULL, 'Esenboğa otoyolu')) AS v(tur, tutar, litre, aciklama)
WHERE gr.talep_id = 4 AND NOT EXISTS (SELECT 1 FROM masraf);

INSERT INTO bakim (arac_id, tarih, km, aciklama, tutar)
SELECT a.arac_id, now() - v.once, a.son_bakim_km, v.aciklama, v.tutar
FROM arac a
JOIN (VALUES ('06 MTP 201', interval '20 day', 'Periyodik bakım + fren balatası', 7800.00),
             ('06 BTK 101', interval '45 day', 'Periyodik bakım', 4200.00)) AS v(plaka, once, aciklama, tutar)
  ON v.plaka = a.plaka
WHERE NOT EXISTS (SELECT 1 FROM bakim);

COMMIT;
