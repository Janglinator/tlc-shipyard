#requires -Version 7.4
# PowerShell 7.4+ preserves the native git cat-file byte stream on redirection.
# Package a clean commit only. Never walk dist, an installed mod or a game profile.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$root = Split-Path -Parent $PSScriptRoot
$revision = git -C $root rev-parse --verify HEAD
if (git -C $root status --porcelain --untracked-files=all) {
    throw 'Package from a clean checkout, including the packaging script and instructions.'
}

function Get-ShipYardDigest([byte[]]$Bytes) {
    [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($Bytes)).ToLowerInvariant()
}

$version = '0.5.0-m5'
$files = @{}
$docs = @('LICENSE', 'docs/install.md', 'docs/changes.md', 'docs/notices.md')
$tree = git -C $root ls-tree -r $revision -- @docs src/ShipYard/Scripts/
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$temp = [IO.Path]::GetTempFileName()
try {
    foreach ($line in $tree) {
        if ($line -cnotmatch '^100644 blob ([a-f0-9]+)\t(.+)$') { throw "Unexpected tree entry $line" }
        $id, $path = $Matches[1], $Matches[2]
        if ($path -cin $docs) {
            $name = [IO.Path]::GetFileName($path)
        } elseif ($path -cmatch '^src/(ShipYard/Scripts/(?:main|sy_[a-z0-9_]+)\.lua)$') {
            $name = $Matches[1]
        } else {
            throw "Unexpected release input $path"
        }
        git -C $root cat-file blob $id > $temp
        $bytes = [IO.File]::ReadAllBytes($temp)
        $text = $utf8.GetString($bytes)
        if (!$bytes.Length -or $text.Contains([char]0) -or
            $text -match '(?i)(?:[A-Z]:[\\/]Users[\\/]|/(?:Users|home)/[^/\s]+/|\b7656119\d{10}\b|github_pat_|gh[pousr]_[a-z0-9]{20,}|-----BEGIN .*PRIVATE KEY-----)') {
            throw "Review release input $path for binary or private data"
        }
        # Voyage exports each hull surface to a temporary GLB in ProjectSavedDir.
        # Exempt only the one reviewed binary read from the instrumentation scan.
        if ($path -ceq 'src/ShipYard/Scripts/sy_moon_surface.lua') {
            $read = [regex]'(?m)^ +local f <close> = assert\(io\.open\(file,"rb"\)\)\r?$'
            $text = $read.Replace($text, '', 1)
        }
        if ($path.EndsWith('.lua') -and $text -match '(?i)ShipYardLab|\b(?:io\.open|loadfile|dofile)\s*\(|\bdebug\.|\.sav\b') {
            throw "Review $path for test instrumentation"
        }
        $files.Add($name, $bytes)
    }
} finally {
    Remove-Item -LiteralPath $temp
}
foreach ($path in $docs + 'src/ShipYard/Scripts/main.lua') {
    if (!$tree.Where({ $_.EndsWith("`t$path") })) { throw "Missing $path" }
}
# The ZIP contains only selected documents, flattened into its root.
foreach ($name in $files.Keys.Where({ $_.EndsWith('.md') })) {
    foreach ($link in [regex]::Matches($utf8.GetString($files[$name]), '\]\(([^)#\s]+)')) {
        $target = $link.Groups[1].Value
        if ($target -notmatch '^https://' -and $target -cnotin $files.Keys) {
            throw "Missing archive link target in ${name}: $target"
        }
    }
}
if (!$utf8.GetString($files['ShipYard/Scripts/main.lua']).Contains("[ShipYard] $version ready")) {
    throw 'Package and runtime versions disagree'
}
$files.Add('ShipYard/enabled.txt', [byte[]]::new(0))
$files.Add('revision.txt', $utf8.GetBytes("$revision`n"))
$names = [string[]]$files.Keys
[Array]::Sort($names, [StringComparer]::Ordinal)
$manifest = foreach ($name in $names) { "$(Get-ShipYardDigest $files[$name])  $name`n" }
$files.Add('SHA256SUMS', $utf8.GetBytes($manifest -join ''))

# Fixed metadata, stable ordering and stored entries avoid machine-specific compression.
$buffer = [IO.MemoryStream]::new()
$zip = [IO.Compression.ZipArchive]::new($buffer, 'Create', $true)
try {
    foreach ($name in $names + 'SHA256SUMS') {
        $entry = $zip.CreateEntry($name, [IO.Compression.CompressionLevel]::NoCompression)
        $entry.LastWriteTime = [DateTimeOffset]::new(2000,1,1,0,0,0,[TimeSpan]::Zero)
        $entry.ExternalAttributes = 0
        $stream = $entry.Open()
        try { $stream.Write($files[$name], 0, $files[$name].Length) } finally { $stream.Dispose() }
    }
} finally { $zip.Dispose() }

function Test-ShipYardArchive([string]$Path) {
    $zip = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        if ($zip.Entries.Count -ne $files.Count) { throw 'Archive file count mismatch' }
        foreach ($name in $files.Keys) {
            $entry = $zip.GetEntry($name)
            if (!$entry -or $entry.Length -ne $files[$name].Length) { throw "Invalid entry $name" }
            $stream = $entry.Open()
            try { $actual = [Security.Cryptography.SHA256]::HashData($stream) } finally { $stream.Dispose() }
            if ([Convert]::ToHexString($actual) -ne (Get-ShipYardDigest $files[$name])) {
                throw "Corrupt entry $name"
            }
        }
    } finally { $zip.Dispose() }
}

$folder = [IO.Directory]::CreateDirectory((Join-Path $root 'dist'))
$path = Join-Path $folder.FullName "ShipYard-$version-$($revision.Substring(0,7)).zip"
$bytes = $buffer.ToArray()
$buffer.Dispose()
if (Test-Path -LiteralPath $path) {
    if ((Get-FileHash -LiteralPath $path).Hash -ne (Get-ShipYardDigest $bytes)) {
        throw 'A different archive already exists at the target path. Move it aside first.'
    }
} else {
    [IO.File]::WriteAllBytes($path, $bytes)
}
Test-ShipYardArchive $path
Write-Output $path
