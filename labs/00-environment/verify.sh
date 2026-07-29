#!/usr/bin/env bash
set -euo pipefail

required=(docker kubectl kind)
for cmd in "${required[@]}"; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "missing: $cmd" >&2; exit 1; }
done

docker info >/dev/null
kubectl cluster-info >/dev/null
kubectl wait --for=condition=Ready nodes --all --timeout=120s

nodes=$(kubectl get nodes --no-headers | wc -l | tr -d ' ')
[[ "$nodes" -ge 3 ]] || { echo "expected at least 3 nodes, found $nodes" >&2; exit 1; }

kubectl get nodes -o wide
kubectl get pods -A
echo 'Lab 00 environment verification passed.'
