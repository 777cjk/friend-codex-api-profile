param(
    [ValidateSet('stable', 'fast')]
    [string]$Profile = 'stable',
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$CodexArgs
)

$ErrorActionPreference = 'Stop'
$HomePath = if ($env:FRIEND_CODEX_HOME) {
    $env:FRIEND_CODEX_HOME
} else {
    Join-Path $env:APPDATA 'FriendCodex\home'
}
$ProfileName = if ($Profile -eq 'fast') { 'friend-api-fast' } else { 'friend-api-base' }
$ConfigPath = Join-Path $HomePath "$ProfileName.config.toml"
if (-not (Test-Path -LiteralPath $ConfigPath)) {
    throw "Profile missing. Run Install-FriendCodex.ps1 first."
}

$Codex = if ($env:CODEX_BIN) { $env:CODEX_BIN } else { 'codex' }
$env:CODEX_HOME = $HomePath
$env:FRIEND_CODEX_HOME = $HomePath
Remove-Item Env:OPENAI_API_KEY -ErrorAction SilentlyContinue
Remove-Item Env:OPENAI_BASE_URL -ErrorAction SilentlyContinue

if ($CodexArgs -and $CodexArgs[0] -eq 'app') {
    $runningDesktop = Get-Process -ErrorAction SilentlyContinue |
        Where-Object { $_.ProcessName -match '^(ChatGPT|Codex|CodexCLI)$' }
    if ($runningDesktop) {
        $names = ($runningDesktop | Select-Object -ExpandProperty ProcessName -Unique) -join ', '
        throw "DESKTOP_APP_ALREADY_RUNNING: close the existing $names desktop app completely, then run this command again. A running app keeps its previous provider and can consume account quota."
    }
    & $Codex app --help *> $null
    if ($LASTEXITCODE -ne 0) {
        throw 'DESKTOP_APP_UNAVAILABLE: this Codex installation does not expose the app command. Run the CLI profile with .\windows\friend-codex.ps1 fast.'
    }
    Copy-Item -LiteralPath $ConfigPath -Destination (Join-Path $HomePath 'config.toml') -Force
    $ConfigText = Get-Content -Raw -LiteralPath $ConfigPath
    $ModelMatch = [regex]::Match($ConfigText, '(?m)^model\s*=\s*"([^"]+)"')
    $TierMatch = [regex]::Match($ConfigText, '(?m)^service_tier\s*=\s*"([^"]+)"')
    if (-not $ModelMatch.Success -or -not $TierMatch.Success) {
        throw 'ROUTE_BLOCKED_CONFIG: the selected profile has no explicit model or service_tier.'
    }
    $AppConfigArgs = @(
        '-c', 'model_provider="friend_api"',
        '-c', ('model="{0}"' -f $ModelMatch.Groups[1].Value),
        '-c', ('service_tier="{0}"' -f $TierMatch.Groups[1].Value),
        '-c', 'features.fast_mode=true'
    )
    $CodexArgs = if ($CodexArgs.Count -gt 1) { $CodexArgs[1..($CodexArgs.Count - 1)] } else { @() }
    & $Codex app @AppConfigArgs @CodexArgs
    exit $LASTEXITCODE
}

& $Codex --profile $ProfileName @CodexArgs
exit $LASTEXITCODE
