#!/usr/bin/env bash
set -euo pipefail
for cmd in docker kubectl kind; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "missing: $cmd" >&2; exit 1; }
done
docker info >/dev/null
kubectl cluster-info >/dev/null
kubectl auth can-i create deployments.apps -n capstone >/dev/null || true
echo 'Capstone preflight checks completed.'
