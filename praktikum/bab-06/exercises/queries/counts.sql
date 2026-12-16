\pset pager off
-- Latihan 4: bandingkan volume tersimpan vs terparse.
SELECT count(*) AS total_tersimpan FROM logs.fluentbit_ex;

SELECT tag, count(*) AS total
FROM logs.fluentbit_ex
GROUP BY tag
ORDER BY tag;

SELECT
    count(*) FILTER (WHERE data ? 'service')     AS json_valid,
    count(*) FILTER (WHERE NOT data ? 'service') AS json_invalid
FROM logs.fluentbit_ex;
