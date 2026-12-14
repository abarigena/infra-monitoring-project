#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C
log_file=access.log

awk 'BEGIN {
    split("192.168.1.10 10.0.0.5 172.16.0.7 192.168.1.20 10.0.0.8", ip)
    for (i = 0; i < 300; i++) {
        slot = i % 10
        host = (slot < 4 ? 1 : slot < 7 ? 2 : slot == 7 ? 3 : slot == 8 ? 4 : 5)
        code = i % 5
        method = (code == 1 ? "POST" : "GET")
        path = (code == 1 ? "/api/login" : "/api/users")
        split("200 401 404 500 200", status)
        printf "%s - - [15/Aug/2026:10:%02d:%02d] \"%s %s HTTP/1.1\" %s\n",
            ip[host], 15 + int(i / 60), i % 60, method, path, status[code + 1]
    }
}' > "$log_file"

printf 'Всего запросов: %s\n' "$(awk 'END { print NR }' "$log_file")"
printf 'Топ-3 IP-адреса (запросы, IP):\n'
grep -E '^([0-9]{1,3}\.){3}[0-9]{1,3}[[:space:]]' "$log_file" |
    awk '{ print $1 }' |
    sort |
    uniq -c |
    sort -k1,1nr -k2,2 |
    awk 'NR <= 3 { printf "  %s  %s\n", $1, $2 }'

awk '
    $NF ~ /^4[0-9]{2}$/ { client_errors++ }
    $NF ~ /^5[0-9]{2}$/ { server_errors++ }
    END {
        printf "Запросы с кодами 4xx: %d\n", client_errors
        printf "Запросы с кодами 5xx: %d\n", server_errors
    }
' "$log_file"
