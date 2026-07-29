#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

fail=0

echo '== Bash syntax =='
while IFS= read -r -d '' file; do
  bash -n "$file" || fail=1
done < <(find scripts labs projects -type f -name '*.sh' -print0)

if command -v shellcheck >/dev/null 2>&1; then
  echo '== ShellCheck =='
  mapfile -d '' shell_files < <(find scripts labs projects -type f -name '*.sh' -print0)
  shellcheck "${shell_files[@]}" || fail=1
else
  echo 'ShellCheck unavailable: skipped'
fi

if command -v yamllint >/dev/null 2>&1; then
  echo '== YAML syntax/style =='
  mapfile -d '' yaml_files < <(find labs projects -type f \( -name '*.yaml' -o -name '*.yml' \) \
    -not -path '*/helm/*/templates/*' -print0)
  yamllint -c .yamllint.yml "${yaml_files[@]}" || fail=1
else
  echo 'yamllint unavailable: skipped'
fi

echo '== JSON syntax =='
python3 - <<'PY'
import json
from pathlib import Path
for path in Path('.').rglob('*.json'):
    with path.open() as f:
        json.load(f)
    print(path)
PY

if command -v go >/dev/null 2>&1; then
  echo '== Go tests =='
  (cd labs/01-containers/app && go test ./...) || fail=1
else
  echo 'Go unavailable: tests skipped'
fi

if command -v helm >/dev/null 2>&1; then
  echo '== Helm lint =='
  helm lint labs/03-packaging-delivery/helm/demo-api || fail=1
else
  echo 'Helm unavailable: lint skipped'
fi

if command -v kubectl >/dev/null 2>&1; then
  echo '== Kustomize render =='
  while IFS= read -r file; do
    dir=$(dirname "$file")
    kubectl kustomize "$dir" >/dev/null || fail=1
  done < <(find labs projects -name kustomization.yaml -not -path '*/helm/*' | sort)
else
  echo 'kubectl unavailable: Kustomize render skipped'
fi

if grep -RInE '[[:blank:]]+$' --exclude-dir=.git --exclude='*.md' .; then
  echo 'Trailing whitespace found.' >&2
  fail=1
fi

((fail == 0)) || exit 1
echo 'Repository validation passed.'
