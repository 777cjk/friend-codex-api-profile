$ErrorActionPreference = 'Stop'
$HomePath = if ($env:FRIEND_CODEX_HOME) {
    $env:FRIEND_CODEX_HOME
} else {
    Join-Path $env:APPDATA 'FriendCodex\home'
}
New-Item -ItemType Directory -Force -Path $HomePath | Out-Null
$TokenPath = Join-Path $HomePath 'friend-codex-api-token.dpapi'
$SecureToken = Read-Host 'Paste the API token. Input is hidden' -AsSecureString
$Encrypted = ConvertFrom-SecureString $SecureToken
Set-Content -LiteralPath $TokenPath -Value $Encrypted -Encoding UTF8
Write-Host "Encrypted token saved for this Windows user at $TokenPath"
