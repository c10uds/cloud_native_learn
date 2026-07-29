#!/usr/bin/env bash
set -u

passed=0
warnings=0
errors=0

check() {
  local cmd="$1"
  local level="${2:-required}"

  if command -v "$cmd" >/dev/null 2>&1; then
    printf '✅ %-12s %s\n' "$cmd" "$(command -v "$cmd")"
    passed=$((passed + 1))
  elif [[ "$level" == "optional" ]]; then
    printf '⚪ %-12s optional / not found\n' "$cmd"
    warnings=$((warnings + 1))
  else
    printf '❌ %-12s required / not found\n' "$cmd"
    errors=$((errors + 1))
  fi
}

echo '== System =='
printf 'Kernel:    %s\n' "$(uname -s)"
printf 'Release:   %s\n' "$(uname -r)"
printf 'Arch:      %s\n' "$(uname -m)"
printf 'Shell:     %s\n' "${SHELL:-unknown}"

if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  printf 'Distro:    %s\n' "${PRETTY_NAME:-${ID:-unknown}}"
else
  printf 'Distro:    unknown (/etc/os-release not found)\n'
fi

if command -v nproc >/dev/null 2>&1; then
  printf 'CPU:       %s\n' "$(nproc)"
fi
if command -v free >/dev/null 2>&1; then
  printf 'Memory:    %s\n' "$(free -h | awk '/^Mem:/ {print $2}')"
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo
  echo '❌ This learning environment is now Linux-first; the current host is not Linux.'
  errors=$((errors + 1))
fi

echo
echo '== Base tools =='
for cmd in git make curl jq python3; do check "$cmd"; done
for cmd in lsof ip ss dig tcpdump; do check "$cmd" optional; done

echo
echo '== Cloud-native lab tools =='
for cmd in docker kubectl kind helm; do check "$cmd"; done
for cmd in yq go tofu terraform; do check "$cmd" optional; done

echo
echo '== Runtime =='
if command -v systemctl >/dev/null 2>&1; then
  if systemctl is-active --quiet docker 2>/dev/null; then
    echo '✅ docker.service is active'
    passed=$((passed + 1))
  else
    echo '⚠️  docker.service is not active or not managed by systemd'
    warnings=$((warnings + 1))
  fi
fi

if command -v docker >/dev/null 2>&1; then
  if docker info >/dev/null 2>&1; then
    echo '✅ Docker daemon is reachable without sudo'
    passed=$((passed + 1))
  else
    echo '❌ Docker CLI exists, but the daemon is unavailable or the current user lacks permission'
    echo '   Try: sudo systemctl enable --now docker'
    echo '   If group membership was just changed, log out and back in.'
    errors=$((errors + 1))
  fi
fi

if command -v kubectl >/dev/null 2>&1; then
  context=$(kubectl config current-context 2>/dev/null || true)
  printf 'Kubernetes context: %s\n' "${context:-none}"
fi

echo
echo "Summary: ${passed} passed, ${warnings} optional/warnings, ${errors} errors"
if (( errors > 0 )); then
  echo 'Next: inspect scripts/bootstrap-linux.sh, then run it with --install on Debian/Ubuntu if you agree.'
  exit 1
fi
