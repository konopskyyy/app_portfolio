# Kontrakty

Katalog kontraktów wymiany danych i interfejsów `app_portfolio`.

## Zawartość

- `contracts/cyclonedx/` — przykładowe i wzorcowe dokumenty SBOM w formacie CycloneDX JSON 1.4/1.5/1.6 oraz fixture testowe (planowane od E04).
- `contracts/openapi.json` — specyfikacja OpenAPI REST API backendu (planowana od E02/E03).

## Zasady

- Kontrakty są wersjonowane w repozytorium i traktowane jako źródło prawdy dla integracji backend–frontend.
- Surowe BOM-y dostarczone przez użytkowników nie są commitowane jako kontrakty; trafiają na wolumen jako `.json.gz` zgodnie z ADR-0001.
- Dopóki plik nie istnieje, jego status pozostaje „w przygotowaniu” — nie opisujemy nieistniejących endpointów jako działających.
