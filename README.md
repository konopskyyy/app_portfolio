# app_portfolio

System inwentaryzacji i oceny bezpieczeństwa aplikacji: **katalog aplikacji i powiązań (APM)**, **SBOM i podatności CVE**, **firewall / ekspozycja**, **słownik danych** oraz **polityki i alerty**.

Architektura i decyzje domenowe:

- [ADR-0001: Stos technologiczny i pojedyncza MongoDB](docs/adr/0001-stack-i-baza-danych.md)
- [ADR-0002: CycloneDX, PURL, źródła CVE i ochrona triage VEX](docs/adr/0002-sbom-cve-i-vex.md)
- [AGENTS.md](AGENTS.md) — konwencje dla agentów i ludzi
- [Indeks dokumentacji](docs/README.md) i [kontrakty](contracts/README.md)

## Instalacja narzędzi na PC

Instalator (`scripts/install-tools.sh`) przygotowuje Ubuntu/Debian: narzędzia CLI, JDK 21, Node.js 22 LTS oraz Docker CE z pluginem Compose.

```bash
bash scripts/install-tools.sh --check   # sprawdzenie braków, bez sudo
bash scripts/install-tools.sh           # instalacja po potwierdzeniu
bash scripts/install-tools.sh --yes     # instalacja bez pytania
DRY_RUN=1 bash scripts/install-tools.sh --yes  # podgląd komend bez zmian w systemie
bash scripts/test-install-tools.sh      # test instalatora na atrapach komend
```

Po instalacji Dockera dodaj użytkownika do grupy `docker` (instalator robi to automatycznie), a następnie **przeloguj się** lub wykonaj `newgrp docker`, aby nie używać `sudo` przy komendach Dockera.

Gdy na maszynie nie ma lokalnego JDK 21, kompilację i testy Gradle można uruchomić w kontenerze (Docker fallback):

```bash
docker run --rm --network host -v "$PWD":/workspace -w /workspace \
  eclipse-temurin:21-jdk ./gradlew --no-daemon compileJava
```

## Przygotowanie środowiska

Skopiuj wzorzec zmiennych i uzupełnij lokalne wartości (prawdziwe klucze i hasła zostają poza repozytorium):

```bash
cp .env.example .env
```

`.env`, `.keys/` oraz `*.pem` są ignorowane przez Git; reguły sprawdza `bash scripts/verify-gitignore.sh`.

## Porty

| Port | Przeznaczenie | Uwagi |
| --- | --- | --- |
| `8080` | API backendu / SPA | `server.port` w `application.yml` |
| `127.0.0.1:27017` | MongoDB | `directConnection=true` dla klienta z hosta; replica set wymagany dla transakcji |
| `11025` | Mailpit SMTP | odbiór maili i alertów e-mail |
| `18025` | Mailpit UI | interfejs webowy Mailpita |
| `15173` | Vite dev server | frontend w `frontend/` |

**Uwaga — konflikty portów z innymi projektami na tej samej maszynie:** `2101`, `8025`, `1125`, `13306`, `18080`, `18573` są już używane. Nie przypisuj ich bez sprawdzenia.

Endpointy aplikacji (poza kontrolerem startowym) są **w przygotowaniu** i powstaną w kolejnych epikach.

## Specyfikacje OpenSpec

Wszystkie specyfikacje i propozycje zmian są pisane po polsku w `openspec/`. Bieżąca fala: `openspec/changes/e01-fundament-projektu/`. Walidacja:

```bash
npx --yes @fission-ai/openspec validate e01-fundament-projektu
```
