#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
helm lint "$root/labs/03-packaging-delivery/helm/demo-api"
helm template demo-api "$root/labs/03-packaging-delivery/helm/demo-api" --namespace demo >/tmp/demo-api-helm.yaml
kubectl kustomize "$root/labs/03-packaging-delivery/kustomize/overlays/dev" >/tmp/demo-api-dev.yaml
kubectl kustomize "$root/labs/03-packaging-delivery/kustomize/overlays/prod" >/tmp/demo-api-prod.yaml
echo 'Rendered files: /tmp/demo-api-{helm,dev,prod}.yaml'
