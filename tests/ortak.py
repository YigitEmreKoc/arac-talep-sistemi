"""Testlerin ortak yardımcıları. Testler tests/calistir.py tarafından ayrı bir test
veritabanında (arac_test) çalıştırılır; gerçek veritabanına dokunulmaz."""
import os
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(KOK))
if "arac_test" not in os.environ.get("DATABASE_URL", ""):
    sys.exit("Testleri doğrudan değil, 'python tests/calistir.py' ile çalıştırın (test veritabanı gerekir).")

import psycopg  # noqa: E402
from flask.testing import FlaskClient  # noqa: E402

import app as uyg  # noqa: E402

uyg.app.testing = False  # hatalar gerçek kullanıcıdaki gibi 500 sayfasına dönsün

_ham_ac = FlaskClient.open


def talep_ekleri(veri):
    """Talep formunun zorunlu telefon ve 'diğer yolcular' alanlarını (verilmemişse) ekler."""
    veri = dict(veri)
    veri.setdefault("iletisim_tel", "0532 111 22 33")
    if "yolcu_ad" not in veri:
        try:
            n = int(veri.get("yolcu_sayisi") or 1)
        except ValueError:
            n = 1
        if 1 < n <= 80:
            veri["yolcu_ad"] = [f"Yolcu {i}" for i in range(1, n)]
            veri["yolcu_birim"] = ["1"] * (n - 1)
    return veri


def _csrf_ac(self, *a, **kw):
    """POST isteklerine oturumdaki CSRF anahtarını ekler (tarayıcıdaki gizli alan gibi).
    Talep formlarına da zorunlu telefon / yolcu alanlarını ekler."""
    yol = str(a[0]) if a else ""
    if kw.get("method") == "POST" and isinstance(kw.get("data"), dict) and (
            yol == "/talep/yeni" or yol.endswith("/duzenle")) and "gidis_zamani" in kw["data"]:
        kw["data"] = talep_ekleri(kw["data"])
    if kw.get("method") == "POST" and isinstance(kw.get("data") or {}, dict) and "csrf" not in (kw.get("data") or {}):
        with self.session_transaction() as s:
            kw["data"] = {**(kw.get("data") or {}), "csrf": s.get("csrf", "")}
    return _ham_ac(self, *a, **kw)


FlaskClient.open = _csrf_ac

DB = psycopg.connect(os.environ["DATABASE_URL"], autocommit=True)


def q1(sorgu_metni, *p):
    return DB.execute(sorgu_metni, p).fetchone()


sonuc = []


def kontrol(ad, kosul, ek=""):
    sonuc.append(bool(kosul))
    print(("OK  " if kosul else "HATA") + " " + ad + (f"  [{ek}]" if ek and not kosul else ""))


def giris(kadi, sifre="Sifre123"):
    c = uyg.app.test_client()
    c.get("/giris")
    with c.session_transaction() as s:
        kod = s["captcha"]
    r = c.post("/giris", data={"kullanici_adi": kadi, "sifre": sifre, "captcha": kod})
    return c, r


def metin(r):
    return r.get_data(as_text=True)


def bitir():
    print(f"\n{sum(sonuc)}/{len(sonuc)} kontrol geçti")
    sys.exit(0 if all(sonuc) else 1)
