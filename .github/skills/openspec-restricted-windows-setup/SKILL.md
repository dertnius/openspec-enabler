---
name: openspec-restricted-windows-setup
description: 'Install, configure and run OpenSpec (@fission-ai/openspec) on a locked-down corporate Windows machine with an internal npm registry, no internet access, no admin rights, and a profile that is reset each day. Use when the user asks to install OpenSpec, set up OpenSpec, run openspec init, fix "openspec is not recognized", fix npm registry or certificate errors for OpenSpec, or add OpenSpec validation to GitLab CI.'
license: MIT
---

# OpenSpec on a restricted Windows network

Use this skill to install and run OpenSpec when:
- The network allows only internal repositories (Artifactory, Nexus, or similar).
- The Windows profile is reset each day (AppData and the home folder are not kept).
- The user has no admin rights.

Write all messages to the user in plain, short sentences (ASD-STE100 style).

## Files in this skill

| File | Use |
|---|---|
| [scripts/openspec-env.ps1](scripts/openspec-env.ps1) | Environment script. Copy to `{{TOOLS_DIR}}` and fill in the placeholders. |
| [scripts/openspec-env.cmd](scripts/openspec-env.cmd) | Same as above, for when a GPO blocks PowerShell scripts. |
| [assets/gitlab-ci-openspec.yml](assets/gitlab-ci-openspec.yml) | GitLab CI job template. |
| [assets/vscode-settings.json](assets/vscode-settings.json) | VS Code terminal profile that loads the environment script. |
| [references/troubleshooting.md](references/troubleshooting.md) | Error table. Read it when a command fails. |

## Placeholders

Replace these values before you run commands. If a value is not known, keep the placeholder. Then tell the user which value to get and from whom (usually the platform or DevOps team).

| Placeholder | Meaning | Example |
|---|---|---|
| `{{DEV_ROOT}}` | Folder that is kept after the daily reset | `C:\Users\envuser\dev` |
| `{{TOOLS_DIR}}` | Folder for tools | `{{DEV_ROOT}}\tools` |
| `{{NODE_ZIP_SOURCE}}` | Internal location of the portable Node.js Windows .zip | `https://artifactory.corp/generic/nodejs/node-v22.x-win-x64.zip` |
| `{{NPM_REGISTRY_URL}}` | Internal npm registry (remote or virtual repository) | `https://artifactory.corp/api/npm/npm-remote/` |
| `{{NPM_AUTH_TOKEN}}` | Registry auth token, if needed. The user enters it. | — |
| `{{CORP_CA_PEM}}` | Company root CA in PEM format | `{{TOOLS_DIR}}\certs\corp-root-ca.pem` |
| `{{HTTP_PROXY}}` | Corporate proxy, if npm needs one. Empty if not. | `http://proxy.corp:8080` |
| `{{OPENSPEC_VERSION}}` | Pinned OpenSpec version | `1.10.0` |
| `{{AI_TOOL_ID}}` | OpenSpec tool ID. Get it from `openspec init --help`. | `github-copilot` |
| `{{REPO_DIR}}` | Repository where OpenSpec is set up | `{{DEV_ROOT}}\my-service` |
| `{{NPM_REGISTRY_HOST_PATH}}` | `{{NPM_REGISTRY_URL}}` without `https://` (for `.npmrc` auth lines) | `artifactory.corp/api/npm/npm-remote/` |
| `{{INTERNAL_NODE_IMAGE}}` | Internal container image with Node 20.19 or later | `registry.corp/base/node:22` |

## Important: terminal sessions in Copilot

Each terminal command that Copilot runs can start in a new shell. Environment variables from an earlier command are then lost.

Load the environment script **in the same command** as each OpenSpec or npm command:

```powershell
. {{TOOLS_DIR}}\openspec-env.ps1; openspec --version
```

Do not assume that an earlier command loaded the script.

## Step 1: Check Node.js

OpenSpec needs Node.js 20.19.0 or later.

```powershell
node --version
```

If Node is missing or too old:
1. Download the portable Windows .zip from `{{NODE_ZIP_SOURCE}}`.
2. Extract it to `{{TOOLS_DIR}}\node`. Make sure that `node.exe` is directly in that folder.

The .zip needs no installer and no admin rights.

## Step 2: Install the environment script

1. Copy [scripts/openspec-env.ps1](scripts/openspec-env.ps1) to `{{TOOLS_DIR}}\openspec-env.ps1`.
2. Replace the placeholders in the copy.
3. Remove the proxy lines if `{{HTTP_PROXY}}` is empty.

The script puts the npm prefix, cache and config under `{{TOOLS_DIR}}`, because AppData is lost each day. It also sets `OPENSPEC_TELEMETRY=0` and `DO_NOT_TRACK=1`. These stop telemetry and update checks, so that OpenSpec makes no outbound calls.

