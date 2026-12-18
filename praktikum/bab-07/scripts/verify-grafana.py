"""Check the provisioned Grafana dashboard and read-only PostgreSQL datasource."""

import base64
import json
from pathlib import Path
from urllib.request import Request, urlopen


BASE_URL = "http://127.0.0.1:3000"


def read_env():
    values = {}
    for line in (Path(__file__).resolve().parents[1] / ".env").read_text().splitlines():
        key, sep, value = line.partition("=")
        if sep and key.startswith("GRAFANA_"):
            values[key] = value.strip().strip('"').strip("'")
    return values


def main():
    env = read_env()
    credentials = f'{env["GRAFANA_ADMIN_USER"]}:{env["GRAFANA_ADMIN_PASSWORD"]}'
    authorization = base64.b64encode(credentials.encode()).decode()

    def request(path, payload=None):
        headers = {
            "Authorization": f"Basic {authorization}",
            "Content-Type": "application/json",
        }
        body = json.dumps(payload).encode() if payload is not None else None
        with urlopen(Request(BASE_URL + path, data=body, headers=headers), timeout=20) as response:
            return json.load(response)

    dashboard = request("/api/dashboards/uid/bab7-resource-monitoring")
    panels = dashboard["dashboard"]["panels"]
    assert len(panels) >= 5, "Dashboard tidak memuat panel yang diperlukan"
    print(f"PASS: Dashboard memuat {len(panels)} panel.")

    for uid in ("prometheus-bab7", "postgres-logs-bab6"):
        health = request(f"/api/datasources/uid/{uid}/health")
        assert health["status"] == "OK", f"Datasource {uid} belum sehat"
        print(f"PASS: Datasource {uid} sehat.")

    payload = {
        "queries": [
            {
                "refId": "A",
                "datasource": {"uid": "postgres-logs-bab6", "type": "postgres"},
                "rawSql": (
                    "SELECT current_user AS db_role, count(*) AS total_logs, "
                    "has_table_privilege(current_user, 'logs.fluentbit', 'SELECT') AS can_select, "
                    "has_table_privilege(current_user, 'logs.fluentbit', 'INSERT') AS can_insert "
                    "FROM logs.fluentbit"
                ),
                "format": "table",
            }
        ],
        "from": "now-1h",
        "to": "now",
    }
    frame = request("/api/ds/query", payload)["results"]["A"]["frames"][0]
    role, count, can_select, can_insert = (column[0] for column in frame["data"]["values"])
    assert role == env["GRAFANA_DB_USER"] and count > 0
    assert can_select is True and can_insert is False
    print(f"PASS: Role {role} membaca {count} record log.")
    print("PASS: Hak SELECT tersedia dan hak INSERT tidak tersedia.")


if __name__ == "__main__":
    main()
