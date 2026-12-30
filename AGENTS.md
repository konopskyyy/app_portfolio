# AGENTS.md — konwencje projektu `app_portfolio`

Plik jest wiążący dla agentów i ludzi pracujących w tym repozytorium. Specyfikacje zachowania znajdują się w `openspec/` i są pisane **po polsku** (nagłówki strukturalne OpenSpec pozostają w formie wymaganej przez schemat).

## Stos technologiczny

- **Backend**: Java 21 LTS, Spring Boot 4.x ze **Spring MVC** (`spring-boot-starter-webmvc`) — **zakaz WebFlux**, **Spring Data MongoDB** (brak JPA / Hibernate / Spring Data Relational), Gradle Kotlin DSL z `gradle/libs.versions.toml` (od E02).
- **Frontend**: React + TypeScript + Vite w katalogu `frontend/` (SPA).
- **Baza danych**: jedna MongoDB z replica set (transakcje ACID); szczegóły w `docs/adr/0001-stack-i-baza-danych.md` i `docs/adr/0002-sbom-cve-i-vex.md`.
- **Kompilacja Javy bez lokalnego JDK**: `docker run --rm --network host -v "$PWD":/workspace -w /workspace eclipse-temurin:21-jdk ./gradlew --no-daemon compileJava`.

## Konwencje kodu

- **Zakaz Lomboka** (`@Data`, `@Getter`, `@Builder` itd.). DTO to `record`; dokumenty MongoDB to **jawne klasy** z jawnymi konstruktorami, getterami i setterami.
- Identyfikatory dokumentów to `String` w formacie UUID, dziedziczone z `org.springframework.data.annotation.Id` w klasie bazowej rozszerzającej `BaseDocument` (od E02/E03).
- Indeksy deklarowane jawnie przez `@Indexed` i `@CompoundIndexes`, z `spring.data.mongodb.auto-index-creation: true`.
- Kontrolery wyłącznie w warstwie `api`, logika domenowa w `domain`, integracje i repozytoria w `infra`.

## Struktura pakietów

W `src/main/java/pl/portfolio` znajdują się moduły: `common`, `identity`, `catalog`, `relations`, `datadict`, `sbom`, `vuln`, `policy`, `alerting`, `reporting`. Każdy z nich ma `package-info.java` opisujący odpowiedzialność oraz wewnętrzny podział `api` (kontrolery i DTO), `domain` (serwisy, modele, porty) i `infra` (repozytoria Mongo, klienci HTTP, schedulery). Klasa startowa `AppPortfolioApplication` pozostaje w `pl.portfolio`. Nie tworzymy sztucznych pustych klas „na zapas”.

## Testy

- **Zakaz odwołań do prawdziwego internetu** w testach: używamy mocków HTTP (np. WireMock/MockWebServer) oraz fixture w `src/test/resources/fixtures/`.
- MongoDB w testach integracyjnych przez **Testcontainers** (`mongodb` z replica set, gdy testowane są transakcje).
- Weryfikacja jakości kodu: `(od E02: make check)` oraz `(od E02: /health)` po uruchomieniu aplikacji.

## Praca z Todoist (`todoist-task-runner`)

- Źródło zadań: `config/todoist.yaml` (projekt `Programowanko`, sekcja `Aplikacja app portfolio`).
- **Pomijaj** zadania z labelem `czeka` (lub `waiting`) oraz `do-sprawdzenia` — te drugie są zaimplementowane i czekają na review człowieka. Nigdy nie zdejmuj `czeka` bez wyraźnej prośby użytkownika.
- Przed podjęciem zadania sprawdź pole `Wymaga:` — każda wskazana zależność musi być zamknięta albo mieć label `do-sprawdzenia`.
- Kolejność pracy: przeczytaj pełny opis zadania (`fetch`), zaimplementuj zakres, uruchom Weryfikację z opisu (oraz `make check` i `/health` wg skilla, gdy istnieją), wykonaj lokalny commit.
- Po commicie dodaj komentarz `Gotowe do sprawdzenia.` (Co zrobiono / Jak sprawdzono / Uwagi) i label `do-sprawdzenia` (scalony z obecnymi). **NIE zamykaj zadań** — robi to wyłącznie człowiek po review.

## Przepływ OpenSpec

- `openspec/specs/` opisuje zachowanie wdrożone w głównym branchu; `openspec/changes/<nazwa>/` zawiera propozycję, projekt techniczny, specyfikację delty i listę zadań dla zmiany.
- Przed zmianą zachowania: utwórz lub zaktualizuj change i zweryfikuj go komendą `npx --yes @fission-ai/openspec validate <nazwa>`.
- Wszystkie artefakty (`proposal.md`, `design.md`, `tasks.md`, `spec.md`) pisane są po polsku; wymagane przez schemat nagłówki (`## Purpose`, `## ADDED Requirements`, `### Requirement:`, `#### Scenario:`, `**WHEN**`, `**THEN**`) pozostają w formie z szablonu.
- Po review i merge change archiwizujemy przez `openspec archive <nazwa>`, co aktualizuje `openspec/specs/`.

## Bezpieczeństwo

- Nie commituj `.env`, kluczy `.keys/`, certyfikatów `*.pem` / `*.p12` ani prawdziwych tokenów i haseł. Wzorzec zmiennych to `.env.example`; reguły ignorowania weryfikuje `bash scripts/verify-gitignore.sh`.
- Instalator narzędzi `scripts/install-tools.sh` w trybach `--check` i `DRY_RUN=1` nie może wywoływać `sudo` ani modyfikować systemu (test: `bash scripts/test-install-tools.sh`).
