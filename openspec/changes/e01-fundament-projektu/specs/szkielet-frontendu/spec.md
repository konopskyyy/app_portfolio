# Spec Delta

## Purpose

Udostępnia szkielet jednostronicowej aplikacji React + TypeScript + Vite wygenerowany oficjalnym CLI, gotowy do późniejszego rozwoju interfejsu i weryfikacji w CI.

## ADDED Requirements

### Requirement: Szkielet SPA z oficjalnego szablonu react-ts

Katalog `frontend/` MUSI zawierać projekt wygenerowany przez `npm create vite@latest frontend -- --template react-ts`, w tym `package.json` ze skryptami `dev`, `build`, `lint`, `preview`, pliki `tsconfig*.json` oraz `vite.config.ts`. W tym kroku NIE MOŻE instalować Mantine, Cytoscape ani react-router.

#### Scenario: Weryfikacja plików szablonu
- **WHEN** sprawdzany jest `frontend/package.json` i konfiguracja TypeScript/Vite
- **THEN** obecne są skrypty `dev`, `build`, `lint`, `preview` oraz pliki `tsconfig*.json` i `vite.config.ts`

### Requirement: Powtarzalna instalacja i budowanie

`frontend/package-lock.json` MUSI być commitowany w repozytorium, natomiast `frontend/node_modules/` i `frontend/dist/` MUSZĄ być ignorowane przez Git. Komenda `npm --prefix frontend install && npm --prefix frontend run build` MUSI kończyć się pomyślnie i tworzyć katalog `frontend/dist`.

#### Scenario: Budowanie aplikacji
- **WHEN** uruchamiane jest `npm --prefix frontend install && npm --prefix frontend run build`
- **THEN** budowanie kończy się pomyślnie, powstaje `frontend/dist`, a `git check-ignore frontend/node_modules frontend/dist` potwierdza ignorowanie obu katalogów
