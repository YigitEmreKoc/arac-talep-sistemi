"""
Kurulu veritabanını VERİLERİ SİLMEDEN en son sürüme günceller.
(Sıfırdan kurulum için db/kur.py kullanılır.)

Kullanım:  python db/guncelle.py
"""
import os
import sys
from pathlib import Path

import psycopg
from dotenv import load_dotenv

KOK = Path(__file__).resolve().parent
load_dotenv(KOK.parent / ".env")
url = os.getenv("DATABASE_URL", "postgresql://postgres@localhost:5432/arac_talep")

ADIMLAR = [
    # Yeni enum değeri kendi işleminde eklenmeli (aynı işlemde kullanılamaz)
    ("AMIR_BEKLIYOR durumu", "ALTER TYPE talep_durum ADD VALUE IF NOT EXISTS 'AMIR_BEKLIYOR' BEFORE 'BEKLIYOR'"),
    ("04_filo_guncelleme.sql", None),
    ("05_yeni_ozellikler.sql", None),
    ("06_guvenlik_bildirim.sql", None),
    ("07_yolcu_telefon.sql", None),
    ("08_talep_no.sql", None),
    ("09_ehliyet.sql", None),
    ("10_kullanici_adlari.sql", None),
    ("11_arac_ekleme.sql", None),
    ("12_sofor_ekleme.sql", None),
    ("13_rutin_talep.sql", None),
    ("14_yakit_fisi.sql", None),
    ("02_triggers_procedures.sql", None),
]

with psycopg.connect(url, autocommit=True) as conn:
    for ad, komut in ADIMLAR:
        print(f"Çalıştırılıyor: {ad}")
        try:
            conn.execute(komut or (KOK / ad).read_text(encoding="utf-8"))
        except psycopg.Error as e:
            print(f"HATA ({ad}): {e}")
            sys.exit(1)
print("Güncelleme tamamlandı.")
