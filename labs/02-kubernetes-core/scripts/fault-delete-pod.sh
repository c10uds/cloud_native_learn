#!/usr/bin/env bash
set -euo pipefail

namespace="${NAMESPACE:-demo}"
pod=$(kubectl -n "$namespace" get pods -l app.kubernetes.io/name=demo-api \
  -o jsonpath='{.items[0].metadata.name}')
old_uid=$(kubectl -n "$namespace" get pod "$pod" -o jsonpath='{.metadata.uid}')
echo "Deleting $pod (uid=$old_uid)"
kubectl -n "$namespace" delete pod "$pod"
kubectl -n "$namespace" rollout status deployment/demo-api --timeout=120s
kubectl -n "$namespace" get pods -l app.kubernetes.io/name=demo-api \
  -o custom-columns=NAME:.metadata.name,UID:.metadata.uid,READY:.status.containerStatuses[0].ready
