# Araç Talep ve Şoför Yönlendirme Sistemi

BMT-311 Veri Tabanı Yönetim Sistemleri projesi. PostgreSQL + Python (Flask).

Garajlar: **BALGAT GARAJ**, **MİTHATPAŞA**, **BATIKENT** — her garajda 10 araç (Fiat Egea, Togg T10X, Renault Master) ve 15 şoför.

## İş akışı

1. Personel (TALEP rolü) bir garaja araç talebi gönderir.
   Biriminde birim amiri varsa talep önce `AMIR_BEKLIYOR` durumunda amire gider (`trg_talep_amir_yonlendir`).
2. Birim amiri (AMIR rolü) talebi onaylar → `BEKLIYOR` (garajın Gelen Talepleri) ya da reddeder → `IPTAL`
   (`sp_talep_amir_karar`).
3. Garaj yetkilisi (GARAJ rolü) onay ekranında o garajdaki araç ve şoförü seçer. `sp_talep_onayla`
   aracın / şoförün bakımda-izinli olmadığını ve talebin saatlerinde **başka görevle çakışmadığını**
   (`fn_kaynak_cakisma`) kontrol eder → `ONAYLANDI`. İleri tarihli rezervasyon yapılabilir.
   Görev formu otomatik olarak yazıcı penceresinde açılır.
4. Şoför (SOFOR rolü) "Yola çıktım" (`sp_gorev_basla`) ve "Döndüm" (dönüş km → `sp_talep_kapat`) der,
   yakıt / otoyol / otopark masraflarını girer. Garaj da talebi kapatabilir → `KAPATILDI`.
5. Kapanışta aracın km'si güncellenir; bakım aralığı aşıldıysa araç otomatik `BAKIMDA` olur
   (`trg_arac_bakim_kontrol`). Garaj "Bakımı tamamla" der → bakım kaydı oluşur, araç `MUSAIT` (`sp_bakim_tamamla`).
6. Talep, personel veya garaj tarafından iptal edilebilir (`sp_talep_iptal`) → `IPTAL`.

## Roller (5 yetki)

| Rol | Ekran |
|-----|-------|
| ADMIN | Admin paneli: tüm tablolarda ekle / sil / güncelle / listele / ara, şifre sıfırlama, denetim kaydı, raporlar, tüm garaj ekranları |
| GARAJ | Şoför yönlendirme: gelen / onaylanan / kapatılan / iptal edilen talepler, onay, yazdırma, bakım, masraf, raporlar |
| AMIR | Birim talepleri: kendi birimindeki personelin taleplerine ön onay / red |
| TALEP | Talep gönderme, amir onayından önce düzenleme, iptal, arama |
| SOFOR | Kendisine atanan görevler, yola çıkış / dönüş, masraf girişi |

Tüm listelerde gelişmiş arama (metin + tarih aralığı + durum / garaj) ve **Excel (CSV) indirme** vardır;
her rol yalnızca görebildiği talepleri indirir. Uzun listeler 25'erli sayfalara bölünür.

Talep durumu değişince ilgili kişilere uygulama içi **bildirim** gider (üst menüde 🔔):
talep edene sonuç, birim amirine onay bekleyen talep, garaja yeni talep, şoföre yeni görev.

## Güvenlik

- Robot doğrulaması (sunucuda üretilen resimli kod).
- **Hesap kilidi:** art arda 5 hatalı şifrede hesap 5 dakika kilitlenir (veritabanında tutulur,
  çerez silinerek aşılamaz). Admin "Şifre sıfırla" ile kilidi kaldırabilir.
- **CSRF koruması:** her form oturuma özel gizli bir anahtar taşır; anahtarsız istek reddedilir (400).
- Oturum çerezi `HttpOnly` ve `SameSite=Lax`; `SECRET_KEY` `.env` içinde yoksa güçlü bir anahtar
  üretilip `.env`'e yazılır (uygulama yeniden başlayınca oturumlar düşmez).
- Şifre en az 8 karakter, harf + rakam; admin atadığı şifreyi kullanıcı ilk girişte değiştirmek zorundadır.

## Veritabanı nesneleri

- **Tablolar (14):** rol, garaj, birim, kullanici, arac_tipi, arac, sofor, talep, gorevlendirme,
  talep_hareket (zayıf varlık), bakim, masraf, denetim_log, bildirim
- **Trigger'lar (11 fonksiyon):** talep no üretme, amire yönlendirme, durum geçiş kontrolü, hareket kaydı,
  kaynak ayırma, kaynak bırakma, bakım km kontrolü, masraf tutarlılığı, şifre politikası,
  bildirim üretme, denetim kaydı (8 tabloya bağlı)