Do not use `openspec config set telemetry.enabled false` as the only control. It writes to the profile, which is reset each day. The environment variables have higher priority.

If the registry needs auth, tell the user to add this line to `{{TOOLS_DIR}}\.npmrc` themselves. Use the host part of `{{NPM_REGISTRY_URL}}`, without `https:`:

```
//artifactory.corp/api/npm/npm-remote/:_authToken={{NPM_AUTH_TOKEN}}
```

Never ask for the token in chat. Never write the token yourself.

If only the `@fission-ai` scope is on a different registry, add this line to `.npmrc`:

```
@fission-ai:registry={{NPM_REGISTRY_URL}}
```

If the execution policy blocks the .ps1 file, run it with `powershell -ExecutionPolicy Bypass -Command ". {{TOOLS_DIR}}\openspec-env.ps1; <command>"`. If a GPO blocks this too, use [scripts/openspec-env.cmd](scripts/openspec-env.cmd) in `cmd.exe`.

## Step 3: Check the registry

```powershell
. {{TOOLS_DIR}}\openspec-env.ps1; npm view @fission-ai/openspec version
```

If the result is not a version number, read [references/troubleshooting.md](references/troubleshooting.md).

## Step 4: Install

Always pin the version. Do not use `@latest` in shared setups.

```powershell
. {{TOOLS_DIR}}\openspec-env.ps1; npm install -g @fission-ai/openspec@{{OPENSPEC_VERSION}}; openspec --version
```

The command shim is `{{TOOLS_DIR}}\npm-global\openspec.cmd`.

### Step 4b: Offline bundle (only if security policy allows)

Use this only when the registry cannot get the package and the user confirms that an approved transfer channel exists.

On a **Windows** machine with internet access (on Linux, npm does not create the `.cmd` shims):

```powershell
mkdir openspec-bundle; cd openspec-bundle
npm init -y
npm install @fission-ai/openspec@{{OPENSPEC_VERSION}}
```

Zip the folder. Move it through the approved channel to `{{TOOLS_DIR}}\openspec-bundle`. Then add `{{TOOLS_DIR}}\openspec-bundle\node_modules\.bin` to `$env:Path` in the environment script.

## Step 5: Initialize the repository

```powershell
. {{TOOLS_DIR}}\openspec-env.ps1; cd {{REPO_DIR}}; openspec init --help
```

Get the exact tool ID from the output. Do not guess it. Then run:

```powershell
. {{TOOLS_DIR}}\openspec-env.ps1; cd {{REPO_DIR}}; openspec init --tools {{AI_TOOL_ID}}
```

- Always pass `--tools`. The interactive picker can stop in a non-interactive terminal.
- Use `--tools none` for only the `openspec/` folder structure.
- Tell the user to commit `openspec/` and the generated files under `.github/`. They are in the repo, so the daily reset does not delete them.

## Step 6: Verify

```powershell
. {{TOOLS_DIR}}\openspec-env.ps1; cd {{REPO_DIR}}; openspec --version; openspec list; openspec validate
```

## Step 7: Load the script automatically in VS Code (optional)

Merge [assets/vscode-settings.json](assets/vscode-settings.json) into `{{REPO_DIR}}\.vscode\settings.json`. Replace `{{TOOLS_DIR}}`. In JSON, write each backslash as `\\`.

Note: this changes the user's integrated terminal. Copilot agent commands can still start in a separate shell, so keep the rule from "Important: terminal sessions in Copilot".

## Step 8: Upgrade

```powershell
. {{TOOLS_DIR}}\openspec-env.ps1; npm install -g @fission-ai/openspec@{{NEW_OPENSPEC_VERSION}}; cd {{REPO_DIR}}; openspec update
```

Run `openspec update` in each repo to regenerate the assistant files. Tell the user to commit the changes.

## Step 9: GitLab CI (optional)

Copy [assets/gitlab-ci-openspec.yml](assets/gitlab-ci-openspec.yml) into `.gitlab-ci.yml` or include it. Replace the placeholders. Put `{{NPM_AUTH_TOKEN}}` in a masked CI/CD variable named `NPM_AUTH_TOKEN`, never in the YAML.

## Where to put this skill

The home folder is reset each day. So a personal skill in `~/.copilot/skills/` is lost. Put this skill in the repository:

```
{{REPO_DIR}}/.github/skills/openspec-restricted-windows-setup/
```

## Rules

- Never ask for, show, or write tokens or passwords. The user enters them.
- Do not suggest ways around corporate security controls. Use only approved registries and transfer channels.
- Always pin `{{OPENSPEC_VERSION}}`.
- Load the environment script in the same command as each npm or OpenSpec command.
