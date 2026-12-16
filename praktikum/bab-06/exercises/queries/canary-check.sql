\pset pager off
-- Latihan 3: buktikan canary sintetis tidak pernah mencapai PostgreSQL.
SELECT count(*) AS baris_mengandung_canary
FROM logs.fluentbit_ex
WHERE data::text LIKE '%DEMO-06%';

-- Field token tetap ada, tetapi nilainya sudah diredaksi.
SELECT
    time,
    data ->> 'service' AS service,
    data ->> 'token'   AS token
FROM logs.fluentbit_ex
WHERE data ? 'token';
