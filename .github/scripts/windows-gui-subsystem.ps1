[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$Path,
    [int]$Subsystem = 2
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($Subsystem -ne 2 -and $Subsystem -ne 3) { throw "Subsystem must be 2 (GUI) or 3 (console), got $Subsystem" }
$full = [System.IO.Path]::GetFullPath($Path)
$bytes = [System.IO.File]::ReadAllBytes($full)
if ($bytes.Length -lt 0x100) { throw "File is too small to be a PE executable: $full" }
if ($bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) { throw "Missing MZ header: $full" }

$pe = [System.BitConverter]::ToInt32($bytes, 0x3C)
if ($pe -lt 0 -or $pe + 24 + 70 -gt $bytes.Length) { throw "Invalid PE header offset: $pe" }
if ($bytes[$pe] -ne 0x50 -or $bytes[$pe + 1] -ne 0x45 -or $bytes[$pe + 2] -ne 0 -or $bytes[$pe + 3] -ne 0) {
    throw "Missing PE signature: $full"
}

$opt = $pe + 24
$magic = [System.BitConverter]::ToUInt16($bytes, $opt)
if ($magic -ne 0x10B -and $magic -ne 0x20B) { throw ("Unsupported optional header magic 0x{0:X4}" -f $magic) }

$offset = $opt + 68
$current = [System.BitConverter]::ToUInt16($bytes, $offset)
if ($current -ne $Subsystem) {
    $bytes[$offset] = [byte]($Subsystem -band 0xFF)
    $bytes[$offset + 1] = [byte](($Subsystem -shr 8) -band 0xFF)
    $tmp = "$full.gui.tmp"
    [System.IO.File]::WriteAllBytes($tmp, $bytes)
    Move-Item -Force -LiteralPath $tmp -Destination $full
}

$verify = [System.IO.File]::ReadAllBytes($full)
$final = [System.BitConverter]::ToUInt16($verify, $offset)
if ($final -ne $Subsystem) { throw "PE subsystem rewrite failed: got $final, wanted $Subsystem" }
$label = if ($final -eq 2) { 'WINDOWS_GUI' } elseif ($final -eq 3) { 'WINDOWS_CUI' } else { "$final" }
Write-Host "PE subsystem for $full is $final ($label)."
