# Contributing

Thanks for helping! Bug reports, translations, test results (especially **multiplayer**) and code are all welcome.
Issues and pull requests may be written in **English or German**.

## Reporting bugs

Use the [bug report form](../../issues/new/choose). Please include:

- game build (main menu, bottom corner) and whether you are host, client or single player
- the `[PermanentHarp]` / `[WaterFilter]` lines from `<game>\Subnautica2\Binaries\Win64\ue4ss\UE4SS.log`
- what you expected and what happened

## Project layout

```
package/                    everything that goes into the release zip
  Install.bat, Uninstall.bat, Update.bat
  version.txt               release version; the installer writes it to ue4ss\Subnautica2-Mods.version
  installer/setup.ps1       installer and uninstaller (Windows PowerShell 5.1)
  mod/PermanentHarp/        Lua mod: permanent harp
  mod/WaterFilter/          Lua mod: water filter
                            (every folder in mod/ is installed as one mod)
tools/
  build.ps1                 builds dist/Subnautica2-Mods.zip
  test_installer.ps1        installer tests against fake game folders
  HarpDebug/, WaterDebug/   developer-only UE4SS mods (never shipped)
```

## Development setup

1. Install the mods once with `package\Install.bat`.
2. In `<game>\Subnautica2\Binaries\Win64\ue4ss\UE4SS-settings.ini` set `EnableHotReloadSystem = 1`.
3. Edit the Lua file in the game folder (or copy it there), then press **Ctrl+R** in game to reload all Lua mods.
4. Watch `UE4SS.log` for output.

Set `EnableHotReloadSystem` back to `0` when you are done.

### Debug tools

Copy a folder from `tools/` into `ue4ss\Mods` and add `<Name> : 1` to `mods.txt`. Do **not** ship them.

| Tool | Key | Action |
|---|---|---|
| HarpDebug | Ctrl+F6 | Teleport to the harp (Tar Delta) |
| WaterDebug | Ctrl+F5 | Dump relevant classes and functions to `ue4ss\Mods\WaterDebug\dump.txt` |
| WaterDebug | Ctrl+F4 | Unlock the Metal Farm through its story goals |
| WaterDebug | Ctrl+F3 | Test: add water to the nearest locker |
| WaterDebug | Ctrl+F2 | Print the labels of nearby lockers |

Avoid F8: it opens the game's feedback menu. Cheat console commands are disabled in shipping builds.

### Useful game API (build 326)

| What | Where |
|---|---|
| Harp control | `SN2HarpGameStateComponent`: `ActivateHarp(location, seconds)`, `IsHarpActive`, `GetHarpRemainingPlayTime`, `GetHarpLocation`, `DeactivateHarp` (server only) |
| Metal Farm | `SN2MetalFarm`: `IsPowered`, `HasMetalSeedLoaded`; storage title in `InventoryComponent.InventoryName` |
| Lockers | `SN2Locker`: `.Inventory`; label in `UGCComponent.PlayerTexts` (struct `UWEPlayerText`) |
| Inventory | `AddItemTypeToInventory(itemType, count)`, `GetItemCountByType`, `IsFull` |
| Water item | `/Game/Data/ItemType/DA_Water_ItemType.DA_Water_ItemType` |
| Message to all | `Default__UWEGameplayMessageBPLibrary:BroadcastStringMessageToAllPlayers(worldContext, text)` |

## Settings

The installer keeps users' changed settings across updates. For that it reads the `Settings` block of each mod's `main.lua`:

- The block starts with a `-- Settings` line and ends at the next dashed line.
- Each setting is **one line**: `local NAME = value -- comment`, with `NAME` in upper case.
- Renaming a setting counts as removing the old one and adding a new one (users lose their value).

On install it saves the shipped file as `Scripts/main.default.lua` to tell user changes from old defaults. Tests: section C of `tools/test_installer.ps1`.

## Adding a language

In-game texts live in the `TEXTS` table at the top of `package/mod/WaterFilter/Scripts/main.lua`.

1. Copy the `en` block and rename the key to the two-letter language code the game reports (for example `fr`, `es`, `pl`). The log shows the detected code as `language: xx`.
2. Translate the strings. Keep the `%d` placeholders in the same order. Plain ASCII is safest for in-game text.
3. If the word for "water" differs, add it in lower case to `LABELS`.
4. Add the language to the "Languages" section of both READMEs.

Installer messages use `L 'German' 'English'` in `package/installer/setup.ps1`. More installer languages would need a small lookup instead; open an issue first.

## Pull requests

- One topic per pull request. Keep changes small.
- Code, comments and log messages in English. User-facing text in all supported languages.
- Run the installer tests if you touched the installer (close the game first):

  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\test_installer.ps1
  ```

- Test Lua changes in game and say what you tested (single player / host / client, game build).
- Update both READMEs when behaviour, settings or limitations change.
- Never commit game files, extracted assets or anything from other games.

## Releases

1. Set the new version in `package/version.txt` (Update.bat compares it with the release tag, so they must match).
2. Run `tools\build.ps1`, which creates `dist\Subnautica2-Mods.zip`.
3. Create a GitHub release with a `vX.Y.Z` tag and attach the zip.

By contributing you agree that your contribution is licensed under the [MIT License](LICENSE).
