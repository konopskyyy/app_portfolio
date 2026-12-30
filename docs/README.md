# Indeks dokumentacji

Dokumenty projektu `app_portfolio` pogrupowane według epików. Pliki oznaczone jako „planowane” powstaną wraz z realizacją wskazanego epiku.

## Decyzje architektoniczne (E01)

- [ADR-0001: Stos technologiczny i pojedyncza MongoDB](adr/0001-stack-i-baza-danych.md) — Java 21, Spring MVC, Gradle Kotlin DSL, MongoDB replica set, limit dokumentu 16 MB.
- [ADR-0002: CycloneDX, PURL, źródła CVE i model podatności z VEX](adr/0002-sbom-cve-i-vex.md) — format SBOM, klucz komponentu, trzy kolekcje podatności, ochrona triage, limity API.

## Planowane dokumenty

| Dokument | Epik | Status |
| --- | --- | --- |
| Konfiguracja środowiska i Docker Compose (`make check`, `/health`) | E02 | planowane |
| Modele danych i indeksy MongoDB | E03 | planowane |
| Architektura importu SBOM i dopasowań CVE | E04 | planowane |
| Polityki, alerty i webhooki | E05 | planowane |
| Słownik danych i kontrakty JSON Schema | E06 | planowane |
| Firewall, ekspozycja i graf powiązań | E07 | planowane |
| Testy, CI i obserwowalność | E08 | planowane |

## Konwencje i specyfikacje

- [AGENTS.md](../AGENTS.md) — twarde zasady dla agentów i ludzi.
- [openspec/](../openspec/) — specyfikacje zachowania i zmiany (po polsku).
- [contracts/README.md](../contracts/README.md) — indeks kontraktów.
