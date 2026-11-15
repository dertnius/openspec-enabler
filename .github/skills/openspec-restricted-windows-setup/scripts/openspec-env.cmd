@echo off
rem OpenSpec environment for cmd.exe (use when a GPO blocks PowerShell scripts).
rem Copy to {{TOOLS_DIR}}\openspec-env.cmd and replace all {{...}} placeholders.
rem Usage: call {{TOOLS_DIR}}\openspec-env.cmd && openspec --version

set "TOOLS={{TOOLS_DIR}}"

set "PATH=%TOOLS%\node;%TOOLS%\npm-global;%PATH%"
set "npm_config_prefix=%TOOLS%\npm-global"
set "npm_config_cache=%TOOLS%\npm-cache"
set "npm_config_userconfig=%TOOLS%\.npmrc"

set "npm_config_registry={{NPM_REGISTRY_URL}}"
set "NODE_EXTRA_CA_CERTS={{CORP_CA_PEM}}"

rem Proxy (remove these two lines if no proxy is needed)
set "npm_config_proxy={{HTTP_PROXY}}"
set "npm_config_https_proxy={{HTTP_PROXY}}"

set "OPENSPEC_TELEMETRY=0"
set "DO_NOT_TRACK=1"

if not exist "%TOOLS%\npm-global" mkdir "%TOOLS%\npm-global"
if not exist "%TOOLS%\npm-cache" mkdir "%TOOLS%\npm-cache"
