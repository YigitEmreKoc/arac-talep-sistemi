-- =====================================================================
--  TRIGGER, FONKSİYON, PROCEDURE ve VIEW'LAR
--  İşlemi yapan kullanıcı, uygulama tarafından her işlemde
--  set_config('app.kullanici_id', ...) ile oturuma yazılır.
--  Dosya tekrar çalıştırılabilir (CREATE OR REPLACE).
-- =====================================================================

-- Yardımcı: oturumdaki kullanıcı id'si
CREATE OR REPLACE FUNCTION fn_aktif_kullanici() RETURNS INT
LANGUAGE sql STABLE AS $$
    SELECT NULLIF(current_setting('app.kullanici_id', true), '')::INT;
$$;

-- Yardımcı: talebin bitiş zamanı (dönüş girilmediyse gün sonu, en az 1 saat)
CREATE OR REPLACE FUNCTION fn_talep_bitis(p_gidis TIMESTAMP, p_donus TIMESTAMP) RETURNS TIMESTAMP
LANGUAGE sql IMMUTABLE AS $$
    SELECT GREATEST(COALESCE(p_donus, date_trunc('day', p_gidis) + interval '1 day'),
                    p_gidis + interval '1 hour');
$$;

-- Yardımcı: verilen zaman aralığında araç / şoförün çakışan görevi var mı?
--   Çakışan talebin numarasını döndürür, yoksa NULL.
-- Şoförün ehliyeti, aracın tipinin istediği sınıfı karşılıyor mu?
--   Üst sınıflar alttakileri kapsar: D ehliyeti D1 ve B araçları, C ehliyeti C1 ve B araçları sürebilir.
CREATE OR REPLACE FUNCTION fn_ehliyet_yeterli(p_sofor VARCHAR, p_gerekli VARCHAR) RETURNS BOOLEAN
LANGUAGE sql IMMUTABLE AS $$
    SELECT CASE p_gerekli
        WHEN 'B'   THEN p_sofor IN ('B','BE','C1','C1E','C','CE','D1','D1E','D','DE')
        WHEN 'BE'  THEN p_sofor IN ('BE','C1E','CE','D1E','DE')
        WHEN 'C1'  THEN p_sofor IN ('C1','C1E','C','CE')
        WHEN 'C1E' THEN p_sofor IN ('C1E','CE')
        WHEN 'C'   THEN p_sofor IN ('C','CE')
        WHEN 'CE'  THEN p_sofor = 'CE'
        WHEN 'D1'  THEN p_sofor IN ('D1','D1E','D','DE')
        WHEN 'D1E' THEN p_sofor IN ('D1E','DE')
        WHEN 'D'   THEN p_sofor IN ('D','DE')
        WHEN 'DE'  THEN p_sofor = 'DE'
        ELSE FALSE END
$$;

CREATE OR REPLACE FUNCTION fn_kaynak_cakisma(p_arac_id INT, p_sofor_id INT,
                                             p_bas TIMESTAMP, p_bit TIMESTAMP, p_haric_talep INT)
RETURNS VARCHAR
LANGUAGE sql STABLE AS $$
    SELECT t.talep_no
      FROM gorevlendirme g
      JOIN talep t ON t.talep_id = g.talep_id
     WHERE t.durum = 'ONAYLANDI'
       AND t.talep_id <> COALESCE(p_haric_talep, 0)
       AND (p_arac_id  IS NULL OR g.arac_id  = p_arac_id)
       AND (p_sofor_id IS NULL OR g.sofor_id = p_sofor_id)
       AND tsrange(t.gidis_zamani, fn_talep_bitis(t.gidis_zamani, t.donus_zamani))
           && tsrange(p_bas, p_bit)
     ORDER BY t.gidis_zamani
     LIMIT 1;
$$;

-- ---------------------------------------------------------------------
-- TRIGGER 1: Talep numarası üret (4 haneli: 0001)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_talep_no() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    NEW.talep_no := lpad(NEW.talep_id::TEXT, 4, '0');
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_talep_no
BEFORE INSERT ON talep
FOR EACH ROW EXECUTE FUNCTION trg_fn_talep_no();

-- ---------------------------------------------------------------------
-- TRIGGER 2: Yeni talebi birim amirine yönlendir
--   Talep edenin biriminde aktif bir birim amiri varsa talep önce
--   AMIR_BEKLIYOR durumunda başlar; amir onaylayınca garaja düşer.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_talep_amir_yonlendir() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1
                 FROM kullanici te
                 JOIN kullanici am ON am.birim_id = te.birim_id AND am.aktif
                 JOIN rol r        ON r.rol_id = am.rol_id AND r.rol_kodu = 'AMIR'
                WHERE te.kullanici_id = NEW.talep_eden_id) THEN
        NEW.durum := 'AMIR_BEKLIYOR';
    ELSE
        NEW.durum := 'BEKLIYOR';
    END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_talep_amir_yonlendir
BEFORE INSERT ON talep
FOR EACH ROW EXECUTE FUNCTION trg_fn_talep_amir_yonlendir();

