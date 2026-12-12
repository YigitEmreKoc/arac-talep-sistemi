"""
Konteyner giriş noktası:
  1) Veritabanı bağlantı kabul edene kadar bekler.
  2) Veritabanı boşsa kurar: db/veri_yedegi.sql varsa tüm verilerle, yoksa örnek verilerle.
     Dolu bir veritabanına hiçbir zaman dokunmaz.
  3) Bekleyen şema güncellemelerini uygular (db/guncelle.py, tekrar çalıştırılabilir).
  4) Uygulamayı waitress ile sunar.
"""
import os
import subprocess
import sys
import time
from pathlib import Path

import psycopg

KOK = Path(__file__).resolve().parent.parent
url = os.environ["DATABASE_URL"]


def bekle():
    for _ in range(60):
        try:
            with psycopg.connect(url, connect_timeout=3) as c:
                c.execute("SELECT 1")
                return
        except psycopg.OperationalError:
            time.sleep(2)
    sys.exit("Veritabanına 2 dakika içinde bağlanılamadı.")


def bos_mu():
    with psycopg.connect(url) as c:
        return c.execute("SELECT to_regclass('public.talep') IS NULL").fetchone()[0]


def calistir(*arg):
    if subprocess.call([sys.executable, *arg], cwd=KOK):
        sys.exit(f"Başarısız: {' '.join(arg)}")


bekle()
if bos_mu():
    yedek = KOK / "db" / "veri_yedegi.sql"
    if yedek.exists() and yedek.stat().st_size > 0:
        print("Veritabanı boş: db/veri_yedegi.sql yükleniyor", flush=True)
        calistir("db/kur.py", "--yedekten")
    else:
        print("Veritabanı boş: örnek verilerle kuruluyor", flush=True)
        calistir("db/kur.py")
calistir("db/guncelle.py")

from waitress import serve  # noqa: E402

sys.path.insert(0, str(KOK))
from app import app  # noqa: E402

print(f"Uygulama hazır: http://localhost:{os.getenv('PORT', '5000')}", flush=True)
serve(app, host="0.0.0.0", port=int(os.getenv("PORT", "5000")), threads=8)
