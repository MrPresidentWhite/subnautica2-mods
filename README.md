# Subnautica 2 Mods

**English** | [Deutsch](README.de.md)

A collection of Lua mods for **Subnautica 2** (Early Access): a **permanent Leviathan Harp** that keeps the Collector Leviathan away, and a **water filter** that makes fresh water from an empty Metal Farm. All mods come in one package with a one-click installer for Windows (UE4SS).

**Website:** https://mrpresidentwhite.github.io/subnautica2-mods/

## Mods

> [!WARNING]
> **Story spoiler (PermanentHarp):** this README names the Leviathan Harp and the Collector Leviathan from the story.
> The mod itself does not spoil the story: in a new save it waits until you have played the harp yourself. Pressing **F7** starts it earlier, if you want that.
> It only affects the Collector Leviathan, no other leviathans.

| Mod | What it does |
|---|---|
| **[PermanentHarp](#permanent-harp)** | Keeps the Leviathan Harp playing all the time. The **Collector Leviathan** stays at the harp instead of hunting players. Starts once you have played the harp in the story, or with F7. |
| **[WaterFilter](#water-filter)** | An **empty Metal Farm** with power puts **1 water per minute** into a locker labelled **"Water"** (or "Wasser"). |

> Fan-made mod. Not affiliated with or endorsed by Unknown Worlds or KRAFTON.
> Use at your own risk and back up your save (the installer does this for you).

---

## Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Permanent Harp](#permanent-harp)
- [Water Filter](#water-filter)
- [Languages](#languages)
- [Settings](#settings)
- [Limitations and known issues](#limitations-and-known-issues)
- [Troubleshooting](#troubleshooting)
- [After a game update](#after-a-game-update)
- [Uninstalling](#uninstalling)
- [Back up and restore your save](#back-up-and-restore-your-save)
- [Manual installation](#manual-installation)
- [Contributing](#contributing) · [License](#license)

---

## Requirements

- Windows 10 or 11
- Subnautica 2 on **Steam**, regular (non-experimental) branch
- Internet connection during installation (to download the mod loader [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS))
- **Multiplayer:** only the **host** installs the mods. Other players need nothing.

Tested with game build 326 (version 0.2, December 2026).

## Installation

1. Close Subnautica 2.
2. Download `Subnautica2-Mods.zip` from the [latest release](../../releases/latest) and unzip it anywhere (for example on the desktop).
3. Double-click **`Install.bat`**.
4. Start the game through Steam as usual.

The installer:

- finds the game in all Steam libraries. If it can't, it asks for the game folder.
- **backs up your saves** to the desktop (folder `Subnautica2_Backup_<date>`).
- downloads UE4SS from GitHub if it is not installed yet.
- copies all mods into the game.
- shows its messages in German on a German Windows, otherwise in English.

**Existing mods are left alone.** If UE4SS is already installed, the installer uses it and does not change its settings. Other mods and their lines in `mods.txt` stay as they are. Missing UE4SS files are added, existing files are never overwritten.

If Windows shows *"Windows protected your PC"*, click **More info** and then **Run anyway**. The scripts are plain text: you can read them in `installer\setup.ps1` before running.

## Permanent Harp

- **No spoilers:** the permanent harp only starts on its own once the harp has been played **in this save**, through the story. In a new save it waits.
- After that there is nothing to do: it starts automatically when the world is loaded and keeps playing.
- **F7** starts or stops the permanent harp at any time (host only), also in a save where the harp was not played yet. The F7 choice applies until you load another world.
- You do **not** need to swim to the harp. Its position is built in.
- `AUTO_START = false` (see [Settings](#settings)) turns off the automatic start: then only F7 starts it.
- When the harp starts, the game's normal harp dialogue may play. That is expected.

## Water Filter

1. Build a Metal Farm. In the build menu it is now called **"Water Filter / Metal Farm"**. The Metal Farm must be unlocked in your game.
2. Do **not** put a metal seed in. The farm must be empty.
3. Connect the farm to power, like a normal Metal Farm.
4. Place a locker within **50 m** of the farm.
5. Rename the locker in game so its label contains **"Water"** or **"Wasser"**, for example "Water", "Drinking water" or "Trinkwasser". Upper/lower case does not matter.

After a few seconds the farm becomes a water filter and all players see a short message. From then on **1 water per minute** goes into the locker, up to **10 water**. Take water out and the filter refills it.

**When does a Metal Farm become a water filter?** Only if **both** are true:

- the farm is **empty** (no metal seed), **and**
- a locker with "Water" or "Wasser" in its label is at most 50 m away.

All other Metal Farms stay normal Metal Farms, including running farms in existing saves. Put a seed into a filter or remove the label, and it becomes a normal Metal Farm again.

**Status:** open the farm. The title of its storage shows the status:

| Title | Meaning |
|---|---|
| `Water filter: 3/10 water, next in 0:45` | Running. |
| `Water filter: no power` | Connect power. |
| `Water filter: paused (nobody nearby)` | No power reported and no player within 200 m. Comes back on its own. |
| `Water filter: locker full (10 water)` | Take water out. |

Several filters may fill the same locker. Each filter supplies the nearest labelled locker.

## Languages

- **In game** (Water Filter texts): German or English, chosen automatically from the game language. Any other game language uses English. You can force a language with `LANGUAGE` (see [Settings](#settings)).
- **Locker label:** "Water" and "Wasser" both work in every language.
- **Installer:** German on a German Windows, otherwise English.
- **Log file:** always English.

To add a language, see [CONTRIBUTING.md](CONTRIBUTING.md#adding-a-language).

## Settings

Open the file with a text editor (for example Notepad) and change the values at the top, in the `Settings` section. Changes apply after restarting the game.

**Water Filter:** `<game>\Subnautica2\Binaries\Win64\ue4ss\Mods\WaterFilter\Scripts\main.lua`

| Setting | Meaning | Default |
|---|---|---|
| `INTERVAL` | Seconds per water | `60` |
| `MAX_WATER` | Maximum water in the locker | `10` |
| `LABELS` | Words that mark the locker | `{ "wasser", "water" }` |
| `LOCKER_RANGE` | Range in cm | `5000` (50 m) |
| `ANNOUNCE` | Message to all players on status changes | `true` |
| `PLAYER_RANGE` | Without a player this close, "no power" pauses quietly (cm) | `20000` (200 m) |
| `LANGUAGE` | `"auto"`, `"de"` or `"en"` | `"auto"` |

**Permanent Harp:** `<game>\Subnautica2\Binaries\Win64\ue4ss\Mods\PermanentHarp\Scripts\main.lua`

| Setting | Meaning | Default |
|---|---|---|
| `TOGGLE_KEY` | Key to start and stop the harp | `Key.F7` |
| `AUTO_START` | Start on its own once the harp was played in this save (`false` = only F7) | `true` |
| `PLAY_TIME` | Seconds per harp activation (re-armed automatically) | `3600` |
| `OVERRIDE_LOCATION` | Lure the Collector to another place instead of the harp | `nil` |

**Updating:** close the game and double-click **`Update.bat`** (from version 1.4.0 on). It checks GitHub for a newer release, downloads it and installs it. Without internet, or for older versions, download the new zip and run `Install.bat`. Either way the installer finds the settings you changed, lists them and asks **"Keep your values? [Y/n]"**. `Y` (or Enter) keeps your values, `n` resets everything to the defaults. New settings of a new version are added with their default value; settings that no longer exist are listed and dropped.

`<game>` is usually `C:\Program Files (x86)\Steam\steamapps\common\Subnautica2`, or the same path in another Steam library.

## Limitations and known issues

**General**

- Subnautica 2 is in **Early Access**. Every game update can break UE4SS or the mods. See [After a game update](#after-a-game-update).
- The installer supports **Steam on Windows** only. Other stores (for example Xbox / Game Pass) are not supported by the installer and untested.
- Does not work on the **experimental branch**.
- The mods only run on the **host**. On a client without the host having the mods, nothing happens.
- Tested in single player and multiplayer (host with the mods, client without). Both mods work in multiplayer.
- The mods add no new items or buildings. Your save stays loadable without the mods.
- UE4SS is downloaded from the official [RE-UE4SS releases](https://github.com/UE4SS-RE/RE-UE4SS/releases) (experimental build, which is the one that supports Subnautica 2).

**Permanent Harp**

- The harp only affects the **Collector Leviathan**. Other leviathans and creatures are **not** affected.
- "Played in this save" is detected through the harp position the game stores. If the game forgets it after reloading a save, the automatic start does not happen: then press **F7** once per session.
- The harp position is built in (measured in build 326). If a game update moves the harp, the mod uses the position the game reports, as soon as it is known.
- F7 only works on the host.

**Water Filter**

- Water is created from nothing. There is no recipe cost; only the farm's power requirement applies.
- Whether an empty Metal Farm actually draws power is not verified. The filter only checks that the farm is powered.
- **The base must be near the host.** The game only fully loads the world in a certain radius around the host. Far away, the farm can look unpowered even though the base has power. If no player is within 200 m (`PLAYER_RANGE`), the filter then **pauses quietly** ("paused (nobody nearby)") instead of announcing "no power", and continues when someone comes back. If a client is at the base while the host is far away, the filter may still report "no power". A base far away from everyone does not produce water.
- The status title is set on the host. **Other players may see the normal storage title.** The water itself arrives for everyone.
- Status messages to all players use the **host's** game language.
- The game language is detected once per game start. After changing the language, restart the game.
- The build menu name changes a few seconds after a world is loaded. Close and reopen the build menu if it still says "Metal Farm".
- After uninstalling, filters are normal Metal Farms again. Water in lockers stays.

## Troubleshooting

All mod messages are in the log:

```
<game>\Subnautica2\Binaries\Win64\ue4ss\UE4SS.log
```

Search it for `[PermanentHarp]` or `[WaterFilter]` (Ctrl+F).

**Nothing happens, no lines in the log**

- UE4SS is not running. Check that `UE4SS.log` exists. If not, run `Install.bat` again.
- Are you on the experimental branch? UE4SS does not work there.

**Permanent Harp**

| Log line | Meaning |
|---|---|
| `Harp (re)activated …` / `harp active` | Harp is playing, all good. |
| `waiting: harp component not found` | Normal in the menu and while loading. |
| `waiting: not the host …` | The mod is only needed on the host. |
| `waiting: harp not played in this save yet …` | No spoilers: harp not reached in the story yet. Press F7 to start anyway. |
| `started (F7)` / `stopped (F7)` | Started or stopped with F7. |
| `disabled (F7)` | Stopped with F7. Press F7 to start again. |

**Water Filter**

| Log line | Meaning |
|---|---|
| `language: de` / `language: en` | Language used for in-game texts. |
| `seed=true, …` | The farm has a seed and stays a Metal Farm. |
| `seed=false, labelled locker in range=false` | No labelled locker within 50 m. Check the label. |
| `Water filter: …` / `Wasserfilter: …` | Filter is running (see status above). |
| `Error: …` | Please [open an issue](../../issues/new/choose) and attach the log. |

## After a game update

Game updates can make UE4SS or the mods stop working for a while. If the game crashes or nothing happens any more:

1. Run `Uninstall.bat`.
2. Later, when UE4SS has been updated, run `Install.bat` again.

## Uninstalling

1. Close the game.
2. Double-click **`Uninstall.bat`**.

- Removes all mods of this package and their lines in `mods.txt`.
- Removes UE4SS only if this installer installed it **and** no other mods still use it. Otherwise UE4SS stays and the uninstaller lists the mods that need it.
- Other mods are never touched.

## Back up and restore your save

Saves are in `%LOCALAPPDATA%\Subnautica2\Saved\SaveGames`. `Install.bat` backs them up to the desktop on every install.

**Back up by hand**

1. Close the game.
2. Press **Windows + R**, enter `%LOCALAPPDATA%\Subnautica2\Saved` and press Enter.
3. Copy the `SaveGames` folder, for example to the desktop.

**Restore**

1. Close the game.
2. In Steam: right-click Subnautica 2 → Properties → General → turn **Steam Cloud** off. Otherwise the cloud may overwrite the backup.
3. Replace the `SaveGames` folder in `%LOCALAPPDATA%\Subnautica2\Saved` with the backup.
4. Start the game, check the save, then turn Steam Cloud back on.

## Manual installation

If the installer does not work for you:

1. Install [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases) (experimental build): unzip it into `<game>\Subnautica2\Binaries\Win64`, so that `dwmapi.dll` and the `ue4ss` folder are next to `Subnautica2-Win64-Shipping.exe`.
2. Copy the mod folders from `mod\` in the zip (for example `mod\PermanentHarp` and `mod\WaterFilter`) into `<game>\Subnautica2\Binaries\Win64\ue4ss\Mods`.
3. Add these lines to `ue4ss\Mods\mods.txt`:
   ```
   PermanentHarp : 1
   WaterFilter : 1
   ```

You can install only some of the mods: leave out their folders and lines.

## Contributing

Bug reports, translations and improvements are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Subnautica 2 and all related names belong to their respective owners. This repository contains no game files.
