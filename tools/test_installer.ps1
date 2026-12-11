$ErrorActionPreference = 'Stop'
$setup = 'C:\Development\subnautica_2_mod\package\installer\setup.ps1'
$base  = Join-Path $env:TEMP 'ph_installer_test'
$env:LOCALAPPDATA = Join-Path $base "localappdata"   # no saves here, so no backups on the real desktop
if (Test-Path $base) { Remove-Item $base -Recurse -Force }
function Run($w, [switch]$u, $zip, $keep = 'no', [switch]$up) {
    $a = @('-NoProfile','-ExecutionPolicy','Bypass','-File',$setup,'-Win64Dir',$w,'-KeepSettings',$keep)
    if ($u) { $a += '-Uninstall' }; if ($up) { $a += '-Update' }; if ($zip) { $a += @('-UE4SSZip',$zip) }
    & powershell.exe @a | Out-Null; if ($LASTEXITCODE) { throw "setup failed ($LASTEXITCODE)" }
}
function Check($cond, $msg) { if (-not $cond) { throw "FAIL: $msg" }; Write-Host "ok   $msg" }

# fake UE4SS zip
$src = Join-Path $base 'zipsrc'
New-Item "$src\ue4ss\Mods\Keybinds", "$src\ue4ss\Mods\BPModLoaderMod" -ItemType Directory -Force | Out-Null
'dll' | Set-Content "$src\dwmapi.dll"; 'core' | Set-Content "$src\ue4ss\UE4SS.dll"
'Default=1' | Set-Content "$src\ue4ss\UE4SS-settings.ini"
"BPModLoaderMod : 1`r`nKeybinds : 1" | Set-Content "$src\ue4ss\Mods\mods.txt"
'x' | Set-Content "$src\ue4ss\Mods\Keybinds\main.lua"; 'x' | Set-Content "$src\ue4ss\Mods\BPModLoaderMod\main.lua"
$zip = Join-Path $base 'ue4ss.zip'; Compress-Archive "$src\*" $zip

# A: fresh game, install, then a foreign mod appears, uninstall keeps UE4SS
$w = Join-Path $base 'A\Subnautica2\Binaries\Win64'; New-Item $w -ItemType Directory -Force | Out-Null
Run $w -zip $zip
Check (Test-Path "$w\dwmapi.dll") 'A install: UE4SS added'
Check ((Get-Content "$w\ue4ss\installed_by_PermanentHarp.txt") -contains 'Keybinds') 'A install: marker lists bundled mods'
Check ((Test-Path "$w\ue4ss\Mods\PermanentHarp") -and (Test-Path "$w\ue4ss\Mods\WaterFilter")) 'A install: our mods copied'
New-Item "$w\ue4ss\Mods\OtherMod" -ItemType Directory | Out-Null; 'keep' | Set-Content "$w\ue4ss\Mods\OtherMod\main.lua"
Run $w -u
Check (-not (Test-Path "$w\ue4ss\Mods\PermanentHarp")) 'A uninstall: our mod removed'
Check (Test-Path "$w\ue4ss\Mods\OtherMod\main.lua") 'A uninstall: foreign mod kept'
Check (Test-Path "$w\dwmapi.dll") 'A uninstall: UE4SS kept because of foreign mod'
Remove-Item "$w\ue4ss\Mods\OtherMod" -Recurse
Run $w -zip $zip; Run $w -u
Check (-not (Test-Path "$w\ue4ss") -and -not (Test-Path "$w\dwmapi.dll")) 'A uninstall: UE4SS removed when only its own mods left'

