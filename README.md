# Mouse Tweaks for Tinkerlands

**English** · [Русский](README.ru.md)

Inventory mouse gestures inspired by [Mouse Tweaks](https://github.com/YaLTeR/MouseTweaks) for Minecraft, adapted to Tinkerlands.

[Releases](https://github.com/MatteoAq/TinkerlandsMouseTweaks/releases) · [Report a bug](https://github.com/MatteoAq/TinkerlandsMouseTweaks/issues/new/choose) · [Compatibility](docs/COMPATIBILITY.md)

> [!NOTE]
> The mod is being updated for **Seas of Fortune**. Version 1.0.0 was prepared against earlier game builds; compatibility with the new release is not yet verified. No updated download has been published here.

## Features

| Gesture | Action |
| --- | --- |
| Shift + left drag | Move stacks between inventory and storage, or between the hotbar and main inventory. |
| Shift + left drag with an item | Move matching stacks. |
| Left drag | Collect matching items into the carried stack. |
| Right drag | Distribute one item per visited compatible slot. |
| Scroll down / up | Send or retrieve one item at a time. |

Shift-drag and wheel transfers have been confirmed in earlier game builds. The other gestures and special slots still need in-game verification. Favorite items are protected from automatic transfers; Alt retains its original function.

## Installation

Once a compatible build is available on [Releases](https://github.com/MatteoAq/TinkerlandsMouseTweaks/releases):

1. Close Tinkerlands.
2. Open the game's installation folder (Steam → Properties → Installed Files → Browse).
3. Remove any older Mouse Tweaks package from the `mods` folder.
4. Place the new mod ZIP in `mods` **without extracting it**.
5. Launch the game.

No additional mods or DLLs are required.

## Configuration

Settings are stored in `MouseTweaks.ini`. The mod includes optional integration with SiRan's QoL Mod Settings menu. Without QoL, settings can be edited in the INI file while the game is closed.

## Compatibility

Optional adapters are implemented for Just Enough Items, Better Organizer, SiRan's QoL, Target Reforge, Chest Network and ModList. Additional standard chests use the native container route. These integrations do not require the other mods to be installed.

See [compatibility notes](docs/COMPATIBILITY.md) for scope and verification status. Multiplayer, some special slots and virtual storage are not yet fully supported.

## Reporting problems

Please include the game build, mod version, other installed mods, steps to reproduce and the expected result. Press **F7** in the game to insert a diagnostic marker, then **F8** to copy the report. Remove any personal information before posting it.

Reports in English and Russian are welcome.

## Credits

Inspired by [YaLTeR's Mouse Tweaks](https://github.com/YaLTeR/MouseTweaks). This is an independent implementation for Tinkerlands, not a port of its Java source code. Not affiliated with the developers of either game or the referenced mods.
