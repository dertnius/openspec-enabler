# OpenSpec environment for a restricted Windows machine with a daily profile reset.
# Copy to {{TOOLS_DIR}}\openspec-env.ps1 and replace all {{...}} placeholders.
# Load in the same command as each npm/openspec call:
#   . {{TOOLS_DIR}}\openspec-env.ps1; openspec --version

$Tools = '{{TOOLS_DIR}}'

# Paths (keep everything outside AppData)
$env:Path = "$Tools\node;$Tools\npm-global;$env:Path"
$env:npm_config_prefix     = "$Tools\npm-global"
$env:npm_config_cache      = "$Tools\npm-cache"
$env:npm_config_userconfig = "$Tools\.npmrc"

# Internal registry
$env:npm_config_registry   = '{{NPM_REGISTRY_URL}}'

# Corporate TLS inspection
$env:NODE_EXTRA_CA_CERTS   = '{{CORP_CA_PEM}}'

# Proxy (remove these two lines if no proxy is needed)
$env:npm_config_proxy       = '{{HTTP_PROXY}}'
$env:npm_config_https_proxy = '{{HTTP_PROXY}}'

# No telemetry, no update checks
$env:OPENSPEC_TELEMETRY = '0'
$env:DO_NOT_TRACK       = '1'

# Create folders on first run
foreach ($d in "$Tools\npm-global", "$Tools\npm-cache") {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null }
}
