# OpenSpec lab: Bug Tracker with .NET and GitHub Copilot CLI

A hands-on lab for Spec-Driven Development (SDD). You build a small Bug Tracker, one feature at a time. For each feature you do the same loop: propose, review, apply, verify, archive.

| Item | Value |
|---|---|
| Time | 2 to 3 hours |
| Level | Intermediate C# developer. No OpenSpec experience is necessary. |
| Agent | GitHub Copilot CLI |
| Spec tool | [OpenSpec](https://github.com/Fission-AI/OpenSpec) (`@fission-ai/openspec`) |
| App | ASP.NET Core Minimal API, one static page, xUnit tests |

## The loop

```mermaid
flowchart TD
    P[Propose: proposal, specs, design, tasks] --> R[Review the artifacts]
    R --> Q{Are they correct?}
    Q -->|No| P
    Q -->|Yes| A[Apply: tests first, then code]
    A --> V[Verify: dotnet test, openspec validate, run the app]
    V --> D{Are all tasks done?}
    D -->|No| A
    D -->|Yes| Z[Archive the change]
```

## What you build

| Feature | Result |
|---|---|
| `create-bug` | A form and `POST /api/bugs`. This feature also creates the solution. |
| `list-bugs` | A table and `GET /api/bugs`, newest first |
| `triage-bug` | `POST /api/bugs/{id}/triage`. Status goes from `New` to `Triaged`. |

The full requirements are in [requirements.md](requirements.md).

## Files in this folder

| File | Purpose |
|---|---|
| `README.md` | This lab |
| `requirements.md` | Product requirements. The input for each proposal. |
| `openspec-config.yaml` | Project context and rules for OpenSpec |

There is no application code in this folder. The agent writes the code during the lab.

## Before you start

You need:

1. .NET 10 SDK. Check with `dotnet --version`.
2. Node.js 20.19.0 or later. Check with `node --version`.
3. GitHub Copilot CLI, signed in. Check with `copilot --version`.
4. Git.
5. A NuGet feed that has `xunit` and `Microsoft.AspNetCore.Mvc.Testing`.

On a restricted Windows machine, do the setup skill of this repository first: [openspec-restricted-windows-setup](../../.github/skills/openspec-restricted-windows-setup/SKILL.md). It installs OpenSpec from the internal npm registry and keeps the tools in a folder that the daily reset does not delete.

## Part 1: Setup and the first feature

### Step 1: Make the lab repository

Use a folder that is kept after the daily reset.

```powershell
mkdir bug-tracker; cd bug-tracker
git init
```

Copy `requirements.md` and `openspec-config.yaml` from this folder into `bug-tracker`.

### Step 2: Install OpenSpec

Use a fixed version. The generated files in this lab were checked with version 2.3.0.

```powershell
npm install -g @fission-ai/openspec@2.3.0
openspec --version
```

### Step 3: Initialize OpenSpec for Copilot

```powershell
openspec init --tools github-copilot --no-copilot-cloud --scope project
```

| Option | Why |
|---|---|
| `--tools github-copilot` | Makes the skills for GitHub Copilot |
| `--no-copilot-cloud` | Does not add files for the Copilot cloud agent |
| `--scope project` | Puts the skills in the repository, not in the user profile |

The command makes these items:

```
.agents/skills/openspec-explore/
.agents/skills/openspec-propose/
.agents/skills/openspec-apply-change/
.agents/skills/openspec-update-change/
.agents/skills/openspec-sync-specs/
.agents/skills/openspec-archive-change/
.agents/skills/openspec/
openspec/config.yaml
openspec/specs/
openspec/changes/archive/
```

Copilot CLI reads project skills from `.agents/skills`.

### Step 4: Set the project context

Replace the generated configuration with the lab configuration. Then commit.

```powershell
Move-Item -Force openspec-config.yaml openspec\config.yaml
git add -A
git commit -m "Set up OpenSpec"
```

Read `openspec/config.yaml`. It has three parts:

| Part | Effect |
|---|---|
| `context` | Facts that the agent cannot find in the code |
| `rules` | Rules for each artifact (proposal, specs, tasks) |
| `operations` | Guidance for the apply step |

### Step 5: Start Copilot CLI and check the skills

```powershell
copilot
```

In the session:

```
/skills list
```

The list must show the `openspec-*` skills. If it does not, enter `/skills reload`.

### Step 6: Propose `create-bug`

```
/openspec-propose @requirements.md Plan only the create-bug feature. Include the scaffolding for the solution, the API project, the test project, the static page and LAB-README.md. Do not include list-bugs or triage-bug behavior.
```

If the slash command is not available, write: `Use the openspec-propose skill.` Then add the same text.

The agent makes these files. It does not change project code in this step.

```
openspec/changes/create-bug/
  proposal.md                  What changes and why
  design.md                    How it is built
  tasks.md                     Ordered checklist
  specs/<capability>/spec.md   Requirements and scenarios (a delta)
```

### Step 7: Review the artifacts

Read each file. Make sure that:

- Each requirement in `requirements.md` for `create-bug` has a scenario.
- Each API scenario gives an HTTP status code.
- The scenarios are testable. A scenario such as "the page looks good" is not testable.
- `tasks.md` puts the tests before the implementation.
- The proposal says what is out of scope.

Then validate the format:

```powershell
openspec validate create-bug
```

If something is wrong, tell the agent what to change. For example:

```
/openspec-update-change create-bug Add a scenario for a title that has only spaces. Expected result: 400.
```

Do not continue until the artifacts are correct. A correction here is cheap. A correction in the code is not.

### Step 8: Apply the change

Start a new conversation first. This removes the planning discussion from the context. The artifacts are in files, so nothing is lost.

```
/clear
/openspec-apply-change create-bug
```

The agent does the tasks in order and marks each task as done in `tasks.md`. Approve each tool request only after you read it.

### Step 9: Verify

```powershell
dotnet test
openspec validate create-bug
dotnet run --project src/BugTracker.Api
```

1. All tests must pass.
2. Open the URL that `dotnet run` shows. Create a bug with a valid title.
3. Create a bug with an empty title. The page must show an error.
4. Open `tasks.md`. All checkboxes must be marked.

Then ask for a review of the diff against the spec:

```
/review Compare the changes with openspec/changes/create-bug/specs. List each scenario that has no test.
```

### Step 10: Archive

```
/clear
/openspec-archive-change create-bug
```

The change moves to `openspec/changes/archive/`. The delta becomes part of the main specs in `openspec/specs/`. Commit the result.

```powershell
openspec list --specs
git add -A
git commit -m "Add create-bug"
```

## Part 2: The other two features

Do the same loop again. Work alone or in a group of two or three persons.

### Feature A: `list-bugs`

| Step | Command |
|---|---|
| Propose | `/clear` then `/openspec-propose @requirements.md Plan only the list-bugs feature.` |
| Review | Read `openspec/changes/list-bugs/`. Run `openspec validate list-bugs`. |
| Apply | `/clear` then `/openspec-apply-change list-bugs` |
| Verify | `dotnet test`, then run the app |
| Archive | `/clear` then `/openspec-archive-change list-bugs` |

Make sure that the spec has scenarios for:

- The newest bug is first.
- A title longer than 50 characters is cut and ends with `…`.
- A bug with no severity shows `Untriaged`.

### Feature B: `triage-bug`

| Step | Command |
|---|---|
| Propose | `/clear` then `/openspec-propose @requirements.md Plan only the triage-bug feature.` |
| Review | Read `openspec/changes/triage-bug/`. Run `openspec validate triage-bug`. |
| Apply | `/clear` then `/openspec-apply-change triage-bug` |
| Verify | `dotnet test`, then run the app |
| Archive | `/clear` then `/openspec-archive-change triage-bug` |

Make sure that the spec has scenarios for:

- A valid triage sets the severity and the status `Triaged`. Result: `200`.
- An unknown id. Result: `404`.
- A missing or unsupported severity. Result: `400`.
- A bug that is already `Triaged`. Result: `409`, and the bug does not change.
- The `Triage` button is disabled until a severity is selected.

## Part 3: Discussion

- What information was in the spec that is usually lost in a chat?
- Which defect did you find in the review step, before there was code?
- Did the tests-first order change the code?
- Where can this loop be used in your own repositories? Where is it too heavy?

## Reference

### OpenSpec skills (core profile, version 2.3.0)

| Skill | Purpose |
|---|---|
| `/openspec-explore` | Examine an idea before you make a change |
| `/openspec-propose` | Make a change with all planning artifacts |
| `/openspec-update-change` | Correct the artifacts of a change |
| `/openspec-apply-change` | Do the tasks of a change |
| `/openspec-sync-specs` | Merge the delta specs into the main specs |
| `/openspec-archive-change` | Archive a completed change |

More workflows (for example `verify`) are available with `openspec config profile`. That command writes to the user profile. On a machine with a daily reset, you must run it again each day.

### OpenSpec CLI

| Command | Purpose |
|---|---|
| `openspec list` | Show the open changes |
| `openspec list --specs` | Show the main specs |
| `openspec show <name>` | Show a change or a spec |
| `openspec validate <name>` | Check the format of a change or a spec |
| `openspec update` | Make the skills again after an OpenSpec upgrade |

### Copilot CLI

| Input | Purpose |
|---|---|
| `@path` | Add a file to the prompt |
| `/clear` or `/new` | Start a new conversation |
| `/skills list` | Show the skills |
| `/skills reload` | Load the skills again |
| `/review` | Review the changes |
| `/context` | Show the context window usage |

## Why a new conversation for each command

- The context window stays small.
- The agent does not mix details from an earlier feature into the current feature.
- It shows that the spec files hold the necessary information. The chat history does not.

## Why tests first

If the agent writes the tests after the code, the tests describe what the code does. If the agent writes the tests first, the tests describe what the spec requires. Only the second type can show that the code is wrong.

## Troubleshooting

| Symptom | Action |
|---|---|
| `/openspec-propose` is not found | Enter `/skills reload`. Make sure that `.agents/skills` is in the repository root and that you started `copilot` there. |
| `openspec` is not recognized | Load the environment script from the setup skill. |
| `dotnet restore` fails | The package is not in the NuGet feed. Do not add a public feed. Ask the platform team. |
| The agent writes code during the propose step | Stop it. Discard the code changes with Git. Run the propose command again. |
| The agent creates the solution a second time | Stop it. Tell it that the scaffolding exists and that it must change the existing projects. |

## Status

- The `openspec init` output, the skill names and the configuration file were checked with OpenSpec 2.3.0.
- The lab was not run from start to end with Copilot CLI and the .NET SDK. Run it one time before you teach it.

## Credit

The exercise (a Bug Tracker in three features) and the sequence of steps come from the [AI Spec-Driven Development Workshop](https://github.com/improving/ai-sdd-openspec-workshop) by Improving. That workshop uses Node.js, React and Devin Desktop. All text in this folder is new. No file from that repository is in this folder.
