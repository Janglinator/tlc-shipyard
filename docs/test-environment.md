# Isolated ShipYard development build

[Issue #1](https://github.com/Janglinator/tlc-shipyard/issues/1) · [T01](../planning/playtests.md#t01)

Tested on Windows x64, Steam app 1783560 build 27464364, UE 5.8.2, PowerShell 7.7 and [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0). The `0.5.0-m5` package includes all runtime Lua modules and an enable flag. Install the entire `ShipYard` directory under `ue4ss/Mods`, including `Scripts/sy_kit.lua` and `Scripts/sy_hangar.lua`. The game supplies the models and materials at runtime. It can change player inventory and save progress. Use a separate profile with verified backup copies. Older M0 research scripts are independent and must stay disabled during an M5 run.

## First run

Close the game. Keep Steam running. In a clean checkout, use PowerShell from the repository root. Adjust the Steam library path if needed. Use a new working directory outside Git and cloud sync with at least 25 GB free.

```powershell
$ErrorActionPreference = 'Stop'
$source = "${env:ProgramFiles(x86)}\Steam\steamapps\common\Voyage"
$lab = "$env:LOCALAPPDATA\ShipYardLab-01"
if (Test-Path $lab) { throw 'Choose a new lab directory' }
$bin = "$lab\Game\Voyage\Binaries\Win64"
$exe = "$bin\VoyageSteam-Win64-Shipping.exe"
New-Item -ItemType Directory "$lab\Test" | Out-Null
robocopy $source "$lab\Game" /E /XJ /R:0 /W:0
if ($LASTEXITCODE -ge 8 -or !(Test-Path $exe)) { throw 'Copy failed' }
if ((Test-Path "$bin\ue4ss") -or (Test-Path "$bin\dwmapi.dll")) { throw 'Use a clean install' }
$url = 'https://github.com/UE4SS-RE/RE-UE4SS/releases/download/v4.0.0/UE4SS_v4.0.0.zip'
Invoke-WebRequest $url -OutFile "$lab\loader.zip"
if ((Get-FileHash "$lab\loader.zip").Hash -ne '251ad0d1381a241750e036f5918cbf2b5d7ec58ebc608cb2dd09d459d0c81e45') { throw 'Check loader version' }
Expand-Archive "$lab\loader.zip" $bin
Set-Content "$bin\ue4ss\Mods\mods.txt" '; No bundled mods enabled' -Encoding ascii
$package = & ./tools/build.ps1
Copy-Item $package "$bin\ue4ss\Mods" -Recurse
$env:SteamAppId = $env:SteamGameId = '1783560'
$options = @("-UserDir=`"$lab\Test`"", '-windowed', '-ResX=960', '-ResY=540', '-nosplash', '-nosound')
$log = "$bin\ue4ss\UE4SS.log"
function Start-ShipYardTest {
    Start-Process $exe -WorkingDirectory $bin -ArgumentList $options -PassThru
}
Start-ShipYardTest
```

Confirm the running executable is the copy and that settings appear under `Test\Saved` before using saves. Stop if Steam redirects to the original. Keep the normal renderer. On this build a headless launch reached the menu but an attempt to enter the world from Welcome crashed. The rendered run through MainMenu succeeded.

The launch above uses `-nosound`. For [Rivet's audio checks](../planning/playtests.md#t04), exit the game, remove that argument from `$options` and run `Start-ShipYardTest` again. Record the audio result separately from the muted checks.

## Fixtures and recovery

1. With the game closed, copy the entire original `%LOCALAPPDATA%\Voyage\Saved\SaveGames` tree into a private archive. Keep relative paths and account files together. Work exclusively under the lab from now on. Never move or replace the originals.
2. Prepare separate directories under `$lab\Fixtures`. For **Pre**, create a fresh game in an unused slot and save before activating the beacon. For **Post**, copy the archived tree containing a save with *Signals From Silence* completed. For **Crowded**, make an independent copy of a high-attachment save. One qualifying world can supply both latter fixtures. Verify each by loading the intended slot.
3. Exit before each reset. Move the lab's current `Test\Saved\SaveGames` tree aside under a fresh name and copy the selected fixture into its place. Restore any paired mod data from the same snapshot. Check matching relative names and SHA-256 values with `Get-FileHash` before relaunching. Never merge snapshots. Use a fresh lab when changing game or loader builds.

For [the shore controls and crane](https://github.com/Janglinator/tlc-shipyard/issues/26), keep an offline fixture with electrical cable, a source that can supply 1 kWh, a charged repair tool and [materials for all three repairs](../README.md#power-and-repairs). Enable effects for the [Rivet and starter](https://github.com/Janglinator/tlc-shipyard/issues/28) checks. Use a powered copy with an anchored ship and enough parts for one purchase to check the menus and welding. Test with the player on foot and the inspection camera off. A scripted menu call cannot verify the physical **E** key or the aiming prompt.

## Verify and disable

Launch twice, exiting between runs. After each startup save the current log outside Git and check the count below. Expect exactly one on each run, including after changing maps.

```powershell
@(Select-String -LiteralPath $log -SimpleMatch '[ShipYard] 0.5.0-m5 ready').Count
```

**Stop before disabling.** Keep every upgraded save paired with its matching package. At 2,300 L a stock tank would be 300 L over capacity. M5 has no in-place downgrade and cannot protect a save once the loader has been removed. Archive the entire profile, verify its hashes and test [restoration](m1.md#sy-107--acceptance) with the matching mod enabled. Use a separate clean pre-mod profile for the disabled control. Reverting to that older profile also reverts later game progress.

Close the game. Move `$bin\ue4ss\Mods\ShipYard` outside the Mods directory. Restore the clean fixture, call `Start-ShipYardTest` again and verify a fresh log, normal startup and zero hits. The loader stays installed for the negative control. The original Steam install stays clean. Keep logs, profiles, the loader and the game copy out of contributions.

## Building a candidate

Tested toolchain includes PowerShell 7.7.0, .NET 11.0.0, Git 2.56.0.windows.4 and Node 24.24.0 on Windows x64. The packaging script requires PowerShell 7.4 or later. Node is for the plan check. From a clean checkout on the candidate revision run

```powershell
node planning/issues.mjs | Select-Object -Last 1
$zip = & ./tools/package.ps1
Get-FileHash -LiteralPath $zip -Algorithm SHA256
```

The script reads tracked blobs from the commit, sorts entries, fixes timestamps, rejects unexpected paths and checks the archive. See [installation and recovery](install.md). Rebuild from the exact commit in revision.txt to compare ZIP digests. A later documentation commit changes the revision in the package.
