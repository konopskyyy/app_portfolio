# Projekt techniczny

## Kontekst

Repozytorium zawiera obecnie wyłącznie `.gitignore`, `README.md`, `config/todoist.yaml`, `opencode.json`, skill `todoist-task-runner` oraz zainicjowany OpenSpec. Na hoście dostępne są Node 22 (przez nvm), Docker i Make, natomiast brak lokalnego JDK 21 — kompilację Javy wykonuje się w kontenerze `eclipse-temurin:21-jdk`. Motywacja zmiany znajduje się w `proposal.md`, a kontrakt zachowania w `specs/`.

## Cele / Poza zakresem

**Cele:**
- Powtarzalne przygotowanie środowiska PC i repozytorium bez modyfikacji systemu w trybach `--check` i `DRY_RUN=1`.
- Szkielety backendu i frontendu wygenerowane oficjalnymi CLI, bez ręcznego składania konfiguracji.
- Jednoznaczna dokumentacja decyzji, pakietów, konwencji i portów dla kolejnych fal.

**Poza zakresem:**
- Kod biznesowy, kontrolery REST, modele domenowe, integracje HTTP z zewnętrznymi API CVE.
- Docker Compose, Makefile, CI/CD, Testcontainers i konfiguracja Mongo poza bazowymi wartościami `application.yml` (wchodzą w skład E02 i E03).

## Decyzje

1. **OpenSpec jako źródło specyfikacji (schema `spec-driven`).** Zainicjowano w trybie projektowym (`--scope project`, `--tools opencode`), aby artefakty były współdzielone w Git i widoczne dla agentów OpenCode. Odrzucono konfigurację globalną, bo specyfikacje są specyficzne dla tego repozytorium.
2. **Sześć spójnych capability zamiast jednego na ticket.** Zachowania pogrupowano według trwałych granic systemu (`higiena-repozytorium`, `instalator-narzedzi`, `szkielet-backendu`, `szkielet-frontendu`, `konfiguracja-srodowiska`, `decyzje-architektoniczne`), aby kolejne fale mogły rozszerzać istniejące specyfikacje bez duplikatów.
3. **Język polski treści przy angielskich markerach schematu.** `openspec/config.yaml` wskazuje język polski; tytuły, opisy i wymagania pisane są po polsku, a nagłówki `### Requirement:` / `#### Scenario:` i kroki `**WHEN**` / `**THEN**` pozostają w formie wymaganej przez walidator OpenSpec.
4. **Oficjalne CLI dla szkieletów.** Spring Initializr (`start.spring.io/starter.zip`) i `npm create vite@latest` gwarantują aktualne wersje i poprawny wrapper Gradle / lockfile npm. Alternatywa ręcznego pisania plików została odrzucona w ticketach E01-02 i E01-12.
5. **Instalator bez `curl | sudo bash`.** Klucze GPG trafiają do `/etc/apt/keyrings/` przez `gpg --dearmor`, a wszystkie komendy przechodzą przez `run_cmd` umożliwiający `DRY_RUN=1`. Dzięki temu test na atrapach (E01-06) potrafi zagwarantować zero wywołań `sudo`.
6. **Kolejność wg zależności Todoist.** Praca przebiega w porządku topologicznym z pól `Wymaga:`, dzięki czemu każdy ticket ma już przygotowane pliki wejściowe.

## Ryzyka / Kompromisy

- **[Ryzyko] Initializr nadpisze istniejący `.gitignore` lub usunie wpisy chroniące sekrety** → po rozpakowaniu scalenie `.gitignore` i uruchomienie `scripts/verify-gitignore.sh` (E01-07).
- **[Ryzyko] Brak lokalnego JDK 21 uniemożliwi `compileJava`** → kompilacja przez `docker run --rm --network host -v "$PWD":/workspace -w /workspace eclipse-temurin:21-jdk ./gradlew --no-daemon compileJava`, zgodnie z weryfikacją E01-02.
- **[Ryzyko] Atrapy w E01-06 przepuszczą prawdziwe wywołanie sieciowe lub `sudo`** → `BIN` na początku `PATH` zawiera atrapy dla wszystkich komend używanych przez instalator, a test asercjonuje 0 wywołań `sudo` w `DRY_RUN` i `--check`.
- **[Ryzyko] Aktualna wersja Vite/React wygeneruje skrypt `lint` w innym kształcie** → sprawdzenie `frontend/package.json` i uruchomienie `npm --prefix frontend run build` jako kryterium akceptacji.

## Plan wdrożenia

Wszystkie 14 ticketów E01 wykonuje się na jednym nowym branchu `openspec/fala-a-e01`, w kolejności zależności, z weryfikacją po każdym tickecie i jednym commitem po zakończeniu całej fali. Po commicie każdy ticket otrzymuje komentarz `Gotowe do sprawdzenia.` i label `do-sprawdzenia`; zadania nie są zamykane.

## Otwarte pytania

Brak — zakres i kryteria akceptacji wszystkich 14 ticketów są jednoznaczne.