-- ---------------------------------------------------------------------
-- TRIGGER 3: Durum geçiş kuralı + güncelleme zamanı
--   KAPATILDI ve IPTAL son durumlardır, değiştirilemez.
--   AMIR_BEKLIYOR -> BEKLIYOR | IPTAL
--   BEKLIYOR      -> ONAYLANDI | IPTAL
--   ONAYLANDI     -> KAPATILDI | IPTAL
--   İçerik yalnızca amir onayından önce düzenlenebilir.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_talep_durum_kontrol() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.durum IN ('KAPATILDI', 'IPTAL') THEN
        RAISE EXCEPTION 'Talep % % durumunda, değiştirilemez.', OLD.talep_no, OLD.durum;
    END IF;

    IF NEW.durum <> OLD.durum THEN
        IF NOT ( (OLD.durum = 'AMIR_BEKLIYOR' AND NEW.durum IN ('BEKLIYOR', 'IPTAL'))
              OR (OLD.durum = 'BEKLIYOR'      AND NEW.durum IN ('ONAYLANDI', 'IPTAL'))
              OR (OLD.durum = 'ONAYLANDI'     AND NEW.durum IN ('KAPATILDI', 'IPTAL')) ) THEN
            RAISE EXCEPTION 'Geçersiz durum geçişi: % -> %', OLD.durum, NEW.durum;
        END IF;
    ELSIF NOT (OLD.durum = 'AMIR_BEKLIYOR'
               OR (OLD.durum = 'BEKLIYOR' AND OLD.amir_onaylayan_id IS NULL)) THEN
        -- Amir onayı almış veya garajca onaylanmış talebin içeriği değiştirilemez
        RAISE EXCEPTION 'Bu talep onay sürecine girdiği için düzenlenemez.';
    END IF;

    NEW.guncelleme := now();
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_talep_durum_kontrol
BEFORE UPDATE ON talep
FOR EACH ROW EXECUTE FUNCTION trg_fn_talep_durum_kontrol();

-- ---------------------------------------------------------------------
-- TRIGGER 4: Talep hareket kaydı (zayıf varlık tablosunu doldurur)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_talep_hareket() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    v_sira INT;
BEGIN
    IF TG_OP = 'UPDATE' AND NEW.durum = OLD.durum THEN
        RETURN NEW;
    END IF;

    SELECT COALESCE(MAX(sira_no), 0) + 1 INTO v_sira
    FROM talep_hareket WHERE talep_id = NEW.talep_id;

    INSERT INTO talep_hareket (talep_id, sira_no, eski_durum, yeni_durum, islem_yapan, aciklama)
    VALUES (NEW.talep_id, v_sira,
            CASE WHEN TG_OP = 'UPDATE' THEN OLD.durum END,
            NEW.durum,
            COALESCE(fn_aktif_kullanici(), NEW.talep_eden_id),
            CASE WHEN TG_OP = 'INSERT' AND NEW.durum = 'AMIR_BEKLIYOR'
                     THEN 'Talep oluşturuldu, birim amiri onayı bekleniyor'
                 WHEN TG_OP = 'INSERT' THEN 'Talep oluşturuldu, garaja iletildi'
                 WHEN NEW.durum = 'IPTAL' THEN NEW.iptal_nedeni
                 WHEN NEW.durum = 'BEKLIYOR' THEN 'Birim amiri onayladı, garaja iletildi'
                 WHEN NEW.durum = 'ONAYLANDI' THEN 'Araç ve şoför atandı'
                 WHEN NEW.durum = 'KAPATILDI' THEN 'Görev tamamlandı'
                 ELSE 'Durum güncellendi' END);
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_talep_hareket
AFTER INSERT OR UPDATE OF durum ON talep
FOR EACH ROW EXECUTE FUNCTION trg_fn_talep_hareket();

-- ---------------------------------------------------------------------
-- TRIGGER 5: Görevlendirme oluşunca araç ve şoförü GOREVDE yap
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_gorev_kaynak_ayir() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE arac  SET durum = 'GOREVDE' WHERE arac_id  = NEW.arac_id;
    UPDATE sofor SET durum = 'GOREVDE' WHERE sofor_id = NEW.sofor_id;
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_gorev_kaynak_ayir
AFTER INSERT ON gorevlendirme
FOR EACH ROW EXECUTE FUNCTION trg_fn_gorev_kaynak_ayir();

