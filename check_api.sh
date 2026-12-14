#!/usr/bin/env bash

if [[ $# -ne 1 ]]; then
    printf 'Использование: %s <http:// или https:// URL>\n' "$0" >&2
    exit 1
fi

# curl печатает 000 через write-out, если HTTP-ответ не получен.
if http_code=$(curl --disable --silent --output /dev/null --write-out '%{http_code}' \
    --proto '=http,https' --connect-timeout 5 --max-time 15 -- "$1") &&
    [[ "$http_code" == 200 ]]; then
    printf 'API доступен\n'
    exit 0
fi

printf 'API недоступен, код ответа: %s\n' "${http_code:-000}"
exit 1
