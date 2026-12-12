-- =====================================================================
--  ARAÇ TALEP VE GARAJ YÖNETİM SİSTEMİ  —  PostgreSQL ŞEMA
--  Garajlar: BALGAT GARAJ, MİTHATPAŞA, BATIKENT
-- =====================================================================
DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;

-- Talep durumları için ENUM tipi
CREATE TYPE talep_durum AS ENUM ('AMIR_BEKLIYOR', 'BEKLIYOR', 'ONAYLANDI', 'KAPATILDI', 'IPTAL');
CREATE TYPE kaynak_durum AS ENUM ('MUSAIT', 'GOREVDE', 'BAKIMDA', 'IZINLI');

-- ---------------------------------------------------------------------
-- 1) ROL  (güçlü varlık)  — kullanıcı yetkileri
-- ---------------------------------------------------------------------
CREATE TABLE rol (
    rol_id     SMALLSERIAL PRIMARY KEY,
    rol_kodu   VARCHAR(20)  NOT NULL UNIQUE,     -- ADMIN, GARAJ, AMIR, TALEP, SOFOR
    rol_adi    VARCHAR(50)  NOT NULL
);

-- ---------------------------------------------------------------------
-- 2) GARAJ  (güçlü varlık)
-- ---------------------------------------------------------------------
CREATE TABLE garaj (
    garaj_id   SERIAL PRIMARY KEY,
    garaj_adi  VARCHAR(60)  NOT NULL UNIQUE,
    adres      VARCHAR(200),
    telefon    VARCHAR(20),
    kapasite   INT NOT NULL DEFAULT 50 CHECK (kapasite > 0)
);

-- ---------------------------------------------------------------------
-- 3) BIRIM  (talep eden departmanlar)
-- ---------------------------------------------------------------------
CREATE TABLE birim (
    birim_id   SERIAL PRIMARY KEY,
    birim_adi  VARCHAR(100) NOT NULL UNIQUE
);

-- ---------------------------------------------------------------------
-- 4) KULLANICI
-- ---------------------------------------------------------------------
CREATE TABLE kullanici (
    kullanici_id   SERIAL PRIMARY KEY,
    kullanici_adi  VARCHAR(40)  NOT NULL UNIQUE,
    sifre_hash     VARCHAR(100) NOT NULL,
    ad_soyad       VARCHAR(80)  NOT NULL,
    eposta         VARCHAR(100) UNIQUE,
    rol_id         SMALLINT NOT NULL REFERENCES rol(rol_id),
    garaj_id       INT REFERENCES garaj(garaj_id) ON DELETE SET NULL,  -- GARAJ / SOFOR rolü için
    birim_id       INT REFERENCES birim(birim_id) ON DELETE SET NULL,  -- TALEP / AMIR rolü için
    aktif          BOOLEAN NOT NULL DEFAULT TRUE,
    sifre_degismeli BOOLEAN NOT NULL DEFAULT FALSE,   -- admin şifre atadıysa ilk girişte değiştirilir
    sifre_degisim  TIMESTAMP NOT NULL DEFAULT now(),
    hatali_giris   SMALLINT NOT NULL DEFAULT 0,       -- art arda hatalı şifre sayısı
    kilit_bitis    TIMESTAMP,                         -- 5 hatada hesap bu zamana kadar kilitli
    son_giris      TIMESTAMP,
    olusturma      TIMESTAMP NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 5) ARAC_TIPI
-- ---------------------------------------------------------------------
CREATE TABLE arac_tipi (
    tip_id     SMALLSERIAL PRIMARY KEY,
    tip_adi    VARCHAR(40) NOT NULL UNIQUE,      -- Binek, Minibüs, Kamyonet...
    kapasite   SMALLINT NOT NULL CHECK (kapasite BETWEEN 1 AND 80),
    ehliyet_sinifi VARCHAR(3) NOT NULL DEFAULT 'B'   -- bu tipi sürmek için gereken en düşük ehliyet
               CONSTRAINT chk_tip_ehliyet CHECK (ehliyet_sinifi IN ('B','BE','C1','C1E','C','CE','D1','D1E','D','DE'))
);