- **Procedure'ler (8):** `sp_talep_onayla`, `sp_talep_kapat`, `sp_talep_iptal`, `sp_talep_amir_karar`,
  `sp_gorev_basla`, `sp_arac_bakima_al`, `sp_bakim_tamamla`, `sp_sifre_sifirla`
- **Fonksiyonlar:** `fn_garaj_ozet`, `fn_arac_kullanim`, `fn_birim_talep_ozet`, `fn_kaynak_cakisma`,
  `fn_talep_bitis`, `fn_aktif_kullanici` · **View:** `v_talep_detay`
- Şifreler `pgcrypto` ile bcrypt hash olarak saklanır; admin şifre atadığında kullanıcı ilk girişte
  şifresini değiştirmek zorundadır.

## Çalıştırma (Docker)

Sistem iki konteynerde çalışır (`docker-compose.yml`):

- `db`: PostgreSQL 18. Veriler `arac_pgdata` adlı Docker biriminde (volume) kalıcı olarak saklanır.
- `app`: Flask uygulaması, `waitress` ile (`Dockerfile`).

Gereken: Docker Desktop ve `.env` dosyasında `DB_SIFRE` ile `SECRET_KEY` (bkz. `.env.example`).

`baslat.bat` dosyasına çift tıklayın: Docker Desktop kapalıysa açar, konteynerleri kurup başlatır ve
http://localhost:5000/giris adresini açar. Veritabanı ilk kez boş açıldığında `db/veri_yedegi.sql` içindeki
tüm veriler yüklenir (dosya yoksa örnek veriler); dolu veritabanına dokunulmaz. Her açılışta bekleyen şema
güncellemeleri (`db/guncelle.py`) uygulanır. Docker Desktop açıldığında sistem
kendiliğinden başlamaz; her seferinde `baslat.bat` ile açılır.

- Durdurmak: `durdur.bat` (veya `docker compose stop`)
- Kayıtlar: `docker compose logs -f app`
- psql: `psql.bat`
- Yedek almak: `.venv\Scripts\python db\kur.py --yedek-al` (bilgisayardaki `pg_dump` ile 5440 portuna bağlanır)
- Kodu değiştirdikten sonra: `docker compose up -d --build`

pgAdmin ile bağlanmak için: host `localhost`, port `5440`, kullanıcı `arac_app`, şifre `.env` içindeki
`DB_SIFRE`. Her iki port da yalnızca bu bilgisayardan erişilebilir (127.0.0.1).

**Uyarı:** `docker compose down -v` veri birimini siler; tüm veriler gider. Önce yedek alın.

## Testler

Konteynerler açıkken, bilgisayardaki Python ortamıyla çalışır (ilk seferde ilk iki satır gerekir):

```powershell
python -m venv .venv
.venv\Scripts\pip install -r requirements.txt
.venv\Scripts\python tests\calistir.py
```

Her test dosyası için ayrı bir `arac_test` veritabanı örnek verilerle kurulur ve test bitince silinir;
gerçek `arac_talep` veritabanına dokunulmaz.

- `tests/test_temel.py`: giriş, rol yetkileri, talep CRUD, onay / kapatma, admin tanımları.
- `tests/test_akis.py`: amir onayı, rezervasyon çakışması, şoför paneli, bakım, CSV, rapor, şifre, CSRF,
  hesap kilidi, bildirimler.
- `tests/test_hatalar.py`: hata ve sınır durumları. Girişsiz ve yetkisiz erişim, başkasının kaydı,
  açık yönlendirme, SQL enjeksiyonu, XSS, bozuk / boş / aşırı uzun / NUL karakterli girdiler,
  geçmiş tarih, NaN ve sonsuz tutarlar, tekrarlanan işlemler, olmayan adresler.
  Hiçbir isteğin 500 (sunucu hatası) vermediği de kontrol edilir.

## Deneme hesapları (şifre: `Sifre123`)

`admin` · `balgat` · `mithatpasa` · `batikent` · `amir1` … `amir4` · `personel1` … `personel10` · `sofor1` … `sofor45`

Birim amirleri: amir1 Bilgi İşlem, amir2 İnsan Kaynakları, amir3 Fen İşleri, amir4 Destek Hizmetleri.

Girişte robot doğrulaması (sunucuda üretilen resimli kod) vardır; 5 hatalı denemede hesap 5 dakika kilitlenir.
