# Zadania

## 1. Fundament repozytorium i konfiguracja agentowa

- [x] 1.1 E01-01: Utworzyć `.gitattributes` i `.editorconfig`, sprawdzić konfigurację Git i zweryfikować `git status -sb && git check-ignore .env .keys/test.pem`
- [x] 1.2 E01-03: Zweryfikować `config/todoist.yaml`, frontmatter i sekcje `.claude/skills/todoist-task-runner/SKILL.md` oraz brak ignorowania plików agentowych przez Git

## 2. Instalator narzędzi na PC i jego testy

- [x] 2.1 E01-04: Napisać `scripts/install-tools.sh` z trybami `--help`, `--check`, `--yes`, `DRY_RUN=1`, `run_cmd`, pakietami CLI i JDK 21; zweryfikować `bash -n`, `--help`, `--check` i suchy run
- [x] 2.2 E01-05: Rozszerzyć instalator o Node.js 22 LTS (nvm lub NodeSource) i Docker CE z Compose z zachowaniem idempotencji; zweryfikować `--check` i `bash -n`
- [x] 2.3 E01-06: Napisać `scripts/test-install-tools.sh` z atrapami komend i scenariuszami A/B; zweryfikować `bash scripts/test-install-tools.sh` oraz 0 wywołań `sudo`

## 3. Szkielet backendu i struktura pakietów

- [x] 3.1 E01-02: Pobrać stabilną wersję Boot 4.x (4.2.1) i wygenerować szkielet przez `start.spring.io/starter.zip`, scalić `.gitignore`, ustawić `application.yml`; zweryfikować `compileJava` w JDK 21
- [x] 3.2 E01-07: Scalić `.gitignore` po Initializr i dodać `scripts/verify-gitignore.sh`; zweryfikować ignorowanie sekretów i nieignorowanie `gradle-wrapper.jar` oraz `.env.example`
- [x] 3.3 E01-10: Dodać `package-info.java` dla `common`, `identity`, `catalog`, `relations`, `datadict`, `sbom`, `vuln`, `policy`, `alerting`, `reporting` oraz opis podziału `api`/`domain`/`infra`; zweryfikować `compileJava`

## 4. Szkielet frontendu

- [x] 4.1 E01-12: Wygenerować `frontend/` przez `npm create vite@latest frontend -- --template react-ts`, zainstalować zależności i zweryfikować `npm --prefix frontend run build`

## 5. Decyzje architektoniczne i konwencje

- [x] 5.1 E01-08: Napisać `docs/adr/0001-stack-i-baza-danych.md` w formacie MADR z uzasadnieniem limitu 16 MB i replica set; zweryfikować obecność sekcji i frazy `16 MB`
- [x] 5.2 E01-09: Napisać `docs/adr/0002-sbom-cve-i-vex.md` z tabelą trzech kolekcji i ochroną triage; zweryfikować frazę `vulnerability_triage`
- [x] 5.3 E01-11: Napisać `AGENTS.md` ze stosem, zakazami, zasadami Todoist i przepływem OpenSpec; zweryfikować `grep -E 'Lombok|WebFlux|czeka|do-sprawdzenia' AGENTS.md`

## 6. Konfiguracja środowiska i dokumentacja wejściowa

- [x] 6.1 E01-13: Dodać `.env.example` z komentarzami po polsku i bez sekretów oraz wzmiankę o `.env` w README; zweryfikować `git check-ignore .env && ! git check-ignore .env.example`
- [x] 6.2 E01-14: Napisać `README.md` z instalacją narzędzi i tabelą portów, `docs/README.md` oraz `contracts/README.md`; zweryfikować `grep -q 'install-tools.sh' README.md && ls docs/README.md contracts/README.md`

## 7. Weryfikacja całej fali

- [x] 7.1 Uruchomić `openspec validate e01-fundament-projektu`, kompilację backendu, build frontendu, test instalatora i test `.gitignore`, a następnie wykonać jeden commit dla całej fali i oznaczyć 14 ticketów w Todoist jako `do-sprawdzenia`

## Workflow follow-up

- Po review człowieka: zaktualizować specyfikacje główne przez `openspec archive e01-fundament-projektu` i zamknąć zadania w Todoist (wyłącznie człowiek).
