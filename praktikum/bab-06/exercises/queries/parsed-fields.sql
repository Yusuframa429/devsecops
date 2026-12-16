\pset pager off
-- Latihan 2: parser JSON mengangkat isi data.log menjadi field terstruktur.
SELECT
    count(*) FILTER (WHERE data ? 'service')     AS terparse,
    count(*) FILTER (WHERE NOT data ? 'service') AS tidak_terparse,
    count(*)                                     AS total
FROM logs.fluentbit_ex;

-- Bandingkan record valid (terparse) vs log bukan-JSON (tetap mentah di data.log).
SELECT
    time,
    data ->> 'service' AS service,
    data ->> 'log'     AS raw_log
FROM logs.fluentbit_ex
ORDER BY (data ? 'service') ASC, time DESC
LIMIT 10;