-- ---------------------------------------------------------------------
-- TRIGGER 6: Talep KAPATILDI / IPTAL olunca araç ve şoförü serbest bırak
--   Başka onaylı (ileri tarihli) görevi varsa GOREVDE kalır.
--   Kapanışta aracın km bilgisini de günceller.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_talep_kaynak_birak() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    g gorevlendirme%ROWTYPE;
BEGIN
    IF NEW.durum IN ('KAPATILDI', 'IPTAL') AND OLD.durum = 'ONAYLANDI' THEN
        SELECT * INTO g FROM gorevlendirme WHERE talep_id = NEW.talep_id;
        IF FOUND THEN
            UPDATE arac a
               SET km = GREATEST(a.km, COALESCE(g.donus_km, a.km)),
                   durum = CASE
                       WHEN a.durum <> 'GOREVDE' THEN a.durum
                       WHEN EXISTS (SELECT 1 FROM gorevlendirme g2 JOIN talep t2 ON t2.talep_id = g2.talep_id
                                     WHERE g2.arac_id = a.arac_id AND t2.durum = 'ONAYLANDI'
                                       AND t2.talep_id <> NEW.talep_id) THEN 'GOREVDE'
                       ELSE 'MUSAIT' END
             WHERE a.arac_id = g.arac_id;

            UPDATE sofor s
               SET durum = CASE
                       WHEN s.durum <> 'GOREVDE' THEN s.durum
                       WHEN EXISTS (SELECT 1 FROM gorevlendirme g2 JOIN talep t2 ON t2.talep_id = g2.talep_id
                                     WHERE g2.sofor_id = s.sofor_id AND t2.durum = 'ONAYLANDI'
                                       AND t2.talep_id <> NEW.talep_id) THEN 'GOREVDE'
                       ELSE 'MUSAIT' END
             WHERE s.sofor_id = g.sofor_id;
        END IF;
    END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_talep_kaynak_birak
AFTER UPDATE OF durum ON talep
FOR EACH ROW EXECUTE FUNCTION trg_fn_talep_kaynak_birak();

-- ---------------------------------------------------------------------
-- TRIGGER 7: Bakım takibi
--   Aracın km'si arttığında son bakımdan bu yana bakım aralığı aşıldıysa
--   ve araç müsaitse otomatik olarak BAKIMDA durumuna alınır.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_arac_bakim_kontrol() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.km > OLD.km
       AND NEW.km - NEW.son_bakim_km >= NEW.bakim_araligi
       AND NEW.durum = 'MUSAIT' THEN
        NEW.durum := 'BAKIMDA';
        RAISE NOTICE 'Araç % bakım km''sine ulaştı (% km), BAKIMDA durumuna alındı.', NEW.plaka, NEW.km;
    END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_arac_bakim_kontrol
BEFORE UPDATE OF km, durum ON arac
FOR EACH ROW EXECUTE FUNCTION trg_fn_arac_bakim_kontrol();

-- ---------------------------------------------------------------------
-- TRIGGER 8: Masraf kaydı tutarlılığı
--   Göreve bağlı masrafın aracı, görevin aracı olur; yakıt dışı
--   masraflarda litre bilgisi silinir; giren kullanıcı otomatik yazılır.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_masraf_kontrol() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    v_arac_yakit VARCHAR(10);
BEGIN
    IF NEW.gorev_id IS NOT NULL THEN
        SELECT arac_id INTO NEW.arac_id FROM gorevlendirme WHERE gorev_id = NEW.gorev_id;
    END IF;
    IF NEW.tur <> 'YAKIT' THEN
        NEW.litre := NULL;
    ELSIF NEW.yakit_turu IS NOT NULL THEN
        -- Yakıt türü aracın yakıt türüyle uyuşmalı (ör. elektrikli araca motorin girilemez)
        SELECT yakit_turu INTO v_arac_yakit FROM arac WHERE arac_id = NEW.arac_id;
        IF v_arac_yakit IS NOT NULL AND v_arac_yakit <> NEW.yakit_turu THEN
            RAISE EXCEPTION 'Bu araç % ile çalışır; % yakıt fişi girilemez.',
                  initcap(v_arac_yakit), initcap(NEW.yakit_turu) USING ERRCODE = 'P0001';
        END IF;
    END IF;
    NEW.giren_id := COALESCE(NEW.giren_id, fn_aktif_kullanici());
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_masraf_kontrol
BEFORE INSERT OR UPDATE ON masraf
FOR EACH ROW EXECUTE FUNCTION trg_fn_masraf_kontrol();

-- ---------------------------------------------------------------------
-- TRIGGER 9: Şifre politikası
--   Şifreyi başkası (admin) atadıysa kullanıcı ilk girişte değiştirmek
--   zorundadır; kullanıcı kendi şifresini değiştirince zorunluluk kalkar.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_kullanici_sifre() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        NEW.sifre_degismeli := fn_aktif_kullanici() IS NOT NULL;
        NEW.sifre_degisim := now();
    ELSIF NEW.sifre_hash IS DISTINCT FROM OLD.sifre_hash THEN
        NEW.sifre_degismeli := fn_aktif_kullanici() IS DISTINCT FROM NEW.kullanici_id;
        NEW.sifre_degisim := now();
    END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_kullanici_sifre
BEFORE INSERT OR UPDATE OF sifre_hash ON kullanici
FOR EACH ROW EXECUTE FUNCTION trg_fn_kullanici_sifre();

-- ---------------------------------------------------------------------
-- TRIGGER 10: Denetim kaydı (audit log)
--   Tanım tablolarındaki her ekleme / güncelleme / silme işlemini,
--   eski ve yeni değerleriyle denetim_log tablosuna yazar.
--   TG_ARGV[0] = tablonun birincil anahtar kolonu
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_denetim() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    v_eski JSONB;
    v_yeni JSONB;
