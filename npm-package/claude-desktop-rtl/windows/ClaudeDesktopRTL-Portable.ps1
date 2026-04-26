[CmdletBinding()]
param(
    [ValidateSet("run", "install", "status", "reset")]
    [string]$Mode = "run"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$payload = $PSScriptRoot
$localAppData = [Environment]::GetFolderPath("LocalApplicationData")
if (-not $localAppData) {
    $localAppData = "C:\Users\ronip\AppData\Local"
}

$root = Join-Path $localAppData "ClaudeDesktopRTL"
$injectedDir = Join-Path $root "Claude-Injected"
$injectedExe = Join-Path $injectedDir "Claude.exe"
$injectedAsar = Join-Path $injectedDir "resources\app.asar"
$log = Join-Path $root "ClaudeDesktopRTL.log"
$sourceMarker = Join-Path $root "source.marker"
$installedRunner = Join-Path $root "ClaudeDesktopRTL-Portable.ps1"
$installedCmd = Join-Path $root "ClaudeDesktopRTL.cmd"
$installedIcon = Join-Path $root "ClaudeDesktopRTL.ico"

New-Item -ItemType Directory -Force -Path $root | Out-Null

foreach ($name in @(
    "ClaudeDesktopRTL-Portable.ps1",
    "Patch-Claude-Asar-RTL.ps1",
    "Patch-Claude-Exe-AsarIntegrity.ps1",
    "ClaudeDesktopRTL.ico"
)) {
    $src = Join-Path $payload $name
    if (Test-Path $src) {
        Copy-Item $src (Join-Path $root $name) -Force
    }
}

Set-Content -Path $installedCmd -Encoding ASCII -Value @"
@echo off
set "RTL_PWSH=C:\Program Files\PowerShell\7\pwsh.exe"
if exist "%RTL_PWSH%" (
  "%RTL_PWSH%" -NoProfile -ExecutionPolicy Bypass -File "$installedRunner"
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$installedRunner"
)
"@

function Log {
    param([string]$Message)
    Add-Content -Path $log -Value ("{0} {1}" -f (Get-Date).ToString("s"), $Message)
}

function Find-OfficialClaudeApp {
    $roots = New-Object System.Collections.Generic.List[string]

    $repoKey = "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\Repository\Packages"
    Get-ChildItem $repoKey -ErrorAction SilentlyContinue |
        Where-Object { $_.PSChildName -like "Claude_*" } |
        ForEach-Object {
            $packageRoot = $_.GetValue("PackageRootFolder")
            if ($packageRoot) {
                $roots.Add([string]$packageRoot)
            }
        }

    $knownRoot = "C:\Program Files\WindowsApps\Claude_1.4758.0.0_x64__pzs8sxrjxfjjc"
    if (Test-Path $knownRoot) {
        $roots.Add($knownRoot)
    }

    $candidate = $roots |
        Select-Object -Unique |
        ForEach-Object {
            $app = Join-Path $_ "app"
            if ((Test-Path (Join-Path $app "Claude.exe")) -and (Test-Path (Join-Path $app "resources\app.asar"))) {
                $app
            }
        } |
        Select-Object -First 1

    if (-not $candidate) {
        throw "Claude Desktop was not found. Install Claude Desktop first."
    }

    return $candidate
}

function Get-SourceSignature {
    param([string]$SourceApp)

    $asar = Join-Path $SourceApp "resources\app.asar"
    $exe = Join-Path $SourceApp "Claude.exe"
    $asarInfo = Get-Item -LiteralPath $asar
    $exeInfo = Get-Item -LiteralPath $exe
    return @(
        $SourceApp
        $asarInfo.Length
        $asarInfo.LastWriteTimeUtc.Ticks
        $exeInfo.Length
        $exeInfo.LastWriteTimeUtc.Ticks
    ) -join "|"
}

function Stop-ClaudeDesktop {
    Get-Process Claude -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Path -like "*\ClaudeDesktopRTL\Claude-Injected\Claude.exe" -or
            $_.Path -like "*\WindowsApps\Claude_*\app\Claude.exe"
        } |
        Stop-Process -Force -ErrorAction SilentlyContinue
}

function Write-Status {
    $official = $null
    try {
        $official = Find-OfficialClaudeApp
    } catch {
        $official = $null
    }

    [pscustomobject]@{
        Mode = $Mode
        Root = $root
        OfficialClaudeApp = $official
        InjectedExe = $injectedExe
        InjectedExists = (Test-Path $injectedExe)
        Shortcut = (Join-Path ([Environment]::GetFolderPath("DesktopDirectory")) "Claude Desktop RTL.lnk")
        Log = $log
    } | Format-List
}

Log "Starting"

if ($Mode -eq "status") {
    Write-Status
    return
}

Stop-ClaudeDesktop

Start-Sleep -Seconds 1

$source = $null
$signature = $null
try {
    $source = Find-OfficialClaudeApp
    $signature = Get-SourceSignature -SourceApp $source
} catch {
    if (-not (Test-Path $injectedExe)) {
        throw
    }
    Log "Official Claude not found; using existing injected copy"
}

if ($Mode -eq "reset") {
    if (Test-Path $injectedDir) {
        Remove-Item $injectedDir -Recurse -Force
    }
    if (Test-Path $sourceMarker) {
        Remove-Item $sourceMarker -Force
    }
    Log "Reset completed"
    Write-Host "Reset completed: $root"
    return
}

$existingSignature = $null
if (Test-Path $sourceMarker) {
    $existingSignature = Get-Content -Raw -Path $sourceMarker
}

$needsCopy = -not (Test-Path $injectedExe)
if ($signature -and ($existingSignature -ne $signature)) {
    $needsCopy = $true
}

if ($needsCopy) {
    if (-not $source) {
        throw "Claude Desktop was not found. Install Claude Desktop first."
    }
    Log "Copying from $source"
    if (Test-Path $injectedDir) {
        Remove-Item $injectedDir -Recurse -Force
    }
    Copy-Item $source $injectedDir -Recurse -Force
    Set-Content -Path $sourceMarker -Encoding ASCII -Value $signature
}

Log "Patching ASAR"
& (Join-Path $payload "Patch-Claude-Asar-RTL.ps1") `
    -Target $injectedAsar `
    -BackupPath (Join-Path $root "app.asar.pre-rtl-bak") |
    ForEach-Object { Log $_ }

Log "Patching EXE integrity"
& (Join-Path $payload "Patch-Claude-Exe-AsarIntegrity.ps1") `
    -ExePath $injectedExe `
    -AsarPath $injectedAsar |
    ForEach-Object { Log $_ }

$desktop = [Environment]::GetFolderPath("DesktopDirectory")
if ($desktop) {
    $shortcutPath = Join-Path $desktop "Claude Desktop RTL.lnk"
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $installedCmd
    $shortcut.WorkingDirectory = $root
    if (Test-Path $installedIcon) {
        $shortcut.IconLocation = $installedIcon
    } else {
        $shortcut.IconLocation = $injectedExe
    }
    $shortcut.Save()
}

$task = "ClaudeDesktopRTL"
schtasks /Delete /TN $task /F 2>$null | Out-Null
if ($Mode -eq "install") {
    Log "Install completed"
    Write-Host "Installed Claude Desktop RTL in $root"
} else {
    $runAt = (Get-Date).AddMinutes(1).ToString("HH:mm")
    $command = ('"{0}" --force-renderer-accessibility' -f $injectedExe)
    schtasks /Create /TN $task /TR $command /SC ONCE /ST $runAt /F | Out-Null
    schtasks /Run /TN $task | Out-Null

    Log "Launched"
}
