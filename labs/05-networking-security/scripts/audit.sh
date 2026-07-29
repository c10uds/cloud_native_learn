#!/usr/bin/env bash
set -euo pipefail

subject='system:serviceaccount:secure-demo:auditor'
check() {
  local expected=$1; shift
  local result
  result=$(kubectl auth can-i --as "$subject" "$@")
  printf '%-55s expected=%-3s actual=%s\n' "$*" "$expected" "$result"
  [[ "$result" == "$expected" ]]
}

check yes get pods -n secure-demo
check yes get pods/log -n secure-demo
check no delete pods -n secure-demo
check no get secrets -n secure-demo

echo 'RBAC audit passed.'
