#!/usr/bin/env bash
set -euo pipefail

if [[ "${CONFIRM:-no}" != "yes" ]]; then
  echo 'Refusing to inject fault. Re-run with CONFIRM=yes after defining scope and rollback.' >&2
  exit 1
fi

namespace="${NAMESPACE:-demo}"
selector="${SELECTOR:-app.kubernetes.io/name=demo-api}"
mapfile -t pods < <(kubectl -n "$namespace" get pods -l "$selector" -o name)
((${#pods[@]} > 0)) || { echo 'No target pods found.' >&2; exit 1; }

target=${pods[RANDOM % ${#pods[@]}]}
echo "Fault injection: deleting $target in namespace $namespace"
kubectl -n "$namespace" delete "$target"
kubectl -n "$namespace" get pods -l "$selector" -w
