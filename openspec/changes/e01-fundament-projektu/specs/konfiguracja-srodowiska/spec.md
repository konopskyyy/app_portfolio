# Spec Delta

## Purpose

Dostarcza udokumentowany wzorzec zmiennych środowiskowych oraz punkt wejścia dla dewelopera: instalację narzędzi, mapę portów i indeks dokumentacji i kontraktów.

## ADDED Requirements

### Requirement: Wzorzec konfiguracji bez sekretów

`.env.example` MUSI zawierać z komentarzami po polsku zmienne: `MONGODB_URI=mongodb://127.0.0.1:27017/app_portfolio?directConnection=true`, `APP_FRONTEND_URL=http://localhost:15173`, `APP_JWT_PRIVATE_KEY_PATH=.keys/jwt-private.pem`, `APP_JWT_PUBLIC_KEY_PATH=.keys/jwt-public.pem`, `APP_JWT_TTL_SECONDS=3600`, `NVD_API_KEY=`, `APP_ALERT_WEBHOOK_ALLOW_PRIVATE=false`, `SPRING_MAIL_HOST=localhost`, `SPRING_MAIL_PORT=11025`, `APP_ADMIN_EMAIL=admin@example.com`, `APP_ADMIN_INITIAL_PASSWORD=`. Klucze API i hasła NIE MOGĄ zawierać prawdziwych wartości, a `.env` NIE MOŻE być śledzony przez Git.

#### Scenario: Kontrola wzorca i ignorowania plików
- **WHEN** uruchamiane jest `git check-ignore .env && ! git check-ignore .env.example`
- **THEN** sprawdzenie kończy się pomyślnie, a `grep` znajduje `MONGODB_URI`, `APP_JWT_PRIVATE_KEY_PATH`, `NVD_API_KEY` i `SPRING_MAIL_PORT` w `.env.example`

### Requirement: Dokumentacja instalacji i portów w README

`README.md` MUSI opisywać system (APM + SBOM/CVE + firewall/ekspozycja + słownik danych + polityki i alerty), sekcję **Instalacja narzędzi na PC** z `bash scripts/install-tools.sh --check` oraz `bash scripts/install-tools.sh` (lub `--yes`), informację o grupie `docker` (przelogowanie lub `newgrp docker`) i Docker fallbacku Gradle przy braku JDK, a także wzmiankę o skopiowaniu `.env.example` do `.env`. Tabela portów MUSI zawierać `8080` (API/SPA), `127.0.0.1:27017` (Mongo z `directConnection=true` dla klienta z hosta), `11025`/`18025` (Mailpit), `15173` (Vite dev) oraz ostrzeżenie o portach zajętych przez inne projekty (`2101`, `8025`, `1125`, `13306`, `18080`, `18573`). Nieistniejące endpointy NIE MOGĄ być opisywane bez oznaczenia „w przygotowaniu”.

#### Scenario: Weryfikacja punktu wejścia
- **WHEN** sprawdzany jest `README.md`
- **THEN** zawiera sekcję instalacji przez `scripts/install-tools.sh`, tabelę portów z `directConnection=true` i instrukcję przygotowania `.env`

### Requirement: Indeks dokumentacji i kontraktów

MUSZĄ istnieć `docs/README.md` z indeksem planowanych dokumentów oznaczonych epikami oraz `contracts/README.md` opisujący katalog `contracts/cyclonedx/` i plik `contracts/openapi.json`.

#### Scenario: Weryfikacja indeksów
- **WHEN** uruchamiane jest `ls docs/README.md contracts/README.md`
- **THEN** oba pliki istnieją i zawierają opis planowanych dokumentów oraz kontraktów
