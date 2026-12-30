#!/usr/bin/env bash
# Instalator narzędzi na PC dla projektu app_portfolio (Ubuntu/Debian).
set -euo pipefail

DRY_RUN="${DRY_RUN:-0}"
ASSUME_YES=0
MODE="install"

usage() {
  cat <<'EOF'
Użycie: bash scripts/install-tools.sh [OPCJE]

Instaluje narzędzia potrzebne do pracy nad app_portfolio na Ubuntu/Debian.

Opcje:
  --help           Wyświetla tę pomoc i kończy z kodem 0.
  --check          Sprawdza obecność i wersje narzędzi bez użycia sudo (kod 1 przy brakach).
  --yes            Instaluje brakujące narzędzia bez pytania o potwierdzenie.

Zmienne środowiskowe:
  DRY_RUN=1        Wypisuje komendy instalacji bez ich wykonywania (bez sudo).

Wymagane narzędzia: git, curl, ca-certificates, gnupg, make, openssl,
python3, jq, unzip, zip, Java 21, Node.js >= 20 (nvm 22 lub NodeSource),
Docker CE z pluginem Compose.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --help | -h)
      usage
      exit 0
      ;;
    --check)
      MODE="check"
      shift
      ;;
    --yes | -y)
      ASSUME_YES=1
      shift
      ;;
    *)
      printf 'Nieznana opcja: %s\n' "$1" >&2
      usage >&2
      exit 64
      ;;
  esac
done

# Wszystkie komendy modyfikujące system przechodzą przez tę funkcję.
# W trybie DRY_RUN=1 wyłącznie wypisują polecenie, bez wywołania sudo/apt-get.
run_cmd() {
  if [[ "$DRY_RUN" == "1" ]]; then
    printf '+ %s\n' "$*"
  else
    "$@"
  fi
}

detect_os_id() {
  local os_id=""
  if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    os_id="${ID:-}"
  fi
  printf '%s\n' "$os_id"
}

first_line() {
  "$@" 2>&1 | head -n 1 || true
}

java_major() {
  if ! command -v java >/dev/null 2>&1; then
    return 1
  fi
  local line major
  line="$(first_line java -version)"
  major="$(printf '%s' "$line" | sed -n 's/.*version "\([0-9][0-9]*\).*/\1/p' | head -n 1)"
  if [[ -z "$major" ]]; then
    major="$(printf '%s' "$line" | sed -n 's/.* \([0-9][0-9]*\)\..*/\1/p' | head -n 1)"
  fi
  [[ -n "$major" ]] || return 1
  printf '%s\n' "$major"
}

node_major() {
  if ! command -v node >/dev/null 2>&1; then
    return 1
  fi
  local line major
  line="$(first_line node -v)"
  major="$(printf '%s' "$line" | sed -n 's/^v\([0-9][0-9]*\).*/\1/p')"
  [[ -n "$major" ]] || return 1
  printf '%s\n' "$major"
}

docker_compose_version() {
  if ! command -v docker >/dev/null 2>&1; then
    return 1
  fi
  docker compose version >/dev/null 2>&1 || return 1
  first_line docker compose version
}

check_mode() {
  local missing=0
  printf '%-24s %-6s %s\n' 'NARZĘDZIE' 'STATUS' 'WERSJA'

  check_item() {
    local name="$1" version="$2"
    if [[ -n "$version" ]]; then
      printf '%-24s %-6s %s\n' "$name" 'OK' "$version"
    else
      printf '%-24s %-6s %s\n' "$name" 'BRAK' '-'
      missing=1
    fi
  }

  local java_ver=""
  local major
  if major="$(java_major)"; then
    if [[ "$major" == "21" ]]; then
      java_ver="$(first_line java -version)"
    else
      java_ver="" # wymagana jest dokładnie wersja 21
    fi
  fi
  check_item 'java (21)' "$java_ver"

  local cli_specs=(
    'jq:jq' 'git:git' 'curl:curl' 'make:make' 'openssl:openssl' 'python3:python3'
  )
  local spec cmd pkg version
  for spec in "${cli_specs[@]}"; do
    cmd="${spec%%:*}"
    pkg="${spec#*:}"
    version=""
    if command -v "$cmd" >/dev/null 2>&1; then
      if [[ "$cmd" == "openssl" ]]; then
        version="$(first_line openssl version)"
      else
        version="$(first_line "$cmd" --version)"
        [[ -n "$version" ]] || version="$(first_line "$cmd" -version)"
      fi
    fi
    check_item "$pkg" "$version"
  done

  local node_ver=""
  if major="$(node_major)" && (( major >= 20 )); then
    node_ver="v$(first_line node -v | sed 's/^v//')"
  fi
  check_item 'node (>= 20)' "$node_ver"
  check_item 'docker compose' "$(docker_compose_version || true)"

  if (( missing > 0 )); then
    printf '\nBrakujące lub nieaktualne narzędzia. Uruchom: bash scripts/install-tools.sh\n' >&2
    return 1
  fi
  printf '\nWszystkie wymagane narzędzia są dostępne.\n'
  return 0
}

