# Spec Delta

## Purpose

Utrwala w repozytorium decyzje o stosie, modelu danych SBOM/CVE i konwencjach pracy, aby kolejne fale implementacji oraz agenci mieli jednoznaczne, weryfikowalne reguły.

## ADDED Requirements

### Requirement: ADR-0001 — stos technologiczny i pojedyncza MongoDB

`docs/adr/0001-stack-i-baza-danych.md` MUSI być w formacie MADR (Status: accepted, Kontekst, Decyzja, Konsekwencje, Alternatywy) i uzasadniać Java 21 LTS, Spring MVC (zakaz WebFlux), Gradle Kotlin DSL z `libs.versions.toml` oraz jedną MongoDB z replica set (transakcje ACID) zamiast SQL + Mongo. Konsekwencje MUSZĄ obejmować limit dokumentu 16 MB (surowe BOM-y jako `.json.gz` na wolumenie, metadane i komponenty w osobnych dokumentach), filtrowanie tablic przez `elemMatch` oraz wymóg replica set dla transakcji.

#### Scenario: Weryfikacja ADR-0001
- **WHEN** uruchamiane jest `test -f docs/adr/0001-stack-i-baza-danych.md && grep -q '16 MB' docs/adr/0001-stack-i-baza-danych.md`
- **THEN** plik istnieje, zawiera sekcje Kontekst, Decyzja, Konsekwencje i opis limitu 16 MB oraz wymogu replica set

### Requirement: ADR-0002 — CycloneDX, PURL, źródła CVE i ochrona triage VEX

`docs/adr/0002-sbom-cve-i-vex.md` MUSI opisywać wejście CycloneDX JSON 1.4/1.5/1.6 (SPDX poza MVP), klucz komponentu oparty na PURL z fallbackiem `(type, group, name)` oraz tabelę kolekcji `vulnerabilities` (katalog CVE + CVSS + EPSS + KEV), `vulnerability_matches` (zmaterializowane dopasowanie aplikacja/komponent/CVE z `fixedVersions`) i `vulnerability_triage` (decyzje człowieka VEX). Dokument MUSI stanowić, że `vulnerability_triage` NIE MOŻE być nadpisywane przez re-skan, oraz określać źródła i limity: OSV `querybatch` (max 1000 zapytań na batch), CISA KEV JSON, EPSS FIRST.org, NVD API 2.0 wyłącznie do CVSS (5 req/30 s bez klucza) i `endoflife.date` z cache 24 h.

#### Scenario: Weryfikacja ADR-0002
- **WHEN** sprawdzany jest `docs/adr/0002-sbom-cve-i-vex.md`
- **THEN** zawiera tabelę trzech kolekcji, zasadę ochrony `vulnerability_triage` oraz opis limitów źródeł zewnętrznych

### Requirement: Konwencje projektu w `AGENTS.md` z przepływem OpenSpec i Todoist

`AGENTS.md` w root MUSI określać stos (Java 21, Spring Boot MVC, Spring Data MongoDB bez JPA, React+Vite w `frontend/`), zakaz Lomboka i WebFlux, rekordy dla DTO, jawne klasy dokumentów, `String` UUID z `BaseDocument`, indeksy `@Indexed`/`@CompoundIndexes` z `auto-index-creation: true`, zakaz odwołań do prawdziwego internetu w testach (mocki HTTP i fixture w `src/test/resources/fixtures/`) oraz Mongo przez Testcontainers. Sekcja Todoist MUSI opisywać `config/todoist.yaml`, pomijanie `czeka` i `do-sprawdzenia`, sprawdzanie `Wymaga:`, komentarz `Gotowe do sprawdzenia.` z labelem `do-sprawdzenia` oraz zakaz zamykania zadań przez agenta. Komendy powstające w późniejszych epikach MUSZĄ być oznaczone jako „od E02”. Plik MUSI też opisywać przepływ OpenSpec (`openspec/specs/`, `openspec/changes/`, `openspec validate`) i język polski specyfikacji.

#### Scenario: Weryfikacja konwencji
- **WHEN** uruchamiane jest `grep -E 'Lombok|WebFlux|czeka|do-sprawdzenia' AGENTS.md`
- **THEN** wszystkie cztery wyrażenia są obecne, a opis pakietów zgadza się ze strukturą `src/main/java/pl/portfolio`
