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

if ($CodexArgs -and $CodexArgs[0] -eq 'app') {
    & $Codex app --help *> $null
    if ($LASTEXITCODE -ne 0) {
        throw 'DESKTOP_APP_UNAVAILABLE: this Codex installation does not expose the app command. Run the CLI profile with .\windows\friend-codex.ps1 fast.'
    }
    Copy-Item -LiteralPath $ConfigPath -Destination (Join-Path $HomePath 'config.toml') -Force
    $CodexArgs = if ($CodexArgs.Count -gt 1) { $CodexArgs[1..($CodexArgs.Count - 1)] } else { @() }
    & $Codex app @CodexArgs
    exit $LASTEXITCODE
}

& $Codex --profile $ProfileName @CodexArgs
exit $LASTEXITCODE
