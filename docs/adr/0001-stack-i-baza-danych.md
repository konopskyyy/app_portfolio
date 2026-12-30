# ADR-0001: Stos technologiczny i pojedyncza baza MongoDB

- Status: accepted
- Data: 2026-12-30
- Epik: E01
- Decydenci: zespół projektu `app_portfolio`

## Kontekst

`app_portfolio` łączy w jednym systemie: katalog aplikacji i ich powiązań (APM), import i analizę SBOM oraz podatności CVE, widok ekspozycji/firewalli, słownik danych, polityki bezpieczeństwa i alertowanie. Dane są silnie powiązane (aplikacja → komponenty → dopasowania CVE → decyzje triage → polityki → alerty), a część z nich ma postać dokumentów o zmiennej strukturze (CycloneDX JSON, schematy JSON Schema, metadane PURL).

Na etapie startowym nie ma kodu produkcyjnego ani danych historycznych, więc decyzje o stosie i modelu pamięci warto utrwalić przed pierwszymi migracjami i integracjami.

## Decyzja

1. **Java 21 LTS** — długoterminowe wsparcie oraz zgodność z bibliotekami potrzebnymi w dalszych epikach (CycloneDX, `org.apache.maven:maven-artifact` / `ComparableVersion`, `packageurl-java`).
2. **Spring Boot z Spring MVC** (`spring-boot-starter-webmvc`) — synchroniczny model żądań bez reaktywności; **zakaz WebFlux**.
3. **Gradle Kotlin DSL** z katalogiem wersji `gradle/libs.versions.toml` (wprowadzanym w E02) — spójne zarządzanie zależnościami i wtyczkami.
4. **Pojedyncza baza MongoDB z replica set** zamiast rozdzielenia na SQL + MongoDB:
   - transakcje ACID wymagają replica set (nawet jednowęzłowego w dev);
   - jeden spójny model dokumentowy dla katalogu, SBOM, podatności i polityk;
   - brak dodatkowego silnika i operacji łączenia danych między bazami.
5. **Frontend: React + TypeScript + Vite** w katalogu `frontend/`, budowany niezależnie od backendu.

## Konsekwencje

- **Limit dokumentu BSON 16 MB** w MongoDB: surowe pliki BOM są zapisywane jako `.json.gz` na wolumenie (`var/`), a w bazie trafiają wyłącznie metadane i komponenty w osobnych dokumentach powiązanych identyfikatorem aplikacji/BOM. Żaden dokument kolekcji nie może przekroczyć 16 MB.
- **Filtrowanie tablic** wymaga operatora `$elemMatch`, aby warunki na wielu polach elementu dotyczyły tego samego elementu tablicy (np. komponent + wersja + zakres).
- **Transakcje ACID wymagają replica set** — lokalne środowisko dev i CI muszą uruchamiać Mongo jako `rs0`, a aplikacja łączy się przez `mongodb://127.0.0.1:27017/app_portfolio?directConnection=true`.
- **Indeksy** zdefiniowane jawnie adnotacjami `@Indexed` / `@CompoundIndexes` z `spring.data.mongodb.auto-index-creation: true` (konfiguracja w E02/E03).
- Jedna baza oznacza wspólny cykl kopii zapasowych i wspólny plan pojemności; nie wprowadzamy osobnego magazynu relacyjnego.

## Alternatywy

| Alternatywa | Dlaczego odrzucona |
| --- | --- |
| PostgreSQL + MongoDB | Podwójny model danych, konieczność synchronizacji i łączeń między bazami bez realnej korzyści dla dokumentowego SBOM. |
| Spring WebFlux / R2DBC | Brak wymagań reaktywnych; znacznie wyższa złożoność testów i debugowania przy integracjach HTTP. |
| Maven | Z mniejszą elastycznością konfiguracji wielomodułowej i katalogu wersji niż Gradle Kotlin DSL. |
| Zapis całego BOM jako dokument MongoDB | Ryzyko przekroczenia limitu 16 MB dla dużych SBOM-ów oraz trudne aktualizacje pojedynczych komponentów. |
