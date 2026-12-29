---
name: todoist-task-runner
description: Run ready Todoist tasks for this project. Read config/todoist.yaml to locate the project/section, pick ready-to-do tasks, implement them, verify the result, then mark them as ready for review (do sprawdzenia). Use when the user asks to take a task from Todoist, execute the next Todoist task, or work from the configured Todoist backlog.
---

# Todoist Task Runner

Use this skill when work should be pulled from Todoist for this repository.

## Config

Source of truth: `config/todoist.yaml`.

Expected shape:
```yaml
todoist:
  project: Programowanko
  section: Aplikacja app portfolio
```
`project` and `section` select the Todoist scope. If the config changes, follow it.

## Project stack context

- Backend: Java 21 (LTS), Spring Boot (Spring MVC, Spring Security, Spring Data MongoDB), Gradle Kotlin DSL (`./gradlew`).
- Database: single MongoDB (replica set enabled in Docker Compose) — applications, relations, data dictionary, SBOM metadata/components, vulnerabilities, RBAC, alerts.
- Frontend: React + TypeScript + Vite in `frontend/` (Mantine, TanStack Query, Cytoscape).
- App runs on `http://localhost:8080` (one port for API and built SPA). Health endpoint is `GET http://localhost:8080/health` (NOT `/actuator/health`).
- Local JDK may not be installed on the host: `make` targets / `scripts/gradlew.sh` fall back to Docker with JDK 21 (`--network host` and `/var/run/docker.sock` so Testcontainers works on Linux).

## Workflow

By default execute **one** ready task per invocation (unless the user explicitly asks for N tasks or a full wave). Always do them in dependency-safe order.

1. **Read config**: load `config/todoist.yaml` and resolve `project` + `section` by name via Todoist tools (`find-projects`, `find-sections`). Never guess IDs. Section in this project: `Aplikacja app portfolio` in project `Programowanko`.
2. **List candidate tasks in that exact section**:
   - Call `find-tasks` with `projectId`, `sectionId`, `responsibleUserFiltering="all"`, `limit=100` (paginate with `cursor` while `hasMore` is true).
   - **Defensive client-side filtering (mandatory):** MCP `find-tasks` can return broader results when only `projectId` is given. Keep ONLY tasks where `task.sectionId === resolvedSectionId` AND (`task.labels` includes `app-portfolio` OR title starts with `[E` pattern `[EXX-YY]`).
   - Skip completed (`checked` / `completedAt`), deleted, or `isUncompletable` tasks.
3. **Pick ready tasks ("gotowe zadanka do robienia")**:
   - Skip tasks labeled `czeka` (or `waiting`). Never remove `czeka` from any task unless the user explicitly asks to unblock a wave.
   - Skip tasks labeled `do-sprawdzenia` — they are already implemented and waiting for human review.
   - **Dependencies (`Wymaga:` line in description):**
     - Format is `Wymaga: brak` or `Wymaga: E01-02 (6jGmr5M6Jr8PmcHg), E01-05 (6jGmr...)`.
     - `Wymaga: brak` (or missing line) → no dependencies.
     - For each `(<id>)` in `Wymaga:`, call `fetch-object({ id: "<id>" })`. A dependency is SATISFIED iff `object.checked === true` OR `object.completedAt` is set OR `object.labels` includes `do-sprawdzenia`. If `fetch-object` fails or returns not-found, treat that dependency as unsatisfied.
     - If ANY dependency is unsatisfied → skip this task for now (it is blocked). When reporting to the user, mention briefly which tasks were skipped due to open dependencies if helpful.
   - If the user named a specific task key (e.g. `E05-03`) or id, run that one (still respecting `Wymaga:` unless the user says "force").
   - **Order of multiple ready tasks:** lowest explicit Todoist `order`/`childOrder` if set, then numeric `[EXX-YY]` ascending (lower `XX`, then lower `YY`), then oldest `addedAt`.
4. **Understand before changing**:
   - Read the full task via `fetch-object({ id, includeChildren: true })` (it returns full `description`, not truncated preview) and its comments (`find-comments` / overview if available). Earlier review comments may contain fixes requested by the user — apply them.
   - Inspect `AGENTS.md`, `README.md`, `docs/adr/`, and existing code in the repo. Follow conventions strictly (Java 21 records for DTOs, no Lombok, Spring MVC not WebFlux, String UUID `@Id`, explicit tests).
5. **Implement**:
   - Make the smallest complete change satisfying the ticket's `Zakres` and respecting `Czego NIE robić`.
   - Keep scope 15–60 min; write down out-of-scope follow-ups in `Uwagi / next:` instead of expanding scope.
   - Add the tests required by `Kryteria akceptacji`. Never hit real external APIs (OSV, NVD, KEV, endoflife.date) in automated tests — use mocks / WireMock / MockRestServiceServer and recorded JSON fixtures.
6. **Verify**:
   - Run the exact `Weryfikacja:` command from the ticket plus the repo canonical checks when applicable:
     - `make check` (or `./gradlew check` via `scripts/gradlew.sh` before `make check` exists; `npm run lint && npm run build` / tests in `frontend/` for frontend tickets) — must be green.
     - `make up` then `curl -fsS http://localhost:8080/health` must return JSON with `"status":"ok"` and `"database":"up"` (exactly `{"status":"ok","database":"up"}`) for tasks touching app runtime/Docker/security. Use `make down` afterwards unless user wants stack up.
   - During early bootstrap tickets where a Makefile target does not exist yet, run the ticket's explicit verification command and mention it in `Jak sprawdzono:`.
   - **Do not claim done if checks fail.** Fix within scope or stop and report what failed (leave a comment describing the blocker only if abandoning; do not add `do-sprawdzenia` when broken).
7. **Commit locally (traceability)**:
   - If inside a git repo and checks pass, stage ONLY files belonging to this ticket (never `.env`, `.keys/`, secrets) and commit with message `[EXX-YY] <short ticket title>`. Do not push.
8. **Mark as ready for review ("do sprawdzenia")**:
   - Do **not** complete/close the task (`complete-tasks` forbidden unless user explicitly asks). Only the user closes tasks after review.
   - Add a Todoist comment via `add-comments` using the exact template below (in Polish).
   - Apply label `do-sprawdzenia` via `update-tasks({ tasks: [{ id: taskId, labels: [...existingLabelsWithoutDuplicates, "do-sprawdzenia"] }] })`. `update-tasks` **replaces all labels**, so merge carefully (keep `app-portfolio`, `BE`/`FE`, `type:*`, `area:*`, and keep `czeka` if it was there — user removes `czeka` when unblocking). Never send `projectId` or `sectionId` in `update-tasks`.

## Comment template

```text
Gotowe do sprawdzenia.

Co zrobiono:
- ... (w tym commit `<hash>` jeśli był commit)

Jak sprawdzono:
- ...

Uwagi / next:
- ...
```

## Safety / hygiene

- Never delete, edit or comment on tasks outside the resolved section (unless the user explicitly asks about a specific other task).
- Never touch tasks belonging to other projects (e.g. beauty saloon, other sections of `Programowanko` without `app-portfolio` and not in the target section).
- Never commit secrets, JWT private keys, API tokens, or `.env` files with real credentials.
- Backlog tasks intentionally have no due dates — do not add due dates or deadlines.
- Use Todoist tools for reads/writes (`find-tasks`, `fetch-object`, `add-comments`, `update-tasks`). Respect MCP limits (`add-comments` max 25/call, `update-tasks` max 25/call).
