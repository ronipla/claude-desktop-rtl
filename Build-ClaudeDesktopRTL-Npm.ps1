[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$packageRoot = Join-Path $root "npm-package\claude-desktop-rtl"
$dist = Join-Path $root "dist"
$tmp = Join-Path $dist "npm-pack-temp"
$tgz = Join-Path $dist "claude-desktop-rtl-0.1.0.tgz"

New-Item -ItemType Directory -Force -Path (Join-Path $packageRoot "windows") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $packageRoot "macos") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $packageRoot "lib") | Out-Null
New-Item -ItemType Directory -Force -Path $dist | Out-Null

Copy-Item (Join-Path $root "ClaudeDesktopRTL-Portable.ps1") (Join-Path $packageRoot "windows\ClaudeDesktopRTL-Portable.ps1") -Force
Copy-Item (Join-Path $root "Patch-Claude-Asar-RTL.ps1") (Join-Path $packageRoot "windows\Patch-Claude-Asar-RTL.ps1") -Force
Copy-Item (Join-Path $root "Patch-Claude-Exe-AsarIntegrity.ps1") (Join-Path $packageRoot "windows\Patch-Claude-Exe-AsarIntegrity.ps1") -Force
Copy-Item (Join-Path $root "ClaudeDesktopRTL.ico") (Join-Path $packageRoot "windows\ClaudeDesktopRTL.ico") -Force

if (Test-Path $tmp) {
    $resolvedTmp = (Resolve-Path $tmp).Path
    $resolvedDist = (Resolve-Path $dist).Path
    if (-not $resolvedTmp.StartsWith($resolvedDist, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to remove unexpected path: $resolvedTmp"
    }
    Remove-Item -LiteralPath $tmp -Recurse -Force
}

New-Item -ItemType Directory -Force -Path (Join-Path $tmp "package") | Out-Null
Copy-Item (Join-Path $packageRoot "package.json") (Join-Path $tmp "package\package.json") -Force
Copy-Item (Join-Path $packageRoot "README.md") (Join-Path $tmp "package\README.md") -Force
Copy-Item (Join-Path $packageRoot "bin") (Join-Path $tmp "package\bin") -Recurse -Force
Copy-Item (Join-Path $packageRoot "lib") (Join-Path $tmp "package\lib") -Recurse -Force
Copy-Item (Join-Path $packageRoot "macos") (Join-Path $tmp "package\macos") -Recurse -Force
Copy-Item (Join-Path $packageRoot "windows") (Join-Path $tmp "package\windows") -Recurse -Force

if (Test-Path $tgz) {
    Remove-Item -LiteralPath $tgz -Force
}

tar -czf $tgz -C $tmp package
if (-not (Test-Path $tgz)) {
    throw "Failed to create $tgz"
}

Remove-Item -LiteralPath $tmp -Recurse -Force

Write-Host "Built $tgz"
