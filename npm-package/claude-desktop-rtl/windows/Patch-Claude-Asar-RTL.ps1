[CmdletBinding()]
param(
    [string]$Target = "C:\Program Files\WindowsApps\Claude_1.4758.0.0_x64__pzs8sxrjxfjjc\app\resources\app.asar",
    [string]$BackupPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$markerStart = 'n.webFrame.insertCSS(`'
$markerEnd = '`,{cssOrigin:"author"});'

$rtlCss = @'
main :is(article,[role=article],[class*=prose],[data-testid*=message],p,li,h1,h2,h3){direction:rtl!important;text-align:right!important;unicode-bidi:plaintext!important}main :is(pre,code,textarea,input,[contenteditable]){direction:ltr!important;text-align:left!important;unicode-bidi:isolate!important}
'@.Trim()

if (-not (Test-Path -LiteralPath $Target)) {
    throw "Target not found: $Target"
}

$bytes = [System.IO.File]::ReadAllBytes($Target)

function Find-Bytes {
    param(
        [byte[]]$Haystack,
        [byte[]]$Needle,
        [int]$From = 0
    )
    for ($i = $From; $i -le $Haystack.Length - $Needle.Length; $i++) {
        $matched = $true
        for ($j = 0; $j -lt $Needle.Length; $j++) {
            if ($Haystack[$i + $j] -ne $Needle[$j]) {
                $matched = $false
                break
            }
        }
        if ($matched) {
            return $i
        }
    }
    return -1
}

$encoding = [System.Text.Encoding]::UTF8
$markerStartBytes = $encoding.GetBytes($markerStart)
$markerEndBytes = $encoding.GetBytes($markerEnd)

$start = Find-Bytes -Haystack $bytes -Needle $markerStartBytes
if ($start -lt 0) {
    throw "Could not find insertCSS marker in $Target"
}

$cssStart = $start + $markerStartBytes.Length
$end = Find-Bytes -Haystack $bytes -Needle $markerEndBytes -From $cssStart
if ($end -lt 0) {
    throw "Could not find insertCSS end marker in $Target"
}

$oldLength = $end - $cssStart
$rtlBytes = $encoding.GetBytes($rtlCss)
if ($rtlBytes.Length -gt $oldLength) {
    throw "RTL CSS is too long ($($rtlBytes.Length)) for fixed patch slot ($oldLength)."
}

$newBytes = New-Object byte[] $oldLength
[Array]::Copy($rtlBytes, 0, $newBytes, 0, $rtlBytes.Length)
for ($i = $rtlBytes.Length; $i -lt $newBytes.Length; $i++) {
    $newBytes[$i] = 0x20
}

if (-not $BackupPath) {
    $BackupPath = "$Target.pre-rtl-bak"
}

$backup = $BackupPath
if (-not (Test-Path -LiteralPath $backup)) {
    Copy-Item -LiteralPath $Target -Destination $backup -Force
}

[Array]::Copy($newBytes, 0, $bytes, $cssStart, $oldLength)

# Electron validates individual ASAR file integrity entries. Since this patch
# changes mainView.js in-place, update its SHA256 hash in the ASAR header too.
$hashLength = 64
$sha = [System.Security.Cryptography.SHA256]::Create()
try {
    $headerSize = [BitConverter]::ToUInt32($bytes, 12)
    $headerText = $encoding.GetString($bytes, 16, [int]$headerSize)
    $headerJson = $headerText | ConvertFrom-Json
    $entry = $headerJson.files.'.vite'.files.build.files.'mainView.js'
    $oldHash = [string]$entry.integrity.hash
    $dataStart = 8 + [BitConverter]::ToUInt32($bytes, 4)
    $fileStart = $dataStart + [int64]$entry.offset
    $fileSize = [int]$entry.size
    $newHash = [BitConverter]::ToString($sha.ComputeHash($bytes, [int]$fileStart, $fileSize)).Replace("-", "").ToLowerInvariant()
}
finally {
    $sha.Dispose()
}

$newHashBytes = $encoding.GetBytes($newHash)
if ($newHashBytes.Length -ne $hashLength) {
    throw "Unexpected SHA256 length: $($newHashBytes.Length)"
}

$oldHashBytes = $encoding.GetBytes($oldHash)
$replaceAt = 16
$replaced = 0
while ($true) {
    $replaceAt = Find-Bytes -Haystack $bytes -Needle $oldHashBytes -From $replaceAt
    if ($replaceAt -lt 0 -or $replaceAt -ge (16 + [int]$headerSize)) {
        break
    }
    [Array]::Copy($newHashBytes, 0, $bytes, $replaceAt, $hashLength)
    $replaceAt += $hashLength
    $replaced++
}

if ($replaced -lt 1) {
    throw "Could not replace ASAR integrity hash $oldHash in header."
}

[System.IO.File]::WriteAllBytes($Target, $bytes)
Write-Host "Patched $Target"
Write-Host "Backup: $backup"
Write-Host "mainView.js SHA256: $newHash"
