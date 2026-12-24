param(
    [string]$ApiBaseUrl = $(if ($env:FRIEND_CODEX_API_BASE_URL) { $env:FRIEND_CODEX_API_BASE_URL } else { '' }),
    [string]$Model = $(if ($env:FRIEND_CODEX_MODEL) { $env:FRIEND_CODEX_MODEL } else { '' })
)

$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    Write-Error 'ENVIRONMENT_BLOCKED: Bootstrap-FriendCodex.ps1 must run on the friend Windows computer.'
    exit 20
}

function Refresh-ProcessPath {
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machinePath;$userPath"
}

function Has-Command([string]$Name) {
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Add-NpmGlobalPath {
    if (Has-Command 'npm') {
        $prefix = (& npm config get prefix 2>$null | Select-Object -First 1)
        if ($prefix) {
            $prefix = $prefix.ToString().Trim()
            if (Test-Path -LiteralPath $prefix) {
                $env:Path = "$prefix;$env:Path"
            }
        }
        $npmAppData = Join-Path $env:APPDATA 'npm'
        if (Test-Path -LiteralPath $npmAppData) {
            $env:Path = "$npmAppData;$env:Path"
        }
    }
}

function Install-WingetPackage([string]$CommandName, [string]$PackageId) {
    Refresh-ProcessPath
    if (Has-Command $CommandName) {
        return
    }
    Write-Host "Installing $PackageId with winget..."
    & winget install --exact --id $PackageId --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) {
        throw "winget failed for $PackageId with exit code $LASTEXITCODE"
    }
    Refresh-ProcessPath
}

Set-ExecutionPolicy -Scope Process Bypass -Force
Refresh-ProcessPath

if (-not (Has-Command 'winget')) {
    Write-Error 'BOOTSTRAP_BLOCKED_WINGET: install Microsoft App Installer from https://apps.microsoft.com/detail/9nblggh4nns1, reopen PowerShell, then run this script again.'
    exit 22
}

Install-WingetPackage 'git' 'Git.Git'
Install-WingetPackage 'node' 'OpenJS.NodeJS.LTS'
Refresh-ProcessPath

if (-not (Has-Command 'npm')) {
    throw 'BOOTSTRAP_BLOCKED_NODE: npm is still unavailable after installing Node.js LTS. Reopen PowerShell and run this script again.'
}

Add-NpmGlobalPath
if (-not (Has-Command 'codex')) {
    Write-Host 'Installing the official @openai/codex CLI package...'
    & npm install --global @openai/codex
    if ($LASTEXITCODE -ne 0) {
        throw "npm failed to install @openai/codex with exit code $LASTEXITCODE"
    }
    Refresh-ProcessPath
    Add-NpmGlobalPath
}

if (-not (Has-Command 'codex')) {
    throw 'BOOTSTRAP_BLOCKED_CODEX: Codex CLI was installed but is not on PATH. Reopen PowerShell and run this script again.'
}

$ScriptRoot = Split-Path -Parent $PSScriptRoot
$Root = Split-Path -Parent $ScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $Root 'profiles'))) {
    $DownloadRoot = Join-Path $env:TEMP "friend-codex-bootstrap-$PID"
    New-Item -ItemType Directory -Force -Path $DownloadRoot | Out-Null
    $Archive = Join-Path $DownloadRoot 'friend-codex-api-profile.zip'
    try {
        Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/777cjk/friend-codex-api-profile/archive/refs/heads/main.zip' -OutFile $Archive
        Expand-Archive -LiteralPath $Archive -DestinationPath $DownloadRoot -Force
    } catch {
        throw 'BOOTSTRAP_BLOCKED_NETWORK: could not download the FriendCodex repository from GitHub.'
    }
    $Extracted = Get-ChildItem -LiteralPath $DownloadRoot -Directory |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'profiles') } |
        Select-Object -First 1
    if (-not $Extracted) {
        throw 'BOOTSTRAP_BLOCKED_ARCHIVE: the downloaded repository did not contain the expected profiles directory.'
    }
    $Root = $Extracted.FullName
}

$Installer = Join-Path $Root 'windows\Install-FriendCodex.ps1'
$InstallerArgs = @()
if ($ApiBaseUrl) { $InstallerArgs += @('-ApiBaseUrl', $ApiBaseUrl) }
if ($Model) { $InstallerArgs += @('-Model', $Model) }
& $Installer @InstallerArgs
if ($LASTEXITCODE -ne 0) {
    throw 'FriendCodex configuration did not complete.'
}

Write-Host ''
Write-Host 'Bootstrap complete. Store the API token separately:'
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$env:APPDATA\FriendCodex\home\bin\Set-FriendCodexToken.ps1`""
Write-Host 'Then launch the fast desktop profile:'
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$Root\windows\friend-codex.ps1`" fast app"