-- ---------------------------------------------------------------------
-- 6) ARAC
-- ---------------------------------------------------------------------
CREATE TABLE arac (
    arac_id    SERIAL PRIMARY KEY,
    plaka      VARCHAR(12)  NOT NULL UNIQUE
               CHECK (plaka ~ '^[0-9]{2} ?[A-Z]{1,3} ?[0-9]{2,4}$'),
    marka      VARCHAR(40)  NOT NULL,
    model      VARCHAR(40)  NOT NULL,
    model_yili SMALLINT CHECK (model_yili BETWEEN 1990 AND 2100),
    tip_id     SMALLINT NOT NULL REFERENCES arac_tipi(tip_id),
    garaj_id   INT NOT NULL REFERENCES garaj(garaj_id),
    km         INT NOT NULL DEFAULT 0 CHECK (km >= 0),
    son_bakim_km  INT NOT NULL DEFAULT 0 CHECK (son_bakim_km >= 0),
    bakim_araligi INT NOT NULL DEFAULT 15000 CHECK (bakim_araligi BETWEEN 1000 AND 100000),
    yakit_turu VARCHAR(10) CHECK (yakit_turu IN ('BENZIN', 'MOTORIN', 'LPG', 'ELEKTRIK')),  -- boş = belirtilmemiş
    durum      kaynak_durum NOT NULL DEFAULT 'MUSAIT'
);

-- ---------------------------------------------------------------------
-- 7) SOFOR
-- ---------------------------------------------------------------------
CREATE TABLE sofor (
    sofor_id        SERIAL PRIMARY KEY,
    ad_soyad        VARCHAR(80) NOT NULL,
    telefon         VARCHAR(20),
    ehliyet_sinifi  VARCHAR(5)  NOT NULL DEFAULT 'B'
                    CONSTRAINT chk_sofor_ehliyet CHECK (ehliyet_sinifi IN ('B','BE','C1','C1E','C','CE','D1','D1E','D','DE')),
    garaj_id        INT NOT NULL REFERENCES garaj(garaj_id),
    kullanici_id    INT UNIQUE REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
    durum           kaynak_durum NOT NULL DEFAULT 'MUSAIT'
);

-- ---------------------------------------------------------------------
-- 8) TALEP
-- ---------------------------------------------------------------------
-- Garaj amirinin tanımladığı tekrarlayan (rutin) talep: tarih aralığındaki her gün aynı saatte aynı güzergâh.
-- Her gün için ayrı bir TALEP satırı üretilir; araç ve şoför her seferinde ayrı atanır.
CREATE TABLE rutin_talep (
    rutin_id      SERIAL PRIMARY KEY,
    garaj_id      INT NOT NULL REFERENCES garaj(garaj_id),
    olusturan_id  INT NOT NULL REFERENCES kullanici(kullanici_id),
    tip_id        SMALLINT REFERENCES arac_tipi(tip_id),
    cikis_yeri    VARCHAR(150) NOT NULL,
    varis_yeri    VARCHAR(150) NOT NULL,
    gidis_saati   TIME NOT NULL,
    donus_saati   TIME,
    baslangic     DATE NOT NULL,
    bitis         DATE NOT NULL,
    yolcu_sayisi  SMALLINT NOT NULL DEFAULT 1 CHECK (yolcu_sayisi BETWEEN 1 AND 80),
    amac          VARCHAR(300) NOT NULL,
    aktif         BOOLEAN NOT NULL DEFAULT TRUE,
    olusturma     TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_rutin_tarih CHECK (bitis >= baslangic AND bitis <= baslangic + 365),
    CONSTRAINT chk_rutin_saat CHECK (donus_saati IS NULL OR donus_saati > gidis_saati)
);