BEGIN
    IF TG_OP <> 'INSERT' THEN v_eski := to_jsonb(OLD) - 'sifre_hash'; END IF;
    IF TG_OP <> 'DELETE' THEN v_yeni := to_jsonb(NEW) - 'sifre_hash'; END IF;

    -- Sadece son giriş zamanı / hatalı giriş sayacı değiştiyse kayıt tutma
    IF TG_OP = 'UPDATE' AND (v_eski - 'son_giris' - 'hatali_giris') = (v_yeni - 'son_giris' - 'hatali_giris')
       AND (to_jsonb(OLD) ->> 'sifre_hash') IS NOT DISTINCT FROM (to_jsonb(NEW) ->> 'sifre_hash') THEN
        RETURN NULL;
    END IF;

    INSERT INTO denetim_log (tablo, islem, kayit_id, eski, yeni, kullanici_id)
    VALUES (TG_TABLE_NAME, TG_OP,
            (COALESCE(v_yeni, v_eski) ->> TG_ARGV[0])::INT,
            v_eski, v_yeni, fn_aktif_kullanici());
    RETURN NULL;
END $$;

DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN SELECT * FROM (VALUES ('garaj', 'garaj_id'), ('birim', 'birim_id'), ('arac_tipi', 'tip_id'),
                                   ('arac', 'arac_id'), ('sofor', 'sofor_id'), ('kullanici', 'kullanici_id'),
                                   ('masraf', 'masraf_id'), ('bakim', 'bakim_id'),
                                   ('talep_yolcu', 'yolcu_id')) AS v(tablo, pk)
    LOOP
        EXECUTE format('CREATE OR REPLACE TRIGGER %I AFTER INSERT OR UPDATE OR DELETE ON %I
                        FOR EACH ROW EXECUTE FUNCTION trg_fn_denetim(%L)',
                       'trg_denetim_' || r.tablo, r.tablo, r.pk);
    END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- TRIGGER 11: Bildirim üret
--   Talep oluşunca / durumu değişince ilgili kişilere uygulama içi
--   bildirim yazar: talep eden, birim amiri, garaj yetkilisi, şoför.
--   İşlemi yapan kişiye kendi işlemi için bildirim gönderilmez.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_talep_bildirim() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
DECLARE
    v_yapan INT := fn_aktif_kullanici();
BEGIN
    IF TG_OP = 'UPDATE' AND NEW.durum = OLD.durum THEN
        RETURN NULL;
    END IF;

    -- 1) Talep edene durum bildirimi
    IF TG_OP = 'UPDATE' AND NEW.talep_eden_id IS DISTINCT FROM v_yapan THEN
        INSERT INTO bildirim (kullanici_id, talep_id, mesaj)
        VALUES (NEW.talep_eden_id, NEW.talep_id, NEW.talep_no || ' ' || CASE NEW.durum
                    WHEN 'BEKLIYOR'  THEN 'birim amirinizce onaylandı, garaja iletildi.'
                    WHEN 'ONAYLANDI' THEN 'onaylandı: araç ve şoför atandı.'
                    WHEN 'KAPATILDI' THEN 'görevi tamamlandı.'
                    WHEN 'IPTAL'     THEN 'iptal edildi: ' || COALESCE(NEW.iptal_nedeni, '')
                    ELSE 'güncellendi.' END);
    END IF;

    -- 2) Birim amirine onay bekleyen talep
    IF NEW.durum = 'AMIR_BEKLIYOR' THEN
        INSERT INTO bildirim (kullanici_id, talep_id, mesaj)
        SELECT am.kullanici_id, NEW.talep_id,
               NEW.talep_no || ': ' || te.ad_soyad || ' araç talebi onayınızı bekliyor.'
          FROM kullanici te
          JOIN kullanici am ON am.birim_id = te.birim_id AND am.aktif
          JOIN rol r ON r.rol_id = am.rol_id AND r.rol_kodu = 'AMIR'
         WHERE te.kullanici_id = NEW.talep_eden_id;
    END IF;

    -- 3) Garaj yetkilisine yeni gelen talep
    IF NEW.durum = 'BEKLIYOR' THEN
        INSERT INTO bildirim (kullanici_id, talep_id, mesaj)
        SELECT k.kullanici_id, NEW.talep_id,
               NEW.talep_no || ': yeni araç talebi (' || NEW.cikis_yeri || ' → ' || NEW.varis_yeri || ').'
          FROM kullanici k JOIN rol r ON r.rol_id = k.rol_id AND r.rol_kodu = 'GARAJ'
         WHERE k.garaj_id = NEW.garaj_id AND k.aktif;
    END IF;

    -- 4) Şoföre yeni görev / görev iptali
    IF TG_OP = 'UPDATE' AND (NEW.durum = 'ONAYLANDI' OR (NEW.durum = 'IPTAL' AND OLD.durum = 'ONAYLANDI')) THEN
        INSERT INTO bildirim (kullanici_id, talep_id, mesaj)
        SELECT s.kullanici_id, NEW.talep_id,
               CASE WHEN NEW.durum = 'ONAYLANDI'
                    THEN 'Yeni görev ' || NEW.talep_no || ': ' || to_char(NEW.gidis_zamani, 'DD.MM.YYYY HH24:MI')
                         || ', ' || NEW.cikis_yeri || ' → ' || NEW.varis_yeri || ' (' || a.plaka || ').'
                    ELSE NEW.talep_no || ' görevi iptal edildi.' END
          FROM gorevlendirme g
          JOIN sofor s ON s.sofor_id = g.sofor_id
          JOIN arac a  ON a.arac_id  = g.arac_id
         WHERE g.talep_id = NEW.talep_id AND s.kullanici_id IS NOT NULL
           AND s.kullanici_id IS DISTINCT FROM v_yapan;
    END IF;
    RETURN NULL;
