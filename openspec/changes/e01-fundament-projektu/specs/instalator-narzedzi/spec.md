# Spec Delta

## Purpose

Umożliwia przygotowanie stacji roboczej pod rozwój aplikacji w sposób powtarzalny i bezpieczny, z wykrywaniem braków oraz trybem suchego uruchomienia niezmieniającym systemu.

## ADDED Requirements

### Requirement: Tryby sprawdzania, pomocy i suchego uruchomienia

Skrypt `scripts/install-tools.sh` MUSI obsługiwać `--help` (kod 0), `--check` (bez `sudo`, tabela narzędzi OK/BRAK z wersją, kod 1 przy brakach) oraz `DRY_RUN=1` wypisujący komendy bez ich wykonywania. Wszystkie komendy wymagające uprawnień MUSZĄ przechodzić przez funkcję `run_cmd`, która w `DRY_RUN=1` wyłącznie wypisuje polecenie i NIE MOŻE wywołać `sudo`.

#### Scenario: Pomoc i kontrola braków na maszynie bez JDK 21
- **WHEN** uruchamiane jest `--help`, a następnie `--check` na maszynie bez Javy 21
- **THEN** `--help` kończy się kodem 0, a `--check` wypisuje wersje `java`, `jq`, `git`, `curl`, `make`, `openssl`, `python3` i kończy się kodem 1

#### Scenario: Suche uruchomienie bez zmian w systemie
- **WHEN** uruchamiane jest `DRY_RUN=1 --yes`
- **THEN** skrypt wypisuje komendy instalacji, lecz NIE wywołuje `sudo` ani `apt-get`

### Requirement: Obsługa systemu Ubuntu/Debian i instalacja narzędzi CLI oraz JDK 21

Na Ubuntu/Debian skrypt MUSI instalować przez `apt-get update` oraz `apt-get install -y` wyłącznie brakujące pakiety CLI: `git`, `curl`, `ca-certificates`, `gnupg`, `make`, `openssl`, `python3`, `jq`, `unzip`, `zip`. Gdy `java -version` nie wskazuje wersji 21, MUSI zainstalować `openjdk-21-jdk` (lub `temurin-21-jdk` z repozytorium Adoptium po dodaniu klucza do `/etc/apt/keyrings/adoptium.gpg`) i wypisać `JAVA_HOME`. Na innym systemie skrypt MUSI wypisać listę narzędzi i zakończyć się kodem 2 bez wołania `sudo`.

#### Scenario: Idempotentna instalacja przy obecnych narzędziach
- **WHEN** wszystkie wymagane pakiety CLI i Java 21 są już obecne
- **THEN** skrypt NIE wywołuje `apt-get install` i kończy się pomyślnie

#### Scenario: Brak JDK 21 w repozytorium systemowym
- **WHEN** `apt-cache policy` nie pokazuje `openjdk-21-jdk`
- **THEN** skrypt dodaje repozytorium Adoptium z kluczem GPG zapisanym przez `gpg --dearmor` w `/etc/apt/keyrings/` i instaluje `temurin-21-jdk`

### Requirement: Obsługa Node.js 22 LTS i Docker CE z pluginem Compose

Skrypt MUSI wymagać `node -v` z wersją główną co najmniej 20; przy braku lub zbyt starej wersji MUSI użyć `$HOME/.nvm/nvm.sh` i `nvm install 22` bez `sudo`, a gdy nvm nie istnieje — dodać repozytorium NodeSource 22.x z kluczem `/etc/apt/keyrings/nodesource.gpg` i zainstalować `nodejs`. Gdy brak `docker` albo `docker compose version` zwraca błąd, MUSI dodać klucz `/etc/apt/keyrings/docker.asc` i repozytorium `download.docker.com/linux/<ID>` oraz zainstalować `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-buildx-plugin`, `docker-compose-plugin`, a następnie włączyć usługę i dodać użytkownika do grupy `docker` z komunikatem o przelogowaniu. Istniejącej instalacji NIE MOŻE nadpisywać. Tryb `--check` MUSI sprawdzać wersję Node oraz `docker compose version`.

#### Scenario: Obecny Node 22 przez nvm
- **WHEN** na maszynie działa Node v22 zainstalowany przez nvm
- **THEN** `--check` raportuje Node jako OK, a instalacja NIE podejmuje próby doinstalowania Node

#### Scenario: Sucha instalacja przy braku Node i Dockera
- **WHEN** uruchamiane jest `DRY_RUN=1 --yes` przy zasymulowanym braku Node i Dockera
- **THEN** wypisywane są komendy dodania kluczy GPG w `/etc/apt/keyrings/` oraz instalacji pakietów `nodejs`, `docker-ce` i `docker-compose-plugin`

### Requirement: Testowalność na atrapach komend bez ruszania systemu

`scripts/test-install-tools.sh` MUSI działać w tymczasowym katalogu `mktemp -d` usuwanym przez `trap ... EXIT`, z atrapami komend na początku `PATH` logującymi wywołania do `calls.log`, obejmującymi `java`, `javac`, `node`, `npm`, `docker`, `git`, `make`, `curl`, `jq`, `openssl`, `python3`, `gpg`, `apt-get`, `apt-cache`, `sudo`, `systemctl`, `usermod`. Test MUSI obejmować scenariusz A (wszystko obecne: `--check` → 0, brak `apt-get install` w `DRY_RUN`) oraz scenariusz B (brak `java` i `jq`: `--check` → 1, log zawiera `openjdk-21-jdk` i `jq`), a atrapa `sudo` MUSI mieć zero wywołań w `DRY_RUN` i `--check`.

#### Scenario: Scenariusz A — kompletne środowisko
- **WHEN** uruchamiany jest `bash scripts/test-install-tools.sh` z atrapami raportującymi Java 21, Node 22 i działający `docker compose`
- **THEN** `--check` zwraca 0, `DRY_RUN=1 --yes` nie loguje żadnego `apt-get install`, a katalog tymczasowy zostaje usunięty

#### Scenario: Scenariusz B — braki w środowisku
- **WHEN** atrapy zgłaszają brak `java` i `jq`
- **THEN** `--check` zwraca 1, `DRY_RUN=1 --yes` loguje pakiety `openjdk-21-jdk` i `jq`, a mock `sudo` ma 0 wywołań
