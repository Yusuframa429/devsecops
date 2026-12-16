#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh
load_env

out="reports/praktikum-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$out"
echo "Evidence: $out"
app_sql() {
    docker compose exec -T app-db psql -XAt -v ON_ERROR_STOP=1 -U "$APP_DB_ADMIN_USER" -d "$APP_DB_NAME" "$@"
}
log_sql() {
    docker compose exec -T log-db psql -X -v ON_ERROR_STOP=1 -U "$LOG_DB_ADMIN_USER" -d "$LOG_DB_NAME" "$@"
}
events() {
    log_sql "$@" <<'SQL'
WITH events AS (
    SELECT time, tag,
           CASE WHEN left(ltrim(data ->> 'log'), 1) = '{'
                THEN (data ->> 'log')::jsonb END AS event
    FROM logs.fluentbit
)
SELECT event ->> 'timestamp' AS event_time, time AS forwarded_time, tag,
       event ->> 'severity' AS severity, event ->> 'event' AS event,
       event ->> 'request_id' AS request_id, event ->> 'attempt' AS attempt,
       event ->> 'error_code' AS error_code
FROM events
WHERE event ->> 'request_id' = :'id'
ORDER BY event_time, time;
SQL
}
expect_status() {
    local id="$1" expected="$2" result
    for ((i=0; i<30; i++)); do
        result="$(app_sql -c "SELECT status, attempt, coalesce(failure_code,'') FROM registrations WHERE request_id='$id'")"
        if [[ "$result" == "$expected" ]]; then
            printf '%s %s\n' "$id" "$result"
            return
        fi
        sleep 1
    done
    printf 'Status %s: %s, diharapkan %s\n' "$id" "$result" "$expected" >&2
    return 1
}
wait_event() {
    local id="$1" event="$2" file="$3"
    for ((i=0; i<45; i++)); do
        events -v id="$id" >"$file"
        if grep -q "$event" "$file"; then return; fi
        sleep 1
    done
    printf 'Event %s belum tersimpan untuk %s\n' "$event" "$id" >&2
    return 1
}
restore() {
    if [[ "${db_stopped:-0}" == 1 ]]; then docker compose start log-db >&2; fi
    if [[ "${timeout_mode:-0}" == 1 ]]; then bash scripts/set-incident.sh none >&2; fi
    if [[ -n "${login_cookie:-}" ]]; then rm -f "$login_cookie"; fi
}
trap restore EXIT

docker compose ps >"$out/compose-ps.txt"
bash scripts/validate.sh >"$out/validation.txt" 2>&1
docker compose run --rm --no-deps registration-api python -m unittest discover -s tests -v >"$out/unit-tests.txt" 2>&1
wait_http "Portal PMB" "http://127.0.0.1:8080/healthz"

login_cookie="$(mktemp)"
csrf="$(curl -fsS -c "$login_cookie" http://127.0.0.1:8080/login | extract_csrf)"
login_id="REQ-AUTH-$(date +%s)"
login_status="$(curl -sS -o /dev/null -w '%{http_code}' -b "$login_cookie" \
    -H "X-Request-ID: $login_id" --data-urlencode "csrf_token=$csrf" \
    --data-urlencode "username=${LAB_USERNAME:-student}" \
    --data-urlencode "password=wrong-practicum-input" http://127.0.0.1:8080/login)"
wait_event "$login_id" login_failed "$out/login-failed.txt"
printf 'Login gagal: %s HTTP %s\n' "$login_id" "$login_status" | tee "$out/results.txt"

bash scripts/set-incident.sh none >"$out/mode-baseline.txt"
baseline="$(submit_application BASELINE)"
expect_status "$baseline" 'VERIFIED|1|' | tee -a "$out/results.txt"
wait_event "$baseline" verification_completed "$out/baseline.txt"

timeout_mode=1
bash scripts/set-incident.sh timeout >"$out/mode-incident.txt"
incident="$(submit_application INCIDENT)"
expect_status "$incident" 'FAILED|3|VERIFY-TIMEOUT' | tee -a "$out/results.txt"
wait_event "$incident" dependency_timeout "$out/incident.txt"
[[ "$(grep -c 'verification_retry' "$out/incident.txt")" == 3 ]]

bash scripts/set-incident.sh none >"$out/mode-recovery.txt"
timeout_mode=0
recovery="$(submit_application RECOVERY)"
expect_status "$recovery" 'VERIFIED|1|' | tee -a "$out/results.txt"
expect_status "$incident" 'FAILED|3|VERIFY-TIMEOUT' | tee -a "$out/results.txt"
wait_event "$recovery" verification_completed "$out/recovery.txt"

count_logs() { log_sql -At -c 'SELECT count(*) FROM logs.fluentbit'; }
metrics() { curl -fsS "http://127.0.0.1:2020/api/v1/$1" >"$out/$2.json"; }
before="$(count_logs)"
metrics metrics metrics-before
metrics storage storage-before
outage_start="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
db_stopped=1
docker compose stop log-db
docker compose ps -a log-db >"$out/log-db-outage.txt"
buffered="$(submit_application BUFFER)"
printf 'Backlog request ID: %s\n' "$buffered" | tee -a "$out/results.txt"
expect_status "$buffered" 'VERIFIED|1|' | tee -a "$out/results.txt"
metrics metrics metrics-outage
metrics storage storage-outage
docker compose logs --since "$outage_start" fluent-bit |
    awk '/\[engine\]|\[output:pgsql/ {print}' >"$out/fluent-bit-outage.txt"
docker compose start log-db
db_stopped=0
docker compose up -d --wait log-db
wait_event "$buffered" verification_completed "$out/backlog.txt"
after="$(count_logs)"
printf 'Jumlah log sebelum=%s sesudah=%s\n' "$before" "$after" | tee -a "$out/results.txt"
[[ "$after" -gt "$before" ]]
metrics metrics metrics-after
metrics storage storage-after

log_sql -c 'SELECT tag, count(*) FROM logs.fluentbit GROUP BY tag ORDER BY tag' >"$out/log-tags.txt"
log_sql -c "SELECT count(*) AS exact_duplicate_groups FROM (SELECT tag, time, data FROM logs.fluentbit GROUP BY tag, time, data HAVING count(*) > 1) AS duplicates" >"$out/duplicates.txt"
log_sql -c "SELECT count(*) AS suspicious FROM logs.fluentbit WHERE data ->> 'log' ~* '(password|passwd|authorization|bearer|cookie|session[_-]?secret|api[_-]?key|wrong-practicum-input|@example[.]test)'" >"$out/secret-check.txt"
app_sql -c "SELECT request_id, status, attempt, failure_code, submitted_at, updated_at, updated_at-submitted_at AS elapsed FROM registrations WHERE request_id IN ('$baseline','$incident','$recovery','$buffered') ORDER BY submitted_at" >"$out/registration-status.txt"
bash scripts/verify.sh >"$out/verify.txt"
sha256sum compose.yaml app/*.py app/requirements.txt fluent-bit/fluent-bit.conf \
    init-app/*.sh init-log/*.sh queries/incident-analysis.sql scripts/run-practicum.sh >"$out/config-sha256.txt"