END $$;

CREATE OR REPLACE TRIGGER trg_talep_bildirim
AFTER INSERT OR UPDATE OF durum ON talep
FOR EACH ROW EXECUTE FUNCTION trg_fn_talep_bildirim();

-- =====================================================================
--  PROCEDURE'LER
-- =====================================================================

-- PROCEDURE 1: Talebi onayla — araç + şoför ata
--   Araç ve şoför bakımda / izinli olmamalı ve talebin saatlerinde
--   başka onaylı görevle çakışmamalıdır (ileri tarihli rezervasyon).
CREATE OR REPLACE PROCEDURE sp_talep_onayla(
    p_talep_id INT, p_arac_id INT, p_sofor_id INT, p_onaylayan INT, p_cikis_km INT DEFAULT NULL)
LANGUAGE plpgsql AS $$
DECLARE
    t talep%ROWTYPE;
    a arac%ROWTYPE;
    s sofor%ROWTYPE;
    v_kapasite SMALLINT;
    v_ehliyet  VARCHAR;
    v_bitis    TIMESTAMP;
    v_cakisan  VARCHAR;
BEGIN
    PERFORM set_config('app.kullanici_id', p_onaylayan::TEXT, true);

    SELECT * INTO t FROM talep WHERE talep_id = p_talep_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Talep bulunamadı.'; END IF;
    IF t.durum <> 'BEKLIYOR' THEN
        RAISE EXCEPTION 'Sadece BEKLIYOR durumundaki talep onaylanabilir (şu an: %).', t.durum;
    END IF;

    SELECT * INTO a FROM arac  WHERE arac_id  = p_arac_id  FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Araç seçilmedi.'; END IF;
    SELECT * INTO s FROM sofor WHERE sofor_id = p_sofor_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Şoför seçilmedi.'; END IF;

    IF a.garaj_id <> t.garaj_id OR s.garaj_id <> t.garaj_id THEN
        RAISE EXCEPTION 'Araç ve şoför talebin gönderildiği garaja ait olmalı.';
    END IF;
    IF a.durum IN ('BAKIMDA', 'IZINLI') THEN RAISE EXCEPTION 'Araç % kullanılamaz (%).', a.plaka, a.durum; END IF;
    IF s.durum IN ('BAKIMDA', 'IZINLI') THEN RAISE EXCEPTION 'Şoför % kullanılamaz (%).', s.ad_soyad, s.durum; END IF;

    v_bitis := fn_talep_bitis(t.gidis_zamani, t.donus_zamani);
    v_cakisan := fn_kaynak_cakisma(a.arac_id, NULL, t.gidis_zamani, v_bitis, t.talep_id);
    IF v_cakisan IS NOT NULL THEN
        RAISE EXCEPTION 'Araç % bu saatlerde % numaralı talep için ayrılmış.', a.plaka, v_cakisan;
    END IF;
    v_cakisan := fn_kaynak_cakisma(NULL, s.sofor_id, t.gidis_zamani, v_bitis, t.talep_id);
    IF v_cakisan IS NOT NULL THEN
        RAISE EXCEPTION 'Şoför % bu saatlerde % numaralı talepte görevli.', s.ad_soyad, v_cakisan;
    END IF;

    SELECT kapasite, ehliyet_sinifi INTO v_kapasite, v_ehliyet FROM arac_tipi WHERE tip_id = a.tip_id;
    IF t.yolcu_sayisi > v_kapasite THEN
        RAISE EXCEPTION 'Araç kapasitesi (%) yolcu sayısından (%) az.', v_kapasite, t.yolcu_sayisi;
    END IF;
    IF NOT fn_ehliyet_yeterli(s.ehliyet_sinifi, v_ehliyet) THEN
        RAISE EXCEPTION 'Şoför % (% sınıfı ehliyet) % aracını süremez: bu araç için % sınıfı ehliyet gerekir.',
            s.ad_soyad, s.ehliyet_sinifi, a.plaka, v_ehliyet;
    END IF;

    INSERT INTO gorevlendirme (talep_id, arac_id, sofor_id, onaylayan_id, cikis_km)
    VALUES (p_talep_id, p_arac_id, p_sofor_id, p_onaylayan, COALESCE(p_cikis_km, a.km));

    UPDATE talep SET durum = 'ONAYLANDI' WHERE talep_id = p_talep_id;
END $$;

