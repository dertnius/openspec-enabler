# OpenSpec troubleshooting (restricted Windows)

| Symptom | Cause | Action |
|---|---|---|
| `E404` on `npm view` or `npm install` | Package not mirrored in the internal registry | Ask the platform team to mirror `@fission-ai/openspec`, or use the offline bundle (Step 4b) if policy allows. |
| `E401` / `E403` | Auth missing or wrong | Tell the user to check the `_authToken` line in `{{TOOLS_DIR}}\.npmrc`. |
| `ETIMEDOUT` / `ENOTFOUND` / `ECONNREFUSED` | Wrong registry URL or proxy | Check `{{NPM_REGISTRY_URL}}` and `{{HTTP_PROXY}}`. Run `npm config get registry`. |
| `SELF_SIGNED_CERT_IN_CHAIN` / `UNABLE_TO_GET_ISSUER_CERT_LOCALLY` | Corporate CA not trusted | Check that `{{CORP_CA_PEM}}` exists and is PEM (starts with `-----BEGIN CERTIFICATE-----`). Do not set `strict-ssl=false`. |
| `openspec` is not recognized | Environment script not loaded in this shell | Load the script in the same command. Check that `{{TOOLS_DIR}}\npm-global` is in `$env:Path`. |
| Worked yesterday, fails today | Daily profile reset | Load the script again. Check that all paths are under `{{DEV_ROOT}}`, not AppData or the home folder. |
| `openspec` hangs or is slow | Blocked outbound telemetry or update call | Check that `OPENSPEC_TELEMETRY=0` and `DO_NOT_TRACK=1` are set. |
| `openspec init` waits for input | Interactive picker in a non-interactive terminal | Stop the command. Run it again with `--tools {{AI_TOOL_ID}}`. |
| Node version error | Node older than 20.19 | Replace `{{TOOLS_DIR}}\node` with Node 20.19 or later. |
| `openspec` gone after a Node change | Global install belongs to one Node install | Install OpenSpec again. |
| Script blocked: "running scripts is disabled" | Execution policy | Use `powershell -ExecutionPolicy Bypass -Command ...`, or `scripts/openspec-env.cmd`. |
