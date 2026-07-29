#!/usr/bin/env bash
set -euo pipefail

url="${URL:-http://127.0.0.1:8080/}"
duration="${DURATION:-30}"
concurrency="${CONCURRENCY:-5}"
end=$((SECONDS + duration))
results=$(mktemp)
trap 'rm -f "$results"' EXIT

worker() {
  while (( SECONDS < end )); do
    curl -sS -o /dev/null -w '%{http_code} %{time_total}\n' "$url" >>"$results" || echo '000 0' >>"$results"
  done
}

for _ in $(seq 1 "$concurrency"); do worker & done
wait

awk '
  {count++; codes[$1]++; sum += $2; if ($2 > max) max=$2}
  END {
    print "requests=" count;
    for (code in codes) print "status_" code "=" codes[code];
    if (count > 0) print "avg_seconds=" sum/count;
    print "max_seconds=" max;
  }
' "$results" | sort
