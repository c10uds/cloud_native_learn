#!/usr/bin/env bash
set -euo pipefail

show_plan() {
  cat <<'PLAN'
This script prepares a Linux cloud-native learning environment.

Automated installation target:
  - Debian or Ubuntu using apt

Installed components:
  - Base diagnostics: git, make, curl, jq, Python, lsof, iproute2,
    dnsutils, tcpdump, ca-certificates and GnuPG
  - Docker Engine from Docker's official apt repository
  - kubectl from the current stable Kubernetes binary release
  - kind from the current release selected below
  - Helm using Helm's official installation script

The script also adds the login user to the docker group. Membership in this
 group grants root-equivalent access to the host. A logout/login is required
before the new membership is visible in all terminals.

No package is installed unless --install is supplied.
PLAN

  printf '\nPinned/default values:\n'
  printf '  KIND_VERSION=%s\n' "${KIND_VERSION:-v0.32.0}"
}

show_plan

if [[ "${1:-}" != "--install" ]]; then
  echo
  echo 'Dry plan only. Run ./scripts/bootstrap-linux.sh --install to proceed.'
  exit 0
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo 'This installer must run on Linux.' >&2
  exit 1
fi

if [[ ! -r /etc/os-release ]]; then
  echo '/etc/os-release was not found; cannot determine the distribution.' >&2
  exit 1
fi

# shellcheck disable=SC1091
. /etc/os-release
case "${ID:-}" in
  ubuntu|debian) ;;
  *)
    echo "Automatic installation supports Debian/Ubuntu only; detected: ${PRETTY_NAME:-unknown}." >&2
    echo 'Install Docker, kubectl, kind and Helm using your distribution and their official documentation.' >&2
    exit 1
    ;;
esac

if ! command -v sudo >/dev/null 2>&1; then
  echo 'sudo is required for package and binary installation.' >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y \
  ca-certificates curl gnupg git make jq python3 \
  lsof iproute2 dnsutils tcpdump procps

install_docker() {
  local codename
  local arch

  codename="${VERSION_CODENAME:-${UBUNTU_CODENAME:-}}"
  if [[ -z "$codename" ]]; then
    echo 'Could not determine the apt distribution codename.' >&2
    exit 1
  fi

  arch=$(dpkg --print-architecture)

  sudo install -m 0755 -d /etc/apt/keyrings
  curl -fsSL "https://download.docker.com/linux/${ID}/gpg" \
    | sudo tee /etc/apt/keyrings/docker.asc >/dev/null
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  printf 'Types: deb\nURIs: https://download.docker.com/linux/%s\nSuites: %s\nComponents: stable\nArchitectures: %s\nSigned-By: /etc/apt/keyrings/docker.asc\n' \
    "$ID" "$codename" "$arch" \
    | sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null

  sudo apt-get update
  sudo apt-get install -y \
    docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
}

if ! command -v docker >/dev/null 2>&1; then
  install_docker
else
  echo 'Docker CLI already exists; skipping Docker package installation.'
fi

sudo systemctl enable --now docker

target_user="${SUDO_USER:-${USER:-$(id -un)}}"
getent group docker >/dev/null 2>&1 || sudo groupadd docker
if ! id -nG "$target_user" | tr ' ' '\n' | grep -qx docker; then
  sudo usermod -aG docker "$target_user"
  echo "Added ${target_user} to the docker group. Log out and back in before using Docker without sudo."
fi

machine=$(uname -m)
case "$machine" in
  x86_64) binary_arch=amd64 ;;
  aarch64|arm64) binary_arch=arm64 ;;
  *) echo "Unsupported CPU architecture: $machine" >&2; exit 1 ;;
esac

install_kubectl() {
  local version tmpdir
  version=$(curl -fsSL https://dl.k8s.io/release/stable.txt)
  tmpdir=$(mktemp -d)

  curl -fsSLo "$tmpdir/kubectl" \
    "https://dl.k8s.io/release/${version}/bin/linux/${binary_arch}/kubectl"
  curl -fsSLo "$tmpdir/kubectl.sha256" \
    "https://dl.k8s.io/release/${version}/bin/linux/${binary_arch}/kubectl.sha256"

  printf '%s  %s\n' "$(cat "$tmpdir/kubectl.sha256")" "$tmpdir/kubectl" | sha256sum --check
  sudo install -o root -g root -m 0755 "$tmpdir/kubectl" /usr/local/bin/kubectl
  rm -rf "$tmpdir"
}

install_kind() {
  local version tmpdir
  version="${KIND_VERSION:-v0.32.0}"
  tmpdir=$(mktemp -d)

  curl -fsSLo "$tmpdir/kind" \
    "https://kind.sigs.k8s.io/dl/${version}/kind-linux-${binary_arch}"
  sudo install -o root -g root -m 0755 "$tmpdir/kind" /usr/local/bin/kind
  rm -rf "$tmpdir"
}

install_helm() {
  local installer
  installer=$(mktemp)
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 -o "$installer"
  chmod 700 "$installer"
  "$installer"
  rm -f "$installer"
}

command -v kubectl >/dev/null 2>&1 || install_kubectl
command -v kind >/dev/null 2>&1 || install_kind
command -v helm >/dev/null 2>&1 || install_helm

echo
echo 'Installation finished.'
echo 'Open a new login session, then run: make doctor'