CREATE TABLE talep (
    talep_id        SERIAL PRIMARY KEY,
    talep_no        VARCHAR(20) UNIQUE,                 -- trigger üretir: 0001
    talep_eden_id   INT NOT NULL REFERENCES kullanici(kullanici_id),
    garaj_id        INT NOT NULL REFERENCES garaj(garaj_id),
    tip_id          SMALLINT REFERENCES arac_tipi(tip_id),  -- istenen araç tipi (opsiyonel)
    cikis_yeri      VARCHAR(150) NOT NULL,
    varis_yeri      VARCHAR(150) NOT NULL,
    gidis_zamani    TIMESTAMP NOT NULL,
    donus_zamani    TIMESTAMP,
    yolcu_sayisi    SMALLINT NOT NULL DEFAULT 1 CHECK (yolcu_sayisi BETWEEN 1 AND 80),
    amac            VARCHAR(300) NOT NULL,
    iletisim_tel    VARCHAR(20) CONSTRAINT chk_iletisim_tel
                    CHECK (iletisim_tel ~ '^0[0-9]{3} [0-9]{3} [0-9]{2} [0-9]{2}$'),  -- talep edenin telefonu
    durum           talep_durum NOT NULL DEFAULT 'BEKLIYOR',
    iptal_nedeni    VARCHAR(300),
    amir_onaylayan_id INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
    amir_onay_zamani  TIMESTAMP,
    rutin_id        INT REFERENCES rutin_talep(rutin_id) ON DELETE SET NULL,  -- rutin talepten üretildiyse
    olusturma       TIMESTAMP NOT NULL DEFAULT now(),
    guncelleme      TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_tarih CHECK (donus_zamani IS NULL OR donus_zamani >= gidis_zamani)
);

-- Talep edenin dışındaki yolcular (yolcu_sayisi - 1 kişi): adı soyadı ve çalıştığı birim
CREATE TABLE talep_yolcu (
    yolcu_id   SERIAL PRIMARY KEY,
    talep_id   INT NOT NULL REFERENCES talep(talep_id) ON DELETE CASCADE,
    sira       SMALLINT NOT NULL CHECK (sira BETWEEN 1 AND 79),
    ad_soyad   VARCHAR(80) NOT NULL CHECK (btrim(ad_soyad) <> ''),
    birim_id   INT NOT NULL REFERENCES birim(birim_id),
    UNIQUE (talep_id, sira)
);
CREATE INDEX idx_talep_yolcu ON talep_yolcu(talep_id);

-- ---------------------------------------------------------------------
-- 9) GOREVLENDIRME  (talebin onayı: hangi araç + hangi şoför)
-- ---------------------------------------------------------------------
CREATE TABLE gorevlendirme (
    gorev_id        SERIAL PRIMARY KEY,
    talep_id        INT NOT NULL UNIQUE REFERENCES talep(talep_id) ON DELETE CASCADE,
    arac_id         INT NOT NULL REFERENCES arac(arac_id),
    sofor_id        INT NOT NULL REFERENCES sofor(sofor_id),
    onaylayan_id    INT NOT NULL REFERENCES kullanici(kullanici_id),
    onay_zamani     TIMESTAMP NOT NULL DEFAULT now(),
    yazdirma_sayisi SMALLINT NOT NULL DEFAULT 0,
    cikis_km        INT CHECK (cikis_km >= 0),
    yola_cikis      TIMESTAMP,                       -- şoför "yola çıktım" dediği an
    donus_km        INT,
    kapanis_zamani  TIMESTAMP,
    CONSTRAINT chk_km CHECK (donus_km IS NULL OR cikis_km IS NULL OR donus_km >= cikis_km)
);

-- ---------------------------------------------------------------------
-- 10) TALEP_HAREKET  (ZAYIF VARLIK — talep olmadan var olamaz)
--     Birincil anahtar: (talep_id, sira_no)
-- ---------------------------------------------------------------------
CREATE TABLE talep_hareket (
    talep_id     INT NOT NULL REFERENCES talep(talep_id) ON DELETE CASCADE,
    sira_no      INT NOT NULL,
    eski_durum   talep_durum,
    yeni_durum   talep_durum NOT NULL,
    islem_yapan  INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
    aciklama     VARCHAR(300),
    zaman        TIMESTAMP NOT NULL DEFAULT now(),
    PRIMARY KEY (talep_id, sira_no)
);

-- ---------------------------------------------------------------------
-- 11) BAKIM  (tamamlanan araç bakımları)
-- ---------------------------------------------------------------------
CREATE TABLE bakim (
    bakim_id   SERIAL PRIMARY KEY,
    arac_id    INT NOT NULL REFERENCES arac(arac_id) ON DELETE CASCADE,
    tarih      TIMESTAMP NOT NULL DEFAULT now(),
    km         INT NOT NULL CHECK (km >= 0),
    aciklama   VARCHAR(200) NOT NULL,
    tutar      NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (tutar >= 0),
    yapan_id   INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL
);

