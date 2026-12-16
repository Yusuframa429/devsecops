#!/bin/sh
set -eu

: "${SERVICE:?SERVICE belum diatur}"
: "${SEVERITY:?SEVERITY belum diatur}"
: "${EVENT:?EVENT belum diatur}"
: "${RUN_ID:?RUN_ID belum diatur}"

i=1
while [ "$i" -le 15 ]; do
    rid=$(printf 'req-%s-%02d' "$RUN_ID" "$i")
    if [ "$SERVICE" = "auth" ] && [ "$i" -eq 7 ]; then
        printf 'not-json {broken payload i=%s}\n' "$i"
    elif [ "$SERVICE" = "api" ] && [ "$i" -eq 5 ]; then
        printf '{"service":"%s","severity":"%s","event":"%s","request_id":"%s","sequence":%s,"token":"DEMO-06"}\n' "$SERVICE" "$SEVERITY" "$EVENT" "$rid" "$i"
    else
        printf '{"service":"%s","severity":"%s","event":"%s","request_id":"%s","sequence":%s}\n' "$SERVICE" "$SEVERITY" "$EVENT" "$rid" "$i"
    fi
    i=$((i + 1))
    sleep 1
done
