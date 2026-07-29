#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
cluster="${CLUSTER_NAME:-cloud-native-security}"

command -v helm >/dev/null 2>&1 || { echo 'helm is required' >&2; exit 1; }

if ! kind get clusters | grep -qx "$cluster"; then
  kind create cluster --name "$cluster" --config "$root/labs/05-networking-security/kind-config.yaml"
fi
kubectl config use-context "kind-$cluster" >/dev/null

helm repo add cilium https://helm.cilium.io/ --force-update
helm repo update cilium
helm upgrade --install cilium cilium/cilium \
  --namespace kube-system \
  --set ipam.mode=kubernetes \
  --set image.pullPolicy=IfNotPresent \
  --wait --timeout 10m

kubectl wait --for=condition=Ready nodes --all --timeout=300s

docker build -t cloud-native-demo:v1 "$root/labs/01-containers"
kind load docker-image cloud-native-demo:v1 --name "$cluster"
kubectl apply -k "$root/labs/05-networking-security/manifests"
kubectl -n secure-demo rollout status deployment/demo-api --timeout=180s
kubectl -n secure-demo rollout status deployment/allowed-client --timeout=180s

echo "Security lab cluster is ready: kind-$cluster"
