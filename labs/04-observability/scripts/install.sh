#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)

kubectl apply -k "$root/labs/04-observability/prometheus"
kubectl -n observability rollout status deployment/prometheus --timeout=180s
kubectl -n observability get pods

echo 'Prometheus installed. Port-forward with:'
echo 'kubectl -n observability port-forward service/prometheus 9090:9090'
