# Mouse Tweaks for Tinkerlands

English | [Русский](README.ru.md)

Inventory controls inspired by [Mouse Tweaks](https://github.com/YaLTeR/MouseTweaks) for Minecraft.

**Target:** Seas of Fortune. Version 1.0.10 is experimental; gameplay verification is pending. No verified release yet.

## Controls

| Input | Action |
| --- | --- |
| Shift + left drag | Move stacks between containers or between the hotbar and inventory. |
| Shift + left drag with an item on the cursor | Move matching stacks. |
| Left drag starting with an empty cursor | Collect matching items. |
| Left drag starting with an item on the cursor | Distribute items evenly across eligible slots. |
| Right drag | Place one item per slot. |
| Scroll up / down | Pull / push one item. |

Favorite items are excluded from automatic transfers. Alt retains its normal behavior. Mouse Tweaks gestures are disabled while a gamepad is connected.

The 1.0.10 experimental build temporarily disables even distribution and unverified empty-slot detection. These controls describe the intended behavior; see the [validation status](docs/STATUS.md) for unverified or incomplete features.

## Installation

Build the experimental ZIP from source (see below) and place it in the game's `mods` folder without extracting it. Verified releases will be available from [Releases](https://github.com/MatteoAq/TinkerlandsMouseTweaks/releases). Remove any older version first.

No dependencies.

## Settings

Edit `MouseTweaks.ini` with the game closed, or use Mod Settings if SiRan's QoL is installed.

[Mod compatibility and known limitations](docs/COMPATIBILITY.md)

## Bugs

F6 pauses or resumes diagnostic capture. F7 adds a marker and saves a checkpoint. F8 copies and saves the diagnostic report. Attach the report and `MouseTweaks-trace.txt` when reporting gesture problems. See [diagnostic instructions](docs/DIAGNOSTICS.md).

[Report a bug](https://github.com/MatteoAq/TinkerlandsMouseTweaks/issues/new/choose) (English or Russian).

## Development

Build the mod from source with `python build.py` (Python 3). Run the simulated routing tests with `node tests/routing.js` (Node.js). See [current validation status](docs/STATUS.md) and [interface audit](docs/INTERFACES.md). Game binaries are not included.

Version 1.0.10 starts in passive runtime-observation mode. F9 exports a runtime scan; F10 toggles experimental gestures. See [diagnostics](docs/DIAGNOSTICS.md).
