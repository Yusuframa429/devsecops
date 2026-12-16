\pset pager off
-- Latihan 1: telusuri satu transaksi lintas service lewat request_id.
SELECT
    time,
    tag,
    data ->> 'service'    AS service,
    data ->> 'event'      AS event,
    data ->> 'request_id' AS request_id,
    data ->> 'sequence'   AS sequence
FROM logs.fluentbit_ex
WHERE data ->> 'request_id' = 'req-ex42-05'
ORDER BY time;
