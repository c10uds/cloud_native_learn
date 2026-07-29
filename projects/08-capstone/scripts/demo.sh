#!/usr/bin/env bash
set -euo pipefail
namespace="${NAMESPACE:-dev-capstone}"

kubectl -n "$namespace" wait --for=condition=Available deployment/dev-order-api --timeout=180s
kubectl -n "$namespace" get deploy,pods,service,pdb

echo 'Start access with:'
echo "kubectl -n $namespace port-forward service/dev-order-api 8080:80"
echo 'Then run: curl http://127.0.0.1:8080/'
