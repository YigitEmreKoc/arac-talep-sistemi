-- Rutin (tekrarlayan) talepler. Veriler silinmez; tekrar çalıştırılabilir.
-- Garaj amirinin tanımladığı tekrarlayan (rutin) talep: tarih aralığındaki her gün aynı saatte aynı güzergâh.
-- Her gün için ayrı bir TALEP satırı üretilir; araç ve şoför her seferinde ayrı atanır.
CREATE TABLE IF NOT EXISTS rutin_talep (
    rutin_id      SERIAL PRIMARY KEY,
    garaj_id      INT NOT NULL REFERENCES garaj(garaj_id),
    olusturan_id  INT NOT NULL REFERENCES kullanici(kullanici_id),
    tip_id        SMALLINT REFERENCES arac_tipi(tip_id),
    cikis_yeri    VARCHAR(150) NOT NULL,
    varis_yeri    VARCHAR(150) NOT NULL,
    gidis_saati   TIME NOT NULL,
    donus_saati   TIME,
    baslangic     DATE NOT NULL,
    bitis         DATE NOT NULL,
    yolcu_sayisi  SMALLINT NOT NULL DEFAULT 1 CHECK (yolcu_sayisi BETWEEN 1 AND 80),
    amac          VARCHAR(300) NOT NULL,
    aktif         BOOLEAN NOT NULL DEFAULT TRUE,
    olusturma     TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_rutin_tarih CHECK (bitis >= baslangic AND bitis <= baslangic + 365),
    CONSTRAINT chk_rutin_saat CHECK (donus_saati IS NULL OR donus_saati > gidis_saati)
);

ALTER TABLE talep ADD COLUMN IF NOT EXISTS rutin_id INT REFERENCES rutin_talep(rutin_id) ON DELETE SET NULL;

-- Gün seçimi kaldırıldı: aralıktaki her gün için talep üretilir
ALTER TABLE rutin_talep DROP COLUMN IF EXISTS gunler;
