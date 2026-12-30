# Propozycja zmiany

## Why

Repozytorium `app_portfolio` startuje z pustym szkieletem, więc kolejne epiki nie mają wspólnego fundamentu: ustalonego stosu, bezpiecznych reguł Git, narzędzi na stacji roboczej ani udokumentowanych decyzji architektonicznych. Pierwsza fala (epik E01, tickety E01-01…E01-14) musi przygotować środowisko pracy dla ludzi i agentów zanim powstanie logika biznesowa.

## What Changes

- Uporządkowanie repozytorium Git: `.gitattributes`, `.editorconfig`, scalony `.gitignore` chroniący sekrety, surowe SBOM-y i artefakty builda oraz weryfikacja tych reguł skryptem.
- Potwierdzenie konfiguracji pracy agentowej: `config/todoist.yaml` i skill `todoist-task-runner` śledzone w Git, bez duplikatów.
- Dodanie idempotencyjnego instalatora narzędzi na Ubuntu/Debian (`scripts/install-tools.sh`) z trybami `--help`, `--check`, `--yes`, `DRY_RUN=1`, instalacją CLI, JDK 21, Node.js 22 LTS oraz Docker CE z pluginem Compose; wraz z testem na atrapach komend (`scripts/test-install-tools.sh`).
- Wygenerowanie szkieletu backendu Spring Boot przez oficjalny Spring Initializr (Gradle Kotlin DSL, Java 21, `web`, `validation`) oraz struktury pakietów modułowych `pl.portfolio`.
- Wygenerowanie szkieletu frontendu React + TypeScript + Vite w `frontend/` z commitowanym `package-lock.json`.
- Dodanie wzorca konfiguracji `.env.example` bez prawdziwych sekretów.
- Spisanie decyzji architektonicznych ADR-0001 (stos i jedna MongoDB) oraz ADR-0002 (SBOM CycloneDX, PURL, źródła CVE i VEX) i konwencji projektu w `AGENTS.md` (z zasadami OpenSpec i Todoist).
- Przygotowanie `README.md` z instalacją narzędzi i tabelą portów oraz indeksów `docs/` i `contracts/`.
- Zainicjowanie OpenSpec w projekcie i opisanie zachowań pierwszej fali w specyfikacjach po polsku.

## Capabilities

### New Capabilities
- `higiena-repozytorium`: reguły końców linii, formatowania, ignorowania sekretów i artefaktów oraz śledzona konfiguracja Todoist.
- `instalator-narzedzi`: wykrywanie i bezpieczna instalacja narzędzi na PC w trybach sprawdzania, suchym i interaktywnym; testowalność na atrapach.
- `szkielet-backendu`: struktura projektu Gradle Kotlin DSL na Java 21 z bazowym pakietem `pl.portfolio` i podziałem na moduły domenowe.
- `szkielet-frontendu`: aplikacja SPA React + TypeScript + Vite w `frontend/` z powtarzalnym budowaniem.
- `konfiguracja-srodowiska`: dokumentowany wzorzec zmiennych środowiskowych i punkt wejścia dla człowieka (instalacja, porty, mapa dokumentacji).
- `decyzje-architektoniczne`: utrwalone decyzje ADR oraz zasady pracy agentów i ludzi w `AGENTS.md`, w tym przepływ OpenSpec i Todoist.

### Modified Capabilities
Brak — projekt nie ma jeszcze specyfikacji głównych.

## Impact

- Nowe pliki w root repo, `scripts/`, `docs/adr/`, `contracts/`, `frontend/`, `src/main/java/pl/portfolio/`, `openspec/` oraz `.agents/skills/`.
- Skalony `.gitignore` (bez usuwania wyjątków dla `gradle-wrapper.jar` i `.env.example`).
- Żadnych zmian w kontraktach REST, bazie danych ani istniejącym kodzie produkcyjnym (go nie ma); żadnych prawdziwych sekretów ani tokenów w repozytorium.
