#!/usr/bin/env bash
# Weryfikuje, że .gitignore chroni sekrety i artefakty, zachowując wyjątki.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

MUST_IGNORE=(
  .env
  .keys/jwt-private.pem
  var/storage/sbom/a.json
  .gradle/cache
  build/libs/app.jar
  out/production
  frontend/node_modules/
  frontend/dist/
  app.log
  sample.p12
  sample.jks
)

MUST_NOT_IGNORE=(
  gradle/wrapper/gradle-wrapper.jar
  .env.example
)

for path in "${MUST_IGNORE[@]}"; do
  if ! git check-ignore -q "$path"; then
    printf 'BŁĄD: ścieżka powinna być ignorowana: %s\n' "$path" >&2
    exit 1
  fi
done

for path in "${MUST_NOT_IGNORE[@]}"; do
  if git check-ignore -q "$path"; then
    printf 'BŁĄD: ścieżka NIE powinna być ignorowana: %s\n' "$path" >&2
    exit 1
  fi
done

printf 'Weryfikacja .gitignore przeszła pomyślnie.\n'
