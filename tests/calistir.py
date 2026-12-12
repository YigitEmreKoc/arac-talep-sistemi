"""
Tüm testleri çalıştırır. Her test dosyası için 'arac_test' veritabanı örnek verilerle
sıfırdan kurulur, test bitince silinir. Gerçek 'arac_talep' veritabanına dokunulmaz.

Kullanım:  .venv\\Scripts\\python tests\\calistir.py [dosya_adi ...]
"""
import os
import subprocess
import sys
from pathlib import Path

import psycopg
from dotenv import load_dotenv

KOK = Path(__file__).resolve().parent.parent
load_dotenv(KOK / ".env")
ana_url = os.environ["DATABASE_URL"]
test_url = psycopg.conninfo.make_conninfo(ana_url, dbname="arac_test")
yonetici = psycopg.conninfo.make_conninfo(ana_url, dbname="postgres")
ortam = dict(os.environ, DATABASE_URL=test_url, PYTHONIOENCODING="utf-8")


def db_sil():
    with psycopg.connect(yonetici, autocommit=True) as c:
        c.execute("DROP DATABASE IF EXISTS arac_test WITH (FORCE)")


sys.stdout.reconfigure(encoding="utf-8")
dosyalar = sys.argv[1:] or sorted(p.name for p in (KOK / "tests").glob("test_*.py"))
basarisiz = []
for ad in dosyalar:
    print(f"\n===== {ad} =====", flush=True)
    db_sil()
    kur = subprocess.run([sys.executable, str(KOK / "db" / "kur.py")], env=ortam, capture_output=True, text=True,
                         encoding="utf-8")
    if kur.returncode:
        print(kur.stdout, kur.stderr)
        sys.exit("Test veritabanı kurulamadı.")
    if subprocess.call([sys.executable, str(KOK / "tests" / ad)], env=ortam, cwd=KOK):
        basarisiz.append(ad)
db_sil()
print("\n" + ("TÜM TESTLER GEÇTİ" if not basarisiz else "BAŞARISIZ: " + ", ".join(basarisiz)))
sys.exit(1 if basarisiz else 0)
