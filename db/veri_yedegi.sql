-- Araç Talep Sistemi — tam veri yedeği (python db/kur.py --yedekten ile geri yüklenir)
--
-- PostgreSQL database dump
--


-- Dumped from database version 18.7 (Debian 18.7-1.pgdg13+5)
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.talep_yolcu DROP CONSTRAINT IF EXISTS talep_yolcu_talep_id_fkey;
ALTER TABLE IF EXISTS ONLY public.talep_yolcu DROP CONSTRAINT IF EXISTS talep_yolcu_birim_id_fkey;
ALTER TABLE IF EXISTS ONLY public.talep DROP CONSTRAINT IF EXISTS talep_tip_id_fkey;
ALTER TABLE IF EXISTS ONLY public.talep DROP CONSTRAINT IF EXISTS talep_talep_eden_id_fkey;
ALTER TABLE IF EXISTS ONLY public.talep DROP CONSTRAINT IF EXISTS talep_rutin_id_fkey;
ALTER TABLE IF EXISTS ONLY public.talep_hareket DROP CONSTRAINT IF EXISTS talep_hareket_talep_id_fkey;
ALTER TABLE IF EXISTS ONLY public.talep_hareket DROP CONSTRAINT IF EXISTS talep_hareket_islem_yapan_fkey;
ALTER TABLE IF EXISTS ONLY public.talep DROP CONSTRAINT IF EXISTS talep_garaj_id_fkey;
ALTER TABLE IF EXISTS ONLY public.talep DROP CONSTRAINT IF EXISTS talep_amir_onaylayan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.sofor DROP CONSTRAINT IF EXISTS sofor_kullanici_id_fkey;
ALTER TABLE IF EXISTS ONLY public.sofor DROP CONSTRAINT IF EXISTS sofor_garaj_id_fkey;
ALTER TABLE IF EXISTS ONLY public.rutin_talep DROP CONSTRAINT IF EXISTS rutin_talep_tip_id_fkey;
ALTER TABLE IF EXISTS ONLY public.rutin_talep DROP CONSTRAINT IF EXISTS rutin_talep_olusturan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.rutin_talep DROP CONSTRAINT IF EXISTS rutin_talep_garaj_id_fkey;
ALTER TABLE IF EXISTS ONLY public.masraf DROP CONSTRAINT IF EXISTS masraf_gorev_id_fkey;
ALTER TABLE IF EXISTS ONLY public.masraf DROP CONSTRAINT IF EXISTS masraf_giren_id_fkey;
ALTER TABLE IF EXISTS ONLY public.masraf DROP CONSTRAINT IF EXISTS masraf_arac_id_fkey;
ALTER TABLE IF EXISTS ONLY public.kullanici DROP CONSTRAINT IF EXISTS kullanici_rol_id_fkey;
ALTER TABLE IF EXISTS ONLY public.kullanici DROP CONSTRAINT IF EXISTS kullanici_garaj_id_fkey;
ALTER TABLE IF EXISTS ONLY public.kullanici DROP CONSTRAINT IF EXISTS kullanici_birim_id_fkey;
ALTER TABLE IF EXISTS ONLY public.gorevlendirme DROP CONSTRAINT IF EXISTS gorevlendirme_talep_id_fkey;
ALTER TABLE IF EXISTS ONLY public.gorevlendirme DROP CONSTRAINT IF EXISTS gorevlendirme_sofor_id_fkey;
ALTER TABLE IF EXISTS ONLY public.gorevlendirme DROP CONSTRAINT IF EXISTS gorevlendirme_onaylayan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.gorevlendirme DROP CONSTRAINT IF EXISTS gorevlendirme_arac_id_fkey;
ALTER TABLE IF EXISTS ONLY public.denetim_log DROP CONSTRAINT IF EXISTS denetim_log_kullanici_id_fkey;
ALTER TABLE IF EXISTS ONLY public.bildirim DROP CONSTRAINT IF EXISTS bildirim_talep_id_fkey;
ALTER TABLE IF EXISTS ONLY public.bildirim DROP CONSTRAINT IF EXISTS bildirim_kullanici_id_fkey;
ALTER TABLE IF EXISTS ONLY public.bakim DROP CONSTRAINT IF EXISTS bakim_yapan_id_fkey;
ALTER TABLE IF EXISTS ONLY public.bakim DROP CONSTRAINT IF EXISTS bakim_arac_id_fkey;
ALTER TABLE IF EXISTS ONLY public.arac DROP CONSTRAINT IF EXISTS arac_tip_id_fkey;
ALTER TABLE IF EXISTS ONLY public.arac DROP CONSTRAINT IF EXISTS arac_garaj_id_fkey;
DROP TRIGGER IF EXISTS trg_talep_no ON public.talep;
DROP TRIGGER IF EXISTS trg_talep_kaynak_birak ON public.talep;
DROP TRIGGER IF EXISTS trg_talep_hareket ON public.talep;
DROP TRIGGER IF EXISTS trg_talep_durum_kontrol ON public.talep;
DROP TRIGGER IF EXISTS trg_talep_bildirim ON public.talep;
DROP TRIGGER IF EXISTS trg_talep_amir_yonlendir ON public.talep;
DROP TRIGGER IF EXISTS trg_masraf_kontrol ON public.masraf;
DROP TRIGGER IF EXISTS trg_kullanici_sifre ON public.kullanici;
DROP TRIGGER IF EXISTS trg_gorev_kaynak_ayir ON public.gorevlendirme;
DROP TRIGGER IF EXISTS trg_gorev_cikis_km_kilit ON public.gorevlendirme;
DROP TRIGGER IF EXISTS trg_denetim_talep_yolcu ON public.talep_yolcu;
DROP TRIGGER IF EXISTS trg_denetim_sofor ON public.sofor;
DROP TRIGGER IF EXISTS trg_denetim_masraf ON public.masraf;
DROP TRIGGER IF EXISTS trg_denetim_kullanici ON public.kullanici;
DROP TRIGGER IF EXISTS trg_denetim_garaj ON public.garaj;
DROP TRIGGER IF EXISTS trg_denetim_birim ON public.birim;
DROP TRIGGER IF EXISTS trg_denetim_bakim ON public.bakim;
DROP TRIGGER IF EXISTS trg_denetim_arac_tipi ON public.arac_tipi;
DROP TRIGGER IF EXISTS trg_denetim_arac ON public.arac;
DROP TRIGGER IF EXISTS trg_arac_bakim_kontrol ON public.arac;
DROP INDEX IF EXISTS public.ux_masraf_fatura;
DROP INDEX IF EXISTS public.idx_talep_yolcu;
DROP INDEX IF EXISTS public.idx_talep_gidis;
DROP INDEX IF EXISTS public.idx_talep_garaj_durum;
DROP INDEX IF EXISTS public.idx_talep_eden;
DROP INDEX IF EXISTS public.idx_sofor_garaj;
DROP INDEX IF EXISTS public.idx_masraf_arac;
DROP INDEX IF EXISTS public.idx_denetim_zaman;
DROP INDEX IF EXISTS public.idx_bildirim_kullanici;
DROP INDEX IF EXISTS public.idx_arac_garaj;
ALTER TABLE IF EXISTS ONLY public.talep_yolcu DROP CONSTRAINT IF EXISTS talep_yolcu_talep_id_sira_key;
ALTER TABLE IF EXISTS ONLY public.talep_yolcu DROP CONSTRAINT IF EXISTS talep_yolcu_pkey;
ALTER TABLE IF EXISTS ONLY public.talep DROP CONSTRAINT IF EXISTS talep_talep_no_key;
ALTER TABLE IF EXISTS ONLY public.talep DROP CONSTRAINT IF EXISTS talep_pkey;
ALTER TABLE IF EXISTS ONLY public.talep_hareket DROP CONSTRAINT IF EXISTS talep_hareket_pkey;
ALTER TABLE IF EXISTS ONLY public.sofor DROP CONSTRAINT IF EXISTS sofor_pkey;
ALTER TABLE IF EXISTS ONLY public.sofor DROP CONSTRAINT IF EXISTS sofor_kullanici_id_key;
ALTER TABLE IF EXISTS ONLY public.rutin_talep DROP CONSTRAINT IF EXISTS rutin_talep_pkey;
ALTER TABLE IF EXISTS ONLY public.rol DROP CONSTRAINT IF EXISTS rol_rol_kodu_key;
ALTER TABLE IF EXISTS ONLY public.rol DROP CONSTRAINT IF EXISTS rol_pkey;
ALTER TABLE IF EXISTS ONLY public.masraf DROP CONSTRAINT IF EXISTS masraf_pkey;
ALTER TABLE IF EXISTS ONLY public.kullanici DROP CONSTRAINT IF EXISTS kullanici_pkey;
ALTER TABLE IF EXISTS ONLY public.kullanici DROP CONSTRAINT IF EXISTS kullanici_kullanici_adi_key;
ALTER TABLE IF EXISTS ONLY public.kullanici DROP CONSTRAINT IF EXISTS kullanici_eposta_key;
ALTER TABLE IF EXISTS ONLY public.gorevlendirme DROP CONSTRAINT IF EXISTS gorevlendirme_talep_id_key;
ALTER TABLE IF EXISTS ONLY public.gorevlendirme DROP CONSTRAINT IF EXISTS gorevlendirme_pkey;
ALTER TABLE IF EXISTS ONLY public.garaj DROP CONSTRAINT IF EXISTS garaj_pkey;
ALTER TABLE IF EXISTS ONLY public.garaj DROP CONSTRAINT IF EXISTS garaj_garaj_adi_key;
ALTER TABLE IF EXISTS ONLY public.denetim_log DROP CONSTRAINT IF EXISTS denetim_log_pkey;
ALTER TABLE IF EXISTS ONLY public.birim DROP CONSTRAINT IF EXISTS birim_pkey;
ALTER TABLE IF EXISTS ONLY public.birim DROP CONSTRAINT IF EXISTS birim_birim_adi_key;
ALTER TABLE IF EXISTS ONLY public.bildirim DROP CONSTRAINT IF EXISTS bildirim_pkey;
ALTER TABLE IF EXISTS ONLY public.bakim DROP CONSTRAINT IF EXISTS bakim_pkey;
ALTER TABLE IF EXISTS ONLY public.arac_tipi DROP CONSTRAINT IF EXISTS arac_tipi_tip_adi_key;
ALTER TABLE IF EXISTS ONLY public.arac_tipi DROP CONSTRAINT IF EXISTS arac_tipi_pkey;
ALTER TABLE IF EXISTS ONLY public.arac DROP CONSTRAINT IF EXISTS arac_plaka_key;
ALTER TABLE IF EXISTS ONLY public.arac DROP CONSTRAINT IF EXISTS arac_pkey;
ALTER TABLE IF EXISTS public.talep_yolcu ALTER COLUMN yolcu_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.talep ALTER COLUMN talep_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.sofor ALTER COLUMN sofor_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.rutin_talep ALTER COLUMN rutin_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.rol ALTER COLUMN rol_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.masraf ALTER COLUMN masraf_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.kullanici ALTER COLUMN kullanici_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.gorevlendirme ALTER COLUMN gorev_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.garaj ALTER COLUMN garaj_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.denetim_log ALTER COLUMN log_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.birim ALTER COLUMN birim_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.bildirim ALTER COLUMN bildirim_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.bakim ALTER COLUMN bakim_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.arac_tipi ALTER COLUMN tip_id DROP DEFAULT;
ALTER TABLE IF EXISTS public.arac ALTER COLUMN arac_id DROP DEFAULT;
DROP VIEW IF EXISTS public.v_talep_detay;
DROP SEQUENCE IF EXISTS public.talep_yolcu_yolcu_id_seq;
DROP TABLE IF EXISTS public.talep_yolcu;
DROP SEQUENCE IF EXISTS public.talep_talep_id_seq;
DROP TABLE IF EXISTS public.talep_hareket;
DROP TABLE IF EXISTS public.talep;
DROP SEQUENCE IF EXISTS public.sofor_sofor_id_seq;
DROP TABLE IF EXISTS public.sofor;
DROP SEQUENCE IF EXISTS public.rutin_talep_rutin_id_seq;
DROP TABLE IF EXISTS public.rutin_talep;
DROP SEQUENCE IF EXISTS public.rol_rol_id_seq;
DROP TABLE IF EXISTS public.rol;
DROP SEQUENCE IF EXISTS public.masraf_masraf_id_seq;
DROP TABLE IF EXISTS public.masraf;
DROP SEQUENCE IF EXISTS public.kullanici_kullanici_id_seq;
DROP TABLE IF EXISTS public.kullanici;
DROP SEQUENCE IF EXISTS public.gorevlendirme_gorev_id_seq;
DROP TABLE IF EXISTS public.gorevlendirme;
DROP SEQUENCE IF EXISTS public.garaj_garaj_id_seq;
DROP TABLE IF EXISTS public.garaj;
DROP SEQUENCE IF EXISTS public.denetim_log_log_id_seq;
DROP TABLE IF EXISTS public.denetim_log;
DROP SEQUENCE IF EXISTS public.birim_birim_id_seq;
DROP TABLE IF EXISTS public.birim;
DROP SEQUENCE IF EXISTS public.bildirim_bildirim_id_seq;
DROP TABLE IF EXISTS public.bildirim;
DROP SEQUENCE IF EXISTS public.bakim_bakim_id_seq;
DROP TABLE IF EXISTS public.bakim;
DROP SEQUENCE IF EXISTS public.arac_tipi_tip_id_seq;
DROP TABLE IF EXISTS public.arac_tipi;
DROP SEQUENCE IF EXISTS public.arac_arac_id_seq;
DROP TABLE IF EXISTS public.arac;
DROP FUNCTION IF EXISTS public.trg_fn_talep_no();
DROP FUNCTION IF EXISTS public.trg_fn_talep_kaynak_birak();
DROP FUNCTION IF EXISTS public.trg_fn_talep_hareket();
DROP FUNCTION IF EXISTS public.trg_fn_talep_durum_kontrol();
DROP FUNCTION IF EXISTS public.trg_fn_talep_bildirim();
DROP FUNCTION IF EXISTS public.trg_fn_talep_amir_yonlendir();
DROP FUNCTION IF EXISTS public.trg_fn_masraf_kontrol();
DROP FUNCTION IF EXISTS public.trg_fn_kullanici_sifre();
DROP FUNCTION IF EXISTS public.trg_fn_gorev_kaynak_ayir();
DROP FUNCTION IF EXISTS public.trg_fn_gorev_cikis_km_kilit();
DROP FUNCTION IF EXISTS public.trg_fn_denetim();
DROP FUNCTION IF EXISTS public.trg_fn_arac_bakim_kontrol();
DROP PROCEDURE IF EXISTS public.sp_talep_onayla(IN p_talep_id integer, IN p_arac_id integer, IN p_sofor_id integer, IN p_onaylayan integer, IN p_cikis_km integer);
DROP PROCEDURE IF EXISTS public.sp_talep_kapat(IN p_talep_id integer, IN p_donus_km integer, IN p_kullanici integer);
DROP PROCEDURE IF EXISTS public.sp_talep_iptal(IN p_talep_id integer, IN p_neden character varying, IN p_kullanici integer);
DROP PROCEDURE IF EXISTS public.sp_talep_amir_karar(IN p_talep_id integer, IN p_amir integer, IN p_onay boolean, IN p_aciklama character varying);
DROP PROCEDURE IF EXISTS public.sp_sifre_sifirla(IN p_kullanici_id integer, IN p_yeni_sifre character varying, IN p_admin integer);
DROP PROCEDURE IF EXISTS public.sp_gorev_basla(IN p_talep_id integer, IN p_cikis_km integer, IN p_kullanici integer);
DROP PROCEDURE IF EXISTS public.sp_bakim_tamamla(IN p_arac_id integer, IN p_aciklama character varying, IN p_tutar numeric, IN p_kullanici integer);
DROP PROCEDURE IF EXISTS public.sp_arac_bakima_al(IN p_arac_id integer, IN p_kullanici integer);
DROP FUNCTION IF EXISTS public.fn_talep_bitis(p_gidis timestamp without time zone, p_donus timestamp without time zone);
DROP FUNCTION IF EXISTS public.fn_rutin_talep_uret(p_rutin_id integer);
DROP FUNCTION IF EXISTS public.fn_kaynak_cakisma(p_arac_id integer, p_sofor_id integer, p_bas timestamp without time zone, p_bit timestamp without time zone, p_haric_talep integer);
DROP FUNCTION IF EXISTS public.fn_garaj_ozet();
DROP FUNCTION IF EXISTS public.fn_ehliyet_yeterli(p_sofor character varying, p_gerekli character varying);
DROP FUNCTION IF EXISTS public.fn_birim_talep_ozet(p_garaj_id integer);
DROP FUNCTION IF EXISTS public.fn_arac_kullanim(p_garaj_id integer);
DROP FUNCTION IF EXISTS public.fn_aktif_kullanici();
DROP TYPE IF EXISTS public.talep_durum;
DROP TYPE IF EXISTS public.kaynak_durum;
DROP EXTENSION IF EXISTS pgcrypto;
-- *not* dropping schema, since initdb creates it
--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS '';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: kaynak_durum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.kaynak_durum AS ENUM (
    'MUSAIT',
    'GOREVDE',
    'BAKIMDA',
    'IZINLI'
);


--
-- Name: talep_durum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.talep_durum AS ENUM (
    'AMIR_BEKLIYOR',
    'BEKLIYOR',
    'ONAYLANDI',
    'KAPATILDI',
    'IPTAL'
);


