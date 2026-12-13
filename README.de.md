# Subnautica 2 Mods

[English](README.md) | **Deutsch**

Eine Sammlung von Lua-Mods für **Subnautica 2** (Early Access): eine **dauerhafte Leviathan-Harfe**, die den Collector Leviathan fernhält, und ein **Wasserfilter**, der aus einer leeren Metallfarm Trinkwasser macht. Alle Mods kommen in einem Paket mit Ein-Klick-Installer für Windows (UE4SS).

**Webseite:** https://mrpresidentwhite.github.io/subnautica2-mods/de/

## Mods

> [!WARNING]
> **Story-Spoiler (PermanentHarp):** Diese README nennt die Leviathan-Harfe und den Collector Leviathan aus der Story.
> Der Mod selbst spoilert die Story nicht: In einem neuen Spielstand wartet er, bis man die Harfe selbst gespielt hat. Mit **F7** startet man ihn früher, falls man das will.
> Er wirkt nur auf den Collector Leviathan, auf keine anderen Leviathane.

| Mod | Was er macht |
|---|---|
| **[PermanentHarp](#dauer-harfe)** (Dauer-Harfe) | Hält die Leviathan-Harfe dauerhaft am Spielen. Der **Collector Leviathan** bleibt bei der Harfe, statt Spieler zu jagen. Startet, sobald man die Harfe in der Story gespielt hat, oder per F7. |
| **[WaterFilter](#wasserfilter)** (Wasserfilter) | Eine **leere Metallfarm** mit Strom legt **jede Minute 1 Wasser** in einen Schrank, der mit **„Wasser“** (oder „Water“) beschriftet ist. |

> Fan-Mod. Nicht verbunden mit Unknown Worlds oder KRAFTON und nicht von ihnen unterstützt.
> Benutzung auf eigene Gefahr. Spielstand sichern (das macht der Installer automatisch).

---

## Inhalt

- [Voraussetzungen](#voraussetzungen)
- [Installation](#installation)
- [Dauer-Harfe](#dauer-harfe)
- [Wasserfilter](#wasserfilter)
- [Sprachen](#sprachen)
- [Einstellungen](#einstellungen)
- [Einschränkungen und bekannte Probleme](#einschränkungen-und-bekannte-probleme)
- [Probleme lösen](#probleme-lösen)
- [Nach einem Spiel-Update](#nach-einem-spiel-update)
- [Deinstallation](#deinstallation)
- [Spielstand sichern und zurückspielen](#spielstand-sichern-und-zurückspielen)
- [Manuelle Installation](#manuelle-installation)
- [Mitmachen](#mitmachen) · [Lizenz](#lizenz)

---

## Voraussetzungen

- Windows 10 oder 11
- Subnautica 2 über **Steam**, normaler Branch (nicht Experimental)
- Internet während der Installation (für den Mod-Loader [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS))
- **Mehrspieler:** Nur der **Host** installiert die Mods. Mitspieler brauchen nichts.

Getestet mit Spiel-Build 326 (Version 0.2, Dezember 2026).

## Installation

1. Subnautica 2 beenden.
2. `Subnautica2-Mods.zip` aus dem [neuesten Release](../../releases/latest) herunterladen und irgendwohin entpacken (z.B. auf den Desktop).
3. **`Install.bat`** doppelklicken.
4. Spiel ganz normal über Steam starten.

Der Installer:

- findet das Spiel in allen Steam-Bibliotheken. Findet er es nicht, fragt er nach dem Spielordner.
- **sichert den Spielstand** auf den Desktop (Ordner `Subnautica2_Backup_<Datum>`).
- lädt UE4SS von GitHub, falls es noch nicht installiert ist.
- kopiert alle Mods ins Spiel.
- zeigt seine Meldungen auf einem deutschen Windows auf Deutsch, sonst auf Englisch.

**Bestehende Mods bleiben unangetastet.** Ist UE4SS schon installiert, nutzt der Installer es mit und ändert seine Einstellungen nicht. Andere Mods und ihre Zeilen in `mods.txt` bleiben, wie sie sind. Fehlende UE4SS-Dateien werden ergänzt, vorhandene Dateien werden nie überschrieben.

Zeigt Windows *„Der Computer wurde durch Windows geschützt“*: auf **Weitere Informationen** und dann **Trotzdem ausführen** klicken. Die Skripte sind reiner Text: Man kann sie vorher in `installer\setup.ps1` lesen.

## Dauer-Harfe

- **Keine Spoiler:** Die Dauer-Harfe startet nur dann von selbst, wenn die Harfe **in diesem Spielstand** schon gespielt wurde, also über die Story. In einem neuen Spielstand wartet sie.
- Danach gibt es nichts zu tun: Sie startet automatisch, sobald die Welt geladen ist, und spielt immer weiter.
- **F7** startet oder stoppt die Dauer-Harfe jederzeit (nur beim Host), auch in einem Spielstand, in dem die Harfe noch nicht gespielt wurde. Die F7-Wahl gilt, bis man eine andere Welt lädt.
- Man muss **nicht** zur Harfe schwimmen. Die Position ist eingebaut.
- `AUTO_START = false` (siehe [Einstellungen](#einstellungen)) schaltet den automatischen Start ab: Dann startet sie nur per F7.
- Beim Start der Harfe kann der normale Harfen-Dialog aus dem Spiel kommen. Das ist gewollt.

## Wasserfilter

1. Eine Metallfarm bauen. Im Baumenü heißt sie jetzt **„Wasserfilter / Metallfarm“**. Die Metallfarm muss im Spiel freigeschaltet sein.
2. **Keinen** Metall-Samen einlegen. Die Farm muss leer sein.
3. Die Farm mit Strom versorgen, wie eine normale Metallfarm.
4. Einen Schrank höchstens **50 m** von der Farm entfernt aufstellen.
5. Den Schrank im Spiel so beschriften, dass **„Wasser“** oder **„Water“** im Namen steht, z.B. „Wasser“ oder „Trinkwasser“. Groß- und Kleinschreibung ist egal.

Nach wenigen Sekunden wird die Farm zum Wasserfilter, und alle Spieler bekommen eine kurze Meldung. Ab dann kommt **jede Minute 1 Wasser** in den Schrank, bis **10 Wasser** drin sind. Nimmt man Wasser heraus, füllt der Filter wieder auf.

**Wann wird eine Metallfarm zum Wasserfilter?** Nur wenn **beides** zutrifft:

- Die Farm ist **leer** (kein Metall-Samen), **und**
- ein Schrank mit „Wasser“ oder „Water“ in der Beschriftung steht höchstens 50 m entfernt.

Alle anderen Metallfarmen bleiben normale Metallfarmen, auch laufende Farmen in alten Spielständen. Legt man einen Samen in einen Filter oder entfernt die Beschriftung, wird er wieder eine normale Metallfarm.

**Status:** Die Farm öffnen. Der Titel des Stauraums zeigt den Status:

| Titel | Bedeutung |
|---|---|
| `Wasserfilter: 3/10 Wasser, naechstes in 0:45` | Läuft. |
| `Wasserfilter: kein Strom` | Strom anschließen. |
| `Wasserfilter: pausiert (niemand in der Naehe)` | Kein Strom gemeldet und kein Spieler innerhalb 200 m. Läuft von selbst weiter. |
| `Wasserfilter: Schrank voll (10 Wasser)` | Wasser entnehmen. |

Mehrere Filter dürfen denselben Schrank füllen. Jeder Filter beliefert den nächsten beschrifteten Schrank.

## Sprachen

- **Im Spiel** (Texte des Wasserfilters): Deutsch oder Englisch, automatisch nach der Spielsprache. Jede andere Spielsprache nutzt Englisch. Mit `LANGUAGE` lässt sich eine Sprache erzwingen (siehe [Einstellungen](#einstellungen)).
- **Schrank-Beschriftung:** „Wasser“ und „Water“ funktionieren in jeder Sprache.
- **Installer:** Deutsch auf einem deutschen Windows, sonst Englisch.
- **Log-Datei:** immer Englisch.

Eine Sprache hinzufügen: siehe [CONTRIBUTING.md](CONTRIBUTING.md#adding-a-language).

## Einstellungen

Die Datei mit einem Texteditor (z.B. Notepad) öffnen und oben im Abschnitt `Settings` die Werte ändern. Änderungen wirken nach einem Neustart des Spiels.

**Wasserfilter:** `<Spiel>\Subnautica2\Binaries\Win64\ue4ss\Mods\WaterFilter\Scripts\main.lua`

| Wert | Bedeutung | Standard |
|---|---|---|
| `INTERVAL` | Sekunden pro Wasser | `60` |
| `MAX_WATER` | Höchstens so viel Wasser im Schrank | `10` |
| `LABELS` | Wörter, die den Schrank markieren | `{ "wasser", "water" }` |
| `LOCKER_RANGE` | Reichweite in cm | `5000` (50 m) |
| `ANNOUNCE` | Meldung an alle Spieler bei Statuswechsel | `true` |
| `PLAYER_RANGE` | Ohne Spieler in dieser Nähe pausiert „kein Strom“ still (cm) | `20000` (200 m) |
| `LANGUAGE` | `"auto"`, `"de"` oder `"en"` | `"auto"` |

**Dauer-Harfe:** `<Spiel>\Subnautica2\Binaries\Win64\ue4ss\Mods\PermanentHarp\Scripts\main.lua`

| Wert | Bedeutung | Standard |
|---|---|---|
| `TOGGLE_KEY` | Taste zum Starten und Stoppen der Harfe | `Key.F7` |
| `AUTO_START` | Von selbst starten, sobald die Harfe in diesem Spielstand gespielt wurde (`false` = nur F7) | `true` |
| `PLAY_TIME` | Sekunden pro Harfen-Aktivierung (wird automatisch erneuert) | `3600` |
| `OVERRIDE_LOCATION` | Collector an einen anderen Ort locken statt zur Harfe | `nil` |

**Updaten:** Spiel beenden und **`Update.bat`** doppelklicken (ab Version 1.4.0). Es prüft auf GitHub, ob es eine neuere Version gibt, lädt sie herunter und installiert sie. Ohne Internet oder bei älteren Versionen: neue ZIP herunterladen und `Install.bat` ausführen. In beiden Fällen findet der Installer die geänderten Einstellungen, listet sie auf und fragt **„Bisherige Werte beibehalten? [J/n]“**. `J` (oder Enter) behält die eigenen Werte, `n` setzt alles auf Standard zurück. Neue Einstellungen einer neuen Version kommen mit ihrem Standardwert dazu; entfallene Einstellungen werden aufgelistet und entfernt.

`<Spiel>` ist meist `C:\Program Files (x86)\Steam\steamapps\common\Subnautica2` oder der gleiche Pfad in einer anderen Steam-Bibliothek.

## Einschränkungen und bekannte Probleme

**Allgemein**

- Subnautica 2 ist im **Early Access**. Jedes Spiel-Update kann UE4SS oder die Mods kaputt machen. Siehe [Nach einem Spiel-Update](#nach-einem-spiel-update).
- Der Installer unterstützt nur **Steam unter Windows**. Andere Stores (z.B. Xbox / Game Pass) unterstützt der Installer nicht, sie sind ungetestet.
- Funktioniert nicht auf dem **Experimental-Branch**.
- Die Mods laufen nur beim **Host**. Hat der Host die Mods nicht, passiert bei Mitspielern nichts.
- Getestet im Einzelspieler und im Mehrspieler (Host mit Mods, Mitspieler ohne). Beide Mods funktionieren im Mehrspieler.
- Die Mods fügen keine neuen Gegenstände oder Gebäude hinzu. Der Spielstand lässt sich auch ohne Mods laden.
- UE4SS wird aus den offiziellen [RE-UE4SS-Releases](https://github.com/UE4SS-RE/RE-UE4SS/releases) geladen (Experimental-Build, der Subnautica 2 unterstützt).

**Dauer-Harfe**

- Die Harfe wirkt nur auf den **Collector Leviathan**. Andere Leviathane und Kreaturen werden **nicht** beeinflusst.
- „In diesem Spielstand gespielt“ erkennt der Mod an der Harfen-Position, die das Spiel speichert. Vergisst das Spiel sie nach dem Laden eines Spielstands, startet die Harfe nicht automatisch: Dann einmal pro Sitzung **F7** drücken.
- Die Harfen-Position ist eingebaut (gemessen in Build 326). Verschiebt ein Update die Harfe, nutzt der Mod die Position, die das Spiel meldet, sobald sie bekannt ist.
- F7 wirkt nur beim Host.

**Wasserfilter**

- Wasser entsteht aus dem Nichts. Es gibt keine Rezeptkosten, nur die Farm braucht Strom.
- Ob eine leere Metallfarm wirklich Strom verbraucht, ist nicht geprüft. Der Filter prüft nur, ob die Farm Strom hat.
- **Die Basis muss in der Nähe des Hosts sein.** Das Spiel lädt die Welt nur in einem bestimmten Umkreis um den Host vollständig. Weit weg kann die Farm stromlos wirken, obwohl die Basis Strom hat. Ist dann kein Spieler innerhalb 200 m (`PLAYER_RANGE`), **pausiert der Filter still** („pausiert (niemand in der Naehe)“), statt „kein Strom“ zu melden, und läuft weiter, sobald jemand zurückkommt. Ist ein Mitspieler an der Basis, der Host aber weit weg, kann trotzdem „kein Strom“ erscheinen. Eine Basis weit weg von allen produziert kein Wasser.
- Der Status-Titel wird beim Host gesetzt. **Mitspieler sehen evtl. den normalen Stauraum-Titel.** Das Wasser selbst kommt bei allen an.
- Statusmeldungen an alle Spieler erscheinen in der Spielsprache des **Hosts**.
- Die Spielsprache wird einmal pro Spielstart erkannt. Nach einem Sprachwechsel das Spiel neu starten.
- Der Name im Baumenü ändert sich erst einige Sekunden nach dem Laden einer Welt. Steht dort noch „Metallfarm“, das Baumenü schließen und wieder öffnen.
- Nach der Deinstallation sind Filter wieder normale Metallfarmen. Das Wasser in den Schränken bleibt.

## Probleme lösen

Alle Meldungen der Mods stehen im Log:

```
<Spiel>\Subnautica2\Binaries\Win64\ue4ss\UE4SS.log
```

Darin nach `[PermanentHarp]` bzw. `[WaterFilter]` suchen (Strg+F).

**Gar nichts passiert, keine Zeilen im Log**

- UE4SS läuft nicht. Prüfen, ob es `UE4SS.log` gibt. Wenn nicht: `Install.bat` erneut ausführen.
- Läuft das Spiel auf dem Experimental-Branch? Dort funktioniert UE4SS nicht.

**Dauer-Harfe**

| Log-Zeile | Bedeutung |
|---|---|
| `Harp (re)activated …` / `harp active` | Harfe läuft, alles gut. |
| `waiting: harp component not found` | Normal im Menü und beim Laden. |
| `waiting: not the host …` | Der Mod wird nur beim Host gebraucht. |
| `waiting: harp not played in this save yet …` | Keine Spoiler: Harfe in der Story noch nicht erreicht. Mit F7 trotzdem starten. |
| `started (F7)` / `stopped (F7)` | Mit F7 gestartet bzw. gestoppt. |
| `disabled (F7)` | Mit F7 gestoppt. Mit F7 wieder starten. |

**Wasserfilter**

| Log-Zeile | Bedeutung |
|---|---|
| `language: de` / `language: en` | Sprache der Texte im Spiel. |
| `seed=true, …` | Die Farm hat einen Samen und bleibt Metallfarm. |
| `seed=false, labelled locker in range=false` | Kein beschrifteter Schrank in 50 m Nähe. Beschriftung prüfen. |
| `Wasserfilter: …` / `Water filter: …` | Filter läuft (siehe Status oben). |
| `Error: …` | Bitte ein [Issue öffnen](../../issues/new/choose) und das Log anhängen. |

## Nach einem Spiel-Update

Spiel-Updates können UE4SS oder die Mods vorübergehend unbrauchbar machen. Stürzt das Spiel ab oder passiert nichts mehr:

1. `Uninstall.bat` ausführen.
2. Später, wenn UE4SS aktualisiert wurde, `Install.bat` erneut ausführen.

## Deinstallation

1. Spiel beenden.
2. **`Uninstall.bat`** doppelklicken.

- Entfernt alle Mods dieses Pakets und ihre Zeilen in `mods.txt`.
- Entfernt UE4SS nur, wenn dieser Installer es installiert hat **und** keine anderen Mods es noch nutzen. Sonst bleibt UE4SS, und der Uninstaller nennt die Mods, die es brauchen.
- Andere Mods werden nie angefasst.

## Spielstand sichern und zurückspielen

Spielstände liegen in `%LOCALAPPDATA%\Subnautica2\Saved\SaveGames`. `Install.bat` sichert sie bei jeder Installation auf den Desktop.

**Von Hand sichern**

1. Spiel beenden.
2. **Windows + R** drücken, `%LOCALAPPDATA%\Subnautica2\Saved` eingeben, Enter.
3. Den Ordner `SaveGames` kopieren, z.B. auf den Desktop.

**Zurückspielen**

1. Spiel beenden.
2. In Steam: Rechtsklick auf Subnautica 2 → Eigenschaften → Allgemein → **Steam Cloud** ausschalten. Sonst überschreibt die Cloud eventuell das Backup.
3. Den Ordner `SaveGames` in `%LOCALAPPDATA%\Subnautica2\Saved` durch das Backup ersetzen.
4. Spiel starten, Spielstand prüfen, danach Steam Cloud wieder einschalten.

## Manuelle Installation

Falls der Installer nicht funktioniert:

1. [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases) (Experimental-Build) installieren: nach `<Spiel>\Subnautica2\Binaries\Win64` entpacken, sodass `dwmapi.dll` und der Ordner `ue4ss` neben `Subnautica2-Win64-Shipping.exe` liegen.
2. Die Mod-Ordner aus `mod\` in der ZIP (z.B. `mod\PermanentHarp` und `mod\WaterFilter`) nach `<Spiel>\Subnautica2\Binaries\Win64\ue4ss\Mods` kopieren.
3. In `ue4ss\Mods\mods.txt` diese Zeilen ergänzen:
   ```
   PermanentHarp : 1
   WaterFilter : 1
   ```

Man kann auch nur einzelne Mods installieren: die Ordner und Zeilen der anderen weglassen.

## Mitmachen

Fehlerberichte, Übersetzungen und Verbesserungen sind willkommen. Siehe [CONTRIBUTING.md](CONTRIBUTING.md) (auf Englisch, Beiträge auf Deutsch sind ebenso willkommen).

## Lizenz

[MIT](LICENSE). Subnautica 2 und alle zugehörigen Namen gehören ihren jeweiligen Eigentümern. Dieses Repository enthält keine Spieldateien.
