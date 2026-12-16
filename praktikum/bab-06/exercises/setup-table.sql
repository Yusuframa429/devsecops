CREATE TABLE IF NOT EXISTS logs.fluentbit_ex (
    tag  TEXT NOT NULL,
    time TIMESTAMP WITHOUT TIME ZONE NOT NULL,
    data JSONB NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_fluentbit_ex_time
    ON logs.fluentbit_ex (time DESC);

CREATE INDEX IF NOT EXISTS idx_fluentbit_ex_gin
    ON logs.fluentbit_ex USING GIN (data);

GRANT SELECT, INSERT ON TABLE logs.fluentbit_ex TO fluentbit_user;