--
-- Name: fn_aktif_kullanici(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_aktif_kullanici() RETURNS integer
    LANGUAGE sql STABLE
    AS $$
    SELECT NULLIF(current_setting('app.kullanici_id', true), '')::INT;
$$;


--
-- Name: fn_arac_kullanim(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_arac_kullanim(p_garaj_id integer DEFAULT NULL::integer) RETURNS TABLE(arac_id integer, plaka character varying, arac character varying, garaj_adi character varying, durum public.kaynak_durum, gorev_sayisi bigint, toplam_km bigint, masraf numeric, bakim_masraf numeric, bakima_kalan_km integer)
    LANGUAGE sql STABLE
    AS $$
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


--
-- Name: fn_birim_talep_ozet(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_birim_talep_ozet(p_garaj_id integer DEFAULT NULL::integer) RETURNS TABLE(birim_adi character varying, toplam bigint, onaylanan bigint, iptal bigint)
    LANGUAGE sql STABLE
    AS $$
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


--
-- Name: fn_ehliyet_yeterli(character varying, character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_ehliyet_yeterli(p_sofor character varying, p_gerekli character varying) RETURNS boolean
    LANGUAGE sql IMMUTABLE
    AS $$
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


--
-- Name: fn_garaj_ozet(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_garaj_ozet() RETURNS TABLE(garaj_id integer, garaj_adi character varying, bekleyen bigint, onaylanan bigint, kapatilan bigint, iptal bigint, musait_arac bigint, musait_sofor bigint)
    LANGUAGE sql STABLE
    AS $$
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


--
-- Name: fn_kaynak_cakisma(integer, integer, timestamp without time zone, timestamp without time zone, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_kaynak_cakisma(p_arac_id integer, p_sofor_id integer, p_bas timestamp without time zone, p_bit timestamp without time zone, p_haric_talep integer) RETURNS character varying
    LANGUAGE sql STABLE
    AS $$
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


--
-- Name: fn_rutin_talep_uret(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_rutin_talep_uret(p_rutin_id integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: fn_talep_bitis(timestamp without time zone, timestamp without time zone); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_talep_bitis(p_gidis timestamp without time zone, p_donus timestamp without time zone) RETURNS timestamp without time zone
    LANGUAGE sql IMMUTABLE
    AS $$
    SELECT GREATEST(COALESCE(p_donus, date_trunc('day', p_gidis) + interval '1 day'),
                    p_gidis + interval '1 hour');
$$;


--
-- Name: sp_arac_bakima_al(integer, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_arac_bakima_al(IN p_arac_id integer, IN p_kullanici integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);
    UPDATE arac SET durum = 'BAKIMDA' WHERE arac_id = p_arac_id AND durum = 'MUSAIT';
    IF NOT FOUND THEN RAISE EXCEPTION 'Sadece müsait araç bakıma alınabilir.'; END IF;
END $$;


--
-- Name: sp_bakim_tamamla(integer, character varying, numeric, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_bakim_tamamla(IN p_arac_id integer, IN p_aciklama character varying, IN p_tutar numeric, IN p_kullanici integer)
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: sp_gorev_basla(integer, integer, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_gorev_basla(IN p_talep_id integer, IN p_cikis_km integer, IN p_kullanici integer)
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: sp_sifre_sifirla(integer, character varying, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_sifre_sifirla(IN p_kullanici_id integer, IN p_yeni_sifre character varying, IN p_admin integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_admin::TEXT, true);
    IF length(p_yeni_sifre) < 8 THEN RAISE EXCEPTION 'Geçici şifre en az 8 karakter olmalı.'; END IF;
    UPDATE kullanici SET sifre_hash = crypt(p_yeni_sifre, gen_salt('bf')), aktif = TRUE,
                         hatali_giris = 0, kilit_bitis = NULL
     WHERE kullanici_id = p_kullanici_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Kullanıcı bulunamadı.'; END IF;
END $$;


--
-- Name: sp_talep_amir_karar(integer, integer, boolean, character varying); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_talep_amir_karar(IN p_talep_id integer, IN p_amir integer, IN p_onay boolean, IN p_aciklama character varying DEFAULT NULL::character varying)
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: sp_talep_iptal(integer, character varying, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_talep_iptal(IN p_talep_id integer, IN p_neden character varying, IN p_kullanici integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);
    UPDATE talep SET durum = 'IPTAL', iptal_nedeni = COALESCE(NULLIF(p_neden, ''), 'Belirtilmedi')
     WHERE talep_id = p_talep_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Talep bulunamadı.'; END IF;
END $$;


--
-- Name: sp_talep_kapat(integer, integer, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_talep_kapat(IN p_talep_id integer, IN p_donus_km integer, IN p_kullanici integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM set_config('app.kullanici_id', p_kullanici::TEXT, true);

    IF NOT EXISTS (SELECT 1 FROM talep WHERE talep_id = p_talep_id AND durum = 'ONAYLANDI') THEN
        RAISE EXCEPTION 'Sadece ONAYLANDI durumundaki talep kapatılabilir.';
    END IF;

    UPDATE gorevlendirme SET donus_km = p_donus_km, kapanis_zamani = now()
     WHERE talep_id = p_talep_id;
    UPDATE talep SET durum = 'KAPATILDI' WHERE talep_id = p_talep_id;
END $$;


--
-- Name: sp_talep_onayla(integer, integer, integer, integer, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.sp_talep_onayla(IN p_talep_id integer, IN p_arac_id integer, IN p_sofor_id integer, IN p_onaylayan integer, IN p_cikis_km integer DEFAULT NULL::integer)
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_arac_bakim_kontrol(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_arac_bakim_kontrol() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.km > OLD.km
       AND NEW.km - NEW.son_bakim_km >= NEW.bakim_araligi
       AND NEW.durum = 'MUSAIT' THEN
        NEW.durum := 'BAKIMDA';
        RAISE NOTICE 'Araç % bakım km''sine ulaştı (% km), BAKIMDA durumuna alındı.', NEW.plaka, NEW.km;
    END IF;
    RETURN NEW;
END $$;


--
-- Name: trg_fn_denetim(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_denetim() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_gorev_cikis_km_kilit(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_gorev_cikis_km_kilit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF OLD.cikis_km IS NOT NULL AND NEW.cikis_km IS DISTINCT FROM OLD.cikis_km THEN
        RAISE EXCEPTION 'Çıkış km (%) kaydedildikten sonra değiştirilemez.', OLD.cikis_km;
    END IF;
    RETURN NEW;
END $$;


--
-- Name: trg_fn_gorev_kaynak_ayir(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_gorev_kaynak_ayir() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE arac  SET durum = 'GOREVDE' WHERE arac_id  = NEW.arac_id;
    UPDATE sofor SET durum = 'GOREVDE' WHERE sofor_id = NEW.sofor_id;
    RETURN NEW;
END $$;


--
-- Name: trg_fn_kullanici_sifre(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_kullanici_sifre() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_masraf_kontrol(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_masraf_kontrol() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_talep_amir_yonlendir(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_talep_amir_yonlendir() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_talep_bildirim(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_talep_bildirim() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_talep_durum_kontrol(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_talep_durum_kontrol() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_talep_hareket(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_talep_hareket() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_talep_kaynak_birak(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_talep_kaynak_birak() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


--
-- Name: trg_fn_talep_no(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.trg_fn_talep_no() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.talep_no := lpad(NEW.talep_id::TEXT, 4, '0');
    RETURN NEW;
END $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: arac; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.arac (
    arac_id integer NOT NULL,
    plaka character varying(12) NOT NULL,
    marka character varying(40) NOT NULL,
    model character varying(40) NOT NULL,
    model_yili smallint,
    tip_id smallint NOT NULL,
    garaj_id integer NOT NULL,
    km integer DEFAULT 0 NOT NULL,
    durum public.kaynak_durum DEFAULT 'MUSAIT'::public.kaynak_durum NOT NULL,
    son_bakim_km integer DEFAULT 0 NOT NULL,
    bakim_araligi integer DEFAULT 15000 NOT NULL,
    yakit_turu character varying(10),
    CONSTRAINT arac_bakim_araligi_check CHECK (((bakim_araligi >= 1000) AND (bakim_araligi <= 100000))),
    CONSTRAINT arac_km_check CHECK ((km >= 0)),
    CONSTRAINT arac_model_yili_check CHECK (((model_yili >= 1990) AND (model_yili <= 2100))),
    CONSTRAINT arac_plaka_check CHECK (((plaka)::text ~ '^[0-9]{2} ?[A-Z]{1,3} ?[0-9]{2,4}$'::text)),
    CONSTRAINT arac_son_bakim_km_check CHECK ((son_bakim_km >= 0)),
    CONSTRAINT arac_yakit_turu_check CHECK (((yakit_turu)::text = ANY (ARRAY[('BENZIN'::character varying)::text, ('MOTORIN'::character varying)::text, ('LPG'::character varying)::text, ('ELEKTRIK'::character varying)::text])))
);
ALTER TABLE ONLY public.arac ALTER COLUMN arac_id SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN plaka SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN marka SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN model SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN model_yili SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN tip_id SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN garaj_id SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN km SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN durum SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN son_bakim_km SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN bakim_araligi SET (pg_attver=29692488);
ALTER TABLE ONLY public.arac ALTER COLUMN yakit_turu SET (pg_attver=29692488);


--
-- Name: arac_arac_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.arac_arac_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: arac_arac_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.arac_arac_id_seq OWNED BY public.arac.arac_id;


--
-- Name: arac_tipi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.arac_tipi (
    tip_id smallint NOT NULL,
    tip_adi character varying(40) NOT NULL,
    kapasite smallint NOT NULL,
    ehliyet_sinifi character varying(3) DEFAULT 'B'::character varying NOT NULL,
    CONSTRAINT arac_tipi_kapasite_check CHECK (((kapasite >= 1) AND (kapasite <= 80))),
    CONSTRAINT chk_tip_ehliyet CHECK (((ehliyet_sinifi)::text = ANY (ARRAY[('B'::character varying)::text, ('BE'::character varying)::text, ('C1'::character varying)::text, ('C1E'::character varying)::text, ('C'::character varying)::text, ('CE'::character varying)::text, ('D1'::character varying)::text, ('D1E'::character varying)::text, ('D'::character varying)::text, ('DE'::character varying)::text])))
);
ALTER TABLE ONLY public.arac_tipi ALTER COLUMN tip_id SET (pg_attver=29833032);
ALTER TABLE ONLY public.arac_tipi ALTER COLUMN tip_adi SET (pg_attver=29833032);
ALTER TABLE ONLY public.arac_tipi ALTER COLUMN kapasite SET (pg_attver=29833032);
ALTER TABLE ONLY public.arac_tipi ALTER COLUMN ehliyet_sinifi SET (pg_attver=29833032);


--
-- Name: arac_tipi_tip_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.arac_tipi_tip_id_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: arac_tipi_tip_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.arac_tipi_tip_id_seq OWNED BY public.arac_tipi.tip_id;


--
-- Name: bakim; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bakim (
    bakim_id integer NOT NULL,
    arac_id integer NOT NULL,
    tarih timestamp without time zone DEFAULT now() NOT NULL,
    km integer NOT NULL,
    aciklama character varying(200) NOT NULL,
    tutar numeric(10,2) DEFAULT 0 NOT NULL,
    yapan_id integer,
    CONSTRAINT bakim_km_check CHECK ((km >= 0)),
    CONSTRAINT bakim_tutar_check CHECK ((tutar >= (0)::numeric))
);
ALTER TABLE ONLY public.bakim ALTER COLUMN bakim_id SET (pg_attver=29849456);
ALTER TABLE ONLY public.bakim ALTER COLUMN arac_id SET (pg_attver=29849456);
ALTER TABLE ONLY public.bakim ALTER COLUMN tarih SET (pg_attver=29849456);
ALTER TABLE ONLY public.bakim ALTER COLUMN km SET (pg_attver=29849456);
ALTER TABLE ONLY public.bakim ALTER COLUMN aciklama SET (pg_attver=29849456);
ALTER TABLE ONLY public.bakim ALTER COLUMN tutar SET (pg_attver=29849456);
ALTER TABLE ONLY public.bakim ALTER COLUMN yapan_id SET (pg_attver=29849456);


--
-- Name: bakim_bakim_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.bakim_bakim_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bakim_bakim_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.bakim_bakim_id_seq OWNED BY public.bakim.bakim_id;


--
-- Name: bildirim; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bildirim (
    bildirim_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    talep_id integer,
    mesaj character varying(300) NOT NULL,
    okundu boolean DEFAULT false NOT NULL,
    zaman timestamp without time zone DEFAULT now() NOT NULL
);
ALTER TABLE ONLY public.bildirim ALTER COLUMN bildirim_id SET (pg_attver=29869032);
ALTER TABLE ONLY public.bildirim ALTER COLUMN kullanici_id SET (pg_attver=29869032);
ALTER TABLE ONLY public.bildirim ALTER COLUMN talep_id SET (pg_attver=29869032);
ALTER TABLE ONLY public.bildirim ALTER COLUMN mesaj SET (pg_attver=29869032);
ALTER TABLE ONLY public.bildirim ALTER COLUMN okundu SET (pg_attver=29869032);
ALTER TABLE ONLY public.bildirim ALTER COLUMN zaman SET (pg_attver=29869032);


--
-- Name: bildirim_bildirim_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.bildirim_bildirim_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bildirim_bildirim_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.bildirim_bildirim_id_seq OWNED BY public.bildirim.bildirim_id;


--
-- Name: birim; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.birim (
    birim_id integer NOT NULL,
    birim_adi character varying(100) NOT NULL
);
ALTER TABLE ONLY public.birim ALTER COLUMN birim_id SET (pg_attver=29883760);
ALTER TABLE ONLY public.birim ALTER COLUMN birim_adi SET (pg_attver=29883760);


--
-- Name: birim_birim_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.birim_birim_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: birim_birim_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.birim_birim_id_seq OWNED BY public.birim.birim_id;


--
-- Name: denetim_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.denetim_log (
    log_id bigint NOT NULL,
    tablo character varying(40) NOT NULL,
    islem character varying(6) NOT NULL,
    kayit_id integer,
    eski jsonb,
    yeni jsonb,
    kullanici_id integer,
    zaman timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT denetim_log_islem_check CHECK (((islem)::text = ANY (ARRAY[('INSERT'::character varying)::text, ('UPDATE'::character varying)::text, ('DELETE'::character varying)::text])))
);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN log_id SET (pg_attver=29893272);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN tablo SET (pg_attver=29893272);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN islem SET (pg_attver=29893272);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN kayit_id SET (pg_attver=29893272);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN eski SET (pg_attver=29893272);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN yeni SET (pg_attver=29893272);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN kullanici_id SET (pg_attver=29893272);
ALTER TABLE ONLY public.denetim_log ALTER COLUMN zaman SET (pg_attver=29893272);


--
-- Name: denetim_log_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.denetim_log_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: denetim_log_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.denetim_log_log_id_seq OWNED BY public.denetim_log.log_id;


--
-- Name: garaj; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.garaj (
    garaj_id integer NOT NULL,
    garaj_adi character varying(60) NOT NULL,
    adres character varying(200),
    telefon character varying(20),
    kapasite integer DEFAULT 50 NOT NULL,
    CONSTRAINT garaj_kapasite_check CHECK ((kapasite > 0))
);
ALTER TABLE ONLY public.garaj ALTER COLUMN garaj_id SET (pg_attver=29940952);
ALTER TABLE ONLY public.garaj ALTER COLUMN garaj_adi SET (pg_attver=29940952);
ALTER TABLE ONLY public.garaj ALTER COLUMN adres SET (pg_attver=29940952);
ALTER TABLE ONLY public.garaj ALTER COLUMN telefon SET (pg_attver=29940952);
ALTER TABLE ONLY public.garaj ALTER COLUMN kapasite SET (pg_attver=29940952);


--
-- Name: garaj_garaj_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.garaj_garaj_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: garaj_garaj_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.garaj_garaj_id_seq OWNED BY public.garaj.garaj_id;


--
-- Name: gorevlendirme; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gorevlendirme (
    gorev_id integer NOT NULL,
    talep_id integer NOT NULL,
    arac_id integer NOT NULL,
    sofor_id integer NOT NULL,
    onaylayan_id integer NOT NULL,
    onay_zamani timestamp without time zone DEFAULT now() NOT NULL,
    yazdirma_sayisi smallint DEFAULT 0 NOT NULL,
    cikis_km integer,
    donus_km integer,
    kapanis_zamani timestamp without time zone,
    yola_cikis timestamp without time zone,
    CONSTRAINT chk_km CHECK (((donus_km IS NULL) OR (cikis_km IS NULL) OR (donus_km >= cikis_km))),
    CONSTRAINT gorevlendirme_cikis_km_check CHECK ((cikis_km >= 0))
);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN gorev_id SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN talep_id SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN arac_id SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN sofor_id SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN onaylayan_id SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN onay_zamani SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN yazdirma_sayisi SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN cikis_km SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN donus_km SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN kapanis_zamani SET (pg_attver=29959368);
ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN yola_cikis SET (pg_attver=29959368);


--
-- Name: gorevlendirme_gorev_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.gorevlendirme_gorev_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: gorevlendirme_gorev_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.gorevlendirme_gorev_id_seq OWNED BY public.gorevlendirme.gorev_id;


--
-- Name: kullanici; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kullanici (
    kullanici_id integer NOT NULL,
    kullanici_adi character varying(40) NOT NULL,
    sifre_hash character varying(100) NOT NULL,
    ad_soyad character varying(80) NOT NULL,
    eposta character varying(100),
    rol_id smallint NOT NULL,
    garaj_id integer,
    birim_id integer,
    aktif boolean DEFAULT true NOT NULL,
    son_giris timestamp without time zone,
    olusturma timestamp without time zone DEFAULT now() NOT NULL,
    sifre_degismeli boolean DEFAULT false NOT NULL,
    sifre_degisim timestamp without time zone DEFAULT now() NOT NULL,
    hatali_giris smallint DEFAULT 0 NOT NULL,
    kilit_bitis timestamp without time zone
);
ALTER TABLE ONLY public.kullanici ALTER COLUMN kullanici_id SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN kullanici_adi SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN sifre_hash SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN ad_soyad SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN eposta SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN rol_id SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN garaj_id SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN birim_id SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN aktif SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN son_giris SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN olusturma SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN sifre_degismeli SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN sifre_degisim SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN hatali_giris SET (pg_attver=29981264);
ALTER TABLE ONLY public.kullanici ALTER COLUMN kilit_bitis SET (pg_attver=29981264);


--
-- Name: kullanici_kullanici_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kullanici_kullanici_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kullanici_kullanici_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kullanici_kullanici_id_seq OWNED BY public.kullanici.kullanici_id;


--
-- Name: masraf; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.masraf (
    masraf_id integer NOT NULL,
    arac_id integer NOT NULL,
    gorev_id integer,
    tur character varying(10) NOT NULL,
    tutar numeric(10,2),
    litre numeric(6,2),
    tarih timestamp without time zone DEFAULT now() NOT NULL,
    aciklama character varying(200),
    giren_id integer,
    yakit_turu character varying(10),
    fatura_no character varying(30),
    CONSTRAINT chk_litre CHECK (((litre IS NULL) OR ((tur)::text = 'YAKIT'::text))),
    CONSTRAINT chk_masraf_tutar CHECK ((((tur)::text = 'YAKIT'::text) OR (tutar IS NOT NULL))),
    CONSTRAINT chk_yakit_alanlari CHECK ((((tur)::text = 'YAKIT'::text) OR ((yakit_turu IS NULL) AND (fatura_no IS NULL)))),
    CONSTRAINT chk_yakit_fatura CHECK ((((tur)::text <> 'YAKIT'::text) OR ((fatura_no IS NOT NULL) AND (yakit_turu IS NOT NULL) AND (litre IS NOT NULL)))),
    CONSTRAINT masraf_litre_check CHECK ((litre > (0)::numeric)),
    CONSTRAINT masraf_tur_check CHECK (((tur)::text = ANY (ARRAY[('YAKIT'::character varying)::text, ('OTOYOL'::character varying)::text, ('OTOPARK'::character varying)::text, ('YIKAMA'::character varying)::text, ('DIGER'::character varying)::text]))),
    CONSTRAINT masraf_tutar_check CHECK ((tutar > (0)::numeric)),
    CONSTRAINT masraf_yakit_turu_check CHECK (((yakit_turu)::text = ANY (ARRAY[('BENZIN'::character varying)::text, ('MOTORIN'::character varying)::text, ('LPG'::character varying)::text, ('ELEKTRIK'::character varying)::text])))
);
ALTER TABLE ONLY public.masraf ALTER COLUMN masraf_id SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN arac_id SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN gorev_id SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN tur SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN tutar SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN litre SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN tarih SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN aciklama SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN giren_id SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN yakit_turu SET (pg_attver=30013120);
ALTER TABLE ONLY public.masraf ALTER COLUMN fatura_no SET (pg_attver=30013120);


--
-- Name: masraf_masraf_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.masraf_masraf_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: masraf_masraf_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.masraf_masraf_id_seq OWNED BY public.masraf.masraf_id;


--
-- Name: rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol (
    rol_id smallint NOT NULL,
    rol_kodu character varying(20) NOT NULL,
    rol_adi character varying(50) NOT NULL
);
ALTER TABLE ONLY public.rol ALTER COLUMN rol_id SET (pg_attver=30076584);
ALTER TABLE ONLY public.rol ALTER COLUMN rol_kodu SET (pg_attver=30076584);
ALTER TABLE ONLY public.rol ALTER COLUMN rol_adi SET (pg_attver=30076584);


--
-- Name: rol_rol_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rol_rol_id_seq
    AS smallint
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rol_rol_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rol_rol_id_seq OWNED BY public.rol.rol_id;


--
-- Name: rutin_talep; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rutin_talep (
    rutin_id integer NOT NULL,
    garaj_id integer NOT NULL,
    olusturan_id integer NOT NULL,
    tip_id smallint,
    cikis_yeri character varying(150) NOT NULL,
    varis_yeri character varying(150) NOT NULL,
    gidis_saati time without time zone NOT NULL,
    donus_saati time without time zone,
    baslangic date NOT NULL,
    bitis date NOT NULL,
    yolcu_sayisi smallint DEFAULT 1 NOT NULL,
    amac character varying(300) NOT NULL,
    aktif boolean DEFAULT true NOT NULL,
    olusturma timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_rutin_saat CHECK (((donus_saati IS NULL) OR (donus_saati > gidis_saati))),
    CONSTRAINT chk_rutin_tarih CHECK (((bitis >= baslangic) AND (bitis <= (baslangic + 365)))),
    CONSTRAINT rutin_talep_yolcu_sayisi_check CHECK (((yolcu_sayisi >= 1) AND (yolcu_sayisi <= 80)))
);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN rutin_id SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN garaj_id SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN olusturan_id SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN tip_id SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN cikis_yeri SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN varis_yeri SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN gidis_saati SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN donus_saati SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN baslangic SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN bitis SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN yolcu_sayisi SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN amac SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN aktif SET (pg_attver=30088168);
ALTER TABLE ONLY public.rutin_talep ALTER COLUMN olusturma SET (pg_attver=30088168);


--
-- Name: rutin_talep_rutin_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rutin_talep_rutin_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rutin_talep_rutin_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rutin_talep_rutin_id_seq OWNED BY public.rutin_talep.rutin_id;


--
-- Name: sofor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sofor (
    sofor_id integer NOT NULL,
    ad_soyad character varying(80) NOT NULL,
    telefon character varying(20),
    ehliyet_sinifi character varying(5) DEFAULT 'B'::character varying NOT NULL,
    garaj_id integer NOT NULL,
    kullanici_id integer,
    durum public.kaynak_durum DEFAULT 'MUSAIT'::public.kaynak_durum NOT NULL,
    CONSTRAINT chk_sofor_ehliyet CHECK (((ehliyet_sinifi)::text = ANY (ARRAY[('B'::character varying)::text, ('BE'::character varying)::text, ('C1'::character varying)::text, ('C1E'::character varying)::text, ('C'::character varying)::text, ('CE'::character varying)::text, ('D1'::character varying)::text, ('D1E'::character varying)::text, ('D'::character varying)::text, ('DE'::character varying)::text])))
);
ALTER TABLE ONLY public.sofor ALTER COLUMN sofor_id SET (pg_attver=30124264);
ALTER TABLE ONLY public.sofor ALTER COLUMN ad_soyad SET (pg_attver=30124264);
ALTER TABLE ONLY public.sofor ALTER COLUMN telefon SET (pg_attver=30124264);
ALTER TABLE ONLY public.sofor ALTER COLUMN ehliyet_sinifi SET (pg_attver=30124264);
ALTER TABLE ONLY public.sofor ALTER COLUMN garaj_id SET (pg_attver=30124264);
ALTER TABLE ONLY public.sofor ALTER COLUMN kullanici_id SET (pg_attver=30124264);
ALTER TABLE ONLY public.sofor ALTER COLUMN durum SET (pg_attver=30124264);


--
-- Name: sofor_sofor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sofor_sofor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sofor_sofor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sofor_sofor_id_seq OWNED BY public.sofor.sofor_id;


--
-- Name: talep; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.talep (
    talep_id integer NOT NULL,
    talep_no character varying(20),
    talep_eden_id integer NOT NULL,
    garaj_id integer NOT NULL,
    tip_id smallint,
    cikis_yeri character varying(150) NOT NULL,
    varis_yeri character varying(150) NOT NULL,
    gidis_zamani timestamp without time zone NOT NULL,
    donus_zamani timestamp without time zone,
    yolcu_sayisi smallint DEFAULT 1 NOT NULL,
    amac character varying(300) NOT NULL,
    durum public.talep_durum DEFAULT 'BEKLIYOR'::public.talep_durum NOT NULL,
    iptal_nedeni character varying(300),
    olusturma timestamp without time zone DEFAULT now() NOT NULL,
    guncelleme timestamp without time zone DEFAULT now() NOT NULL,
    amir_onaylayan_id integer,
    amir_onay_zamani timestamp without time zone,
    iletisim_tel character varying(20),
    rutin_id integer,
    CONSTRAINT chk_iletisim_tel CHECK (((iletisim_tel)::text ~ '^0[0-9]{3} [0-9]{3} [0-9]{2} [0-9]{2}$'::text)),
    CONSTRAINT chk_tarih CHECK (((donus_zamani IS NULL) OR (donus_zamani >= gidis_zamani))),
    CONSTRAINT talep_yolcu_sayisi_check CHECK (((yolcu_sayisi >= 1) AND (yolcu_sayisi <= 80)))
);
ALTER TABLE ONLY public.talep ALTER COLUMN talep_id SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN talep_no SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN talep_eden_id SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN garaj_id SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN tip_id SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN cikis_yeri SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN varis_yeri SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN gidis_zamani SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN donus_zamani SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN yolcu_sayisi SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN amac SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN durum SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN iptal_nedeni SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN olusturma SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN guncelleme SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN amir_onaylayan_id SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN amir_onay_zamani SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN iletisim_tel SET (pg_attver=30141592);
ALTER TABLE ONLY public.talep ALTER COLUMN rutin_id SET (pg_attver=30141592);


--
-- Name: talep_hareket; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.talep_hareket (
    talep_id integer NOT NULL,
    sira_no integer NOT NULL,
    eski_durum public.talep_durum,
    yeni_durum public.talep_durum NOT NULL,
    islem_yapan integer,
    aciklama character varying(300),
    zaman timestamp without time zone DEFAULT now() NOT NULL
);
ALTER TABLE ONLY public.talep_hareket ALTER COLUMN talep_id SET (pg_attver=30206384);
ALTER TABLE ONLY public.talep_hareket ALTER COLUMN sira_no SET (pg_attver=30206384);
ALTER TABLE ONLY public.talep_hareket ALTER COLUMN eski_durum SET (pg_attver=30206384);
ALTER TABLE ONLY public.talep_hareket ALTER COLUMN yeni_durum SET (pg_attver=30206384);
ALTER TABLE ONLY public.talep_hareket ALTER COLUMN islem_yapan SET (pg_attver=30206384);
ALTER TABLE ONLY public.talep_hareket ALTER COLUMN aciklama SET (pg_attver=30206384);
ALTER TABLE ONLY public.talep_hareket ALTER COLUMN zaman SET (pg_attver=30206384);


--
-- Name: talep_talep_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.talep_talep_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: talep_talep_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.talep_talep_id_seq OWNED BY public.talep.talep_id;


--
-- Name: talep_yolcu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.talep_yolcu (
    yolcu_id integer NOT NULL,
    talep_id integer NOT NULL,
    sira smallint NOT NULL,
    ad_soyad character varying(80) NOT NULL,
    birim_id integer NOT NULL,
    CONSTRAINT talep_yolcu_ad_soyad_check CHECK ((btrim((ad_soyad)::text) <> ''::text)),
    CONSTRAINT talep_yolcu_sira_check CHECK (((sira >= 1) AND (sira <= 79)))
);
ALTER TABLE ONLY public.talep_yolcu ALTER COLUMN yolcu_id SET (pg_attver=30220520);
ALTER TABLE ONLY public.talep_yolcu ALTER COLUMN talep_id SET (pg_attver=30220520);
ALTER TABLE ONLY public.talep_yolcu ALTER COLUMN sira SET (pg_attver=30220520);
ALTER TABLE ONLY public.talep_yolcu ALTER COLUMN ad_soyad SET (pg_attver=30220520);
ALTER TABLE ONLY public.talep_yolcu ALTER COLUMN birim_id SET (pg_attver=30220520);


--
-- Name: talep_yolcu_yolcu_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.talep_yolcu_yolcu_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: talep_yolcu_yolcu_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.talep_yolcu_yolcu_id_seq OWNED BY public.talep_yolcu.yolcu_id;


--
-- Name: v_talep_detay; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_talep_detay AS
 SELECT t.talep_id,
    t.talep_no,
    t.durum,
    t.cikis_yeri,
    t.varis_yeri,
    t.gidis_zamani,
    t.donus_zamani,
    t.yolcu_sayisi,
    t.amac,
    t.iptal_nedeni,
    t.iletisim_tel,
    t.olusturma,
    t.garaj_id,
    g.garaj_adi,
    t.tip_id,
    t.rutin_id,
    t.talep_eden_id,
    k.ad_soyad AS talep_eden,
    k.birim_id AS talep_eden_birim_id,
    b.birim_adi,
    at.tip_adi AS istenen_tip,
    t.amir_onaylayan_id,
    am.ad_soyad AS amir_onaylayan,
    t.amir_onay_zamani,
    gr.gorev_id,
    gr.onay_zamani,
    gr.cikis_km,
    gr.donus_km,
    gr.kapanis_zamani,
    gr.yazdirma_sayisi,
    gr.yola_cikis,
    a.arac_id,
    a.plaka,
    (((a.marka)::text || ' '::text) || (a.model)::text) AS arac_bilgi,
    s.sofor_id,
    s.ad_soyad AS sofor_adi,
    s.telefon AS sofor_tel,
    s.kullanici_id AS sofor_kullanici_id,
    ok.ad_soyad AS onaylayan,
    ( SELECT COALESCE(sum(m.tutar), (0)::numeric) AS "coalesce"
           FROM public.masraf m
          WHERE (m.gorev_id = gr.gorev_id)) AS masraf_toplam
   FROM (((((((((public.talep t
     JOIN public.garaj g ON ((g.garaj_id = t.garaj_id)))
     JOIN public.kullanici k ON ((k.kullanici_id = t.talep_eden_id)))
     LEFT JOIN public.birim b ON ((b.birim_id = k.birim_id)))
     LEFT JOIN public.arac_tipi at ON ((at.tip_id = t.tip_id)))
     LEFT JOIN public.kullanici am ON ((am.kullanici_id = t.amir_onaylayan_id)))
     LEFT JOIN public.gorevlendirme gr ON ((gr.talep_id = t.talep_id)))
     LEFT JOIN public.arac a ON ((a.arac_id = gr.arac_id)))
     LEFT JOIN public.sofor s ON ((s.sofor_id = gr.sofor_id)))
     LEFT JOIN public.kullanici ok ON ((ok.kullanici_id = gr.onaylayan_id)));


--
-- Name: arac arac_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac ALTER COLUMN arac_id SET DEFAULT nextval('public.arac_arac_id_seq'::regclass);


--
-- Name: arac_tipi tip_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac_tipi ALTER COLUMN tip_id SET DEFAULT nextval('public.arac_tipi_tip_id_seq'::regclass);


--
-- Name: bakim bakim_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bakim ALTER COLUMN bakim_id SET DEFAULT nextval('public.bakim_bakim_id_seq'::regclass);


--
-- Name: bildirim bildirim_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bildirim ALTER COLUMN bildirim_id SET DEFAULT nextval('public.bildirim_bildirim_id_seq'::regclass);


--
-- Name: birim birim_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.birim ALTER COLUMN birim_id SET DEFAULT nextval('public.birim_birim_id_seq'::regclass);


--
-- Name: denetim_log log_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.denetim_log ALTER COLUMN log_id SET DEFAULT nextval('public.denetim_log_log_id_seq'::regclass);


--
-- Name: garaj garaj_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.garaj ALTER COLUMN garaj_id SET DEFAULT nextval('public.garaj_garaj_id_seq'::regclass);


--
-- Name: gorevlendirme gorev_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gorevlendirme ALTER COLUMN gorev_id SET DEFAULT nextval('public.gorevlendirme_gorev_id_seq'::regclass);


--
-- Name: kullanici kullanici_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici ALTER COLUMN kullanici_id SET DEFAULT nextval('public.kullanici_kullanici_id_seq'::regclass);


--
-- Name: masraf masraf_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masraf ALTER COLUMN masraf_id SET DEFAULT nextval('public.masraf_masraf_id_seq'::regclass);


--
-- Name: rol rol_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol ALTER COLUMN rol_id SET DEFAULT nextval('public.rol_rol_id_seq'::regclass);


--
-- Name: rutin_talep rutin_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rutin_talep ALTER COLUMN rutin_id SET DEFAULT nextval('public.rutin_talep_rutin_id_seq'::regclass);


--
-- Name: sofor sofor_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sofor ALTER COLUMN sofor_id SET DEFAULT nextval('public.sofor_sofor_id_seq'::regclass);


--
-- Name: talep talep_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep ALTER COLUMN talep_id SET DEFAULT nextval('public.talep_talep_id_seq'::regclass);


--
-- Name: talep_yolcu yolcu_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_yolcu ALTER COLUMN yolcu_id SET DEFAULT nextval('public.talep_yolcu_yolcu_id_seq'::regclass);


--
-- Data for Name: arac; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.arac VALUES (4, '06 BLG 104', 'Togg', 'T10X', 2025, 1, 1, 190300, 'BAKIMDA', 180000, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (10, '06 BTK 103', 'Togg', 'T10X', 2024, 1, 3, 99000, 'MUSAIT', 90000, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (12, '06 MTP 103', 'Fiat', 'Egea', 2023, 1, 2, 18700, 'MUSAIT', 15000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (14, '06 BTK 102', 'Fiat', 'Egea', 2023, 1, 3, 23900, 'MUSAIT', 15000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (17, '06 MTP 105', 'Fiat', 'Egea', 2023, 1, 2, 26800, 'MUSAIT', 15000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (18, '06 BTK 202', 'Renault', 'Master', 2021, 2, 3, 82600, 'MUSAIT', 75000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (19, '06 BLG 203', 'Renault', 'Master', 2024, 2, 1, 17300, 'MUSAIT', 15000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (21, '06 BLG 202', 'Renault', 'Master', 2023, 2, 1, 41700, 'MUSAIT', 30000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (24, '06 BLG 107', 'Fiat', 'Egea', 2021, 1, 1, 52400, 'MUSAIT', 45000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (26, '06 BTK 203', 'Renault', 'Master', 2024, 2, 3, 23800, 'MUSAIT', 15000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (28, '06 MTP 202', 'Renault', 'Master', 2022, 2, 2, 67500, 'MUSAIT', 60000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (29, '06 BTK 107', 'Fiat', 'Egea', 2020, 1, 3, 74100, 'MUSAIT', 60000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (30, '06 MTP 107', 'Fiat', 'Egea', 2022, 1, 2, 38900, 'MUSAIT', 30000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (1, '06 BLG 101', 'Fiat', 'Egea', 2022, 1, 1, 45210, 'GOREVDE', 45000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (2, '06 BLG 102', 'Fiat', 'Egea', 2023, 1, 1, 21050, 'MUSAIT', 15000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (3, '06 BLG 201', 'Renault', 'Master', 2021, 2, 1, 88500, 'GOREVDE', 75000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (5, '06 MTP 101', 'Togg', 'T10X', 2024, 1, 2, 15180, 'GOREVDE', 15000, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (6, '06 MTP 102', 'Fiat', 'Egea', 2022, 1, 2, 30500, 'MUSAIT', 30000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (7, '06 MTP 201', 'Renault', 'Master', 2020, 2, 2, 120000, 'MUSAIT', 120000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (8, '06 BTK 101', 'Fiat', 'Egea', 2021, 1, 3, 61000, 'MUSAIT', 60000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (9, '06 BTK 201', 'Renault', 'Master', 2022, 2, 3, 54000, 'GOREVDE', 45000, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (11, '06 BLG 103', 'Togg', 'T10X', 2024, 1, 1, 12400, 'MUSAIT', 0, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (13, '06 MTP 104', 'Togg', 'T10X', 2025, 1, 2, 4100, 'MUSAIT', 0, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (15, '06 BTK 104', 'Togg', 'T10X', 2025, 1, 3, 2500, 'MUSAIT', 0, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (16, '06 BTK 105', 'Fiat', 'Egea', 2024, 1, 3, 14300, 'MUSAIT', 0, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (20, '06 MTP 106', 'Togg', 'T10X', 2024, 1, 2, 11200, 'MUSAIT', 0, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (22, '06 BLG 105', 'Fiat', 'Egea', 2024, 1, 1, 9800, 'MUSAIT', 0, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (23, '06 MTP 203', 'Renault', 'Master', 2025, 2, 2, 5600, 'MUSAIT', 0, 15000, 'MOTORIN');
INSERT INTO public.arac VALUES (25, '06 BLG 106', 'Togg', 'T10X', 2025, 1, 1, 3100, 'MUSAIT', 0, 15000, 'ELEKTRIK');
INSERT INTO public.arac VALUES (27, '06 BTK 106', 'Togg', 'T10X', 2025, 1, 3, 1900, 'MUSAIT', 0, 15000, 'ELEKTRIK');


--
-- Data for Name: arac_tipi; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.arac_tipi VALUES (1, 'Binek', 4, 'B');
INSERT INTO public.arac_tipi VALUES (2, 'Minibüs', 15, 'D1');


--
-- Data for Name: bakim; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.bakim VALUES (1, 7, '2026-11-17 22:09:13.412786', 120000, 'Periyodik bakım + fren balatası', 7800.00, NULL);
INSERT INTO public.bakim VALUES (2, 8, '2026-10-23 22:09:13.412786', 60000, 'Periyodik bakım', 4200.00, NULL);


--
-- Data for Name: bildirim; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.bildirim VALUES (1, 9, 7, '0007 birim amirinizce onaylandı, garaja iletildi.', false, '2026-12-07 22:34:14.463311');
INSERT INTO public.bildirim VALUES (34, 5, 1, '0001 onaylandı: araç ve şoför atandı.', false, '2026-12-08 19:20:04.965768');
INSERT INTO public.bildirim VALUES (35, 24, 1, 'Yeni görev 0001: 08.12.2026 19:35, Genel Müdürlük → Ankara Adliyesi (06 BLG 201).', false, '2026-12-08 19:20:04.965768');
INSERT INTO public.bildirim VALUES (36, 23, 1, 'Yeni görev: 0001 numaralı talep size atandı.', false, '2026-12-08 19:24:09.074411');
INSERT INTO public.bildirim VALUES (37, 33, 3, 'Yeni görev: 0003 numaralı talep size atandı.', false, '2026-12-08 19:24:09.074411');
INSERT INTO public.bildirim VALUES (69, 5, 1, '0001 görevi tamamlandı.', false, '2026-12-09 17:50:01.407083');
INSERT INTO public.bildirim VALUES (70, 2, 8, '0008: yeni araç talebi (BALGAT GARAJ → ŞAŞMAZ SANAYİ).', true, '2026-12-09 19:20:30.006886');
INSERT INTO public.bildirim VALUES (71, 24, 8, 'Yeni görev 0008: 09.12.2026 19:30, BALGAT GARAJ → ŞAŞMAZ SANAYİ (06 BLG 101).', false, '2026-12-09 19:38:25.207413');
INSERT INTO public.bildirim VALUES (104, 9, 7, '0007 onaylandı: araç ve şoför atandı.', false, '2026-12-09 19:53:08.958594');
INSERT INTO public.bildirim VALUES (105, 47, 7, 'Yeni görev 0007: 09.12.2026 00:09, İnsan Kaynakları → Çankaya Belediyesi (06 MTP 101).', false, '2026-12-09 19:53:08.958594');
INSERT INTO public.bildirim VALUES (2, 3, 7, '0007: yeni araç talebi (İnsan Kaynakları → Çankaya Belediyesi).', true, '2026-12-07 22:34:14.463311');


--
-- Data for Name: birim; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.birim VALUES (1, 'Bilgi İşlem Daire Başkanlığı');
INSERT INTO public.birim VALUES (2, 'İnsan Kaynakları');
INSERT INTO public.birim VALUES (3, 'Fen İşleri');
INSERT INTO public.birim VALUES (4, 'Destek Hizmetleri');


--
-- Data for Name: denetim_log; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.denetim_log VALUES (1, 'kullanici', 'INSERT', 21, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Veli Şahin", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 21, "kullanici_adi": "sofor3", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (2, 'kullanici', 'INSERT', 22, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Murat Aydın", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 22, "kullanici_adi": "sofor4", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (3, 'kullanici', 'INSERT', 23, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Serkan Yıldız", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 23, "kullanici_adi": "sofor5", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (4, 'kullanici', 'INSERT', 24, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Burak Polat", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 24, "kullanici_adi": "sofor6", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (5, 'kullanici', 'INSERT', 25, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Kemal Öztürk", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 25, "kullanici_adi": "sofor7", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (6, 'kullanici', 'INSERT', 26, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Osman Arslan", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 26, "kullanici_adi": "sofor8", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (7, 'kullanici', 'INSERT', 27, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Mustafa Erdem", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 27, "kullanici_adi": "sofor9", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (8, 'kullanici', 'INSERT', 28, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "İbrahim Kurt", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 28, "kullanici_adi": "sofor10", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (9, 'kullanici', 'INSERT', 29, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Yusuf Aksoy", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 29, "kullanici_adi": "sofor11", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (10, 'kullanici', 'INSERT', 30, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Emre Koç", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 30, "kullanici_adi": "sofor12", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (11, 'kullanici', 'INSERT', 31, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Ahmet Doğan", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 31, "kullanici_adi": "sofor13", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (12, 'kullanici', 'INSERT', 32, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Cem Kılıç", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 32, "kullanici_adi": "sofor14", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (13, 'kullanici', 'INSERT', 33, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Okan Uçar", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-07T22:26:46.147379", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 33, "kullanici_adi": "sofor15", "sifre_degisim": "2026-12-07T22:26:46.147379", "sifre_degismeli": false}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (14, 'sofor', 'UPDATE', 2, '{"durum": "MUSAIT", "telefon": "0555 000 00 02", "ad_soyad": "Veli Şahin", "garaj_id": 1, "sofor_id": 2, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 02", "ad_soyad": "Veli Şahin", "garaj_id": 1, "sofor_id": 2, "kullanici_id": 21, "ehliyet_sinifi": "B"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (15, 'sofor', 'UPDATE', 3, '{"durum": "IZINLI", "telefon": "0555 000 00 03", "ad_soyad": "Murat Aydın", "garaj_id": 1, "sofor_id": 3, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "IZINLI", "telefon": "0555 000 00 03", "ad_soyad": "Murat Aydın", "garaj_id": 1, "sofor_id": 3, "kullanici_id": 22, "ehliyet_sinifi": "D"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (16, 'sofor', 'UPDATE', 5, '{"durum": "MUSAIT", "telefon": "0555 000 00 05", "ad_soyad": "Osman Arslan", "garaj_id": 2, "sofor_id": 5, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 05", "ad_soyad": "Osman Arslan", "garaj_id": 2, "sofor_id": 5, "kullanici_id": 26, "ehliyet_sinifi": "D"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (17, 'sofor', 'UPDATE', 7, '{"durum": "MUSAIT", "telefon": "0555 000 00 07", "ad_soyad": "Emre Koç", "garaj_id": 3, "sofor_id": 7, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 07", "ad_soyad": "Emre Koç", "garaj_id": 3, "sofor_id": 7, "kullanici_id": 30, "ehliyet_sinifi": "B"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (18, 'sofor', 'UPDATE', 4, '{"durum": "MUSAIT", "telefon": "0555 000 00 04", "ad_soyad": "Kemal Öztürk", "garaj_id": 2, "sofor_id": 4, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 04", "ad_soyad": "Kemal Öztürk", "garaj_id": 2, "sofor_id": 4, "kullanici_id": 25, "ehliyet_sinifi": "B"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (87, 'sofor', 'INSERT', 22, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 22", "ad_soyad": "Mert Karakaya", "garaj_id": 1, "sofor_id": 22, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (19, 'sofor', 'UPDATE', 8, '{"durum": "MUSAIT", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": 24, "ehliyet_sinifi": "B"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (20, 'sofor', 'UPDATE', 9, '{"durum": "MUSAIT", "telefon": "0555 000 00 12", "ad_soyad": "Yusuf Aksoy", "garaj_id": 2, "sofor_id": 9, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 12", "ad_soyad": "Yusuf Aksoy", "garaj_id": 2, "sofor_id": 9, "kullanici_id": 29, "ehliyet_sinifi": "B"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (21, 'sofor', 'UPDATE', 10, '{"durum": "MUSAIT", "telefon": "0555 000 00 10", "ad_soyad": "Mustafa Erdem", "garaj_id": 2, "sofor_id": 10, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 10", "ad_soyad": "Mustafa Erdem", "garaj_id": 2, "sofor_id": 10, "kullanici_id": 27, "ehliyet_sinifi": "D"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (22, 'sofor', 'UPDATE', 11, '{"durum": "MUSAIT", "telefon": "0555 000 00 11", "ad_soyad": "İbrahim Kurt", "garaj_id": 2, "sofor_id": 11, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 11", "ad_soyad": "İbrahim Kurt", "garaj_id": 2, "sofor_id": 11, "kullanici_id": 28, "ehliyet_sinifi": "B"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (23, 'sofor', 'UPDATE', 12, '{"durum": "MUSAIT", "telefon": "0555 000 00 15", "ad_soyad": "Okan Uçar", "garaj_id": 3, "sofor_id": 12, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 15", "ad_soyad": "Okan Uçar", "garaj_id": 3, "sofor_id": 12, "kullanici_id": 33, "ehliyet_sinifi": "D"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (24, 'sofor', 'UPDATE', 13, '{"durum": "MUSAIT", "telefon": "0555 000 00 08", "ad_soyad": "Serkan Yıldız", "garaj_id": 1, "sofor_id": 13, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 08", "ad_soyad": "Serkan Yıldız", "garaj_id": 1, "sofor_id": 13, "kullanici_id": 23, "ehliyet_sinifi": "D"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (25, 'sofor', 'UPDATE', 14, '{"durum": "MUSAIT", "telefon": "0555 000 00 13", "ad_soyad": "Ahmet Doğan", "garaj_id": 3, "sofor_id": 14, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 13", "ad_soyad": "Ahmet Doğan", "garaj_id": 3, "sofor_id": 14, "kullanici_id": 31, "ehliyet_sinifi": "D"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (26, 'sofor', 'UPDATE', 15, '{"durum": "MUSAIT", "telefon": "0555 000 00 14", "ad_soyad": "Cem Kılıç", "garaj_id": 3, "sofor_id": 15, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 14", "ad_soyad": "Cem Kılıç", "garaj_id": 3, "sofor_id": 15, "kullanici_id": 32, "ehliyet_sinifi": "B"}', NULL, '2026-12-07 22:26:46.147379');
INSERT INTO public.denetim_log VALUES (27, 'sofor', 'UPDATE', 8, '{"durum": "MUSAIT", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": 24, "ehliyet_sinifi": "B"}', '{"durum": "GOREVDE", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": 24, "ehliyet_sinifi": "B"}', 2, '2026-12-08 19:20:04.965768');
INSERT INTO public.denetim_log VALUES (28, 'arac_tipi', 'UPDATE', 2, '{"tip_id": 2, "tip_adi": "Minibüs", "kapasite": 15, "ehliyet_sinifi": "B"}', '{"tip_id": 2, "tip_adi": "Minibüs", "kapasite": 15, "ehliyet_sinifi": "D1"}', NULL, '2026-12-08 19:22:35.549773');
INSERT INTO public.denetim_log VALUES (29, 'sofor', 'UPDATE', 13, '{"durum": "MUSAIT", "telefon": "0555 000 00 08", "ad_soyad": "Serkan Yıldız", "garaj_id": 1, "sofor_id": 13, "kullanici_id": 23, "ehliyet_sinifi": "D"}', '{"durum": "GOREVDE", "telefon": "0555 000 00 08", "ad_soyad": "Serkan Yıldız", "garaj_id": 1, "sofor_id": 13, "kullanici_id": 23, "ehliyet_sinifi": "D"}', 1, '2026-12-08 19:24:09.074411');
INSERT INTO public.denetim_log VALUES (30, 'sofor', 'UPDATE', 8, '{"durum": "GOREVDE", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": 24, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": 24, "ehliyet_sinifi": "B"}', 1, '2026-12-08 19:24:09.074411');
INSERT INTO public.denetim_log VALUES (31, 'sofor', 'UPDATE', 12, '{"durum": "MUSAIT", "telefon": "0555 000 00 15", "ad_soyad": "Okan Uçar", "garaj_id": 3, "sofor_id": 12, "kullanici_id": 33, "ehliyet_sinifi": "D"}', '{"durum": "GOREVDE", "telefon": "0555 000 00 15", "ad_soyad": "Okan Uçar", "garaj_id": 3, "sofor_id": 12, "kullanici_id": 33, "ehliyet_sinifi": "D"}', 1, '2026-12-08 19:24:09.074411');
INSERT INTO public.denetim_log VALUES (32, 'sofor', 'UPDATE', 6, '{"durum": "GOREVDE", "telefon": "0555 000 00 06", "ad_soyad": "Hasan Çelik", "garaj_id": 3, "sofor_id": 6, "kullanici_id": 8, "ehliyet_sinifi": "C"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 06", "ad_soyad": "Hasan Çelik", "garaj_id": 3, "sofor_id": 6, "kullanici_id": 8, "ehliyet_sinifi": "C"}', 1, '2026-12-08 19:24:09.074411');
INSERT INTO public.denetim_log VALUES (62, 'kullanici', 'UPDATE', 1, '{"aktif": true, "eposta": "admin@ornek.local", "rol_id": 1, "ad_soyad": "Sistem Yöneticisi", "birim_id": null, "garaj_id": null, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": "2026-12-09T17:07:06.464644", "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 1, "kullanici_adi": "admin", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', '{"aktif": true, "eposta": "admin@ornek.local", "rol_id": 1, "ad_soyad": "Tuncay Er", "birim_id": null, "garaj_id": null, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": "2026-12-09T17:07:06.464644", "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 1, "kullanici_adi": "admin", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', NULL, '2026-12-09 17:12:09.299179');
INSERT INTO public.denetim_log VALUES (63, 'kullanici', 'UPDATE', 2, '{"aktif": true, "eposta": "balgat@ornek.local", "rol_id": 2, "ad_soyad": "Balgat Garaj Amiri", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": "2026-12-09T17:08:18.063535", "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 2, "kullanici_adi": "balgat", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', '{"aktif": true, "eposta": "balgat@ornek.local", "rol_id": 2, "ad_soyad": "Serdar Kaplan", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": "2026-12-09T17:08:18.063535", "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 2, "kullanici_adi": "balgat", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', NULL, '2026-12-09 17:12:09.299179');
INSERT INTO public.denetim_log VALUES (88, 'sofor', 'INSERT', 23, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 23", "ad_soyad": "Nurettin Polater", "garaj_id": 1, "sofor_id": 23, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (64, 'kullanici', 'UPDATE', 3, '{"aktif": true, "eposta": "mithatpasa@ornek.local", "rol_id": 2, "ad_soyad": "Mithatpaşa Garaj Amiri", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 3, "kullanici_adi": "mithatpasa", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', '{"aktif": true, "eposta": "mithatpasa@ornek.local", "rol_id": 2, "ad_soyad": "Gülay Ekinci", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 3, "kullanici_adi": "mithatpasa", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', NULL, '2026-12-09 17:12:09.299179');
INSERT INTO public.denetim_log VALUES (65, 'kullanici', 'UPDATE', 4, '{"aktif": true, "eposta": "batikent@ornek.local", "rol_id": 2, "ad_soyad": "Batıkent Garaj Amiri", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 4, "kullanici_adi": "batikent", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', '{"aktif": true, "eposta": "batikent@ornek.local", "rol_id": 2, "ad_soyad": "Orhan Demirtaş", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-07T19:35:36.461487", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 4, "kullanici_adi": "batikent", "sifre_degisim": "2026-12-07T22:09:13.412786", "sifre_degismeli": false}', NULL, '2026-12-09 17:12:09.299179');
INSERT INTO public.denetim_log VALUES (66, 'arac', 'INSERT', 16, NULL, '{"km": 14300, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 105", "tip_id": 1, "arac_id": 16, "garaj_id": 3, "model_yili": 2024, "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (67, 'arac', 'INSERT', 17, NULL, '{"km": 26800, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 105", "tip_id": 1, "arac_id": 17, "garaj_id": 2, "model_yili": 2023, "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (68, 'arac', 'INSERT', 18, NULL, '{"km": 82600, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BTK 202", "tip_id": 2, "arac_id": 18, "garaj_id": 3, "model_yili": 2021, "son_bakim_km": 75000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (69, 'arac', 'INSERT', 19, NULL, '{"km": 17300, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BLG 203", "tip_id": 2, "arac_id": 19, "garaj_id": 1, "model_yili": 2024, "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (70, 'arac', 'INSERT', 20, NULL, '{"km": 11200, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 106", "tip_id": 1, "arac_id": 20, "garaj_id": 2, "model_yili": 2024, "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (71, 'arac', 'INSERT', 21, NULL, '{"km": 41700, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BLG 202", "tip_id": 2, "arac_id": 21, "garaj_id": 1, "model_yili": 2023, "son_bakim_km": 30000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (72, 'arac', 'INSERT', 22, NULL, '{"km": 9800, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 105", "tip_id": 1, "arac_id": 22, "garaj_id": 1, "model_yili": 2024, "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (73, 'arac', 'INSERT', 23, NULL, '{"km": 5600, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 203", "tip_id": 2, "arac_id": 23, "garaj_id": 2, "model_yili": 2025, "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (74, 'arac', 'INSERT', 24, NULL, '{"km": 52400, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 107", "tip_id": 1, "arac_id": 24, "garaj_id": 1, "model_yili": 2021, "son_bakim_km": 45000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (75, 'arac', 'INSERT', 25, NULL, '{"km": 3100, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BLG 106", "tip_id": 1, "arac_id": 25, "garaj_id": 1, "model_yili": 2025, "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (76, 'arac', 'INSERT', 26, NULL, '{"km": 23800, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BTK 203", "tip_id": 2, "arac_id": 26, "garaj_id": 3, "model_yili": 2024, "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (77, 'arac', 'INSERT', 27, NULL, '{"km": 1900, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BTK 106", "tip_id": 1, "arac_id": 27, "garaj_id": 3, "model_yili": 2025, "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (78, 'arac', 'INSERT', 28, NULL, '{"km": 67500, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 202", "tip_id": 2, "arac_id": 28, "garaj_id": 2, "model_yili": 2022, "son_bakim_km": 60000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (79, 'arac', 'INSERT', 29, NULL, '{"km": 74100, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 107", "tip_id": 1, "arac_id": 29, "garaj_id": 3, "model_yili": 2020, "son_bakim_km": 60000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (80, 'arac', 'INSERT', 30, NULL, '{"km": 38900, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 107", "tip_id": 1, "arac_id": 30, "garaj_id": 2, "model_yili": 2022, "son_bakim_km": 30000, "bakim_araligi": 15000}', NULL, '2026-12-09 17:22:12.876478');
INSERT INTO public.denetim_log VALUES (81, 'sofor', 'INSERT', 16, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 16", "ad_soyad": "Erkan Toprak", "garaj_id": 1, "sofor_id": 16, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (82, 'sofor', 'INSERT', 17, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 17", "ad_soyad": "Fikret Uslu", "garaj_id": 1, "sofor_id": 17, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (83, 'sofor', 'INSERT', 18, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 18", "ad_soyad": "Gökhan Sarı", "garaj_id": 1, "sofor_id": 18, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (84, 'sofor', 'INSERT', 19, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 19", "ad_soyad": "Halil Duman", "garaj_id": 1, "sofor_id": 19, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (85, 'sofor', 'INSERT', 20, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 20", "ad_soyad": "Kadir Bozkurt", "garaj_id": 1, "sofor_id": 20, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (86, 'sofor', 'INSERT', 21, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 21", "ad_soyad": "Lütfi Ay", "garaj_id": 1, "sofor_id": 21, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (89, 'sofor', 'INSERT', 24, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 24", "ad_soyad": "Recai Tunç", "garaj_id": 1, "sofor_id": 24, "kullanici_id": null, "ehliyet_sinifi": "D1"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (90, 'sofor', 'INSERT', 25, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 25", "ad_soyad": "Taner Işık", "garaj_id": 1, "sofor_id": 25, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (91, 'sofor', 'INSERT', 26, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 26", "ad_soyad": "Sadık Yavuz", "garaj_id": 2, "sofor_id": 26, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (92, 'sofor', 'INSERT', 27, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 27", "ad_soyad": "Tarık Önal", "garaj_id": 2, "sofor_id": 27, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (93, 'sofor', 'INSERT', 28, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 28", "ad_soyad": "Umut Kalkan", "garaj_id": 2, "sofor_id": 28, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (94, 'sofor', 'INSERT', 29, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 29", "ad_soyad": "Volkan Sevim", "garaj_id": 2, "sofor_id": 29, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (95, 'sofor', 'INSERT', 30, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 30", "ad_soyad": "Yasin Akgül", "garaj_id": 2, "sofor_id": 30, "kullanici_id": null, "ehliyet_sinifi": "D1"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (96, 'sofor', 'INSERT', 31, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 31", "ad_soyad": "Zafer Korkmaz", "garaj_id": 2, "sofor_id": 31, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (97, 'sofor', 'INSERT', 32, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 32", "ad_soyad": "Bülent Ergin", "garaj_id": 2, "sofor_id": 32, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (98, 'sofor', 'INSERT', 33, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 33", "ad_soyad": "Cengiz Turan", "garaj_id": 2, "sofor_id": 33, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (99, 'sofor', 'INSERT', 34, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 34", "ad_soyad": "Dursun Akın", "garaj_id": 2, "sofor_id": 34, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (100, 'sofor', 'INSERT', 35, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 35", "ad_soyad": "Ercan Baysal", "garaj_id": 2, "sofor_id": 35, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (101, 'sofor', 'INSERT', 36, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 36", "ad_soyad": "Ferhat Gül", "garaj_id": 3, "sofor_id": 36, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (102, 'sofor', 'INSERT', 37, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 37", "ad_soyad": "Gürsel Tekin", "garaj_id": 3, "sofor_id": 37, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (103, 'sofor', 'INSERT', 38, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 38", "ad_soyad": "Hüseyin Aslan", "garaj_id": 3, "sofor_id": 38, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (104, 'sofor', 'INSERT', 39, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 39", "ad_soyad": "İsmail Bayrak", "garaj_id": 3, "sofor_id": 39, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (105, 'sofor', 'INSERT', 40, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 40", "ad_soyad": "Kaan Yücel", "garaj_id": 3, "sofor_id": 40, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (106, 'sofor', 'INSERT', 41, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 41", "ad_soyad": "Melih Oral", "garaj_id": 3, "sofor_id": 41, "kullanici_id": null, "ehliyet_sinifi": "C"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (107, 'sofor', 'INSERT', 42, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 42", "ad_soyad": "Necati Sezer", "garaj_id": 3, "sofor_id": 42, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (108, 'sofor', 'INSERT', 43, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 43", "ad_soyad": "Orçun Bilgin", "garaj_id": 3, "sofor_id": 43, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (109, 'sofor', 'INSERT', 44, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 44", "ad_soyad": "Rıza Coşkun", "garaj_id": 3, "sofor_id": 44, "kullanici_id": null, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (110, 'sofor', 'INSERT', 45, NULL, '{"durum": "MUSAIT", "telefon": "0555 000 00 45", "ad_soyad": "Sinan Ertaş", "garaj_id": 3, "sofor_id": 45, "kullanici_id": null, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (111, 'kullanici', 'INSERT', 34, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Erkan Toprak", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 34, "kullanici_adi": "sofor16", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (112, 'kullanici', 'INSERT', 35, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Fikret Uslu", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 35, "kullanici_adi": "sofor17", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (113, 'kullanici', 'INSERT', 36, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Gökhan Sarı", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 36, "kullanici_adi": "sofor18", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (114, 'kullanici', 'INSERT', 37, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Halil Duman", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 37, "kullanici_adi": "sofor19", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (115, 'kullanici', 'INSERT', 38, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Kadir Bozkurt", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 38, "kullanici_adi": "sofor20", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (116, 'kullanici', 'INSERT', 39, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Lütfi Ay", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 39, "kullanici_adi": "sofor21", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (117, 'kullanici', 'INSERT', 40, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Mert Karakaya", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 40, "kullanici_adi": "sofor22", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (118, 'kullanici', 'INSERT', 41, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Nurettin Polater", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 41, "kullanici_adi": "sofor23", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (119, 'kullanici', 'INSERT', 42, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Recai Tunç", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 42, "kullanici_adi": "sofor24", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (120, 'kullanici', 'INSERT', 43, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Taner Işık", "birim_id": null, "garaj_id": 1, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 43, "kullanici_adi": "sofor25", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (121, 'kullanici', 'INSERT', 44, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Sadık Yavuz", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 44, "kullanici_adi": "sofor26", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (122, 'kullanici', 'INSERT', 45, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Tarık Önal", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 45, "kullanici_adi": "sofor27", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (123, 'kullanici', 'INSERT', 46, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Umut Kalkan", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 46, "kullanici_adi": "sofor28", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (124, 'kullanici', 'INSERT', 47, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Volkan Sevim", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 47, "kullanici_adi": "sofor29", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (125, 'kullanici', 'INSERT', 48, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Yasin Akgül", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 48, "kullanici_adi": "sofor30", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (126, 'kullanici', 'INSERT', 49, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Zafer Korkmaz", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 49, "kullanici_adi": "sofor31", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (127, 'kullanici', 'INSERT', 50, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Bülent Ergin", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 50, "kullanici_adi": "sofor32", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (128, 'kullanici', 'INSERT', 51, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Cengiz Turan", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 51, "kullanici_adi": "sofor33", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (129, 'kullanici', 'INSERT', 52, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Dursun Akın", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 52, "kullanici_adi": "sofor34", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (130, 'kullanici', 'INSERT', 53, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Ercan Baysal", "birim_id": null, "garaj_id": 2, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 53, "kullanici_adi": "sofor35", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (131, 'kullanici', 'INSERT', 54, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Ferhat Gül", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 54, "kullanici_adi": "sofor36", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (132, 'kullanici', 'INSERT', 55, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Gürsel Tekin", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 55, "kullanici_adi": "sofor37", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (133, 'kullanici', 'INSERT', 56, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Hüseyin Aslan", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 56, "kullanici_adi": "sofor38", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (134, 'kullanici', 'INSERT', 57, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "İsmail Bayrak", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 57, "kullanici_adi": "sofor39", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (135, 'kullanici', 'INSERT', 58, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Kaan Yücel", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 58, "kullanici_adi": "sofor40", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (136, 'kullanici', 'INSERT', 59, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Melih Oral", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 59, "kullanici_adi": "sofor41", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (137, 'kullanici', 'INSERT', 60, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Necati Sezer", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 60, "kullanici_adi": "sofor42", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (138, 'kullanici', 'INSERT', 61, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Orçun Bilgin", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 61, "kullanici_adi": "sofor43", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (139, 'kullanici', 'INSERT', 62, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Rıza Coşkun", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 62, "kullanici_adi": "sofor44", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (140, 'kullanici', 'INSERT', 63, NULL, '{"aktif": true, "eposta": null, "rol_id": 4, "ad_soyad": "Sinan Ertaş", "birim_id": null, "garaj_id": 3, "olusturma": "2026-12-09T17:27:54.300372", "son_giris": null, "kilit_bitis": null, "hatali_giris": 0, "kullanici_id": 63, "kullanici_adi": "sofor45", "sifre_degisim": "2026-12-09T17:27:54.300372", "sifre_degismeli": false}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (141, 'sofor', 'UPDATE', 16, '{"durum": "MUSAIT", "telefon": "0555 000 00 16", "ad_soyad": "Erkan Toprak", "garaj_id": 1, "sofor_id": 16, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 16", "ad_soyad": "Erkan Toprak", "garaj_id": 1, "sofor_id": 16, "kullanici_id": 34, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (142, 'sofor', 'UPDATE', 17, '{"durum": "MUSAIT", "telefon": "0555 000 00 17", "ad_soyad": "Fikret Uslu", "garaj_id": 1, "sofor_id": 17, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 17", "ad_soyad": "Fikret Uslu", "garaj_id": 1, "sofor_id": 17, "kullanici_id": 35, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (143, 'sofor', 'UPDATE', 18, '{"durum": "MUSAIT", "telefon": "0555 000 00 18", "ad_soyad": "Gökhan Sarı", "garaj_id": 1, "sofor_id": 18, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 18", "ad_soyad": "Gökhan Sarı", "garaj_id": 1, "sofor_id": 18, "kullanici_id": 36, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (144, 'sofor', 'UPDATE', 19, '{"durum": "MUSAIT", "telefon": "0555 000 00 19", "ad_soyad": "Halil Duman", "garaj_id": 1, "sofor_id": 19, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 19", "ad_soyad": "Halil Duman", "garaj_id": 1, "sofor_id": 19, "kullanici_id": 37, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (145, 'sofor', 'UPDATE', 20, '{"durum": "MUSAIT", "telefon": "0555 000 00 20", "ad_soyad": "Kadir Bozkurt", "garaj_id": 1, "sofor_id": 20, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 20", "ad_soyad": "Kadir Bozkurt", "garaj_id": 1, "sofor_id": 20, "kullanici_id": 38, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (146, 'sofor', 'UPDATE', 21, '{"durum": "MUSAIT", "telefon": "0555 000 00 21", "ad_soyad": "Lütfi Ay", "garaj_id": 1, "sofor_id": 21, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 21", "ad_soyad": "Lütfi Ay", "garaj_id": 1, "sofor_id": 21, "kullanici_id": 39, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (147, 'sofor', 'UPDATE', 22, '{"durum": "MUSAIT", "telefon": "0555 000 00 22", "ad_soyad": "Mert Karakaya", "garaj_id": 1, "sofor_id": 22, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 22", "ad_soyad": "Mert Karakaya", "garaj_id": 1, "sofor_id": 22, "kullanici_id": 40, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (148, 'sofor', 'UPDATE', 23, '{"durum": "MUSAIT", "telefon": "0555 000 00 23", "ad_soyad": "Nurettin Polater", "garaj_id": 1, "sofor_id": 23, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 23", "ad_soyad": "Nurettin Polater", "garaj_id": 1, "sofor_id": 23, "kullanici_id": 41, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (149, 'sofor', 'UPDATE', 24, '{"durum": "MUSAIT", "telefon": "0555 000 00 24", "ad_soyad": "Recai Tunç", "garaj_id": 1, "sofor_id": 24, "kullanici_id": null, "ehliyet_sinifi": "D1"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 24", "ad_soyad": "Recai Tunç", "garaj_id": 1, "sofor_id": 24, "kullanici_id": 42, "ehliyet_sinifi": "D1"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (150, 'sofor', 'UPDATE', 25, '{"durum": "MUSAIT", "telefon": "0555 000 00 25", "ad_soyad": "Taner Işık", "garaj_id": 1, "sofor_id": 25, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 25", "ad_soyad": "Taner Işık", "garaj_id": 1, "sofor_id": 25, "kullanici_id": 43, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (151, 'sofor', 'UPDATE', 26, '{"durum": "MUSAIT", "telefon": "0555 000 00 26", "ad_soyad": "Sadık Yavuz", "garaj_id": 2, "sofor_id": 26, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 26", "ad_soyad": "Sadık Yavuz", "garaj_id": 2, "sofor_id": 26, "kullanici_id": 44, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (152, 'sofor', 'UPDATE', 27, '{"durum": "MUSAIT", "telefon": "0555 000 00 27", "ad_soyad": "Tarık Önal", "garaj_id": 2, "sofor_id": 27, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 27", "ad_soyad": "Tarık Önal", "garaj_id": 2, "sofor_id": 27, "kullanici_id": 45, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (153, 'sofor', 'UPDATE', 28, '{"durum": "MUSAIT", "telefon": "0555 000 00 28", "ad_soyad": "Umut Kalkan", "garaj_id": 2, "sofor_id": 28, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 28", "ad_soyad": "Umut Kalkan", "garaj_id": 2, "sofor_id": 28, "kullanici_id": 46, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (154, 'sofor', 'UPDATE', 29, '{"durum": "MUSAIT", "telefon": "0555 000 00 29", "ad_soyad": "Volkan Sevim", "garaj_id": 2, "sofor_id": 29, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 29", "ad_soyad": "Volkan Sevim", "garaj_id": 2, "sofor_id": 29, "kullanici_id": 47, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (155, 'sofor', 'UPDATE', 30, '{"durum": "MUSAIT", "telefon": "0555 000 00 30", "ad_soyad": "Yasin Akgül", "garaj_id": 2, "sofor_id": 30, "kullanici_id": null, "ehliyet_sinifi": "D1"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 30", "ad_soyad": "Yasin Akgül", "garaj_id": 2, "sofor_id": 30, "kullanici_id": 48, "ehliyet_sinifi": "D1"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (156, 'sofor', 'UPDATE', 31, '{"durum": "MUSAIT", "telefon": "0555 000 00 31", "ad_soyad": "Zafer Korkmaz", "garaj_id": 2, "sofor_id": 31, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 31", "ad_soyad": "Zafer Korkmaz", "garaj_id": 2, "sofor_id": 31, "kullanici_id": 49, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (157, 'sofor', 'UPDATE', 32, '{"durum": "MUSAIT", "telefon": "0555 000 00 32", "ad_soyad": "Bülent Ergin", "garaj_id": 2, "sofor_id": 32, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 32", "ad_soyad": "Bülent Ergin", "garaj_id": 2, "sofor_id": 32, "kullanici_id": 50, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (158, 'sofor', 'UPDATE', 33, '{"durum": "MUSAIT", "telefon": "0555 000 00 33", "ad_soyad": "Cengiz Turan", "garaj_id": 2, "sofor_id": 33, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 33", "ad_soyad": "Cengiz Turan", "garaj_id": 2, "sofor_id": 33, "kullanici_id": 51, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (159, 'sofor', 'UPDATE', 34, '{"durum": "MUSAIT", "telefon": "0555 000 00 34", "ad_soyad": "Dursun Akın", "garaj_id": 2, "sofor_id": 34, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 34", "ad_soyad": "Dursun Akın", "garaj_id": 2, "sofor_id": 34, "kullanici_id": 52, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (160, 'sofor', 'UPDATE', 35, '{"durum": "MUSAIT", "telefon": "0555 000 00 35", "ad_soyad": "Ercan Baysal", "garaj_id": 2, "sofor_id": 35, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 35", "ad_soyad": "Ercan Baysal", "garaj_id": 2, "sofor_id": 35, "kullanici_id": 53, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (161, 'sofor', 'UPDATE', 36, '{"durum": "MUSAIT", "telefon": "0555 000 00 36", "ad_soyad": "Ferhat Gül", "garaj_id": 3, "sofor_id": 36, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 36", "ad_soyad": "Ferhat Gül", "garaj_id": 3, "sofor_id": 36, "kullanici_id": 54, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (162, 'sofor', 'UPDATE', 37, '{"durum": "MUSAIT", "telefon": "0555 000 00 37", "ad_soyad": "Gürsel Tekin", "garaj_id": 3, "sofor_id": 37, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 37", "ad_soyad": "Gürsel Tekin", "garaj_id": 3, "sofor_id": 37, "kullanici_id": 55, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (163, 'sofor', 'UPDATE', 38, '{"durum": "MUSAIT", "telefon": "0555 000 00 38", "ad_soyad": "Hüseyin Aslan", "garaj_id": 3, "sofor_id": 38, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 38", "ad_soyad": "Hüseyin Aslan", "garaj_id": 3, "sofor_id": 38, "kullanici_id": 56, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (164, 'sofor', 'UPDATE', 39, '{"durum": "MUSAIT", "telefon": "0555 000 00 39", "ad_soyad": "İsmail Bayrak", "garaj_id": 3, "sofor_id": 39, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 39", "ad_soyad": "İsmail Bayrak", "garaj_id": 3, "sofor_id": 39, "kullanici_id": 57, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (165, 'sofor', 'UPDATE', 40, '{"durum": "MUSAIT", "telefon": "0555 000 00 40", "ad_soyad": "Kaan Yücel", "garaj_id": 3, "sofor_id": 40, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 40", "ad_soyad": "Kaan Yücel", "garaj_id": 3, "sofor_id": 40, "kullanici_id": 58, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (166, 'sofor', 'UPDATE', 41, '{"durum": "MUSAIT", "telefon": "0555 000 00 41", "ad_soyad": "Melih Oral", "garaj_id": 3, "sofor_id": 41, "kullanici_id": null, "ehliyet_sinifi": "C"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 41", "ad_soyad": "Melih Oral", "garaj_id": 3, "sofor_id": 41, "kullanici_id": 59, "ehliyet_sinifi": "C"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (167, 'sofor', 'UPDATE', 42, '{"durum": "MUSAIT", "telefon": "0555 000 00 42", "ad_soyad": "Necati Sezer", "garaj_id": 3, "sofor_id": 42, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 42", "ad_soyad": "Necati Sezer", "garaj_id": 3, "sofor_id": 42, "kullanici_id": 60, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (168, 'sofor', 'UPDATE', 43, '{"durum": "MUSAIT", "telefon": "0555 000 00 43", "ad_soyad": "Orçun Bilgin", "garaj_id": 3, "sofor_id": 43, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 43", "ad_soyad": "Orçun Bilgin", "garaj_id": 3, "sofor_id": 43, "kullanici_id": 61, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (169, 'sofor', 'UPDATE', 44, '{"durum": "MUSAIT", "telefon": "0555 000 00 44", "ad_soyad": "Rıza Coşkun", "garaj_id": 3, "sofor_id": 44, "kullanici_id": null, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 44", "ad_soyad": "Rıza Coşkun", "garaj_id": 3, "sofor_id": 44, "kullanici_id": 62, "ehliyet_sinifi": "D"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (170, 'sofor', 'UPDATE', 45, '{"durum": "MUSAIT", "telefon": "0555 000 00 45", "ad_soyad": "Sinan Ertaş", "garaj_id": 3, "sofor_id": 45, "kullanici_id": null, "ehliyet_sinifi": "B"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 45", "ad_soyad": "Sinan Ertaş", "garaj_id": 3, "sofor_id": 45, "kullanici_id": 63, "ehliyet_sinifi": "B"}', NULL, '2026-12-09 17:27:54.300372');
INSERT INTO public.denetim_log VALUES (171, 'arac', 'UPDATE', 3, '{"km": 88400, "durum": "GOREVDE", "marka": "Renault", "model": "Master", "plaka": "06 BLG 201", "tip_id": 2, "arac_id": 3, "garaj_id": 1, "model_yili": 2021, "son_bakim_km": 75000, "bakim_araligi": 15000}', '{"km": 88500, "durum": "GOREVDE", "marka": "Renault", "model": "Master", "plaka": "06 BLG 201", "tip_id": 2, "arac_id": 3, "garaj_id": 1, "model_yili": 2021, "son_bakim_km": 75000, "bakim_araligi": 15000}', 2, '2026-12-09 17:50:01.407083');
INSERT INTO public.denetim_log VALUES (172, 'sofor', 'UPDATE', 13, '{"durum": "GOREVDE", "telefon": "0555 000 00 08", "ad_soyad": "Serkan Yıldız", "garaj_id": 1, "sofor_id": 13, "kullanici_id": 23, "ehliyet_sinifi": "D"}', '{"durum": "MUSAIT", "telefon": "0555 000 00 08", "ad_soyad": "Serkan Yıldız", "garaj_id": 1, "sofor_id": 13, "kullanici_id": 23, "ehliyet_sinifi": "D"}', 2, '2026-12-09 17:50:01.407083');
INSERT INTO public.denetim_log VALUES (173, 'arac', 'UPDATE', 4, '{"km": 190300, "durum": "BAKIMDA", "marka": "Togg", "model": "T10X", "plaka": "06 BLG 104", "tip_id": 1, "arac_id": 4, "garaj_id": 1, "model_yili": 2025, "yakit_turu": null, "son_bakim_km": 180000, "bakim_araligi": 15000}', '{"km": 190300, "durum": "BAKIMDA", "marka": "Togg", "model": "T10X", "plaka": "06 BLG 104", "tip_id": 1, "arac_id": 4, "garaj_id": 1, "model_yili": 2025, "yakit_turu": "ELEKTRIK", "son_bakim_km": 180000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (174, 'arac', 'UPDATE', 10, '{"km": 99000, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BTK 103", "tip_id": 1, "arac_id": 10, "garaj_id": 3, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 90000, "bakim_araligi": 15000}', '{"km": 99000, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BTK 103", "tip_id": 1, "arac_id": 10, "garaj_id": 3, "model_yili": 2024, "yakit_turu": "ELEKTRIK", "son_bakim_km": 90000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (175, 'arac', 'UPDATE', 12, '{"km": 18700, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 103", "tip_id": 1, "arac_id": 12, "garaj_id": 2, "model_yili": 2023, "yakit_turu": null, "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 18700, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 103", "tip_id": 1, "arac_id": 12, "garaj_id": 2, "model_yili": 2023, "yakit_turu": "MOTORIN", "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (176, 'arac', 'UPDATE', 14, '{"km": 23900, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 102", "tip_id": 1, "arac_id": 14, "garaj_id": 3, "model_yili": 2023, "yakit_turu": null, "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 23900, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 102", "tip_id": 1, "arac_id": 14, "garaj_id": 3, "model_yili": 2023, "yakit_turu": "MOTORIN", "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (177, 'arac', 'UPDATE', 1, '{"km": 45210, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 101", "tip_id": 1, "arac_id": 1, "garaj_id": 1, "model_yili": 2022, "yakit_turu": null, "son_bakim_km": 45000, "bakim_araligi": 15000}', '{"km": 45210, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 101", "tip_id": 1, "arac_id": 1, "garaj_id": 1, "model_yili": 2022, "yakit_turu": "MOTORIN", "son_bakim_km": 45000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (178, 'arac', 'UPDATE', 2, '{"km": 21050, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 102", "tip_id": 1, "arac_id": 2, "garaj_id": 1, "model_yili": 2023, "yakit_turu": null, "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 21050, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 102", "tip_id": 1, "arac_id": 2, "garaj_id": 1, "model_yili": 2023, "yakit_turu": "MOTORIN", "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (179, 'arac', 'UPDATE', 3, '{"km": 88500, "durum": "GOREVDE", "marka": "Renault", "model": "Master", "plaka": "06 BLG 201", "tip_id": 2, "arac_id": 3, "garaj_id": 1, "model_yili": 2021, "yakit_turu": null, "son_bakim_km": 75000, "bakim_araligi": 15000}', '{"km": 88500, "durum": "GOREVDE", "marka": "Renault", "model": "Master", "plaka": "06 BLG 201", "tip_id": 2, "arac_id": 3, "garaj_id": 1, "model_yili": 2021, "yakit_turu": "MOTORIN", "son_bakim_km": 75000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (180, 'arac', 'UPDATE', 5, '{"km": 15180, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 101", "tip_id": 1, "arac_id": 5, "garaj_id": 2, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 15180, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 101", "tip_id": 1, "arac_id": 5, "garaj_id": 2, "model_yili": 2024, "yakit_turu": "ELEKTRIK", "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (181, 'arac', 'UPDATE', 6, '{"km": 30500, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 102", "tip_id": 1, "arac_id": 6, "garaj_id": 2, "model_yili": 2022, "yakit_turu": null, "son_bakim_km": 30000, "bakim_araligi": 15000}', '{"km": 30500, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 102", "tip_id": 1, "arac_id": 6, "garaj_id": 2, "model_yili": 2022, "yakit_turu": "MOTORIN", "son_bakim_km": 30000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (182, 'arac', 'UPDATE', 7, '{"km": 120000, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 201", "tip_id": 2, "arac_id": 7, "garaj_id": 2, "model_yili": 2020, "yakit_turu": null, "son_bakim_km": 120000, "bakim_araligi": 15000}', '{"km": 120000, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 201", "tip_id": 2, "arac_id": 7, "garaj_id": 2, "model_yili": 2020, "yakit_turu": "MOTORIN", "son_bakim_km": 120000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (183, 'arac', 'UPDATE', 8, '{"km": 61000, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 101", "tip_id": 1, "arac_id": 8, "garaj_id": 3, "model_yili": 2021, "yakit_turu": null, "son_bakim_km": 60000, "bakim_araligi": 15000}', '{"km": 61000, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 101", "tip_id": 1, "arac_id": 8, "garaj_id": 3, "model_yili": 2021, "yakit_turu": "MOTORIN", "son_bakim_km": 60000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (184, 'arac', 'UPDATE', 9, '{"km": 54000, "durum": "GOREVDE", "marka": "Renault", "model": "Master", "plaka": "06 BTK 201", "tip_id": 2, "arac_id": 9, "garaj_id": 3, "model_yili": 2022, "yakit_turu": null, "son_bakim_km": 45000, "bakim_araligi": 15000}', '{"km": 54000, "durum": "GOREVDE", "marka": "Renault", "model": "Master", "plaka": "06 BTK 201", "tip_id": 2, "arac_id": 9, "garaj_id": 3, "model_yili": 2022, "yakit_turu": "MOTORIN", "son_bakim_km": 45000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (185, 'arac', 'UPDATE', 11, '{"km": 12400, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BLG 103", "tip_id": 1, "arac_id": 11, "garaj_id": 1, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 12400, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BLG 103", "tip_id": 1, "arac_id": 11, "garaj_id": 1, "model_yili": 2024, "yakit_turu": "ELEKTRIK", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (186, 'arac', 'UPDATE', 13, '{"km": 4100, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 104", "tip_id": 1, "arac_id": 13, "garaj_id": 2, "model_yili": 2025, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 4100, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 104", "tip_id": 1, "arac_id": 13, "garaj_id": 2, "model_yili": 2025, "yakit_turu": "ELEKTRIK", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (187, 'arac', 'UPDATE', 15, '{"km": 2500, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BTK 104", "tip_id": 1, "arac_id": 15, "garaj_id": 3, "model_yili": 2025, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 2500, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BTK 104", "tip_id": 1, "arac_id": 15, "garaj_id": 3, "model_yili": 2025, "yakit_turu": "ELEKTRIK", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (188, 'arac', 'UPDATE', 16, '{"km": 14300, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 105", "tip_id": 1, "arac_id": 16, "garaj_id": 3, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 14300, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 105", "tip_id": 1, "arac_id": 16, "garaj_id": 3, "model_yili": 2024, "yakit_turu": "MOTORIN", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (189, 'arac', 'UPDATE', 20, '{"km": 11200, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 106", "tip_id": 1, "arac_id": 20, "garaj_id": 2, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 11200, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 106", "tip_id": 1, "arac_id": 20, "garaj_id": 2, "model_yili": 2024, "yakit_turu": "ELEKTRIK", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (190, 'arac', 'UPDATE', 22, '{"km": 9800, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 105", "tip_id": 1, "arac_id": 22, "garaj_id": 1, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 9800, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 105", "tip_id": 1, "arac_id": 22, "garaj_id": 1, "model_yili": 2024, "yakit_turu": "MOTORIN", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (191, 'arac', 'UPDATE', 23, '{"km": 5600, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 203", "tip_id": 2, "arac_id": 23, "garaj_id": 2, "model_yili": 2025, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 5600, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 203", "tip_id": 2, "arac_id": 23, "garaj_id": 2, "model_yili": 2025, "yakit_turu": "MOTORIN", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (192, 'arac', 'UPDATE', 25, '{"km": 3100, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BLG 106", "tip_id": 1, "arac_id": 25, "garaj_id": 1, "model_yili": 2025, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 3100, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BLG 106", "tip_id": 1, "arac_id": 25, "garaj_id": 1, "model_yili": 2025, "yakit_turu": "ELEKTRIK", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (193, 'arac', 'UPDATE', 27, '{"km": 1900, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BTK 106", "tip_id": 1, "arac_id": 27, "garaj_id": 3, "model_yili": 2025, "yakit_turu": null, "son_bakim_km": 0, "bakim_araligi": 15000}', '{"km": 1900, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 BTK 106", "tip_id": 1, "arac_id": 27, "garaj_id": 3, "model_yili": 2025, "yakit_turu": "ELEKTRIK", "son_bakim_km": 0, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (194, 'arac', 'UPDATE', 17, '{"km": 26800, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 105", "tip_id": 1, "arac_id": 17, "garaj_id": 2, "model_yili": 2023, "yakit_turu": null, "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 26800, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 105", "tip_id": 1, "arac_id": 17, "garaj_id": 2, "model_yili": 2023, "yakit_turu": "MOTORIN", "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (195, 'arac', 'UPDATE', 18, '{"km": 82600, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BTK 202", "tip_id": 2, "arac_id": 18, "garaj_id": 3, "model_yili": 2021, "yakit_turu": null, "son_bakim_km": 75000, "bakim_araligi": 15000}', '{"km": 82600, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BTK 202", "tip_id": 2, "arac_id": 18, "garaj_id": 3, "model_yili": 2021, "yakit_turu": "MOTORIN", "son_bakim_km": 75000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (196, 'arac', 'UPDATE', 19, '{"km": 17300, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BLG 203", "tip_id": 2, "arac_id": 19, "garaj_id": 1, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 17300, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BLG 203", "tip_id": 2, "arac_id": 19, "garaj_id": 1, "model_yili": 2024, "yakit_turu": "MOTORIN", "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (197, 'arac', 'UPDATE', 21, '{"km": 41700, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BLG 202", "tip_id": 2, "arac_id": 21, "garaj_id": 1, "model_yili": 2023, "yakit_turu": null, "son_bakim_km": 30000, "bakim_araligi": 15000}', '{"km": 41700, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BLG 202", "tip_id": 2, "arac_id": 21, "garaj_id": 1, "model_yili": 2023, "yakit_turu": "MOTORIN", "son_bakim_km": 30000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (198, 'arac', 'UPDATE', 24, '{"km": 52400, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 107", "tip_id": 1, "arac_id": 24, "garaj_id": 1, "model_yili": 2021, "yakit_turu": null, "son_bakim_km": 45000, "bakim_araligi": 15000}', '{"km": 52400, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 107", "tip_id": 1, "arac_id": 24, "garaj_id": 1, "model_yili": 2021, "yakit_turu": "MOTORIN", "son_bakim_km": 45000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (199, 'arac', 'UPDATE', 26, '{"km": 23800, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BTK 203", "tip_id": 2, "arac_id": 26, "garaj_id": 3, "model_yili": 2024, "yakit_turu": null, "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 23800, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 BTK 203", "tip_id": 2, "arac_id": 26, "garaj_id": 3, "model_yili": 2024, "yakit_turu": "MOTORIN", "son_bakim_km": 15000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (200, 'arac', 'UPDATE', 28, '{"km": 67500, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 202", "tip_id": 2, "arac_id": 28, "garaj_id": 2, "model_yili": 2022, "yakit_turu": null, "son_bakim_km": 60000, "bakim_araligi": 15000}', '{"km": 67500, "durum": "MUSAIT", "marka": "Renault", "model": "Master", "plaka": "06 MTP 202", "tip_id": 2, "arac_id": 28, "garaj_id": 2, "model_yili": 2022, "yakit_turu": "MOTORIN", "son_bakim_km": 60000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (201, 'arac', 'UPDATE', 29, '{"km": 74100, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 107", "tip_id": 1, "arac_id": 29, "garaj_id": 3, "model_yili": 2020, "yakit_turu": null, "son_bakim_km": 60000, "bakim_araligi": 15000}', '{"km": 74100, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BTK 107", "tip_id": 1, "arac_id": 29, "garaj_id": 3, "model_yili": 2020, "yakit_turu": "MOTORIN", "son_bakim_km": 60000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (202, 'arac', 'UPDATE', 30, '{"km": 38900, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 107", "tip_id": 1, "arac_id": 30, "garaj_id": 2, "model_yili": 2022, "yakit_turu": null, "son_bakim_km": 30000, "bakim_araligi": 15000}', '{"km": 38900, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 MTP 107", "tip_id": 1, "arac_id": 30, "garaj_id": 2, "model_yili": 2022, "yakit_turu": "MOTORIN", "son_bakim_km": 30000, "bakim_araligi": 15000}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (203, 'masraf', 'UPDATE', 1, '{"tur": "YAKIT", "litre": 28.50, "tarih": "2026-12-07T22:09:13.412786", "tutar": 1250.00, "alim_km": null, "arac_id": 5, "aciklama": "Havalimanı dönüşü yakıt", "giren_id": null, "gorev_id": 2, "istasyon": null, "fatura_no": null, "masraf_id": 1, "yakit_turu": null, "birim_fiyat": null, "odeme_sekli": null}', '{"tur": "YAKIT", "litre": 28.50, "tarih": "2026-12-07T22:09:13.412786", "tutar": 1250.00, "alim_km": null, "arac_id": 5, "aciklama": "Havalimanı dönüşü yakıt", "giren_id": null, "gorev_id": 2, "istasyon": "Belirtilmemiş", "fatura_no": "ESKI-1", "masraf_id": 1, "yakit_turu": "ELEKTRIK", "birim_fiyat": 43.86, "odeme_sekli": null}', NULL, '2026-12-09 18:03:43.784409');
INSERT INTO public.denetim_log VALUES (204, 'arac', 'UPDATE', 1, '{"km": 45210, "durum": "MUSAIT", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 101", "tip_id": 1, "arac_id": 1, "garaj_id": 1, "model_yili": 2022, "yakit_turu": "MOTORIN", "son_bakim_km": 45000, "bakim_araligi": 15000}', '{"km": 45210, "durum": "GOREVDE", "marka": "Fiat", "model": "Egea", "plaka": "06 BLG 101", "tip_id": 1, "arac_id": 1, "garaj_id": 1, "model_yili": 2022, "yakit_turu": "MOTORIN", "son_bakim_km": 45000, "bakim_araligi": 15000}', 2, '2026-12-09 19:38:25.207413');
INSERT INTO public.denetim_log VALUES (205, 'sofor', 'UPDATE', 8, '{"durum": "MUSAIT", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": 24, "ehliyet_sinifi": "B"}', '{"durum": "GOREVDE", "telefon": "0555 000 00 09", "ad_soyad": "Burak Polat", "garaj_id": 1, "sofor_id": 8, "kullanici_id": 24, "ehliyet_sinifi": "B"}', 2, '2026-12-09 19:38:25.207413');
INSERT INTO public.denetim_log VALUES (237, 'arac', 'UPDATE', 5, '{"km": 15180, "durum": "MUSAIT", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 101", "tip_id": 1, "arac_id": 5, "garaj_id": 2, "model_yili": 2024, "yakit_turu": "ELEKTRIK", "son_bakim_km": 15000, "bakim_araligi": 15000}', '{"km": 15180, "durum": "GOREVDE", "marka": "Togg", "model": "T10X", "plaka": "06 MTP 101", "tip_id": 1, "arac_id": 5, "garaj_id": 2, "model_yili": 2024, "yakit_turu": "ELEKTRIK", "son_bakim_km": 15000, "bakim_araligi": 15000}', 3, '2026-12-09 19:53:08.958594');
INSERT INTO public.denetim_log VALUES (238, 'sofor', 'UPDATE', 29, '{"durum": "MUSAIT", "telefon": "0555 000 00 29", "ad_soyad": "Volkan Sevim", "garaj_id": 2, "sofor_id": 29, "kullanici_id": 47, "ehliyet_sinifi": "B"}', '{"durum": "GOREVDE", "telefon": "0555 000 00 29", "ad_soyad": "Volkan Sevim", "garaj_id": 2, "sofor_id": 29, "kullanici_id": 47, "ehliyet_sinifi": "B"}', 3, '2026-12-09 19:53:08.958594');


--
-- Data for Name: garaj; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.garaj VALUES (2, 'MİTHATPAŞA', 'Mithatpaşa Cd., Çankaya / ANKARA', '0312 000 00 02', 30);
INSERT INTO public.garaj VALUES (3, 'BATIKENT', 'Batıkent, Yenimahalle / ANKARA', '0312 000 00 03', 35);
INSERT INTO public.garaj VALUES (1, 'BALGAT GARAJ', 'Balgat, Çankaya / ANKARA', '0312 000 00 01', 40);


--
-- Data for Name: gorevlendirme; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.gorevlendirme VALUES (1, 3, 9, 12, 4, '2026-12-07 19:35:36.461487', 1, 54000, NULL, NULL, NULL);
INSERT INTO public.gorevlendirme VALUES (2, 4, 5, 4, 3, '2026-12-07 19:35:36.461487', 5, 15000, 15180, '2026-12-07 19:35:36.461487', NULL);
INSERT INTO public.gorevlendirme VALUES (38, 7, 5, 29, 3, '2026-12-09 19:53:08.958594', 2, 15180, NULL, NULL, NULL);
INSERT INTO public.gorevlendirme VALUES (4, 1, 3, 13, 2, '2026-12-08 19:20:04.965768', 2, 88400, 88500, '2026-12-09 17:50:01.407083', NULL);
INSERT INTO public.gorevlendirme VALUES (3, 2, 3, 1, 1, '2026-12-07 21:50:23.673782', 3, 88400, NULL, NULL, NULL);
INSERT INTO public.gorevlendirme VALUES (5, 8, 1, 8, 2, '2026-12-09 19:38:25.207413', 7, 45210, NULL, NULL, NULL);


--
-- Data for Name: kullanici; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.kullanici VALUES (6, 'personel2', '$2a$06$CLDac0fA19aL/u4OO5QviuZIagIf3KiNsqZIbwfoHmQHmQKpgYMxG', 'Mehmet Demir', 'mehmet@ornek.local', 3, NULL, 3, true, NULL, '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (8, 'sofor2', '$2a$06$19D17tFfoQmsuqf.AuZmH.YeWp5MaemLOrW58HbiK0vsgHZrGmmHm', 'Hasan Çelik', NULL, 4, 3, NULL, true, NULL, '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (9, 'personel3', '$2a$06$h5rPGEriXEF9QNetIK5aGehgXvkFQ2TXZ2o6ntzs1MYH/1xTP1aEm', 'Zeynep Kara', 'zeynep@ornek.local', 3, NULL, 2, true, NULL, '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (10, 'personel4', '$2a$06$zzcbxc5LCk4KkNvJbv8PHugnkTu0xbVoFKQozNkrU3l4CJ8EcuT9G', 'Emre Şimşek', 'emre@ornek.local', 3, NULL, 4, true, NULL, '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (11, 'personel5', '$2a$06$o1t1g0DIk.B7KmhkZIay9eun2y2gLJg99NF71WqMvEoOeMm5S2AH6', 'Elif Aydemir', 'elif@ornek.local', 3, NULL, 1, true, NULL, '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (12, 'personel6', '$2a$06$JSPhal/UoncgWriFPc2GnO/CtUPUOP7ulTcT4k7d1ag6tcRC5QSaO', 'Can Özdemir', 'can@ornek.local', 3, NULL, 3, true, NULL, '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (14, 'personel8', '$2a$06$jZVmmVL43trOGqrlB5XnfuL0Te6wDqj1i6rQ9pMhnb/4xxzlI.OLO', 'Murat Ateş', 'murat@ornek.local', 3, NULL, 4, true, NULL, '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (15, 'personel9', '$2a$06$4uzFEHaYksIDqLf9TfdJ5O4x..9s6/wJNK5MJ6714OqkXtJgbGfNG', 'Selin Güneş', 'selin@ornek.local', 3, NULL, 1, true, NULL, '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (16, 'personel10', '$2a$06$426O90R2lLLa5GNHtYq0Juz0aOofwUFAdqHeaBV.N1MlmnaEmMzly', 'Hakan Bulut', 'hakan@ornek.local', 3, NULL, 3, true, NULL, '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (13, 'personel7', '$2a$06$7DmIbsATQZ0obP9v3Rvz7upLDmZzgl/45cKk/DS9IVdSEdryZC0Bm', 'Fatma Koç', 'fatma@ornek.local', 3, NULL, 2, true, '2026-12-07 21:55:19.192263', '2026-12-07 21:53:54.899166', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (27, 'sofor9', '$2a$06$LiomvwiAfrxAMyacip1d.e3CrcBO4FLM4st6OfPyAUj/vQaal0YDK', 'Mustafa Erdem', NULL, 4, 2, NULL, true, '2026-12-07 22:32:05.07968', '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (19, 'amir3', '$2a$06$MB.PqR6M2Y8zDJaHltQw1e3wpXFGMexrcBh0X/tLjEQlwyMyMVD5O', 'Levent Eren', 'levent@ornek.local', 5, NULL, 3, true, NULL, '2026-12-07 22:09:13.412786', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (20, 'amir4', '$2a$06$5MBpUj2NBP7Jsn1Jss/HguoVhubmKQ5SKAyuUVHa3mKdyXmqV291y', 'Nihan Yurt', 'nihan@ornek.local', 5, NULL, 4, true, NULL, '2026-12-07 22:09:13.412786', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (21, 'sofor3', '$2a$06$RXim/0OXGvnP0NndlSqdvulnC/a5jR.hme30CEPWDsSW5TOVdI1NS', 'Veli Şahin', NULL, 4, 1, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (22, 'sofor4', '$2a$06$NMnbGBcJk9iwgj0jbVz3kOCJmo3eYB2nrEamt3Dgzz334paP2Thwm', 'Murat Aydın', NULL, 4, 1, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (23, 'sofor5', '$2a$06$2eU5pX2v7H0Mx6KZMqur8e93l4HTv04EEkI7ozR8yBxrpsfRuXHua', 'Serkan Yıldız', NULL, 4, 1, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (24, 'sofor6', '$2a$06$6PY0wP6blAMM8aRLjEVN/.NibEunnzn9T060TvtEjW.1K.D4k9rEW', 'Burak Polat', NULL, 4, 1, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (25, 'sofor7', '$2a$06$6y5nouewmLEfglmR5otcPez5RBlfEYbMOOj32ccP9dGH6gyWFwd8G', 'Kemal Öztürk', NULL, 4, 2, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (26, 'sofor8', '$2a$06$X4n4n9D3mfnV6KLpKAP/PuEdHVTQTbjeImUV/0v5zygHrwfJCztbq', 'Osman Arslan', NULL, 4, 2, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (28, 'sofor10', '$2a$06$QmL2bh6su7vNUnsipL/viO/rNsFfRd2ozigpZSk3xJqNHQPGbYxVW', 'İbrahim Kurt', NULL, 4, 2, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (29, 'sofor11', '$2a$06$dxMSn1jA82OkU1E0SrL4mO73bmUJJnh3B.YAIfs7yO3p2FYuOefIy', 'Yusuf Aksoy', NULL, 4, 2, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (30, 'sofor12', '$2a$06$nxMGHh6TvK0EmM8z5Kv4yOzhg5fgreNners2xWw58p41pghQMSCnS', 'Emre Koç', NULL, 4, 3, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (31, 'sofor13', '$2a$06$q4U3AAvrlGuOSRhR.6JvIudo4ushUryIgdTJSsHTUcXDtthq5srxe', 'Ahmet Doğan', NULL, 4, 3, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (32, 'sofor14', '$2a$06$Bg0foC8Vg2baGakO0BDeoOft8idV.XtKkAq4OtR1/G3qZhOWQDhH.', 'Cem Kılıç', NULL, 4, 3, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (33, 'sofor15', '$2a$06$Cp7x24n7nBmXvlxugqgQAuf7YqOizwD6FHy5U2OU1vytoAD4PTD6a', 'Okan Uçar', NULL, 4, 3, NULL, true, NULL, '2026-12-07 22:26:46.147379', false, '2026-12-07 22:26:46.147379', 0, NULL);
INSERT INTO public.kullanici VALUES (7, 'sofor1', '$2a$06$b5azwso5An2fHNtDVijDKOuJSn8HwB27KPUBP8UbUmSkWXwkGeT.6', 'Ali Kaya', NULL, 4, 1, NULL, true, '2026-12-09 17:12:35.365318', '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (1, 'admin', '$2a$06$Qj9gewuFufcFL3iCCZDcOuFAcsttYMmlc65z1vB9KilCtiWddZ5Yy', 'Tuncay Er', 'admin@ornek.local', 1, NULL, NULL, true, '2026-12-09 17:50:27.000848', '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (4, 'batikent', '$2a$06$cGQ07w1m6UNUpgujK4/U4OFDmB3vjG7TduAH8Enps4PHAw9G0gDjO', 'Orhan Demirtaş', 'batikent@ornek.local', 2, 3, NULL, true, NULL, '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (17, 'amir1', '$2a$06$HFgzoE5fRb4.nbOSTdJ0L.9nHHh7IS7u8KxHFaOByStka7id7CZga', 'Kerem Aksu', 'kerem@ornek.local', 5, NULL, 1, true, '2026-12-09 17:28:01.834885', '2026-12-07 22:09:13.412786', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (34, 'sofor16', '$2a$06$80oNn9JmcBHlFZKyH/yCUuXjs7awGAJrLmdREJZFeiGsFo7OYwn8q', 'Erkan Toprak', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (5, 'personel1', '$2a$06$cXsIHHqMmxk5WWx8GKXmk.5RmbSbPaaNRRp7lqlfg1lgc6.Ddxpqu', 'Ayşe Yılmaz', 'ayse@ornek.local', 3, NULL, 1, true, '2026-12-09 17:28:01.930856', '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (2, 'balgat', '$2a$06$ivR0g8xh8Jh2edFr50cT4..0wENPwUOXyUXyNJLtp.Whrjx0ocS9m', 'Serdar Kaplan', 'balgat@ornek.local', 2, 1, NULL, true, '2026-12-09 19:52:40.791814', '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (35, 'sofor17', '$2a$06$n5UQTf123l6y8HnQaExncOmrjWR4zUzZAW5MLvC1rOcAinFDqGFza', 'Fikret Uslu', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (18, 'amir2', '$2a$06$DDnOAOWb8FubHv2/S2e/peHjNHHO4YuDyBEsLyQ0xabh8.6I8e2kq', 'Derya Tan', 'derya@ornek.local', 5, NULL, 2, true, '2026-12-08 19:19:26.78704', '2026-12-07 22:09:13.412786', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (36, 'sofor18', '$2a$06$iXJDonLRw1HgRDP79xmu2eTYtBrNvsWgG1tQQ2IWL8BvLwAkaQGBy', 'Gökhan Sarı', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (3, 'mithatpasa', '$2a$06$H2MPzQSdvxmZWFgCXfA6U.MySbSf7edZsYFBekcOxo6iGLjj6XNsm', 'Gülay Ekinci', 'mithatpasa@ornek.local', 2, 2, NULL, true, '2026-12-09 19:52:52.718677', '2026-12-07 19:35:36.461487', false, '2026-12-07 22:09:13.412786', 0, NULL);
INSERT INTO public.kullanici VALUES (37, 'sofor19', '$2a$06$6JSameNdp6ViO0d2DhiWB.QwSyOjbrPPBnh30ipdK3V0qRPU5Iuky', 'Halil Duman', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (38, 'sofor20', '$2a$06$SSbS59cB54bNWnJNdwFc/eMARL3v3DwDn71TltIGihnfO1ZqpKSXO', 'Kadir Bozkurt', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (39, 'sofor21', '$2a$06$ghn..6fHdl8t/27JVPp8LO76/nFs54ky4JEmDBy88EASDkoR9nGrG', 'Lütfi Ay', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (40, 'sofor22', '$2a$06$Wqk6pOHgKEhxTdlhBoeTQ.2SxfWzAnm0gqIehIk.ZIxDAfyGYNE96', 'Mert Karakaya', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (41, 'sofor23', '$2a$06$6NumLNxXCrm0vRrpyS.gGesWejcYSK8m5uFfEfekraRJTBmSaNT9C', 'Nurettin Polater', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (42, 'sofor24', '$2a$06$YKYcpbRDdlT7G.BjLxR2Ne0R4PzzbgCvdbD5HOvgPiSup.xahGzH.', 'Recai Tunç', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (43, 'sofor25', '$2a$06$W.8KPHGSfi6zZlZBxBpKh.zcPCgHYBN2pi9pwRpVWVr/izYKuHWg6', 'Taner Işık', NULL, 4, 1, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (44, 'sofor26', '$2a$06$hKaPHdzJR.EkWuwTjoMNyevNTcxxn7PvMf1wQLsNeG5qrk1BfIGDa', 'Sadık Yavuz', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (45, 'sofor27', '$2a$06$xg8/jTHge7MESKyJT.4dM.aauMYLcbHeA08tNjcU6t3tM2JJb5jda', 'Tarık Önal', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (46, 'sofor28', '$2a$06$OCSQmt8IHGdMdxLFAsDR7OSXJKeVOMzuKLWIf4s0CcYfTAc3z5EXm', 'Umut Kalkan', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (47, 'sofor29', '$2a$06$ykN.jLeJEQlAN3hPgF2N9OoIfPcPgRZ8jGwPWoLlo4Ch9c0k3an1u', 'Volkan Sevim', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (48, 'sofor30', '$2a$06$r331D.2i0zHaYknNRHNJFeqwF.X7UGmm3X29A1jmDu8ApW7wAQTOy', 'Yasin Akgül', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (49, 'sofor31', '$2a$06$lMgXip63UELS8DxfJ5mJkeVe5ZGpclS0W6.plLp6isjm4GNezoIJK', 'Zafer Korkmaz', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (50, 'sofor32', '$2a$06$NczefbWyNPTOjTyMHOh.puGJapuWzQneMBl1BOIvNHYh4ajFHBPQO', 'Bülent Ergin', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (51, 'sofor33', '$2a$06$VStRy6pDDd3Iow.rPrQY1eLKL4iLL743HwQDEQ84/JBAYKCR7VdEu', 'Cengiz Turan', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (52, 'sofor34', '$2a$06$UGzq6X5Owu9HyAlidnAi..G01E/uOVUAGfgpyLi.khosLmcDDhogW', 'Dursun Akın', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (53, 'sofor35', '$2a$06$.41kl82DDV82lyQIjov91.cPuTyStbGa0f5NG/nJi6XNc6u/kNx.u', 'Ercan Baysal', NULL, 4, 2, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (54, 'sofor36', '$2a$06$sdlMhYD3iVWnAbd.Y1bXkeNYsgTqelOB50UalC9r7kYMu.eALKzMy', 'Ferhat Gül', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (55, 'sofor37', '$2a$06$NfVy3HWoxLt2f.5ooxnHguJL8r6UfDajS0nRFSUtnwis.0l4KgNue', 'Gürsel Tekin', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (56, 'sofor38', '$2a$06$i/cvhK1Me3NAq5pDzw.7TeEjdvcbibibafsJQN7SA/cPuaBSoYw4m', 'Hüseyin Aslan', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (57, 'sofor39', '$2a$06$eDlypEJRhYq1Q8I7GjOhIulHrv7vZLJW4wDGWJ1MgdWGZq/Qr8My6', 'İsmail Bayrak', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (58, 'sofor40', '$2a$06$P9chbcJllUqZyuzPqPVtPu2aC39E8BJA/5zqn.MJaZHECiAOGc/8W', 'Kaan Yücel', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (59, 'sofor41', '$2a$06$qcRaJs1Zn3kHRlDD9fYYTOGklL.Qs5wxtmvn98ZZfYSQWZ4N7IlI.', 'Melih Oral', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (60, 'sofor42', '$2a$06$jdkr4Pcscq5Hkg7XydJdzesNDdwEl6IcEZ0d3uoypSqG.u3vQDbEa', 'Necati Sezer', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (61, 'sofor43', '$2a$06$vA2Xr6/LapAPFiYxUDhbPuODrNfT5/8WYzJgYQPD8cqs.C3Dtd8h.', 'Orçun Bilgin', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (62, 'sofor44', '$2a$06$Wu1FpiqlaeAm9aNZPKeeduzkYipHyNXnnY3X.7076numVmYk4cLkG', 'Rıza Coşkun', NULL, 4, 3, NULL, true, NULL, '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);
INSERT INTO public.kullanici VALUES (63, 'sofor45', '$2a$06$DfL1UDqxDziKPho.gYzQ3.8eNZv7AuqEskgRO2zFIRklUhTRmZzSW', 'Sinan Ertaş', NULL, 4, 3, NULL, true, '2026-12-09 17:28:02.022012', '2026-12-09 17:27:54.300372', false, '2026-12-09 17:27:54.300372', 0, NULL);


--
-- Data for Name: masraf; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.masraf VALUES (2, 5, 2, 'OTOYOL', 85.00, NULL, '2026-12-07 22:09:13.412786', 'Esenboğa otoyolu', NULL, NULL, NULL);
INSERT INTO public.masraf VALUES (1, 5, 2, 'YAKIT', 1250.00, 28.50, '2026-12-07 22:09:13.412786', 'Havalimanı dönüşü yakıt', NULL, 'ELEKTRIK', 'ESKI-1');


--
-- Data for Name: rol; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.rol VALUES (1, 'ADMIN', 'Sistem Yöneticisi');
INSERT INTO public.rol VALUES (2, 'GARAJ', 'Garaj Yetkilisi (Şoför Yönlendirme)');
INSERT INTO public.rol VALUES (3, 'TALEP', 'Talep Eden Personel');
INSERT INTO public.rol VALUES (4, 'SOFOR', 'Şoför');
INSERT INTO public.rol VALUES (5, 'AMIR', 'Birim Amiri (Talep Ön Onayı)');


--
-- Data for Name: rutin_talep; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.rutin_talep VALUES (1, 1, 2, 1, 'BALGAT GARAJ', 'ŞAŞMAZ SANAYİ', '19:30:00', NULL, '2026-12-09', '2026-12-09', 2, 'RUTİN KONTROL', true, '2026-12-09 19:20:30.006886');


--
-- Data for Name: sofor; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.sofor VALUES (29, 'Volkan Sevim', '0555 000 00 29', 'B', 2, 47, 'GOREVDE');
INSERT INTO public.sofor VALUES (1, 'Ali Kaya', '0555 000 00 01', 'D', 1, 7, 'GOREVDE');
INSERT INTO public.sofor VALUES (2, 'Veli Şahin', '0555 000 00 02', 'B', 1, 21, 'MUSAIT');
INSERT INTO public.sofor VALUES (3, 'Murat Aydın', '0555 000 00 03', 'D', 1, 22, 'IZINLI');
INSERT INTO public.sofor VALUES (5, 'Osman Arslan', '0555 000 00 05', 'D', 2, 26, 'MUSAIT');
INSERT INTO public.sofor VALUES (7, 'Emre Koç', '0555 000 00 07', 'B', 3, 30, 'MUSAIT');
INSERT INTO public.sofor VALUES (4, 'Kemal Öztürk', '0555 000 00 04', 'B', 2, 25, 'MUSAIT');
INSERT INTO public.sofor VALUES (9, 'Yusuf Aksoy', '0555 000 00 12', 'B', 2, 29, 'MUSAIT');
INSERT INTO public.sofor VALUES (10, 'Mustafa Erdem', '0555 000 00 10', 'D', 2, 27, 'MUSAIT');
INSERT INTO public.sofor VALUES (11, 'İbrahim Kurt', '0555 000 00 11', 'B', 2, 28, 'MUSAIT');
INSERT INTO public.sofor VALUES (14, 'Ahmet Doğan', '0555 000 00 13', 'D', 3, 31, 'MUSAIT');
INSERT INTO public.sofor VALUES (15, 'Cem Kılıç', '0555 000 00 14', 'B', 3, 32, 'MUSAIT');
INSERT INTO public.sofor VALUES (12, 'Okan Uçar', '0555 000 00 15', 'D', 3, 33, 'GOREVDE');
INSERT INTO public.sofor VALUES (6, 'Hasan Çelik', '0555 000 00 06', 'C', 3, 8, 'MUSAIT');
INSERT INTO public.sofor VALUES (16, 'Erkan Toprak', '0555 000 00 16', 'D', 1, 34, 'MUSAIT');
INSERT INTO public.sofor VALUES (17, 'Fikret Uslu', '0555 000 00 17', 'D', 1, 35, 'MUSAIT');
INSERT INTO public.sofor VALUES (18, 'Gökhan Sarı', '0555 000 00 18', 'B', 1, 36, 'MUSAIT');
INSERT INTO public.sofor VALUES (19, 'Halil Duman', '0555 000 00 19', 'D', 1, 37, 'MUSAIT');
INSERT INTO public.sofor VALUES (20, 'Kadir Bozkurt', '0555 000 00 20', 'B', 1, 38, 'MUSAIT');
INSERT INTO public.sofor VALUES (21, 'Lütfi Ay', '0555 000 00 21', 'B', 1, 39, 'MUSAIT');
INSERT INTO public.sofor VALUES (22, 'Mert Karakaya', '0555 000 00 22', 'D', 1, 40, 'MUSAIT');
INSERT INTO public.sofor VALUES (23, 'Nurettin Polater', '0555 000 00 23', 'B', 1, 41, 'MUSAIT');
INSERT INTO public.sofor VALUES (24, 'Recai Tunç', '0555 000 00 24', 'D1', 1, 42, 'MUSAIT');
INSERT INTO public.sofor VALUES (25, 'Taner Işık', '0555 000 00 25', 'B', 1, 43, 'MUSAIT');
INSERT INTO public.sofor VALUES (26, 'Sadık Yavuz', '0555 000 00 26', 'D', 2, 44, 'MUSAIT');
INSERT INTO public.sofor VALUES (27, 'Tarık Önal', '0555 000 00 27', 'B', 2, 45, 'MUSAIT');
INSERT INTO public.sofor VALUES (28, 'Umut Kalkan', '0555 000 00 28', 'D', 2, 46, 'MUSAIT');
INSERT INTO public.sofor VALUES (30, 'Yasin Akgül', '0555 000 00 30', 'D1', 2, 48, 'MUSAIT');
INSERT INTO public.sofor VALUES (31, 'Zafer Korkmaz', '0555 000 00 31', 'B', 2, 49, 'MUSAIT');
INSERT INTO public.sofor VALUES (32, 'Bülent Ergin', '0555 000 00 32', 'D', 2, 50, 'MUSAIT');
INSERT INTO public.sofor VALUES (33, 'Cengiz Turan', '0555 000 00 33', 'B', 2, 51, 'MUSAIT');
INSERT INTO public.sofor VALUES (34, 'Dursun Akın', '0555 000 00 34', 'D', 2, 52, 'MUSAIT');
INSERT INTO public.sofor VALUES (35, 'Ercan Baysal', '0555 000 00 35', 'B', 2, 53, 'MUSAIT');
INSERT INTO public.sofor VALUES (36, 'Ferhat Gül', '0555 000 00 36', 'D', 3, 54, 'MUSAIT');
INSERT INTO public.sofor VALUES (37, 'Gürsel Tekin', '0555 000 00 37', 'B', 3, 55, 'MUSAIT');
INSERT INTO public.sofor VALUES (38, 'Hüseyin Aslan', '0555 000 00 38', 'D', 3, 56, 'MUSAIT');
INSERT INTO public.sofor VALUES (39, 'İsmail Bayrak', '0555 000 00 39', 'B', 3, 57, 'MUSAIT');
INSERT INTO public.sofor VALUES (40, 'Kaan Yücel', '0555 000 00 40', 'D', 3, 58, 'MUSAIT');
INSERT INTO public.sofor VALUES (41, 'Melih Oral', '0555 000 00 41', 'C', 3, 59, 'MUSAIT');
INSERT INTO public.sofor VALUES (42, 'Necati Sezer', '0555 000 00 42', 'D', 3, 60, 'MUSAIT');
INSERT INTO public.sofor VALUES (43, 'Orçun Bilgin', '0555 000 00 43', 'B', 3, 61, 'MUSAIT');
INSERT INTO public.sofor VALUES (44, 'Rıza Coşkun', '0555 000 00 44', 'D', 3, 62, 'MUSAIT');
INSERT INTO public.sofor VALUES (45, 'Sinan Ertaş', '0555 000 00 45', 'B', 3, 63, 'MUSAIT');
INSERT INTO public.sofor VALUES (13, 'Serkan Yıldız', '0555 000 00 08', 'D', 1, 23, 'MUSAIT');
INSERT INTO public.sofor VALUES (8, 'Burak Polat', '0555 000 00 09', 'B', 1, 24, 'GOREVDE');


--
-- Data for Name: talep; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.talep VALUES (4, '0004', 6, 2, 1, 'Fen İşleri', 'Esenboğa Havalimanı', '2026-12-05 19:35:36.461487', '2026-12-05 22:35:36.461487', 1, 'Misafir karşılama', 'KAPATILDI', NULL, '2026-12-07 19:35:36.461487', '2026-12-07 19:35:36.461487', NULL, NULL, NULL, NULL);
INSERT INTO public.talep VALUES (5, '0005', 5, 2, 1, 'Genel Müdürlük', 'Kızılay', '2026-12-06 19:35:36.461487', NULL, 1, 'Toplantı', 'IPTAL', 'Toplantı ertelendi', '2026-12-07 19:35:36.461487', '2026-12-07 19:35:36.461487', NULL, NULL, NULL, NULL);
INSERT INTO public.talep VALUES (2, '0002', 5, 1, 2, 'Genel Müdürlük', 'Gölbaşı Kampüsü', '2026-12-09 19:35:36.461487', '2026-12-10 01:35:36.461487', 9, 'Eğitim katılımı', 'ONAYLANDI', NULL, '2026-12-07 19:35:36.461487', '2026-12-07 21:50:23.673782', NULL, NULL, NULL, NULL);
INSERT INTO public.talep VALUES (3, '0003', 6, 3, 1, 'Fen İşleri Deposu', 'Sincan Şantiyesi', '2026-12-07 22:35:36.461487', '2026-12-08 03:35:36.461487', 2, 'Malzeme taşıma', 'ONAYLANDI', NULL, '2026-12-07 19:35:36.461487', '2026-12-07 19:35:36.461487', NULL, NULL, NULL, NULL);
INSERT INTO public.talep VALUES (6, '0006', 12, 3, 2, 'Fen İşleri', 'Etimesgut Şantiyesi', '2026-12-09 22:09:13.412786', '2026-12-10 06:09:13.412786', 8, 'Ekip sevkiyatı', 'AMIR_BEKLIYOR', NULL, '2026-12-07 22:09:13.412786', '2026-12-07 22:09:13.412786', NULL, NULL, NULL, NULL);
INSERT INTO public.talep VALUES (1, '0001', 5, 1, 1, 'Genel Müdürlük', 'Ankara Adliyesi', '2026-12-08 19:35:36.461487', '2026-12-08 23:35:36.461487', 2, 'Dosya teslimi', 'KAPATILDI', NULL, '2026-12-07 19:35:36.461487', '2026-12-09 17:50:01.407083', NULL, NULL, NULL, NULL);
INSERT INTO public.talep VALUES (8, '0008', 2, 1, 1, 'BALGAT GARAJ', 'ŞAŞMAZ SANAYİ', '2026-12-09 19:30:00', NULL, 2, 'RUTİN KONTROL', 'ONAYLANDI', NULL, '2026-12-09 19:20:30.006886', '2026-12-09 19:38:25.207413', NULL, NULL, NULL, 1);
INSERT INTO public.talep VALUES (7, '0007', 9, 2, 1, 'İnsan Kaynakları', 'Çankaya Belediyesi', '2026-12-09 00:09:13.412786', '2026-12-09 03:09:13.412786', 3, 'Saha denetimi ziyareti', 'ONAYLANDI', NULL, '2026-12-07 22:09:13.412786', '2026-12-09 19:53:08.958594', 18, '2026-12-07 22:34:14.463311', NULL, NULL);


--
-- Data for Name: talep_hareket; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.talep_hareket VALUES (1, 1, NULL, 'BEKLIYOR', 5, 'Talep oluşturuldu', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (2, 1, NULL, 'BEKLIYOR', 5, 'Talep oluşturuldu', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (3, 1, NULL, 'BEKLIYOR', 6, 'Talep oluşturuldu', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (4, 1, NULL, 'BEKLIYOR', 6, 'Talep oluşturuldu', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (5, 1, NULL, 'BEKLIYOR', 5, 'Talep oluşturuldu', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (3, 2, 'BEKLIYOR', 'ONAYLANDI', 4, 'Durum güncellendi', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (4, 2, 'BEKLIYOR', 'ONAYLANDI', 3, 'Durum güncellendi', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (4, 3, 'ONAYLANDI', 'KAPATILDI', 3, 'Durum güncellendi', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (5, 2, 'BEKLIYOR', 'IPTAL', 5, 'Toplantı ertelendi', '2026-12-07 19:35:36.461487');
INSERT INTO public.talep_hareket VALUES (2, 2, 'BEKLIYOR', 'ONAYLANDI', 1, 'Durum güncellendi', '2026-12-07 21:50:23.673782');
INSERT INTO public.talep_hareket VALUES (6, 1, NULL, 'AMIR_BEKLIYOR', 12, 'Talep oluşturuldu', '2026-12-07 22:09:13.412786');
INSERT INTO public.talep_hareket VALUES (7, 1, NULL, 'AMIR_BEKLIYOR', 9, 'Talep oluşturuldu', '2026-12-07 22:09:13.412786');
INSERT INTO public.talep_hareket VALUES (7, 2, 'AMIR_BEKLIYOR', 'BEKLIYOR', 18, 'Birim amiri onayladı, garaja iletildi', '2026-12-07 22:34:14.463311');
INSERT INTO public.talep_hareket VALUES (1, 2, 'BEKLIYOR', 'ONAYLANDI', 2, 'Araç ve şoför atandı', '2026-12-08 19:20:04.965768');
INSERT INTO public.talep_hareket VALUES (1, 3, 'ONAYLANDI', 'ONAYLANDI', 1, 'Şoför değişti: Burak Polat → Serkan Yıldız (ehliyet sınıfı araca uygun değildi)', '2026-12-08 19:24:09.074411');
INSERT INTO public.talep_hareket VALUES (3, 3, 'ONAYLANDI', 'ONAYLANDI', 1, 'Şoför değişti: Hasan Çelik → Okan Uçar (ehliyet sınıfı araca uygun değildi)', '2026-12-08 19:24:09.074411');
INSERT INTO public.talep_hareket VALUES (1, 4, 'ONAYLANDI', 'KAPATILDI', 2, 'Görev tamamlandı', '2026-12-09 17:50:01.407083');
INSERT INTO public.talep_hareket VALUES (8, 1, NULL, 'BEKLIYOR', 2, 'Talep oluşturuldu, garaja iletildi', '2026-12-09 19:20:30.006886');
INSERT INTO public.talep_hareket VALUES (8, 2, 'BEKLIYOR', 'ONAYLANDI', 2, 'Araç ve şoför atandı', '2026-12-09 19:38:25.207413');
INSERT INTO public.talep_hareket VALUES (7, 3, 'BEKLIYOR', 'ONAYLANDI', 3, 'Araç ve şoför atandı', '2026-12-09 19:53:08.958594');


--
-- Data for Name: talep_yolcu; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Name: arac_arac_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.arac_arac_id_seq', 30, true);


--
-- Name: arac_tipi_tip_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.arac_tipi_tip_id_seq', 4, true);


--
-- Name: bakim_bakim_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.bakim_bakim_id_seq', 2, true);


--
-- Name: bildirim_bildirim_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.bildirim_bildirim_id_seq', 105, true);


--
-- Name: birim_birim_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.birim_birim_id_seq', 4, true);


--
-- Name: denetim_log_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.denetim_log_log_id_seq', 238, true);


--
-- Name: garaj_garaj_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.garaj_garaj_id_seq', 3, true);


--
-- Name: gorevlendirme_gorev_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.gorevlendirme_gorev_id_seq', 38, true);


--
-- Name: kullanici_kullanici_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.kullanici_kullanici_id_seq', 63, true);


--
-- Name: masraf_masraf_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.masraf_masraf_id_seq', 2, true);


--
-- Name: rol_rol_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rol_rol_id_seq', 20, true);


--
-- Name: rutin_talep_rutin_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.rutin_talep_rutin_id_seq', 2, true);


--
-- Name: sofor_sofor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sofor_sofor_id_seq', 45, true);


--
-- Name: talep_talep_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.talep_talep_id_seq', 8, true);


--
-- Name: talep_yolcu_yolcu_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.talep_yolcu_yolcu_id_seq', 1, false);


--
-- Name: arac arac_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac
    ADD CONSTRAINT arac_pkey PRIMARY KEY (arac_id);


--
-- Name: arac arac_plaka_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac
    ADD CONSTRAINT arac_plaka_key UNIQUE (plaka);


--
-- Name: arac_tipi arac_tipi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac_tipi
    ADD CONSTRAINT arac_tipi_pkey PRIMARY KEY (tip_id);


--
-- Name: arac_tipi arac_tipi_tip_adi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac_tipi
    ADD CONSTRAINT arac_tipi_tip_adi_key UNIQUE (tip_adi);


--
-- Name: bakim bakim_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bakim
    ADD CONSTRAINT bakim_pkey PRIMARY KEY (bakim_id);


--
-- Name: bildirim bildirim_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bildirim
    ADD CONSTRAINT bildirim_pkey PRIMARY KEY (bildirim_id);


--
-- Name: birim birim_birim_adi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.birim
    ADD CONSTRAINT birim_birim_adi_key UNIQUE (birim_adi);


--
-- Name: birim birim_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.birim
    ADD CONSTRAINT birim_pkey PRIMARY KEY (birim_id);


--
-- Name: denetim_log denetim_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.denetim_log
    ADD CONSTRAINT denetim_log_pkey PRIMARY KEY (log_id);


--
-- Name: garaj garaj_garaj_adi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.garaj
    ADD CONSTRAINT garaj_garaj_adi_key UNIQUE (garaj_adi);


--
-- Name: garaj garaj_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.garaj
    ADD CONSTRAINT garaj_pkey PRIMARY KEY (garaj_id);


--
-- Name: gorevlendirme gorevlendirme_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gorevlendirme
    ADD CONSTRAINT gorevlendirme_pkey PRIMARY KEY (gorev_id);


--
-- Name: gorevlendirme gorevlendirme_talep_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gorevlendirme
    ADD CONSTRAINT gorevlendirme_talep_id_key UNIQUE (talep_id);


--
-- Name: kullanici kullanici_eposta_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_eposta_key UNIQUE (eposta);


--
-- Name: kullanici kullanici_kullanici_adi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_kullanici_adi_key UNIQUE (kullanici_adi);


--
-- Name: kullanici kullanici_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_pkey PRIMARY KEY (kullanici_id);


--
-- Name: masraf masraf_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masraf
    ADD CONSTRAINT masraf_pkey PRIMARY KEY (masraf_id);


--
-- Name: rol rol_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_pkey PRIMARY KEY (rol_id);


--
-- Name: rol rol_rol_kodu_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_rol_kodu_key UNIQUE (rol_kodu);


--
-- Name: rutin_talep rutin_talep_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rutin_talep
    ADD CONSTRAINT rutin_talep_pkey PRIMARY KEY (rutin_id);


--
-- Name: sofor sofor_kullanici_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sofor
    ADD CONSTRAINT sofor_kullanici_id_key UNIQUE (kullanici_id);


--
-- Name: sofor sofor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sofor
    ADD CONSTRAINT sofor_pkey PRIMARY KEY (sofor_id);


--
-- Name: talep_hareket talep_hareket_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_hareket
    ADD CONSTRAINT talep_hareket_pkey PRIMARY KEY (talep_id, sira_no);


--
-- Name: talep talep_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep
    ADD CONSTRAINT talep_pkey PRIMARY KEY (talep_id);


--
-- Name: talep talep_talep_no_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep
    ADD CONSTRAINT talep_talep_no_key UNIQUE (talep_no);


--
-- Name: talep_yolcu talep_yolcu_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_yolcu
    ADD CONSTRAINT talep_yolcu_pkey PRIMARY KEY (yolcu_id);


--
-- Name: talep_yolcu talep_yolcu_talep_id_sira_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_yolcu
    ADD CONSTRAINT talep_yolcu_talep_id_sira_key UNIQUE (talep_id, sira);


--
-- Name: idx_arac_garaj; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_arac_garaj ON public.arac USING btree (garaj_id, durum);


--
-- Name: idx_bildirim_kullanici; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_bildirim_kullanici ON public.bildirim USING btree (kullanici_id, okundu);


--
-- Name: idx_denetim_zaman; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_denetim_zaman ON public.denetim_log USING btree (tablo, zaman DESC);


--
-- Name: idx_masraf_arac; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_masraf_arac ON public.masraf USING btree (arac_id);


--
-- Name: idx_sofor_garaj; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sofor_garaj ON public.sofor USING btree (garaj_id, durum);


--
-- Name: idx_talep_eden; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_talep_eden ON public.talep USING btree (talep_eden_id);


--
-- Name: idx_talep_garaj_durum; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_talep_garaj_durum ON public.talep USING btree (garaj_id, durum);


--
-- Name: idx_talep_gidis; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_talep_gidis ON public.talep USING btree (gidis_zamani);


--
-- Name: idx_talep_yolcu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_talep_yolcu ON public.talep_yolcu USING btree (talep_id);


--
-- Name: ux_masraf_fatura; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_masraf_fatura ON public.masraf USING btree (fatura_no) WHERE ((tur)::text = 'YAKIT'::text);


--
-- Name: arac trg_arac_bakim_kontrol; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_arac_bakim_kontrol BEFORE UPDATE OF km, durum ON public.arac FOR EACH ROW EXECUTE FUNCTION public.trg_fn_arac_bakim_kontrol();


--
-- Name: arac trg_denetim_arac; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_arac AFTER INSERT OR DELETE OR UPDATE ON public.arac FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('arac_id');


--
-- Name: arac_tipi trg_denetim_arac_tipi; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_arac_tipi AFTER INSERT OR DELETE OR UPDATE ON public.arac_tipi FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('tip_id');


--
-- Name: bakim trg_denetim_bakim; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_bakim AFTER INSERT OR DELETE OR UPDATE ON public.bakim FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('bakim_id');


--
-- Name: birim trg_denetim_birim; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_birim AFTER INSERT OR DELETE OR UPDATE ON public.birim FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('birim_id');


--
-- Name: garaj trg_denetim_garaj; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_garaj AFTER INSERT OR DELETE OR UPDATE ON public.garaj FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('garaj_id');


--
-- Name: kullanici trg_denetim_kullanici; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_kullanici AFTER INSERT OR DELETE OR UPDATE ON public.kullanici FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('kullanici_id');


--
-- Name: masraf trg_denetim_masraf; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_masraf AFTER INSERT OR DELETE OR UPDATE ON public.masraf FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('masraf_id');


--
-- Name: sofor trg_denetim_sofor; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_sofor AFTER INSERT OR DELETE OR UPDATE ON public.sofor FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('sofor_id');


--
-- Name: talep_yolcu trg_denetim_talep_yolcu; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_denetim_talep_yolcu AFTER INSERT OR DELETE OR UPDATE ON public.talep_yolcu FOR EACH ROW EXECUTE FUNCTION public.trg_fn_denetim('yolcu_id');


--
-- Name: gorevlendirme trg_gorev_cikis_km_kilit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_gorev_cikis_km_kilit BEFORE UPDATE OF cikis_km ON public.gorevlendirme FOR EACH ROW EXECUTE FUNCTION public.trg_fn_gorev_cikis_km_kilit();


--
-- Name: gorevlendirme trg_gorev_kaynak_ayir; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_gorev_kaynak_ayir AFTER INSERT ON public.gorevlendirme FOR EACH ROW EXECUTE FUNCTION public.trg_fn_gorev_kaynak_ayir();


--
-- Name: kullanici trg_kullanici_sifre; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_kullanici_sifre BEFORE INSERT OR UPDATE OF sifre_hash ON public.kullanici FOR EACH ROW EXECUTE FUNCTION public.trg_fn_kullanici_sifre();


--
-- Name: masraf trg_masraf_kontrol; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_masraf_kontrol BEFORE INSERT OR UPDATE ON public.masraf FOR EACH ROW EXECUTE FUNCTION public.trg_fn_masraf_kontrol();


--
-- Name: talep trg_talep_amir_yonlendir; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_talep_amir_yonlendir BEFORE INSERT ON public.talep FOR EACH ROW EXECUTE FUNCTION public.trg_fn_talep_amir_yonlendir();


--
-- Name: talep trg_talep_bildirim; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_talep_bildirim AFTER INSERT OR UPDATE OF durum ON public.talep FOR EACH ROW EXECUTE FUNCTION public.trg_fn_talep_bildirim();


--
-- Name: talep trg_talep_durum_kontrol; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_talep_durum_kontrol BEFORE UPDATE ON public.talep FOR EACH ROW EXECUTE FUNCTION public.trg_fn_talep_durum_kontrol();


--
-- Name: talep trg_talep_hareket; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_talep_hareket AFTER INSERT OR UPDATE OF durum ON public.talep FOR EACH ROW EXECUTE FUNCTION public.trg_fn_talep_hareket();


--
-- Name: talep trg_talep_kaynak_birak; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_talep_kaynak_birak AFTER UPDATE OF durum ON public.talep FOR EACH ROW EXECUTE FUNCTION public.trg_fn_talep_kaynak_birak();


--
-- Name: talep trg_talep_no; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_talep_no BEFORE INSERT ON public.talep FOR EACH ROW EXECUTE FUNCTION public.trg_fn_talep_no();


--
-- Name: arac arac_garaj_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac
    ADD CONSTRAINT arac_garaj_id_fkey FOREIGN KEY (garaj_id) REFERENCES public.garaj(garaj_id);


--
-- Name: arac arac_tip_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.arac
    ADD CONSTRAINT arac_tip_id_fkey FOREIGN KEY (tip_id) REFERENCES public.arac_tipi(tip_id);


--
-- Name: bakim bakim_arac_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bakim
    ADD CONSTRAINT bakim_arac_id_fkey FOREIGN KEY (arac_id) REFERENCES public.arac(arac_id) ON DELETE CASCADE;


--
-- Name: bakim bakim_yapan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bakim
    ADD CONSTRAINT bakim_yapan_id_fkey FOREIGN KEY (yapan_id) REFERENCES public.kullanici(kullanici_id) ON DELETE SET NULL;


--
-- Name: bildirim bildirim_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bildirim
    ADD CONSTRAINT bildirim_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanici(kullanici_id) ON DELETE CASCADE;


--
-- Name: bildirim bildirim_talep_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bildirim
    ADD CONSTRAINT bildirim_talep_id_fkey FOREIGN KEY (talep_id) REFERENCES public.talep(talep_id) ON DELETE CASCADE;


--
-- Name: denetim_log denetim_log_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.denetim_log
    ADD CONSTRAINT denetim_log_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanici(kullanici_id) ON DELETE SET NULL;


--
-- Name: gorevlendirme gorevlendirme_arac_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gorevlendirme
    ADD CONSTRAINT gorevlendirme_arac_id_fkey FOREIGN KEY (arac_id) REFERENCES public.arac(arac_id);


--
-- Name: gorevlendirme gorevlendirme_onaylayan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gorevlendirme
    ADD CONSTRAINT gorevlendirme_onaylayan_id_fkey FOREIGN KEY (onaylayan_id) REFERENCES public.kullanici(kullanici_id);


--
-- Name: gorevlendirme gorevlendirme_sofor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gorevlendirme
    ADD CONSTRAINT gorevlendirme_sofor_id_fkey FOREIGN KEY (sofor_id) REFERENCES public.sofor(sofor_id);


--
-- Name: gorevlendirme gorevlendirme_talep_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gorevlendirme
    ADD CONSTRAINT gorevlendirme_talep_id_fkey FOREIGN KEY (talep_id) REFERENCES public.talep(talep_id) ON DELETE CASCADE;


--
-- Name: kullanici kullanici_birim_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_birim_id_fkey FOREIGN KEY (birim_id) REFERENCES public.birim(birim_id) ON DELETE SET NULL;


--
-- Name: kullanici kullanici_garaj_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_garaj_id_fkey FOREIGN KEY (garaj_id) REFERENCES public.garaj(garaj_id) ON DELETE SET NULL;


--
-- Name: kullanici kullanici_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanici
    ADD CONSTRAINT kullanici_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES public.rol(rol_id);


--
-- Name: masraf masraf_arac_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masraf
    ADD CONSTRAINT masraf_arac_id_fkey FOREIGN KEY (arac_id) REFERENCES public.arac(arac_id) ON DELETE CASCADE;


--
-- Name: masraf masraf_giren_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masraf
    ADD CONSTRAINT masraf_giren_id_fkey FOREIGN KEY (giren_id) REFERENCES public.kullanici(kullanici_id) ON DELETE SET NULL;


--
-- Name: masraf masraf_gorev_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.masraf
    ADD CONSTRAINT masraf_gorev_id_fkey FOREIGN KEY (gorev_id) REFERENCES public.gorevlendirme(gorev_id) ON DELETE SET NULL;


--
-- Name: rutin_talep rutin_talep_garaj_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rutin_talep
    ADD CONSTRAINT rutin_talep_garaj_id_fkey FOREIGN KEY (garaj_id) REFERENCES public.garaj(garaj_id);


--
-- Name: rutin_talep rutin_talep_olusturan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rutin_talep
    ADD CONSTRAINT rutin_talep_olusturan_id_fkey FOREIGN KEY (olusturan_id) REFERENCES public.kullanici(kullanici_id);


--
-- Name: rutin_talep rutin_talep_tip_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rutin_talep
    ADD CONSTRAINT rutin_talep_tip_id_fkey FOREIGN KEY (tip_id) REFERENCES public.arac_tipi(tip_id);


--
-- Name: sofor sofor_garaj_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sofor
    ADD CONSTRAINT sofor_garaj_id_fkey FOREIGN KEY (garaj_id) REFERENCES public.garaj(garaj_id);


--
-- Name: sofor sofor_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sofor
    ADD CONSTRAINT sofor_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanici(kullanici_id) ON DELETE SET NULL;


--
-- Name: talep talep_amir_onaylayan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep
    ADD CONSTRAINT talep_amir_onaylayan_id_fkey FOREIGN KEY (amir_onaylayan_id) REFERENCES public.kullanici(kullanici_id) ON DELETE SET NULL;


--
-- Name: talep talep_garaj_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep
    ADD CONSTRAINT talep_garaj_id_fkey FOREIGN KEY (garaj_id) REFERENCES public.garaj(garaj_id);


--
-- Name: talep_hareket talep_hareket_islem_yapan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_hareket
    ADD CONSTRAINT talep_hareket_islem_yapan_fkey FOREIGN KEY (islem_yapan) REFERENCES public.kullanici(kullanici_id) ON DELETE SET NULL;


--
-- Name: talep_hareket talep_hareket_talep_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_hareket
    ADD CONSTRAINT talep_hareket_talep_id_fkey FOREIGN KEY (talep_id) REFERENCES public.talep(talep_id) ON DELETE CASCADE;


--
-- Name: talep talep_rutin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep
    ADD CONSTRAINT talep_rutin_id_fkey FOREIGN KEY (rutin_id) REFERENCES public.rutin_talep(rutin_id) ON DELETE SET NULL;


--
-- Name: talep talep_talep_eden_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep
    ADD CONSTRAINT talep_talep_eden_id_fkey FOREIGN KEY (talep_eden_id) REFERENCES public.kullanici(kullanici_id);


--
-- Name: talep talep_tip_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep
    ADD CONSTRAINT talep_tip_id_fkey FOREIGN KEY (tip_id) REFERENCES public.arac_tipi(tip_id);


--
-- Name: talep_yolcu talep_yolcu_birim_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_yolcu
    ADD CONSTRAINT talep_yolcu_birim_id_fkey FOREIGN KEY (birim_id) REFERENCES public.birim(birim_id);


--
-- Name: talep_yolcu talep_yolcu_talep_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.talep_yolcu
    ADD CONSTRAINT talep_yolcu_talep_id_fkey FOREIGN KEY (talep_id) REFERENCES public.talep(talep_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


