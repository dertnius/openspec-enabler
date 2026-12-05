# Bug Tracker: product requirements (.NET)

This file is the input for the OpenSpec lab in [README.md](README.md).
Give it to the agent with `@requirements.md`.

## Goal

Build a small Bug Tracker web application. It is a demo for a Spec-Driven Development (SDD) lab. It is not a production system.

## Technology

| Part | Choice |
|---|---|
| Runtime | .NET 10 (`net10.0`) |
| Backend | ASP.NET Core Minimal API, C# |
| Frontend | One static page: `wwwroot/index.html` with plain JavaScript and CSS |
| Storage | In memory. One singleton store. No database. |
| Tests | xUnit and `Microsoft.AspNetCore.Mvc.Testing` (`WebApplicationFactory`) |
| Time | `TimeProvider`, so that tests can set the clock |

Rules for the technology:

- Do not use npm, a JavaScript framework, or a CDN link. The page must work with no internet access.
- Use only NuGet packages from the configured NuGet feed. Do not add a new feed.
- Turn on nullable reference types. Treat warnings as errors.

## Solution layout

```
BugTracker.sln
src/BugTracker.Api/            Minimal API, in-memory store, wwwroot/index.html
tests/BugTracker.Api.Tests/    xUnit tests
LAB-README.md                  How to build, test and run
```

Commands that must work from the repository root:

```powershell
dotnet build
dotnet test
dotnet run --project src/BugTracker.Api
```

## Test discipline

- Use Red, Green, Refactor.
- For each scenario in a spec, write a test that fails first. Then write the code.
- Each task list must have this order: tests, implementation, refactor.

## Data model

| Field | Type | Rule |
|---|---|---|
| `id` | GUID | Set by the server |
| `title` | string | Required. Not blank. Maximum 100 characters after trim. |
| `description` | string or null | Optional |
| `severity` | `P1`, `P2`, `P3` or null | Optional at creation |
| `status` | `New` or `Triaged` | `New` at creation |
| `createdAt` | UTC date and time | Set by the server from `TimeProvider` |

JSON uses camelCase names. Enums are strings.

## Features

The user asks for one feature at a time. Make OpenSpec artifacts for that feature only.

### create-bug

API:

- `POST /api/bugs` with `title`, `description` (optional) and `severity` (optional).
- Valid input: return `201 Created` with the new bug and a `Location` header.
- Invalid title or unsupported severity: return `400` as a validation problem (`application/problem+json`). Do not create a bug.

Page:

- Headings: `Bug Tracker`, `Create Bug`, `Bugs`.
- One form with Title, Description and Severity. Severity has an empty first option.
- After a successful submit: show a confirmation, clear the form, and show the new bug in the list.
- After a failed submit: show the error text. Keep the values in the form.
- If the server does not answer, or the answer is not JSON, show an error. Do not throw an uncaught script error.
- An empty list shows exactly `No bugs yet.`
- The page stays usable on a narrow screen.

Scaffolding:

- Only this feature creates the solution, the two projects and `LAB-README.md`.

### list-bugs

API:

- `GET /api/bugs` returns all bugs. The newest bug is first.

Page:

- One table row for each bug with Title, Severity, Status and Created.
- A title longer than 50 characters shows the first 50 characters and then `…`.
- A bug with no severity shows `Untriaged`.
- Created shows the local date and time of the browser.

### triage-bug

API:

- `POST /api/bugs/{id}/triage` with `severity`.
- Valid request for a `New` bug: set the severity, set the status to `Triaged`, return `200` with the updated bug.
- Unknown id: `404`.
- Missing or unsupported severity: `400`.
- Bug that is already `Triaged`: `409`. Do not change the bug.

Page:

- Each `New` row has a severity selector and a `Triage` button.
- The button is disabled until a severity is selected.
- After success, the row shows the severity and status from the server answer.
- A `Triaged` row shows its values and no triage controls.
- After a failure, show the error text. Do not change the row.

## Out of scope

- Login, roles, edit, delete.
- A database or a file store.
- More pages, routes or navigation.

## Rules for the agent

- Do not create the solution again after `create-bug`. Later features change the existing projects.
- Do not rewrite `LAB-README.md` unless the user asks for it.
- When a feature changes the API, also change the page and the tests in the same change.
- A feature is complete only when the API behavior, the page behavior and the tests are all in the spec and in the tasks.
