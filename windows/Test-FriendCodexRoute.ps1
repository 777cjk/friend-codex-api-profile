param(
    [string]$ApiBaseUrl = ''
)

$ErrorActionPreference = 'Stop'
$HomePath = if ($env:FRIEND_CODEX_HOME) {
    $env:FRIEND_CODEX_HOME
} else {
    Join-Path $env:APPDATA 'FriendCodex\home'
}
$TokenScript = Join-Path $HomePath 'bin\friend-codex-token.ps1'
if (-not (Test-Path -LiteralPath $TokenScript)) {
    throw 'ROUTE_BLOCKED_TOKEN_HELPER_MISSING: run Install-FriendCodex.ps1 first.'
}
$ConfigPath = Join-Path $HomePath 'friend-api-fast.config.toml'
if (-not (Test-Path -LiteralPath $ConfigPath)) {
    throw 'ROUTE_BLOCKED_CONFIG_MISSING: run Install-FriendCodex.ps1 first.'
}
$ConfigText = Get-Content -Raw -LiteralPath $ConfigPath
if ($ConfigText -notmatch '(?m)^model_provider\s*=\s*"friend_api"') {
    throw 'ROUTE_BLOCKED_PROVIDER: the installed profile does not select friend_api.'
}
if (-not $ApiBaseUrl) {
    $BaseMatch = [regex]::Match($ConfigText, '(?m)^base_url\s*=\s*"([^"]+)"')
    if (-not $BaseMatch.Success) {
        throw 'ROUTE_BLOCKED_BASE_URL: the installed profile has no API base URL.'
    }
    $ApiBaseUrl = $BaseMatch.Groups[1].Value
}
$Token = (& powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $TokenScript | Out-String).Trim()
if (-not $Token) {
    throw 'ROUTE_BLOCKED_TOKEN_MISSING: run Set-FriendCodexToken.ps1 first.'
}
$ApiBaseUrl = $ApiBaseUrl.TrimEnd('/')
$Uri = [Uri]($ApiBaseUrl + '/models')
$Headers = @{ Authorization = "Bearer $Token" }
try {
    $Response = Invoke-WebRequest -UseBasicParsing -Uri $Uri -Headers $Headers -Method Get -TimeoutSec 15
    $Status = [int]$Response.StatusCode
} catch {
    $Status = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
}
if ($Status -ge 200 -and $Status -lt 300) {
    Write-Output "route=api endpoint=$ApiBaseUrl status=$Status provider=friend_api"
    exit 0
}
Write-Error "ROUTE_BLOCKED_API: endpoint=$ApiBaseUrl status=$Status provider=friend_api"
exit 23