-- PROCEDURE 2: Talebi kapat (görev tamamlandı)
CREATE OR REPLACE PROCEDURE sp_talep_kapat(p_talep_id INT, p_donus_km INT, p_kullanici INT)
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);

    IF NOT EXISTS (SELECT 1 FROM talep WHERE talep_id = p_talep_id AND durum = 'ONAYLANDI') THEN
        RAISE EXCEPTION 'Sadece ONAYLANDI durumundaki talep kapatılabilir.';
    END IF;

    UPDATE gorevlendirme SET donus_km = p_donus_km, kapanis_zamani = now()
     WHERE talep_id = p_talep_id;
    UPDATE talep SET durum = 'KAPATILDI' WHERE talep_id = p_talep_id;
END $$;

-- PROCEDURE 3: Talebi iptal et
CREATE OR REPLACE PROCEDURE sp_talep_iptal(p_talep_id INT, p_neden VARCHAR, p_kullanici INT)
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);
    UPDATE talep SET durum = 'IPTAL', iptal_nedeni = COALESCE(NULLIF(p_neden, ''), 'Belirtilmedi')
     WHERE talep_id = p_talep_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Talep bulunamadı.'; END IF;
END $$;

-- PROCEDURE 4: Birim amiri kararı (onay → garaja iletilir, red → iptal)
CREATE OR REPLACE PROCEDURE sp_talep_amir_karar(
    p_talep_id INT, p_amir INT, p_onay BOOLEAN, p_aciklama VARCHAR DEFAULT NULL)
LANGUAGE plpgsql AS $$
DECLARE
    t talep%ROWTYPE;
BEGIN
    PERFORM set_config('app.kullanici_id', p_amir::TEXT, true);

    SELECT * INTO t FROM talep WHERE talep_id = p_talep_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Talep bulunamadı.'; END IF;
    IF t.durum <> 'AMIR_BEKLIYOR' THEN
        RAISE EXCEPTION 'Bu talep amir onayı beklemiyor (şu an: %).', t.durum;
    END IF;
    IF NOT EXISTS (SELECT 1
                     FROM kullanici am
                     JOIN rol r ON r.rol_id = am.rol_id AND r.rol_kodu = 'AMIR'
                     JOIN kullanici te ON te.kullanici_id = t.talep_eden_id AND te.birim_id = am.birim_id
                    WHERE am.kullanici_id = p_amir AND am.aktif) THEN
        RAISE EXCEPTION 'Sadece talep edenin birim amiri karar verebilir.';
    END IF;

    IF p_onay THEN
        UPDATE talep SET durum = 'BEKLIYOR', amir_onaylayan_id = p_amir, amir_onay_zamani = now()
         WHERE talep_id = p_talep_id;
    ELSE
        UPDATE talep SET durum = 'IPTAL', amir_onaylayan_id = p_amir, amir_onay_zamani = now(),
                         iptal_nedeni = 'Birim amiri reddetti: ' || COALESCE(NULLIF(p_aciklama, ''), 'neden belirtilmedi')
         WHERE talep_id = p_talep_id;
    END IF;
END $$;

-- PROCEDURE 5: Şoför yola çıktı
CREATE OR REPLACE PROCEDURE sp_gorev_basla(p_talep_id INT, p_cikis_km INT, p_kullanici INT)
LANGUAGE plpgsql AS $$
DECLARE
    g gorevlendirme%ROWTYPE;
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);

    SELECT g2.* INTO g FROM gorevlendirme g2 JOIN talep t ON t.talep_id = g2.talep_id
     WHERE g2.talep_id = p_talep_id AND t.durum = 'ONAYLANDI' FOR UPDATE OF g2;
    IF NOT FOUND THEN RAISE EXCEPTION 'Onaylı görev bulunamadı.'; END IF;
    IF g.yola_cikis IS NOT NULL THEN RAISE EXCEPTION 'Bu görev için zaten yola çıkıldı.'; END IF;

    -- Çıkış km garaj onayında kaydedilir ve değiştirilemez (trg_gorev_cikis_km_kilit)
    IF p_cikis_km IS NOT NULL AND p_cikis_km IS DISTINCT FROM g.cikis_km THEN
        RAISE EXCEPTION 'Çıkış km (%) onayda kaydedildi, değiştirilemez.', g.cikis_km;
    END IF;

    UPDATE gorevlendirme SET yola_cikis = now() WHERE gorev_id = g.gorev_id;
END $$;

-- TRIGGER: Görevin çıkış km'si kaydedildikten sonra değiştirilemez
CREATE OR REPLACE FUNCTION trg_fn_gorev_cikis_km_kilit() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.cikis_km IS NOT NULL AND NEW.cikis_km IS DISTINCT FROM OLD.cikis_km THEN
        RAISE EXCEPTION 'Çıkış km (%) kaydedildikten sonra değiştirilemez.', OLD.cikis_km;
    END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE TRIGGER trg_gorev_cikis_km_kilit
BEFORE UPDATE OF cikis_km ON gorevlendirme
FOR EACH ROW EXECUTE FUNCTION trg_fn_gorev_cikis_km_kilit();

-- PROCEDURE 6: Aracı bakıma al
CREATE OR REPLACE PROCEDURE sp_arac_bakima_al(p_arac_id INT, p_kullanici INT)
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);
    UPDATE arac SET durum = 'BAKIMDA' WHERE arac_id = p_arac_id AND durum = 'MUSAIT';
    IF NOT FOUND THEN RAISE EXCEPTION 'Sadece müsait araç bakıma alınabilir.'; END IF;
