-- Yakıt fişi bilgileri (yakıt türü, miktar, fiş no) ve aracın yakıt türü.
-- Tekrar çalıştırılabilir. Yakıtta tutar girilmez.
ALTER TABLE arac ADD COLUMN IF NOT EXISTS yakit_turu VARCHAR(10)
    CHECK (yakit_turu IN ('BENZIN', 'MOTORIN', 'LPG', 'ELEKTRIK'));
UPDATE arac SET yakit_turu = CASE WHEN marka = 'Togg' THEN 'ELEKTRIK' ELSE 'MOTORIN' END WHERE yakit_turu IS NULL;

ALTER TABLE masraf
    ADD COLUMN IF NOT EXISTS yakit_turu VARCHAR(10) CHECK (yakit_turu IN ('BENZIN', 'MOTORIN', 'LPG', 'ELEKTRIK')),
    ADD COLUMN IF NOT EXISTS fatura_no VARCHAR(30);

-- İlk sürümde eklenip ekrandan kaldırılan alanlar
DROP INDEX IF EXISTS ux_masraf_fatura;
ALTER TABLE masraf DROP CONSTRAINT IF EXISTS chk_yakit_alanlari;
ALTER TABLE masraf DROP CONSTRAINT IF EXISTS chk_yakit_fatura;
ALTER TABLE masraf DROP COLUMN IF EXISTS birim_fiyat, DROP COLUMN IF EXISTS istasyon,
                   DROP COLUMN IF EXISTS odeme_sekli, DROP COLUMN IF EXISTS alim_km;
ALTER TABLE masraf ALTER COLUMN tutar DROP NOT NULL;

-- Eski yakıt kayıtları: eksik fiş bilgileri tamamlanır (kayıt silinmez)
UPDATE masraf m SET yakit_turu = COALESCE(m.yakit_turu, a.yakit_turu, 'MOTORIN'),
                    fatura_no = COALESCE(m.fatura_no, 'ESKI-' || m.masraf_id),
                    litre = COALESCE(m.litre, 1)
  FROM arac a WHERE a.arac_id = m.arac_id AND m.tur = 'YAKIT'
   AND (m.yakit_turu IS NULL OR m.fatura_no IS NULL OR m.litre IS NULL);

ALTER TABLE masraf DROP CONSTRAINT IF EXISTS chk_masraf_tutar;
ALTER TABLE masraf ADD CONSTRAINT chk_masraf_tutar CHECK (tur = 'YAKIT' OR tutar IS NOT NULL);
ALTER TABLE masraf ADD CONSTRAINT chk_yakit_alanlari CHECK (tur = 'YAKIT' OR (yakit_turu IS NULL AND fatura_no IS NULL));
ALTER TABLE masraf ADD CONSTRAINT chk_yakit_fatura CHECK (tur <> 'YAKIT' OR (fatura_no IS NOT NULL AND yakit_turu IS NOT NULL
                                                         AND litre IS NOT NULL));
CREATE UNIQUE INDEX IF NOT EXISTS ux_masraf_fatura ON masraf (fatura_no) WHERE tur = 'YAKIT';
