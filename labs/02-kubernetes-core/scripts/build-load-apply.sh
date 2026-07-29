#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
image="${IMAGE:-cloud-native-demo:v1}"
cluster="${CLUSTER_NAME:-cloud-native-lab}"

docker build -t "$image" "$root/labs/01-containers"
kind load docker-image "$image" --name "$cluster"
kubectl apply -k "$root/labs/02-kubernetes-core/manifests"
kubectl -n demo rollout status deployment/demo-api --timeout=120s
kubectl -n demo get pods -o wide
