# Installer / uninstaller for the Subnautica 2 Mods package (Steam). Installs every folder in mod\.
# Works with Windows PowerShell 5.1. Run via Install.bat / Uninstall.bat.
# Optional: -Win64Dir <...\Subnautica2\Binaries\Win64> skips the search,
#           -UE4SSZip <file.zip> installs UE4SS from a local zip instead of GitHub.
#           -KeepSettings yes|no answers the "keep your changed settings?" question.
#           -Update downloads the latest release from GitHub and installs it (Update.bat).
param([switch]$Uninstall, [switch]$Update, [string]$Win64Dir, [string]$UE4SSZip, [ValidateSet('ask', 'yes', 'no')][string]$KeepSettings = 'ask')

$ErrorActionPreference = 'Stop'
$SteamApp  = '1962700'
$GameExe   = 'Subnautica2-Win64-Shipping'
$Marker    = 'installed_by_PermanentHarp.txt'   # we brought UE4SS; lists the mods UE4SS came with
$Root      = Split-Path -Parent $PSScriptRoot
$Version   = "$(Get-Content (Join-Path $Root 'version.txt') -ErrorAction SilentlyContinue)".Trim()
$VerFile   = 'Subnautica2-Mods.version'               # in ue4ss\, the installed version
$LatestApi = 'https://api.github.com/repos/MrPresidentWhite/subnautica2-mods/releases/latest'
$Headers   = @{ 'User-Agent' = 'Subnautica2-Mods-Installer' }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
# Mods that ship with UE4SS itself; used if an old marker has no list.
$UE4SSDefaultMods = 'BPML_GenericFunctions', 'BPModLoaderMod', 'CheatManagerEnablerMod', 'ConsoleCommandsMod',
                    'ConsoleEnablerMod', 'Keybinds', 'LineTraceMod', 'SplitScreenMod', 'shared'

function Say($msg, $color = 'Gray') { Write-Host $msg -ForegroundColor $color }
# German if Windows is German, else English.
$IsDE = (Get-UICulture).TwoLetterISOLanguageName -eq 'de'
function L($de, $en) { if ($IsDE) { $de } else { $en } }

# Settings are the single-line "local NAME = value -- comment" entries
# between the "-- Settings" header and the next dashed line of a mod's main.lua.
$SettingRx = '^(local\s+([A-Z][A-Z0-9_]*)\s*=\s*)(.+?)(\s*(?:--.*)?)$'
$Utf8      = New-Object Text.UTF8Encoding $false

function Get-Settings($file) {
    $h = [ordered]@{}
    if (-not (Test-Path $file)) { return $h }
    $in = $false
    foreach ($line in [IO.File]::ReadAllLines($file, $Utf8)) {
        if ($line -match '^-- Settings') { $in = $true; continue }
        if (-not $in) { continue }
        if ($line -match '^-{10,}') { if ($h.Count) { break } else { continue } }
        if ($line -match $SettingRx) { $h[$matches[2]] = $matches[3] }
    }
    return $h
}

# Writes the user's values into a freshly copied main.lua; new settings keep their default.
function Set-Settings($file, $values) {
    $lines = [IO.File]::ReadAllLines($file, $Utf8) | ForEach-Object {
        if ($_ -match $SettingRx -and $values.Contains($matches[2])) {
            $matches[1] + $values[$matches[2]] + $matches[4]
        } else { $_ }
    }
    [IO.File]::WriteAllLines($file, [string[]]$lines, $Utf8)
}

