# Spec Delta

## Purpose

Dostarcza oficjalnie wygenerowany szkielet serwisu Spring Boot na Java 21 z Gradle Kotlin DSL oraz ustalony podział pakietów pod przyszłe moduły domenowe i reguły ArchUnit.

## ADDED Requirements

### Requirement: Szkielet Spring Boot z oficjalnego Initializr

Projekt MUSI zawierać `build.gradle.kts`, `settings.gradle.kts`, `gradlew`, `gradle/wrapper/gradle-wrapper.jar` oraz `src/main/java/pl/portfolio/AppPortfolioApplication.java`, wygenerowane przez `start.spring.io/starter.zip` z `type=gradle-project-kotlin`, `language=java`, `javaVersion=21`, `packaging=jar`, `bootVersion=4.2.1`, `groupId=pl.portfolio`, `artifactId=app-portfolio`, `packageName=pl.portfolio` i zależnościami `web` oraz `validation` (w Boot 4 mapowanymi na `spring-boot-starter-webmvc` i `spring-boot-starter-validation`). Java toolchain MUSI być ustawiony na 21. W tym kroku NIE MOŻE zawierać Lomboka, WebFlux, JPA ani Spring Data MongoDB.

#### Scenario: Kompilacja szkieletu
- **WHEN** uruchamiane jest `./gradlew --no-daemon compileJava` (lokalnie lub w `eclipse-temurin:21-jdk`)
- **THEN** kompilacja kończy się pomyślnie, a wymagane pliki szkieletu istnieją

#### Scenario: Scalenie z istniejącym repozytorium
- **WHEN** archiwum Initializr jest rozpakowywane do roota repozytorium
- **THEN** `config/`, `.claude/`, `opencode.json` oraz reguły `.gitignore` chroniące `.keys/`, `var/` i `*.pem` pozostają nienaruszone, a wrapper jar jest śledzony przez Git

### Requirement: Podstawowa konfiguracja aplikacji

`src/main/resources/application.yml` MUSI ustawiać `server.port: 8080`, `spring.application.name: app-portfolio`, `spring.jackson.time-zone: Europe/Warsaw` oraz `spring.jackson.default-property-inclusion: non_null`.

#### Scenario: Odczyt konfiguracji bazowej
- **WHEN** aplikacja startuje z domyślnym profilem
- **THEN** nasłuchuje na porcie 8080, a serializacja JSON stosuje strefę `Europe/Warsaw` i pomija wartości `null`

### Requirement: Struktura pakietów modułowych

W `src/main/java/pl/portfolio` MUSZĄ istnieć pakiety z `package-info.java` opisującym odpowiedzialność: `common`, `identity`, `catalog`, `relations`, `datadict`, `sbom`, `vuln`, `policy`, `alerting`, `reporting`. Pakiet główny MUSI w `package-info.java` opisywać wewnętrzny podział każdego modułu na `api` (kontrolery i DTO), `domain` (serwisy, modele, porty) oraz `infra` (repozytoria Mongo, klienci HTTP, schedulery). Klasa `AppPortfolioApplication` MUSI pozostać w `pl.portfolio`, a pakiety NIE MOGĄ zawierać sztucznych pustych klas.

#### Scenario: Weryfikacja struktury i kompilacji
- **WHEN** sprawdzana jest zawartość `src/main/java/pl/portfolio` i uruchamiane jest `compileJava`
- **THEN** wszystkie dziesięć pakietów modułowych ma `package-info.java`, a kompilacja przechodzi
