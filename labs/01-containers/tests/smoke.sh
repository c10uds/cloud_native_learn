#!/usr/bin/env bash
set -euo pipefail

base_url="${BASE_URL:-http://127.0.0.1:8080}"
for _ in $(seq 1 30); do
  if curl -fsS "$base_url/healthz" >/dev/null; then
    break
  fi
  sleep 1
done

curl -fsS "$base_url/healthz" | grep -q ok
curl -fsS "$base_url/readyz" | grep -q ready
curl -fsS "$base_url/" | grep -q 'hello cloud native'
curl -fsS "$base_url/metrics" | grep -q demo_requests_total
curl -fsS "$base_url/work?ms=10" | grep -q 'worked for 10ms'
echo 'Container smoke test passed.'
