\pset pager off
-- Latihan 5: retensi 7 hari secara bertahap (batched) agar tidak mengunci tabel lama.
-- Setiap eksekusi menghapus paling banyak 5000 baris lama; jalankan terjadwal
-- (mis. tiap 10 menit via cron/systemd timer) sampai backlog habis.
SET statement_timeout = '30s';

WITH doomed AS (
    SELECT ctid
    FROM logs.fluentbit_ex
    WHERE time < now() - interval '7 days'
    ORDER BY time
    LIMIT 5000
)
DELETE FROM logs.fluentbit_ex f
USING doomed d
WHERE f.ctid = d.ctid;