END $$;

-- PROCEDURE 7: Bakımı tamamla — bakım kaydı oluştur, sayacı sıfırla, aracı müsait yap
CREATE OR REPLACE PROCEDURE sp_bakim_tamamla(p_arac_id INT, p_aciklama VARCHAR, p_tutar NUMERIC, p_kullanici INT)
LANGUAGE plpgsql AS $$
DECLARE
    a arac%ROWTYPE;
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);

    SELECT * INTO a FROM arac WHERE arac_id = p_arac_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Araç bulunamadı.'; END IF;
    IF a.durum <> 'BAKIMDA' THEN RAISE EXCEPTION 'Araç % bakımda değil (%).', a.plaka, a.durum; END IF;

    INSERT INTO bakim (arac_id, km, aciklama, tutar, yapan_id)
    VALUES (a.arac_id, a.km, COALESCE(NULLIF(p_aciklama, ''), 'Periyodik bakım'), COALESCE(p_tutar, 0), p_kullanici);

    UPDATE arac SET son_bakim_km = km, durum = 'MUSAIT' WHERE arac_id = a.arac_id;
END $$;

-- PROCEDURE 8: Admin şifre sıfırlama (kullanıcı ilk girişte değiştirmek zorunda kalır)
CREATE OR REPLACE PROCEDURE sp_sifre_sifirla(p_kullanici_id INT, p_yeni_sifre VARCHAR, p_admin INT)
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_admin::TEXT, true);
    IF length(p_yeni_sifre) < 8 THEN RAISE EXCEPTION 'Geçici şifre en az 8 karakter olmalı.'; END IF;
    UPDATE kullanici SET sifre_hash = crypt(p_yeni_sifre, gen_salt('bf')), aktif = TRUE,
                         hatali_giris = 0, kilit_bitis = NULL
     WHERE kullanici_id = p_kullanici_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Kullanıcı bulunamadı.'; END IF;
END $$;

-- =====================================================================
--  FONKSİYONLAR (raporlama / arama)
-- =====================================================================

-- Garaj bazında talep sayıları
CREATE OR REPLACE FUNCTION fn_garaj_ozet()
RETURNS TABLE (garaj_id INT, garaj_adi VARCHAR, bekleyen BIGINT, onaylanan BIGINT,
               kapatilan BIGINT, iptal BIGINT, musait_arac BIGINT, musait_sofor BIGINT)
LANGUAGE sql STABLE AS $$
    SELECT g.garaj_id, g.garaj_adi,
           COUNT(t.*) FILTER (WHERE t.durum = 'BEKLIYOR'),
           COUNT(t.*) FILTER (WHERE t.durum = 'ONAYLANDI'),
           COUNT(t.*) FILTER (WHERE t.durum = 'KAPATILDI'),
           COUNT(t.*) FILTER (WHERE t.durum = 'IPTAL'),
           (SELECT COUNT(*) FROM arac  a WHERE a.garaj_id = g.garaj_id AND a.durum = 'MUSAIT'),
           (SELECT COUNT(*) FROM sofor s WHERE s.garaj_id = g.garaj_id AND s.durum = 'MUSAIT')
    FROM garaj g LEFT JOIN talep t ON t.garaj_id = g.garaj_id
    GROUP BY g.garaj_id, g.garaj_adi
    ORDER BY g.garaj_id;
$$;

-- Araç kullanım raporu (garaj verilmezse tüm araçlar)
CREATE OR REPLACE FUNCTION fn_arac_kullanim(p_garaj_id INT DEFAULT NULL)
RETURNS TABLE (arac_id INT, plaka VARCHAR, arac VARCHAR, garaj_adi VARCHAR, durum kaynak_durum,
               gorev_sayisi BIGINT, toplam_km BIGINT, masraf NUMERIC, bakim_masraf NUMERIC,
               bakima_kalan_km INT)
LANGUAGE sql STABLE AS $$
    SELECT a.arac_id, a.plaka, (a.marka || ' ' || a.model)::VARCHAR, g.garaj_adi, a.durum,
           (SELECT COUNT(*) FROM gorevlendirme gr JOIN talep t ON t.talep_id = gr.talep_id
             WHERE gr.arac_id = a.arac_id AND t.durum IN ('ONAYLANDI', 'KAPATILDI')),
           (SELECT COALESCE(SUM(gr.donus_km - gr.cikis_km), 0) FROM gorevlendirme gr
             WHERE gr.arac_id = a.arac_id AND gr.donus_km IS NOT NULL),
           (SELECT COALESCE(SUM(m.tutar), 0) FROM masraf m WHERE m.arac_id = a.arac_id),
           (SELECT COALESCE(SUM(b.tutar), 0) FROM bakim b WHERE b.arac_id = a.arac_id),
           a.son_bakim_km + a.bakim_araligi - a.km
      FROM arac a JOIN garaj g ON g.garaj_id = a.garaj_id
     WHERE p_garaj_id IS NULL OR a.garaj_id = p_garaj_id
     ORDER BY a.garaj_id, a.plaka;
$$;

