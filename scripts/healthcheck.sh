#!/usr/bin/env bash
# Check the HTTP status of the portfolio and log one result per check.
set -u
if (( $# != 0 )); then
    echo "Usage: $0" >&2
    exit 2
fi
log="$HOME/logs/healthcheck.log"
if ! mkdir -p "$HOME/logs"; then
    echo 'Cannot create log directory' >&2
    exit 1
fi
url='http://127.0.0.1/health.txt'
result=FAIL
rc=1
if code=$(curl -sS --max-time 5 -o /dev/null -w '%{http_code}' "$url"); then
    if [[ $code == 200 ]]; then
        result=OK
        rc=0
    fi
else
    code=transport-error
fi
line="$(date -Is) $result $url $code"
if ! echo "$line" >> "$log"; then
    echo 'Cannot append to health log' >&2
    exit 1
fi
if (( rc != 0 )); then
    echo "$line" >&2
else
    echo "$line"
fi
exit "$rc"
