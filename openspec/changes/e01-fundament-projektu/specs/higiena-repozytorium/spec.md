# Spec Delta

## Purpose

Zapewnia spójne końce linii, formatowanie plików oraz ochronę przed przypadkowym zatwierdzeniem sekretów, surowych SBOM-ów i artefaktów builda, a także utrzymuje konfigurację pracy agentowej w repozytorium.

## ADDED Requirements

### Requirement: Spójne końce linii i formatowanie

Repozytorium MUSI zawierać `.gitattributes` z regułą `* text=auto eol=lf`, oznaczeniem `*.jar binary` oraz `gradlew text eol=lf`, a także `.editorconfig` ustawiający UTF-8, LF, 4 spacje dla Java i 2 spacje dla JSON, YAML, JS oraz TS.

#### Scenario: Sprawdzenie plików porządkowych
- **WHEN** deweloper otwiera `.gitattributes` i `.editorconfig` w katalogu głównym repozytorium
- **THEN** oba pliki istnieją i zawierają wymagane reguły końców linii oraz wcięć

### Requirement: Ochrona sekretów i artefaktów przez `.gitignore`

Scalony `.gitignore` MUSI ignorować `.gradle/`, `build/`, `out/`, `.idea/`, `*.iml`, `.vscode/`, `node_modules/`, `frontend/dist/`, `.env`, `.env.*`, `.keys/`, `*.pem`, `*.p12`, `var/` i `*.log`, a jednocześnie NIE MOŻE ignorować `gradle/wrapper/gradle-wrapper.jar` ani `.env.example`.

#### Scenario: Weryfikacja ignorowanych ścieżek
- **WHEN** uruchamiany jest skrypt `scripts/verify-gitignore.sh`
- **THEN** `git check-ignore` potwierdza ignorowanie `.keys/jwt-private.pem`, `.env` i `var/storage/sbom/a.json`, a dla `gradle/wrapper/gradle-wrapper.jar` i `.env.example` zwraca kod 1

#### Scenario: Zachowanie wyjątków po scaleniu z Initializr
- **WHEN** `.gitignore` zostaje scalony po wygenerowaniu szkieletu Spring Boot
- **THEN** reguły `!gradle/wrapper/gradle-wrapper.jar` oraz `!.env.example` pozostają aktywne

### Requirement: Śledzona konfiguracja Todoist i brak duplikatów skilla

Plik `config/todoist.yaml` MUSI wskazywać projekt `Programowanko` i sekcję `Aplikacja app portfolio`, a `.claude/skills/todoist-task-runner/SKILL.md` MUSI zawierać frontmatter z `name` i `description` oraz sekcje Workflow, Comment template i Safety. Reguły NIE MOGĄ być powielane w innych katalogach, a `.gitignore` NIE MOŻE ignorować tych plików ani `opencode.json`.

#### Scenario: Weryfikacja konfiguracji agenta
- **WHEN** uruchamiana jest komenda weryfikacyjna z ticketu E01-03
- **THEN** `config/todoist.yaml` ma wymagane `project` i `section`, `SKILL.md` zawiera zasady pomijania `czeka` i `do-sprawdzenia`, a `git check-ignore` dla tych plików zwraca kod 1
