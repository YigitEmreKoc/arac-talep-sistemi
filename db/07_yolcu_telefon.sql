-- Diğer yolcular (ad soyad + birim) ve talep edenin telefonu.
-- Kurulu veritabanına verileri silmeden uygulanır (db/guncelle.py).
ALTER TABLE talep ADD COLUMN IF NOT EXISTS iletisim_tel VARCHAR(20);
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_iletisim_tel') THEN
        ALTER TABLE talep ADD CONSTRAINT chk_iletisim_tel
            CHECK (iletisim_tel ~ '^0[0-9]{3} [0-9]{3} [0-9]{2} [0-9]{2}$');
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS talep_yolcu (
    yolcu_id   SERIAL PRIMARY KEY,
    talep_id   INT NOT NULL REFERENCES talep(talep_id) ON DELETE CASCADE,
    sira       SMALLINT NOT NULL CHECK (sira BETWEEN 1 AND 79),
    ad_soyad   VARCHAR(80) NOT NULL CHECK (btrim(ad_soyad) <> ''),
    birim_id   INT NOT NULL REFERENCES birim(birim_id),
    UNIQUE (talep_id, sira)
);
CREATE INDEX IF NOT EXISTS idx_talep_yolcu ON talep_yolcu(talep_id);
