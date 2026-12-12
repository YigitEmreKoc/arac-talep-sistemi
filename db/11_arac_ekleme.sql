-- Her garaja 5 araç daha eklenir (garaj başına 10 araç). Var olan plakalar atlanır; veriler silinmez.
INSERT INTO arac (plaka, marka, model, model_yili, tip_id, garaj_id, km, son_bakim_km, durum)
SELECT v.plaka, v.marka, v.model, v.yil, t.tip_id, v.garaj, v.km, v.km - (v.km % 15000), 'MUSAIT'
FROM (VALUES
 ('06 BLG 105', 'Fiat', 'Egea', 2024, 'Binek', 1, 9800),
 ('06 BLG 106', 'Togg', 'T10X', 2025, 'Binek', 1, 3100),
 ('06 BLG 107', 'Fiat', 'Egea', 2021, 'Binek', 1, 52400),
 ('06 BLG 202', 'Renault', 'Master', 2023, 'Minibüs', 1, 41700),
 ('06 BLG 203', 'Renault', 'Master', 2024, 'Minibüs', 1, 17300),
 ('06 MTP 105', 'Fiat', 'Egea', 2023, 'Binek', 2, 26800),
 ('06 MTP 106', 'Togg', 'T10X', 2024, 'Binek', 2, 11200),
 ('06 MTP 107', 'Fiat', 'Egea', 2022, 'Binek', 2, 38900),
 ('06 MTP 202', 'Renault', 'Master', 2022, 'Minibüs', 2, 67500),
 ('06 MTP 203', 'Renault', 'Master', 2025, 'Minibüs', 2, 5600),
 ('06 BTK 105', 'Fiat', 'Egea', 2024, 'Binek', 3, 14300),
 ('06 BTK 106', 'Togg', 'T10X', 2025, 'Binek', 3, 1900),
 ('06 BTK 107', 'Fiat', 'Egea', 2020, 'Binek', 3, 74100),
 ('06 BTK 202', 'Renault', 'Master', 2021, 'Minibüs', 3, 82600),
 ('06 BTK 203', 'Renault', 'Master', 2024, 'Minibüs', 3, 23800)
) AS v(plaka, marka, model, yil, tip, garaj, km)
JOIN arac_tipi t ON t.tip_adi = v.tip
WHERE NOT EXISTS (SELECT 1 FROM arac a WHERE a.plaka = v.plaka);