-- Birim bazında talep özeti (garaj verilirse yalnız o garaja gelen talepler)
CREATE OR REPLACE FUNCTION fn_birim_talep_ozet(p_garaj_id INT DEFAULT NULL)
RETURNS TABLE (birim_adi VARCHAR, toplam BIGINT, onaylanan BIGINT, iptal BIGINT)
LANGUAGE sql STABLE AS $$
    SELECT COALESCE(b.birim_adi, 'Birimsiz')::VARCHAR,
           COUNT(*),
           COUNT(*) FILTER (WHERE t.durum IN ('ONAYLANDI', 'KAPATILDI')),
           COUNT(*) FILTER (WHERE t.durum = 'IPTAL')
      FROM talep t
      JOIN kullanici k ON k.kullanici_id = t.talep_eden_id
 LEFT JOIN birim b ON b.birim_id = k.birim_id
     WHERE p_garaj_id IS NULL OR t.garaj_id = p_garaj_id
     GROUP BY 1
     ORDER BY 2 DESC, 1;
$$;

-- =====================================================================
--  VIEW: Talep detay (listeleme ve yazdırma ekranları için)
-- =====================================================================
-- ---------------------------------------------------------------------
-- FONKSİYON: Rutin talepten günlük talepleri üret
--   Başlangıç-bitiş aralığındaki henüz geçmemiş her gün için bir talep ekler. Aynı gün için ikinci kez talep üretmez.
--   Üretilen talep sayısını döner. Talepler garaja BEKLIYOR olarak düşer.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rutin_talep_uret(p_rutin_id INT) RETURNS INT
LANGUAGE plpgsql AS $$
DECLARE
    r rutin_talep%ROWTYPE;
    v_gun DATE;
    v_sayi INT := 0;
BEGIN
    SELECT * INTO r FROM rutin_talep WHERE rutin_id = p_rutin_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Rutin talep bulunamadı: %', p_rutin_id USING ERRCODE = 'P0002';
    END IF;
    IF NOT r.aktif THEN
        RETURN 0;
    END IF;
    FOR v_gun IN SELECT d::DATE FROM generate_series(r.baslangic, r.bitis, interval '1 day') d LOOP
        CONTINUE WHEN v_gun + r.gidis_saati <= now();
        CONTINUE WHEN EXISTS (SELECT 1 FROM talep WHERE rutin_id = r.rutin_id AND gidis_zamani::DATE = v_gun);
        INSERT INTO talep (talep_eden_id, garaj_id, tip_id, cikis_yeri, varis_yeri, gidis_zamani, donus_zamani,
                           yolcu_sayisi, amac, rutin_id)
        VALUES (r.olusturan_id, r.garaj_id, r.tip_id, r.cikis_yeri, r.varis_yeri, v_gun + r.gidis_saati,
                CASE WHEN r.donus_saati IS NOT NULL THEN v_gun + r.donus_saati END,
                r.yolcu_sayisi, r.amac, r.rutin_id);
        v_sayi := v_sayi + 1;
    END LOOP;
    RETURN v_sayi;
END $$;

DROP VIEW IF EXISTS v_talep_detay;
CREATE VIEW v_talep_detay AS
SELECT t.talep_id, t.talep_no, t.durum, t.cikis_yeri, t.varis_yeri,
       t.gidis_zamani, t.donus_zamani, t.yolcu_sayisi, t.amac, t.iptal_nedeni, t.iletisim_tel,
       t.olusturma, t.garaj_id, g.garaj_adi, t.tip_id, t.rutin_id,
       t.talep_eden_id, k.ad_soyad AS talep_eden, k.birim_id AS talep_eden_birim_id, b.birim_adi,
       at.tip_adi AS istenen_tip,
       t.amir_onaylayan_id, am.ad_soyad AS amir_onaylayan, t.amir_onay_zamani,
       gr.gorev_id, gr.onay_zamani, gr.cikis_km, gr.donus_km, gr.kapanis_zamani, gr.yazdirma_sayisi,
       gr.yola_cikis,
       a.arac_id, a.plaka, a.marka || ' ' || a.model AS arac_bilgi,
       s.sofor_id, s.ad_soyad AS sofor_adi, s.telefon AS sofor_tel, s.kullanici_id AS sofor_kullanici_id,
       ok.ad_soyad AS onaylayan,
       (SELECT COALESCE(SUM(m.tutar), 0) FROM masraf m WHERE m.gorev_id = gr.gorev_id) AS masraf_toplam
FROM talep t
JOIN garaj g           ON g.garaj_id = t.garaj_id
JOIN kullanici k       ON k.kullanici_id = t.talep_eden_id
LEFT JOIN birim b      ON b.birim_id = k.birim_id
LEFT JOIN arac_tipi at ON at.tip_id = t.tip_id
LEFT JOIN kullanici am ON am.kullanici_id = t.amir_onaylayan_id
LEFT JOIN gorevlendirme gr ON gr.talep_id = t.talep_id
LEFT JOIN arac a       ON a.arac_id = gr.arac_id
LEFT JOIN sofor s      ON s.sofor_id = gr.sofor_id
LEFT JOIN kullanici ok ON ok.kullanici_id = gr.onaylayan_id;
