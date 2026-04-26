[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$dist = Join-Path $root "dist"

New-Item -ItemType Directory -Force -Path $dist | Out-Null

& (Join-Path $root "Build-ClaudeDesktopRTL-NativeLauncher.ps1")

& (Join-Path $root "Build-ClaudeDesktopRTL-Npm.ps1")

Get-Item (Join-Path $dist "ClaudeDesktopRTL.exe"), (Join-Path $dist "claude-desktop-rtl-0.1.0.tgz") |
    Select-Object FullName, Length, LastWriteTime |
    Format-Table -AutoSize
