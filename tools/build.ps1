# Build a loose UE4SS mod. Never install the loader or touch a game profile.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$output = Join-Path $root 'dist/ShipYard'
$scripts = New-Item -ItemType Directory -Force -Path "$output/Scripts"
Copy-Item -LiteralPath "$root/src/ShipYard/Scripts/main.lua" -Destination $scripts.FullName
New-Item -ItemType File -Force -Path "$output/enabled.txt" | Out-Null
Write-Output $output
