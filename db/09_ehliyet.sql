-- Ehliyet sınıfı kontrolü: araç tipine gereken ehliyet sınıfı eklenir,
-- şoförlerin ehliyet sınıfı geçerli değerlerle sınırlanır. Veriler silinmez (db/guncelle.py).
ALTER TABLE arac_tipi ADD COLUMN IF NOT EXISTS ehliyet_sinifi VARCHAR(3) NOT NULL DEFAULT 'B';
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_tip_ehliyet') THEN
        ALTER TABLE arac_tipi ADD CONSTRAINT chk_tip_ehliyet CHECK (ehliyet_sinifi IN ('B','BE','C1','C1E','C','CE','D1','D1E','D','DE'));
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_sofor_ehliyet') THEN
        UPDATE sofor SET ehliyet_sinifi = upper(btrim(ehliyet_sinifi));
        ALTER TABLE sofor ADD CONSTRAINT chk_sofor_ehliyet CHECK (ehliyet_sinifi IN ('B','BE','C1','C1E','C','CE','D1','D1E','D','DE'));
    END IF;
END $$;
-- Minibüs (Renault Master, 15 yolcu) için D1 sınıfı gerekir
UPDATE arac_tipi SET ehliyet_sinifi = 'D1' WHERE tip_adi = 'Minibüs' AND ehliyet_sinifi = 'B';
