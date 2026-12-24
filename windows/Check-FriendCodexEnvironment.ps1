$ErrorActionPreference = 'SilentlyContinue'

$isWindows = $env:OS -eq 'Windows_NT'
if (-not $isWindows) {
    Write-Output 'windows=False'
    Write-Output 'powershell=True'
    Write-Error 'ENVIRONMENT_BLOCKED: this script must run on the friend Windows computer.'
    exit 20
}
$targetHome = if ($env:FRIEND_CODEX_HOME) {
    $env:FRIEND_CODEX_HOME
} elseif ($env:APPDATA) {
    Join-Path $env:APPDATA 'FriendCodex\home'
} else {
    ''
}
$git = Get-Command git -ErrorAction SilentlyContinue
$winget = Get-Command winget -ErrorAction SilentlyContinue
$node = Get-Command node -ErrorAction SilentlyContinue
$npm = Get-Command npm -ErrorAction SilentlyContinue
$codex = if ($env:CODEX_BIN) {
    Get-Command $env:CODEX_BIN -ErrorAction SilentlyContinue
} else {
    Get-Command codex -ErrorAction SilentlyContinue
}
$writable = $false
if ($targetHome) {
    try {
        New-Item -ItemType Directory -Force -Path $targetHome | Out-Null
        $probe = Join-Path $targetHome ".friendcodex-write-check-$PID"
        [System.IO.File]::WriteAllText($probe, 'ok')
        Remove-Item -LiteralPath $probe -Force
        $writable = $true
    } catch {
        $writable = $false
    }
}

Write-Output ("windows={0}" -f $isWindows)
Write-Output 'powershell=True'
Write-Output ("winget={0}" -f ([bool]$winget))
Write-Output ("git={0}" -f ([bool]$git))
Write-Output ("node={0}" -f ([bool]$node))
Write-Output ("npm={0}" -f ([bool]$npm))
Write-Output ("codex={0}" -f ([bool]$codex))
Write-Output ("target_home={0}" -f $targetHome)
Write-Output ("target_home_writable={0}" -f $writable)

if (-not $git -or -not $codex -or -not $writable) {
    Write-Error 'ENVIRONMENT_INCOMPLETE: install Git, Codex CLI, and fix the target directory before continuing.'
    exit 21
}
exit 0