function Find-Win64 {
    $libs = @()
    foreach ($key in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam') {
        $p = (Get-ItemProperty $key -ErrorAction SilentlyContinue)
        if ($p.SteamPath)   { $libs += $p.SteamPath }
        if ($p.InstallPath) { $libs += $p.InstallPath }
    }
    foreach ($steam in @($libs)) {
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            $libs += [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"') |
                     ForEach-Object { $_.Groups[1].Value -replace '\\\\', '\' }
        }
    }
    foreach ($lib in ($libs | Select-Object -Unique)) {
        $dir = Join-Path $lib 'steamapps\common\Subnautica2\Subnautica2\Binaries\Win64'
        if (Test-Path (Join-Path $dir "$GameExe.exe")) { return $dir }
    }
    # Fallback: let the user pick the game folder.
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = (L 'Subnautica 2 nicht gefunden. Bitte den Spielordner "Subnautica2" waehlen.' 'Subnautica 2 not found. Please select the "Subnautica2" game folder.')
    if ($dlg.ShowDialog() -ne 'OK') { throw (L 'Kein Spielordner gewaehlt.' 'No game folder selected.') }
    $hit = Get-ChildItem $dlg.SelectedPath -Recurse -Filter "$GameExe.exe" -ErrorAction SilentlyContinue |
           Where-Object { $_.DirectoryName -notmatch '\\Engine\\' } | Select-Object -First 1
    if (-not $hit) { throw (L "$GameExe.exe nicht im gewaehlten Ordner gefunden." "$GameExe.exe not found in the selected folder.") }
    return $hit.DirectoryName
}

function Get-UE4SSZip($dest) {
    $sources = @(
        @{ api = 'https://api.github.com/repos/UE4SS-RE/RE-UE4SS/releases/tags/experimental-latest'; pattern = '^UE4SS_v.*\.zip$' },
        @{ api = 'https://api.github.com/repos/Subnautica2Modding/Subnautica2-UE4SS/releases/latest'; pattern = '^UE4SS.*\.zip$' }
    )
    foreach ($s in $sources) {
        try {
            $rel   = Invoke-RestMethod $s.api -Headers $Headers
            $asset = $rel.assets | Where-Object { $_.name -match $s.pattern } | Select-Object -First 1
            if ($asset) {
                Say ((L "Lade" "Downloading") + " $($asset.name) ...")
                Invoke-WebRequest $asset.browser_download_url -OutFile $dest -Headers $Headers -UseBasicParsing
                return
            }
        } catch { Say ((L "  Quelle nicht erreichbar:" "  Source not reachable:") + " $($s.api)") 'DarkYellow' }
    }
    throw (L 'UE4SS konnte nicht heruntergeladen werden (Internet / GitHub erreichbar?).' 'Could not download UE4SS (is the internet / GitHub reachable?).')
}

try {
    if (Get-Process $GameExe -ErrorAction SilentlyContinue) { throw (L 'Bitte Subnautica 2 zuerst beenden.' 'Please close Subnautica 2 first.') }

    $win64  = if ($Win64Dir) { $Win64Dir } else { Find-Win64 }
    $ue4ss  = Join-Path $win64 'ue4ss'
    $mods   = Join-Path $ue4ss 'Mods'
    $modsTxt = Join-Path $mods 'mods.txt'
    $ourMods = Get-ChildItem (Join-Path $Root 'mod') -Directory | ForEach-Object Name
    Say ((L "Spiel gefunden:" "Game found:") + " $win64")

    if ($Update) {
        $have = "$(Get-Content (Join-Path $ue4ss $VerFile) -ErrorAction SilentlyContinue)".Trim()
        if (-not $have) { $have = '0.0.0' }   # installed before the updater existed
        $rel = try { Invoke-RestMethod $LatestApi -Headers $Headers } catch {
            throw (L 'GitHub nicht erreichbar, Update nicht moeglich.' 'GitHub not reachable, cannot update.')
        }
        $latest = $rel.tag_name.TrimStart('v')
        Say ((L 'Installiert:' 'Installed:') + " $have, " + (L 'neueste Version:' 'latest version:') + " $latest")
        if ([version]$latest -le [version]$have) { Say (L 'Schon aktuell, nichts zu tun.' 'Already up to date, nothing to do.') 'Green'; return }
        $asset = $rel.assets | Where-Object name -eq 'Subnautica2-Mods.zip' | Select-Object -First 1
        if (-not $asset) { throw (L 'Release hat keine Subnautica2-Mods.zip.' 'Release has no Subnautica2-Mods.zip.') }
        $zip = Join-Path $env:TEMP 'Subnautica2-Mods_update.zip'
        $tmp = Join-Path $env:TEMP 'Subnautica2-Mods_update'
        Say ((L 'Lade' 'Downloading') + " v$latest ...")
        Invoke-WebRequest $asset.browser_download_url -OutFile $zip -Headers $Headers -UseBasicParsing
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
        Expand-Archive $zip -DestinationPath $tmp
        Remove-Item $zip -Force
        # The new version installs itself, with its own installer.
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $tmp 'installer\setup.ps1') -Win64Dir $win64 -KeepSettings $KeepSettings
        $code = $LASTEXITCODE
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
        exit $code
    }

    if ($Uninstall) {
        foreach ($m in $ourMods) {
            $modDir = Join-Path $mods $m
            if (Test-Path $modDir) { Remove-Item $modDir -Recurse -Force; Say ("$m " + (L 'entfernt.' 'removed.')) 'Green' }
            if (Test-Path $modsTxt) {
                (Get-Content $modsTxt) | Where-Object { $_ -notmatch "^\s*$m\s*:" } | Set-Content $modsTxt
            }
        }
        Remove-Item (Join-Path $ue4ss $VerFile) -Force -ErrorAction SilentlyContinue
        $markerFile = Join-Path $ue4ss $Marker
        if (Test-Path $markerFile) {
            # Remove UE4SS only if nothing but its own mods is left in Mods.
            $known = @(Get-Content $markerFile | Where-Object { $_ -and $_ -notmatch '^#' -and $_ -notmatch ' ' })
            if ($known.Count -eq 0) { $known = $UE4SSDefaultMods }
            $foreign = @(Get-ChildItem $mods -Directory -ErrorAction SilentlyContinue |
                         Where-Object { $known -notcontains $_.Name } | ForEach-Object Name)
            $logicMods = Join-Path $win64 '..\..\Content\Paks\LogicMods'
            if ((Test-Path $logicMods) -and (Get-ChildItem $logicMods -File -ErrorAction SilentlyContinue)) {
                $foreign += 'Pak-Mods in Content\Paks\LogicMods'
            }
            if ($foreign.Count -eq 0) {
                Remove-Item $ue4ss -Recurse -Force
                Remove-Item (Join-Path $win64 'dwmapi.dll') -Force -ErrorAction SilentlyContinue
                Say (L 'UE4SS entfernt (wurde von diesem Installer installiert).' 'UE4SS removed (it was installed by this installer).') 'Green'
            } else {
                Say ((L 'UE4SS bleibt, weil andere Mods es nutzen:' 'UE4SS stays because other mods use it:') + " $($foreign -join ', ')") 'Yellow'
            }
        } else {
            Say (L 'UE4SS bleibt (war schon vor diesem Installer da).' 'UE4SS stays (it was there before this installer).')
        }
        Say (L 'Fertig.' 'Done.') 'Green'
        return
    }

    $saves = Join-Path $env:LOCALAPPDATA 'Subnautica2\Saved\SaveGames'
    if (Test-Path $saves) {
        $backup = Join-Path ([Environment]::GetFolderPath('Desktop')) ("Subnautica2_Backup_" + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
        Copy-Item $saves $backup -Recurse
        Say ((L "Spielstand gesichert:" "Save games backed up:") + " $backup") 'Green'
    }

    if (-not (Test-Path (Join-Path $win64 'dwmapi.dll')) -or -not (Test-Path $ue4ss)) {
        $hadUE4SS = Test-Path $ue4ss
        $zip = Join-Path $env:TEMP 'PermanentHarp_UE4SS.zip'
        $tmp = Join-Path $env:TEMP 'PermanentHarp_UE4SS'
        if ($UE4SSZip) { Copy-Item $UE4SSZip $zip -Force } else { Get-UE4SSZip $zip }
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
        Expand-Archive $zip -DestinationPath $tmp
        Remove-Item $zip -Force
        if (-not (Test-Path (Join-Path $tmp 'dwmapi.dll'))) { throw (L 'UE4SS-Archiv hatte unerwarteten Aufbau (dwmapi.dll fehlt).' 'Unexpected UE4SS archive layout (dwmapi.dll missing).') }
        # Add only missing files: existing settings, mods and mods.txt stay as they are.
        Get-ChildItem $tmp -Recurse -File | ForEach-Object {
            $target = Join-Path $win64 $_.FullName.Substring($tmp.Length + 1)
            if (-not (Test-Path $target)) {
                New-Item (Split-Path $target) -ItemType Directory -Force | Out-Null
                Copy-Item $_.FullName $target
            }
        }
        if (-not $hadUE4SS) {
            $bundled = Get-ChildItem (Join-Path $tmp 'ue4ss\Mods') -Directory -ErrorAction SilentlyContinue | ForEach-Object Name
            Set-Content (Join-Path $ue4ss $Marker) (@('# UE4SS was installed by the PermanentHarp installer. Mods it came with:') + $bundled)
        }
        Remove-Item $tmp -Recurse -Force
        Say (L 'UE4SS installiert.' 'UE4SS installed.') 'Green'
    } else {
        Say (L 'UE4SS bereits vorhanden, wird mitbenutzt.' 'UE4SS already present, using it.')
    }

    # Settings the user changed in an installed version: what was installed differs
    # from what that version shipped (main.default.lua). Older installs have no
    # snapshot, then the new defaults are the reference.
    $keep = @{}; $report = @(); $added = @(); $dropped = @()
    foreach ($m in $ourMods) {
        $scripts = Join-Path $mods "$m\Scripts"
        if (-not (Test-Path "$scripts\main.lua")) { continue }
        $cur  = Get-Settings "$scripts\main.lua"
        $new  = Get-Settings (Join-Path $Root "mod\$m\Scripts\main.lua")
        $base = if (Test-Path "$scripts\main.default.lua") { Get-Settings "$scripts\main.default.lua" } else { $new }
        $keep[$m] = [ordered]@{}
        foreach ($k in $cur.Keys) {
            if ($base.Contains($k) -and $cur[$k] -eq $base[$k]) { continue }
            if ($new.Contains($k)) {
                $keep[$m][$k] = $cur[$k]
                $report += "  $m  $k = $($cur[$k])   (" + (L 'Standard' 'default') + ": $($new[$k]))"
            } else { $dropped += "  $m  $k = $($cur[$k])" }
        }
        foreach ($k in $new.Keys) { if (-not $cur.Contains($k)) { $added += "  $m  $k = $($new[$k])" } }
    }
    $keepIt = $false
    if ($report) {
        Say ''
        Say (L 'Bei der Installation werden die Einstellungen der Mods ueberschrieben.' 'Installing overwrites the mods'' settings.') 'Yellow'
        Say (L 'Diese Werte hast du geaendert:' 'You changed these values:') 'Yellow'
        $report | ForEach-Object { Say $_ }
        if ($dropped) { Say (L 'Gibt es nicht mehr (entfallen):' 'No longer exist (dropped):'); $dropped | ForEach-Object { Say $_ } }
        $keepIt = switch ($KeepSettings) {
            'yes'   { $true }
            'no'    { $false }
            default { "$(Read-Host (L 'Bisherige Werte beibehalten? [J/n]' 'Keep your values? [Y/n]'))".Trim() -notmatch '^n' }
        }
    }
    if ($added) { Say (L 'Neue Einstellungen (mit Standardwert):' 'New settings (with default value):'); $added | ForEach-Object { Say $_ } }

    New-Item $mods -ItemType Directory -Force | Out-Null
    foreach ($m in $ourMods) {
        Copy-Item (Join-Path $Root "mod\$m") $mods -Recurse -Force
        $scripts = Join-Path $mods "$m\Scripts"
        Copy-Item "$scripts\main.lua" "$scripts\main.default.lua" -Force
        if ($keepIt -and $keep[$m] -and $keep[$m].Count) {
            Set-Settings "$scripts\main.lua" $keep[$m]
            Say ("$m" + (L ': eigene Einstellungen uebernommen.' ': your settings kept.')) 'Green'
        }
        if ((Test-Path $modsTxt) -and -not (Select-String $modsTxt -Pattern "^\s*$m\s*:" -Quiet)) {
            Add-Content $modsTxt "$m : 1"
        }
        Say ("$m " + (L 'installiert.' 'installed.')) 'Green'
    }
    if ($Version) { Set-Content (Join-Path $ue4ss $VerFile) $Version }
    Say ''
    Say (L 'Fertig! Spiel normal ueber Steam starten.' 'Done! Start the game through Steam as usual.') 'Green'
    Say (L 'Dauer-Harfe: startet von selbst, sobald die Harfe im Spielstand gespielt wurde. F7 startet/stoppt.' 'Permanent harp: starts on its own once the harp was played in the save. F7 starts/stops.') 'Green'
    Say (L 'Wasserfilter: Metallfarm ohne Samen + Schrank mit Beschriftung "Wasser".' 'Water filter: Metal Farm without seed + locker labelled "Water".') 'Green'
} catch {
    Say ''
    Say ((L "FEHLER:" "ERROR:") + " $($_.Exception.Message)") 'Red'
    exit 1
}
