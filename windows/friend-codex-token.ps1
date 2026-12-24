$ErrorActionPreference = 'Stop'

$ProcessToken = [Environment]::GetEnvironmentVariable('FRIEND_CODEX_API_TOKEN', 'Process')
$UserToken = [Environment]::GetEnvironmentVariable('FRIEND_CODEX_API_TOKEN', 'User')
if ($ProcessToken) {
    [Console]::Out.Write($ProcessToken)
    exit 0
}
if ($UserToken) {
    [Console]::Out.Write($UserToken)
    exit 0
}

$HomePath = if ($env:FRIEND_CODEX_HOME) {
    $env:FRIEND_CODEX_HOME
} else {
    Join-Path $env:APPDATA 'FriendCodex\home'
}
$TokenPath = Join-Path $HomePath 'friend-codex-api-token.dpapi'
if (-not (Test-Path -LiteralPath $TokenPath)) {
    [Console]::Error.WriteLine('FriendCodex API token is not configured.')
    exit 78
}

$Encrypted = (Get-Content -Raw -LiteralPath $TokenPath).Trim()
if (-not $Encrypted) {
    [Console]::Error.WriteLine('FriendCodex API token file is empty.')
    exit 78
}
$SecureToken = ConvertTo-SecureString $Encrypted
$Bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureToken)
try {
    $PlainToken = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr)
    if (-not $PlainToken) {
        [Console]::Error.WriteLine('FriendCodex API token is empty.')
        exit 78
    }
    [Console]::Out.Write($PlainToken)
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr)
}
