
#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."

wait_http() {
    local name="$1"
    local url="$2"

    for attempt in {1..30}; do
        if curl -fsS "$url" >/dev/null; then
            echo "[PASS] $name siap: $url"
            return 0
        fi
        sleep 2
    done

    echo "[FAIL] $name tidak siap: $url" >&2
    return 1
}

wait_http "Prometheus" "http://127.0.0.1:9090/-/ready"
wait_http "Grafana" "http://127.0.0.1:3000/api/health"

if python3 -c 'import json' >/dev/null 2>&1; then
    python=(python3)
else
    python=(py -3)
fi

for attempt in {1..15}; do
    targets="$(curl -fsS http://127.0.0.1:9090/api/v1/targets)"
    read -r up_count target_count < <("${python[@]}" -c '
import json, sys
targets = json.load(sys.stdin)["data"]["activeTargets"]
print(sum(target["health"] == "up" for target in targets), len(targets))
' <<<"$targets" | tr -d '\r')
    if (( up_count >= 3 && up_count == target_count )); then
        break
    fi
    if (( attempt < 15 )); then sleep 3; fi
done

if (( up_count >= 3 && up_count == target_count )); then
    echo "[PASS] Sedikitnya tiga target berstatus up."
else
    echo "[FAIL] Target up=$up_count dari $target_count target aktif." >&2
    exit 1
fi

for expression in \
    'up' \
    'instance:node_cpu_utilisation:ratio_rate5m' \
    'instance:node_memory_utilisation:ratio' \
    'container_memory_working_set_bytes'; do

    response="$(
        curl -fsS --get \
            --data-urlencode "query=$expression" \
            http://127.0.0.1:9090/api/v1/query
    )"

    if "${python[@]}" -c '
import json, sys
response = json.load(sys.stdin)
sys.exit(not (response["status"] == "success" and response["data"]["result"]))
' <<<"$response"; then
        echo "[PASS] PromQL mengembalikan data: $expression"
    else
        echo "[FAIL] PromQL gagal atau belum mengembalikan data: $expression" >&2
        exit 1
    fi
done

docker compose exec -T prometheus \
    promtool check config /etc/prometheus/prometheus.yml

docker compose exec -T prometheus \
    promtool check rules \
    /etc/prometheus/rules/recording-rules.yml \
    /etc/prometheus/rules/alert-rules.yml

echo "[PASS] Verifikasi dasar stack selesai."