install_cli_packages() {
  local -a missing_pkgs=()
  local spec cmd pkg
  local cli_packages=(
    'git:git' 'curl:curl' 'make:make' 'openssl:openssl' 'python3:python3'
    'jq:jq' 'unzip:unzip' 'zip:zip' 'gpg:gnupg'
  )
  for spec in "${cli_packages[@]}"; do
    cmd="${spec%%:*}"
    pkg="${spec#*:}"
    if ! command -v "$cmd" >/dev/null 2>&1; then
      missing_pkgs+=("$pkg")
    fi
  done
  if [[ ! -f /etc/ssl/certs/ca-certificates.crt ]]; then
    missing_pkgs+=('ca-certificates')
  fi

  if (( ${#missing_pkgs[@]} > 0 )); then
    printf 'Instalacja brakujących pakietów CLI: %s\n' "${missing_pkgs[*]}"
    run_cmd sudo apt-get update
    run_cmd sudo apt-get install -y "${missing_pkgs[@]}"
  fi
}

install_jdk21() {
  local major=""
  if major="$(java_major)" && [[ "$major" == "21" ]]; then
    printf 'Java 21 jest już zainstalowana (%s).\n' "$major"
    return 0
  fi

  if apt-cache policy openjdk-21-jdk 2>/dev/null | grep -Eq 'Candidate:([[:space:]]*)\(none\)'; then
    printf 'openjdk-21-jdk niedostępny w repo — dodaję repozytorium Adoptium.\n'
    run_cmd sudo install -d -m 0755 /etc/apt/keyrings
    run_cmd bash -c 'curl -fsSL https://packages.adoptium.net/artifactory/api/gpg/key/public | gpg --dearmor | sudo tee /etc/apt/keyrings/adoptium.gpg >/dev/null'
    run_cmd bash -c "echo 'deb [signed-by=/etc/apt/keyrings/adoptium.gpg] https://packages.adoptium.net/artifactory/deb ${VERSION_CODENAME:-noble} main' | sudo tee /etc/apt/sources.list.d/adoptium.list >/dev/null"
    run_cmd sudo apt-get update
    run_cmd sudo apt-get install -y temurin-21-jdk
  else
    printf 'Instalacja openjdk-21-jdk...\n'
    run_cmd sudo apt-get update
    run_cmd sudo apt-get install -y openjdk-21-jdk
  fi

  if [[ "$DRY_RUN" == "1" ]]; then
    printf 'JAVA_HOME (po instalacji): /usr/lib/jvm/java-21-openjdk-amd64\n'
  else
    local java_bin
    java_bin="$(readlink -f "$(command -v java)")"
    printf 'JAVA_HOME=%s\n' "$(dirname "$(dirname "$java_bin")")"
  fi
}

install_node() {
  local major=""
  if major="$(node_major)" && (( major >= 20 )); then
    printf 'Node.js jest już aktualny (v%s).\n' "$major"
    return 0
  fi

  if [[ -s "$HOME/.nvm/nvm.sh" ]]; then
    printf 'Instalacja Node.js 22 przez nvm (bez sudo)...\n'
    if [[ "$DRY_RUN" == "1" ]]; then
      printf '+ source "%s/.nvm/nvm.sh" && nvm install 22\n' "$HOME"
    else
      # shellcheck disable=SC1091
      source "$HOME/.nvm/nvm.sh"
      nvm install 22
    fi
  else
    printf 'Brak nvm — dodaję oficjalne repozytorium NodeSource 22.x.\n'
    run_cmd sudo install -d -m 0755 /etc/apt/keyrings
    run_cmd bash -c 'curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/nodesource.gpg >/dev/null'
    run_cmd bash -c 'echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list >/dev/null'
    run_cmd sudo apt-get update
    run_cmd sudo apt-get install -y nodejs
  fi
}

install_docker() {
  if docker_compose_version >/dev/null 2>&1; then
    printf 'Docker CE z pluginem Compose jest już zainstalowany.\n'
    return 0
  fi

  local os_id
  os_id="$(detect_os_id)"
  printf 'Instalacja Docker CE z oficjalnego repozytorium (%s)...\n' "$os_id"
  run_cmd sudo install -d -m 0755 /etc/apt/keyrings
  run_cmd bash -c "curl -fsSL https://download.docker.com/linux/${os_id}/gpg | sudo tee /etc/apt/keyrings/docker.asc >/dev/null"
  run_cmd bash -c "echo \"deb [arch=\$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/${os_id} ${VERSION_CODENAME:-noble} stable\" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null"
  run_cmd sudo apt-get update
  run_cmd sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  run_cmd systemctl enable --now docker
  run_cmd usermod -aG docker "$USER"
  printf 'Uwaga: członkostwo w grupie docker wymaga przelogowania lub wykonania: newgrp docker\n'
}

if [[ "$MODE" == "check" ]]; then
  check_mode
  exit $?
fi

OS_ID="$(detect_os_id)"
if [[ "$OS_ID" != "ubuntu" && "$OS_ID" != "debian" ]]; then
  printf 'Nieobsługiwany system (%s). Wymagane narzędzia: git, curl, ca-certificates, gnupg, make, openssl, python3, jq, unzip, zip, Java 21, Node.js >= 20, Docker CE + Compose plugin.\n' "${OS_ID:-nieznany}" >&2
  exit 2
fi

if [[ "$ASSUME_YES" != "1" && "$DRY_RUN" != "1" ]]; then
  printf 'Zainstalować brakujące narzędzia na tym komputerze? [t/N] '
  read -r answer
  if [[ "$answer" != "t" && "$answer" != "T" && "$answer" != "tak" ]]; then
    printf 'Anulowano.\n'
    exit 0
  fi
fi

install_cli_packages
install_jdk21
install_node
install_docker
printf 'Gotowe.\n'