# B: UE4SS from somewhere else (custom settings, foreign mods, no dwmapi.dll)
$w = Join-Path $base 'B\Subnautica2\Binaries\Win64'; New-Item "$w\ue4ss\Mods\OtherMod" -ItemType Directory -Force | Out-Null
'Custom=1' | Set-Content "$w\ue4ss\UE4SS-settings.ini"; "OtherMod : 1" | Set-Content "$w\ue4ss\Mods\mods.txt"
Run $w -zip $zip
Check ((Get-Content "$w\ue4ss\UE4SS-settings.ini") -eq 'Custom=1') 'B install: existing settings untouched'
$mt = Get-Content "$w\ue4ss\Mods\mods.txt"
Check (($mt -contains 'OtherMod : 1') -and ($mt -contains 'WaterFilter : 1')) 'B install: mods.txt kept + ours appended'
Check (-not (Test-Path "$w\ue4ss\installed_by_PermanentHarp.txt")) 'B install: no marker (UE4SS not ours)'
Run $w -u
Check ((Test-Path "$w\ue4ss\Mods\OtherMod") -and (Test-Path "$w\dwmapi.dll")) 'B uninstall: UE4SS and foreign mod kept'
Check ((Get-Content "$w\ue4ss\Mods\mods.txt") -contains 'OtherMod : 1') 'B uninstall: foreign mods.txt entry kept'
# C: settings migration
$w = Join-Path $base 'C\Subnautica2\Binaries\Win64'; New-Item $w -ItemType Directory -Force | Out-Null
Run $w -zip $zip
$lua = "$w\ue4ss\Mods\WaterFilter\Scripts\main.lua"
function Setting($k) { (Select-String $lua -Pattern "^local $k\s*=" | Select-Object -First 1).Line }
Check (Test-Path "$w\ue4ss\Mods\WaterFilter\Scripts\main.default.lua") 'C install: default snapshot written'
(Get-Content $lua) -replace '^(local INTERVAL\s*=\s*)60', '${1}30' | Set-Content $lua
Run $w -keep yes
Check ((Setting INTERVAL) -match '= 30\s+-- seconds per water') 'C keep: changed value kept, comment intact'
Check ((Setting MAX_WATER) -match '= 10\b') 'C keep: unchanged value stays default'
Run $w -keep no
Check ((Setting INTERVAL) -match '= 60\b') 'C overwrite: value reset to default'
# old install (no snapshot) without PLAYER_RANGE: new setting must be added, user value kept
(Get-Content $lua) -replace '^(local INTERVAL\s*=\s*)60', '${1}45' | Where-Object { $_ -notmatch '^local PLAYER_RANGE' } | Set-Content $lua
Remove-Item "$w\ue4ss\Mods\WaterFilter\Scripts\main.default.lua"
Run $w -keep yes
Check (((Setting INTERVAL) -match '= 45\b') -and ((Setting PLAYER_RANGE) -match '= 20000\b')) 'C migrate: old value kept, new setting added'
Check (-not (Select-String $lua -Pattern '^\uFEFF' -Quiet) -and ([IO.File]::ReadAllBytes($lua)[0] -ne 0xEF)) 'C migrate: main.lua written without BOM'
# D: updater (needs internet: compares with the latest GitHub release)
$w = Join-Path $base 'D\Subnautica2\Binaries\Win64'; New-Item $w -ItemType Directory -Force | Out-Null
Run $w -zip $zip
$vf = "$w\ue4ss\Subnautica2-Mods.version"
Check ((Get-Content $vf) -eq (Get-Content 'C:\Development\subnautica_2_mod\package\version.txt')) 'D install: version file written'
'99.0.0' | Set-Content $vf; Remove-Item "$w\ue4ss\Mods\PermanentHarp" -Recurse
Run $w -up
Check (-not (Test-Path "$w\ue4ss\Mods\PermanentHarp")) 'D update: newer installed version, nothing downloaded'
'0.0.1' | Set-Content $vf
Run $w -up
Check (Test-Path "$w\ue4ss\Mods\PermanentHarp\Scripts\main.lua") 'D update: older version, latest release downloaded and installed'
Run $w -u
Check (-not (Test-Path $vf)) 'D uninstall: version file removed'
Remove-Item $base -Recurse -Force
Write-Host 'ALL PASSED'
