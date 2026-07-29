#!/usr/bin/env bash
set -euo pipefail

namespace="${NAMESPACE:-demo}"
out="${1:-notes/diagnostics-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$out"

kubectl get nodes -o wide >"$out/nodes.txt"
kubectl -n "$namespace" get all -o wide >"$out/resources.txt" 2>&1 || true
kubectl -n "$namespace" get events --sort-by=.lastTimestamp >"$out/events.txt" 2>&1 || true
kubectl -n "$namespace" describe pods >"$out/pods-describe.txt" 2>&1 || true
for pod in $(kubectl -n "$namespace" get pods -o name 2>/dev/null); do
  safe=${pod//\//-}
  kubectl -n "$namespace" logs "$pod" --all-containers --tail=200 >"$out/${safe}.log" 2>&1 || true
done

echo "Diagnostic snapshot written to $out"
