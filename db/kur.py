"""
Veritabanını oluşturur ve kurar.
UYARI: 'public' şeması silinip yeniden oluşturulur (mevcut veriler sıfırlanır).

Kullanım:
  python db/kur.py              -> boş şema + örnek veriler (01, 02, 03 dosyaları)
  python db/kur.py --yedekten   -> db/veri_yedegi.sql içindeki tüm verilerle birlikte geri yükler
  python db/kur.py --yedek-al   -> mevcut veritabanının yedeğini db/veri_yedegi.sql dosyasına yazar
                                   (PostgreSQL'in pg_dump programı gerekir)
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

import psycopg
from psycopg import sql
from dotenv import load_dotenv

KOK = Path(__file__).resolve().parent
YEDEK = KOK / "veri_yedegi.sql"
load_dotenv(KOK.parent / ".env")
url = os.getenv("DATABASE_URL", "postgresql://postgres@localhost:5432/arac_talep")
info = psycopg.conninfo.conninfo_to_dict(url)
db_adi = info.get("dbname", "arac_talep")


def pg_dump_bul():
    yol = shutil.which("pg_dump")
    if yol:
        return yol
    for surum in range(20, 12, -1):
        aday = Path(f"C:/Program Files/PostgreSQL/{surum}/bin/pg_dump.exe")
        if aday.exists():
            return str(aday)
    sys.exit("pg_dump bulunamadı. PostgreSQL'in bin klasörünü PATH'e ekleyin.")


def yedek_al():
    ortam = dict(os.environ, PGPASSWORD=info.get("password", ""))
    cikti = subprocess.run([pg_dump_bul(), "-h", info.get("host", "localhost"), "-p", str(info.get("port", 5432)),
                            "-U", info.get("user", "postgres"), "-d", db_adi, "--inserts", "--no-owner",
                            "--no-privileges", "--clean", "--if-exists", "-E", "UTF8"],
                           capture_output=True, env=ortam)
    if cikti.returncode:
        sys.exit("Yedek alınamadı: " + cikti.stderr.decode("utf-8", "replace"))
    # psql'e özel '\restrict' satırlarını çıkar: dosya psycopg ile de çalıştırılabilsin
    satirlar = [s for s in cikti.stdout.decode("utf-8").splitlines() if not s.startswith("\\")]
    YEDEK.write_text("-- Araç Talep Sistemi — tam veri yedeği (python db/kur.py --yedekten ile geri yüklenir)\n"
                     + "\n".join(satirlar) + "\n", encoding="utf-8")
    print(f"Yedek yazıldı: {YEDEK}")


if "--yedek-al" in sys.argv:
    yedek_al()
    sys.exit(0)

# 1) Veritabanı yoksa oluştur
yonetici = psycopg.conninfo.make_conninfo(url, dbname="postgres")
with psycopg.connect(yonetici, autocommit=True) as conn:
    if not conn.execute("SELECT 1 FROM pg_database WHERE datname = %s", (db_adi,)).fetchone():
        conn.execute(sql.SQL("CREATE DATABASE {} ENCODING 'UTF8' TEMPLATE template0").format(sql.Identifier(db_adi)))
        print(f"Veritabanı oluşturuldu: {db_adi}")

# 2) Şema, trigger/procedure, veriler
if "--yedekten" in sys.argv:
    adimlar = [("şema temizliği", "DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;"),
               (YEDEK.name, YEDEK.read_text(encoding="utf-8"))]
else:
    adimlar = [(d, (KOK / d).read_text(encoding="utf-8"))
               for d in ("01_schema.sql", "02_triggers_procedures.sql", "03_seed.sql")]

with psycopg.connect(url, autocommit=True) as conn:
    for ad, metin in adimlar:
        print(f"Çalıştırılıyor: {ad}")
        try:
            conn.execute(metin)
        except psycopg.Error as e:
            print(f"HATA ({ad}): {e}")
            sys.exit(1)
print("Kurulum tamamlandı. Deneme kullanıcılarının şifresi: Sifre123")
