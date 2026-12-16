#!/usr/bin/env bash
set -Eeuo pipefail

cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
    echo "[INFO] .env sudah ada; konfigurasi dipertahankan."
else
    cp .env.example .env
    chmod 600 .env

    random_hex() {
        if command -v openssl >/dev/null 2>&1; then
            openssl rand -hex 24
        else
            python3 -c 'import secrets; print(secrets.token_hex(24))'
        fi
    }

    sed -i "s/change-me-app-admin/$(random_hex)/" .env
    sed -i "s/change-me-app-writer/$(random_hex)/" .env
    sed -i "s/change-me-log-admin/$(random_hex)/" .env
    sed -i "s/change-me-log-writer/$(random_hex)/" .env
    sed -i "s/change-me-session-secret/$(random_hex)/" .env
    lab_salt="$(random_hex)"
    lab_password="$(random_hex)"
    lab_hash="$(python3 -c 'import hashlib, sys; print(hashlib.pbkdf2_hmac("sha256", sys.argv[1].encode(), sys.argv[2].encode(), 310_000).hex())' "$lab_password" "$lab_salt")"
    sed -i "s/^LAB_PASSWORD_SALT=.*/LAB_PASSWORD_SALT=$lab_salt/; s/change-me-lab-hash/$lab_hash/" .env
    printf 'LAB_LOGIN_PASSWORD=%s\n' "$lab_password" >> .env
    echo "[PASS] .env dibuat dengan credential acak."
fi

chmod +x init-app/01-init-app.sh init-log/01-init-log.sh
chmod +x scripts/*.sh

echo "[INFO] Akun lab student memakai LAB_LOGIN_PASSWORD dari .env."
echo "[INFO] Berikutnya: make validate && make up"
