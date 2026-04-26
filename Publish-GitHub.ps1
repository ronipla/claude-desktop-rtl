[CmdletBinding()]
param(
    [string]$Owner = "ronipla",
    [string]$Repo = "claude-desktop-rtl",
    [string]$Version = "v0.1.0"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoFullName = "$Owner/$Repo"

gh auth status | Out-Null

if (-not (git remote get-url origin 2>$null)) {
    gh repo create $repoFullName --public --source . --remote origin --push
} else {
    git push -u origin main
}

$exe = ".\dist\ClaudeDesktopRTL.exe"
$tgz = ".\dist\claude-desktop-rtl-0.1.0.tgz"
$checksums = ".\dist\CHECKSUMS.txt"
$notes = ".\docs\RELEASE_NOTES_v0.1.0.md"

gh release view $Version --repo $repoFullName *> $null
if ($LASTEXITCODE -eq 0) {
    gh release upload $Version $exe $tgz $checksums --repo $repoFullName --clobber
} else {
    gh release create $Version $exe $tgz $checksums --repo $repoFullName --title "Claude Desktop RTL $Version" --notes-file $notes
}

Write-Host "Published https://github.com/$repoFullName"
