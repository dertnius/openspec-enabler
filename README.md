# openspec-enabler

GitHub Copilot Agent Skill to install and run [OpenSpec](https://github.com/Fission-AI/OpenSpec) (`@fission-ai/openspec`) on a restricted corporate Windows machine:

- Internal npm registry only (Artifactory, Nexus, or similar)
- No admin rights
- Profile (AppData, home folder) reset each day

Works with Copilot agent mode in VS Code, the Copilot CLI, the Copilot cloud agent, and Claude Code.

## Install

Copy the skill folder into your repository:

```
<your-repo>/.github/skills/openspec-restricted-windows-setup/
```

Keep it in the repo. A personal skill in `~/.copilot/skills/` is lost when the profile is reset.

## Configure

Replace the `{{...}}` placeholders. The full list is in [SKILL.md](.github/skills/openspec-restricted-windows-setup/SKILL.md#placeholders). The minimum set:

| Placeholder | Example |
|---|---|
| `{{TOOLS_DIR}}` | `C:\Users\envuser\dev\tools` |
| `{{NPM_REGISTRY_URL}}` | `https://artifactory.corp/api/npm/npm-remote/` |
| `{{CORP_CA_PEM}}` | `C:\Users\envuser\dev\tools\certs\corp-root-ca.pem` |
| `{{OPENSPEC_VERSION}}` | `1.10.0` |

You can also keep the placeholders. The agent then asks for each missing value.

## Use

In Copilot chat (agent mode), ask:

> Set up OpenSpec in this repo.

## Contents

| Path | Purpose |
|---|---|
| `SKILL.md` | Step-by-step procedure for the agent |
| `scripts/openspec-env.ps1` | Environment script (PowerShell) |
| `scripts/openspec-env.cmd` | Environment script (cmd.exe, for when a GPO blocks PowerShell scripts) |
| `assets/gitlab-ci-openspec.yml` | GitLab CI validation job |
| `assets/vscode-settings.json` | VS Code terminal profile that loads the environment script |
| `references/troubleshooting.md` | Error table |

## Templates

Standalone HTML pages. Download the file and open it in a browser; it needs no build or server.

| Template | Purpose |
|---|---|
| [Template 1: database-only change, brownfield, no tests](templates/template-1-database-only-brownfield.html) | Add OpenSpec to an existing SQL Server database (AdventureWorks2022 example), then make pure SQL changes step by step, with SQL verify scripts, snapshots and a rollback round trip in place of a test suite |

Download: open the file on GitHub and use **Download raw file**, or run
`curl -LO https://raw.githubusercontent.com/dertnius/openspec-enabler/main/templates/template-1-database-only-brownfield.html`

## Security

- Never commit registry tokens. Put them in `.npmrc` outside the repo, or in a masked CI/CD variable.
- OpenSpec telemetry and update checks are turned off with `OPENSPEC_TELEMETRY=0` and `DO_NOT_TRACK=1`.

## License

MIT