-- ---------------------------------------------------------------------
-- 12) MASRAF  (yakıt, otoyol, otopark ... görev veya araç bazında)
-- ---------------------------------------------------------------------
CREATE TABLE masraf (
    masraf_id  SERIAL PRIMARY KEY,
    arac_id    INT NOT NULL REFERENCES arac(arac_id) ON DELETE CASCADE,
    gorev_id   INT REFERENCES gorevlendirme(gorev_id) ON DELETE SET NULL,
    tur        VARCHAR(10) NOT NULL CHECK (tur IN ('YAKIT', 'OTOYOL', 'OTOPARK', 'YIKAMA', 'DIGER')),
    tutar      NUMERIC(10,2) CHECK (tutar > 0),            -- yakıt fişinde boş
    litre      NUMERIC(6,2) CHECK (litre > 0),        -- yakıtta miktar (litre / kWh)
    tarih      TIMESTAMP NOT NULL DEFAULT now(),
    aciklama   VARCHAR(200),
    giren_id   INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
    -- Yakıt fişi bilgileri (yalnızca tur = 'YAKIT'); yakıtta tutar girilmez
    yakit_turu VARCHAR(10) CHECK (yakit_turu IN ('BENZIN', 'MOTORIN', 'LPG', 'ELEKTRIK')),
    fatura_no  VARCHAR(30),
    CONSTRAINT chk_masraf_tutar CHECK (tur = 'YAKIT' OR tutar IS NOT NULL),
    CONSTRAINT chk_yakit_alanlari CHECK (tur = 'YAKIT' OR (yakit_turu IS NULL AND fatura_no IS NULL)),
    CONSTRAINT chk_yakit_fatura CHECK (tur <> 'YAKIT' OR (fatura_no IS NOT NULL AND yakit_turu IS NOT NULL
                                                         AND litre IS NOT NULL)),
    CONSTRAINT chk_litre CHECK (litre IS NULL OR tur = 'YAKIT')
);
-- Aynı fatura / fiş numarası iki kez girilemez
CREATE UNIQUE INDEX ux_masraf_fatura ON masraf (fatura_no) WHERE tur = 'YAKIT';

-- ---------------------------------------------------------------------
-- 13) DENETIM_LOG  (tüm tanım tablolarındaki ekle/güncelle/sil işlemleri)
-- ---------------------------------------------------------------------
CREATE TABLE denetim_log (
    log_id       BIGSERIAL PRIMARY KEY,
    tablo        VARCHAR(40) NOT NULL,
    islem        VARCHAR(6)  NOT NULL CHECK (islem IN ('INSERT', 'UPDATE', 'DELETE')),
    kayit_id     INT,
    eski         JSONB,
    yeni         JSONB,
    kullanici_id INT REFERENCES kullanici(kullanici_id) ON DELETE SET NULL,
    zaman        TIMESTAMP NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 14) BILDIRIM  (talep durum değişikliklerinde ilgililere uygulama içi bildirim)
-- ---------------------------------------------------------------------
CREATE TABLE bildirim (
    bildirim_id  SERIAL PRIMARY KEY,
    kullanici_id INT NOT NULL REFERENCES kullanici(kullanici_id) ON DELETE CASCADE,
    talep_id     INT REFERENCES talep(talep_id) ON DELETE CASCADE,
    mesaj        VARCHAR(300) NOT NULL,
    okundu       BOOLEAN NOT NULL DEFAULT FALSE,
    zaman        TIMESTAMP NOT NULL DEFAULT now()
);

-- İndeksler (arama ve listeleme performansı)
CREATE INDEX idx_talep_garaj_durum ON talep(garaj_id, durum);
CREATE INDEX idx_talep_eden        ON talep(talep_eden_id);
CREATE INDEX idx_arac_garaj        ON arac(garaj_id, durum);
CREATE INDEX idx_sofor_garaj       ON sofor(garaj_id, durum);
CREATE INDEX idx_talep_gidis       ON talep(gidis_zamani);
CREATE INDEX idx_masraf_arac       ON masraf(arac_id);
CREATE INDEX idx_denetim_zaman     ON denetim_log(tablo, zaman DESC);
CREATE INDEX idx_bildirim_kullanici ON bildirim(kullanici_id, okundu);
