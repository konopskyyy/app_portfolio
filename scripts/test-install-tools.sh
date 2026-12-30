#!/usr/bin/env bash
# Test scripts/install-tools.sh na atrapach komend — bez ruszania systemu PC.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="$ROOT/scripts/install-tools.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

BIN="$TMP/bin"
CALLS="$TMP/calls.log"
OUT="$TMP/output.log"
mkdir -p "$BIN"
: > "$CALLS"

make_mock() {
  local name="$1" body="$2"
  cat > "$BIN/$name" <<MOCK
#!/usr/bin/env bash
printf '%s %s\n' '$name' "\$*" >> '$CALLS'
$body
MOCK
  chmod +x "$BIN/$name"
}

reset_mocks() {
  local scenario="$1"
  rm -rf "$BIN"
  mkdir -p "$BIN"
  : > "$CALLS"

  if [[ "$scenario" == "A" ]]; then
    make_mock java 'printf '\''openjdk version "21.0.5" 2024-10-15\n'\'''
    make_mock jq 'printf '\''jq-1.7.1\n'\'''
  fi

  make_mock javac 'exit 0'
  make_mock node 'printf '\''v22.20.0\n'\'''
  make_mock npm 'printf '\''10.9.0\n'\'''
  make_mock docker 'if [[ "${1:-}" == "compose" ]]; then printf '\''Docker Compose version v5.6.1\n'\''; exit 0; fi; exit 0'
  make_mock git 'printf '\''git version 2.43.0\n'\'''
  make_mock make 'printf '\''GNU Make 4.3\n'\'''
  make_mock curl 'printf '\''curl 8.5.0\n'\'''
  make_mock openssl 'printf '\''OpenSSL 3.0.13\n'\'''
  make_mock python3 'printf '\''Python 3.12.3\n'\'''
  make_mock unzip 'printf '\''UnZip 6.00\n'\'''
  make_mock zip 'printf '\''Zip 3.0\n'\'''
  make_mock gpg 'exit 0'
  make_mock apt-get 'exit 0'
  make_mock apt-cache 'printf '\''openjdk-21-jdk:\n  Candidate: 21.0.13.1\n'\'''
  make_mock sudo 'exit 0'
  make_mock systemctl 'exit 0'
  make_mock usermod 'exit 0'
}

run_installer() {
  local status=0
  PATH="$BIN:$PATH" bash "$INSTALLER" "$@" > "$OUT" 2>&1 || status=$?
  printf '%s\n' "$status"
}

assert_eq() {
  local expected="$1" actual="$2" message="$3"
  if [[ "$expected" != "$actual" ]]; then
    printf 'BŁĄD: %s (oczekiwano %s, otrzymano %s)\n' "$message" "$expected" "$actual" >&2
    cat "$OUT" >&2
    exit 1
  fi
}

assert_no_mocked_calls() {
  local pattern="$1" message="$2"
  if grep -Eq "$pattern" "$CALLS"; then
    printf 'BŁĄD: %s\n' "$message" >&2
    cat "$CALLS" >&2
    exit 1
  fi
}

# --help
reset_mocks "A"
assert_eq "0" "$(run_installer --help)" "instalator --help powinien zwrócić 0"
assert_no_mocked_calls '.*' "--help nie powinien wywoływać żadnej atrapy"

# Scenariusz A: wszystko obecne
reset_mocks "A"
assert_eq "0" "$(run_installer --check)" "scenariusz A: --check powinien zwrócić 0"
assert_no_mocked_calls 'sudo|apt-get' "scenariusz A: --check nie może wołać sudo ani apt-get"
assert_eq "0" "$(DRY_RUN=1 run_installer --yes)" "scenariusz A: DRY_RUN=1 --yes powinien zwrócić 0"
if grep -q 'apt-get install' "$CALLS"; then
  printf 'BŁĄD: scenariusz A: DRY_RUN nie może wywołać apt-get install\n' >&2
  cat "$CALLS" >&2
  exit 1
fi
assert_no_mocked_calls 'sudo|apt-get' "scenariusz A: DRY_RUN nie może wywołać sudo ani apt-get"

# Scenariusz B: brak java i jq
reset_mocks "B"
assert_eq "1" "$(run_installer --check)" "scenariusz B: --check powinien zwrócić 1"
assert_no_mocked_calls 'sudo|apt-get' "scenariusz B: --check nie może wołać sudo ani apt-get"
assert_eq "0" "$(DRY_RUN=1 run_installer --yes)" "scenariusz B: DRY_RUN=1 --yes powinien zwrócić 0"
assert_no_mocked_calls 'sudo|apt-get' "scenariusz B: DRY_RUN=1 --yes nie może wywołać sudo ani apt-get"
for package in openjdk-21-jdk jq; do
  if ! grep -q "$package" "$OUT"; then
    printf 'BŁĄD: scenariusz B: brak pakietu %s w wypisanych komendach\n' "$package" >&2
    cat "$OUT" >&2
    exit 1
  fi
done

printf 'Wszystkie scenariusze testu instalatora przeszły pomyślnie.\n'
