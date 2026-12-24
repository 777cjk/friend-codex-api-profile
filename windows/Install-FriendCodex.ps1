param(
    [string]$ApiBaseUrl = $(if ($env:FRIEND_CODEX_API_BASE_URL) { $env:FRIEND_CODEX_API_BASE_URL } else { 'https://yf.xqdgsy.com/v1' }),
    [string]$Model = $(if ($env:FRIEND_CODEX_MODEL) { $env:FRIEND_CODEX_MODEL } else { 'gpt-5.6-sol' })
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($ApiBaseUrl) -or $ApiBaseUrl -match '[\r\n"]') {
    throw 'Invalid API base URL. Use an HTTPS URL, or localhost/127.0.0.1 for a local HTTP gateway.'
}
$ApiBaseUrl = $ApiBaseUrl.TrimEnd('/')
try {
    $ApiUri = [Uri]$ApiBaseUrl
} catch {
    throw 'Invalid API base URL.'
}
if ($ApiUri.Scheme -notin @('https', 'http')) {
    throw 'API base URL must use HTTPS, or HTTP on localhost/127.0.0.1.'
}
if ($ApiUri.Scheme -eq 'http' -and $ApiUri.Host -notin @('localhost', '127.0.0.1', '::1')) {
    throw 'HTTP API base URLs are allowed only for localhost, 127.0.0.1, or ::1.'
}
if ([string]::IsNullOrWhiteSpace($Model) -or $Model -notmatch '^[A-Za-z0-9._:-]+$') {
    throw 'Invalid model name.'
}

$Root = Split-Path -Parent $PSScriptRoot
$Doctor = Join-Path $PSScriptRoot 'Check-FriendCodexEnvironment.ps1'
& $Doctor
if ($LASTEXITCODE -ne 0) {
    throw 'FriendCodex environment check failed. Run this script on the friend Windows computer.'
}
$HomePath = if ($env:FRIEND_CODEX_HOME) {
    $env:FRIEND_CODEX_HOME
} else {
    Join-Path $env:APPDATA 'FriendCodex\home'
}

$BinPath = Join-Path $HomePath 'bin'
New-Item -ItemType Directory -Force -Path $HomePath, $BinPath | Out-Null

Copy-Item (Join-Path $PSScriptRoot 'friend-codex-token.ps1') (Join-Path $BinPath 'friend-codex-token.ps1') -Force
Copy-Item (Join-Path $PSScriptRoot 'Set-FriendCodexToken.ps1') (Join-Path $BinPath 'Set-FriendCodexToken.ps1') -Force

$TokenScript = (Join-Path $BinPath 'friend-codex-token.ps1').Replace('\', '/')
foreach ($Profile in @('base', 'fast')) {
    $Source = Join-Path $Root "profiles\windows-friend-api-$Profile.config.toml"
    $Destination = Join-Path $HomePath "friend-api-$Profile.config.toml"
    $Content = Get-Content -Raw -LiteralPath $Source
    $Content = $Content.Replace('__FRIEND_CODEX_API_BASE_URL__', $ApiBaseUrl)
    $Content = $Content.Replace('__FRIEND_CODEX_MODEL__', $Model)
    $Content = $Content.Replace('__FRIEND_CODEX_TOKEN_SCRIPT__', $TokenScript)
    if ($Content.Contains('__FRIEND_CODEX_')) {
        throw "Profile template still contains an unresolved placeholder: $Source"
    }
    if (-not $Content.Contains('wire_api = "responses"') -or -not $Content.Contains('requires_openai_auth = true')) {
        throw "Profile template failed the provider contract check: $Source"
    }
    $Utf8NoBom = New-Object System.Text.UTF8Encoding -ArgumentList $false
    [System.IO.File]::WriteAllText($Destination, $Content, $Utf8NoBom)
}

Write-Host "FriendCodex Windows profiles installed in $HomePath"
Write-Host ''
Write-Host 'Next step to store the API token using Windows user encryption:'
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$BinPath\Set-FriendCodexToken.ps1`""
Write-Host ''
Write-Host 'Launch the ordinary profile:'
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$PSScriptRoot\friend-codex.ps1`" stable"
Write-Host 'Launch the fast profile:'
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$PSScriptRoot\friend-codex.ps1`" fast app"
