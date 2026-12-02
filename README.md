# Mouse Tweaks for Tinkerlands

English | [Русский](README.ru.md)

Inventory controls inspired by [Mouse Tweaks](https://github.com/YaLTeR/MouseTweaks) for Minecraft.

**Game version:** Seas of Fortune support is pending. No downloads yet.

## Controls

| Input | Action |
| --- | --- |
| Shift + left drag | Move stacks between containers or between the hotbar and inventory. |
| Shift + left drag with an item on the cursor | Move matching stacks. |
| Left drag with an item on the cursor | Collect matching items. |
| Right drag | Place one item per slot. |
| Scroll up / down | Pull / push one item. |

Favorite items are excluded from automatic transfers. Alt works as usual.

## Installation

Download the ZIP from [Releases](https://github.com/MatteoAq/TinkerlandsMouseTweaks/releases) and place it in the game's `mods` folder without extracting it. Remove any older version first.

No dependencies.

## Settings

Edit `MouseTweaks.ini` with the game closed, or use Mod Settings if SiRan's QoL is installed.

[Mod compatibility and known limitations](docs/COMPATIBILITY.md)

## Bugs

F7 adds a marker to the log. F8 copies the report.

[Report a bug](https://github.com/MatteoAq/TinkerlandsMouseTweaks/issues/new/choose) (English or Russian).

## Development

Build the mod from source with `python build.py` (Python 3). Run the simulated routing tests with `node tests/routing.js` (Node.js). See [current validation status](docs/STATUS.md) and [interface audit](docs/INTERFACES.md). Game binaries are not included.
