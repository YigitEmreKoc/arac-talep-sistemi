-- Talep numaraları 4 haneli düz sayıya çevrilir (T-2026-000001 -> 0001).
-- Durum trigger'ları kapalı talepleri kilitlediği için güncelleme trigger'lar devre dışıyken yapılır.
SET session_replication_role = replica;
UPDATE bildirim b SET mesaj = replace(b.mesaj, t.talep_no, lpad(t.talep_id::TEXT, 4, '0'))
  FROM talep t WHERE b.talep_id = t.talep_id AND t.talep_no LIKE 'T-%';
UPDATE talep SET talep_no = lpad(talep_id::TEXT, 4, '0') WHERE talep_no LIKE 'T-%';
SET session_replication_role = DEFAULT;
