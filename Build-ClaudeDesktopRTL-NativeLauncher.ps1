[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$dist = Join-Path $root "dist"
$build = Join-Path $root "build-native-launcher"

New-Item -ItemType Directory -Force -Path $dist | Out-Null
if (Test-Path $build) {
    $resolved = (Resolve-Path $build).Path
    if (-not $resolved.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to remove unexpected path: $resolved"
    }
    Remove-Item -LiteralPath $build -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $build | Out-Null

$vcvars = "C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
$rc = "C:\Program Files (x86)\Windows Kits\10\bin\10.0.19041.0\x64\rc.exe"
if (-not (Test-Path $vcvars)) {
    throw "vcvars64.bat not found."
}
if (-not (Test-Path $rc)) {
    throw "rc.exe not found."
}

$cmd = @"
call "$vcvars"
cd /d "$root"
"$rc" /nologo /fo "$build\ClaudeDesktopRTLLauncher.res" "$root\ClaudeDesktopRTLLauncher.rc"
ml64 /nologo /c /Fo"$build\ClaudeDesktopRTLLauncher.obj" "$root\ClaudeDesktopRTLLauncher.asm"
link /nologo /entry:main /subsystem:windows "$build\ClaudeDesktopRTLLauncher.obj" "$build\ClaudeDesktopRTLLauncher.res" kernel32.lib user32.lib /out:"$dist\ClaudeDesktopRTL.exe"
"@

$bat = Join-Path $build "build.cmd"
Set-Content -Path $bat -Value $cmd -Encoding ASCII
cmd.exe /c $bat
if ($LASTEXITCODE -ne 0) {
    throw "Native launcher build failed with exit code $LASTEXITCODE"
}

if (-not (Test-Path (Join-Path $dist "ClaudeDesktopRTL.exe"))) {
    throw "ClaudeDesktopRTL.exe was not created."
}

Write-Host "Built $(Join-Path $dist "ClaudeDesktopRTL.exe")"
