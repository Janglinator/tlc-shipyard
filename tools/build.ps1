# Build a loose UE4SS mod. Never install the loader or touch a game profile.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$output = Join-Path $root 'dist/ShipYard'
$scripts = New-Item -ItemType Directory -Force -Path "$output/Scripts"
$modules = Get-ChildItem -LiteralPath "$root/src/ShipYard/Scripts" -File -Filter '*.lua'
foreach ($entry in Get-ChildItem -LiteralPath $output -Recurse -Force) {
    if ($entry.FullName -eq $scripts.FullName -or $entry.FullName -eq (Join-Path $output 'enabled.txt')) { continue }
    if ($entry.DirectoryName -ne $scripts.FullName -or $entry.Name -notin $modules.Name) {
        throw "Unexpected build entry $($entry.Name). Move the old package aside before building."
    }
}
foreach ($module in $modules) {
    Copy-Item -LiteralPath $module.FullName -Destination $scripts.FullName
}
New-Item -ItemType File -Force -Path "$output/enabled.txt" | Out-Null
Write-Output $output
