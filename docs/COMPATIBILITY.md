# Compatibility

English | [Русский](COMPATIBILITY.ru.md) | [README](../README.md)

## Game versions

- Earlier Playtest: Shift-drag and wheel transfers tested.
- Version 1.0.0: automated tests only.
- Seas of Fortune / 1.0.4: static audit and simulation only; live gameplay not verified. Earlier game builds are not supported by 1.0.4.

## Other mods

Optional integration adapters are retained in 1.0.4. Not tested together in-game.

| Mod | Behavior |
| --- | --- |
| [JEI](https://github.com/SiRanOvO/TinkerlandsJustEnoughItems) | JEI handles its own controls. Gestures pause while its recipe or settings window is open. |
| [Better Organizer](https://github.com/telles0808/Tinkerlands-Mods/tree/main/mods/BO) | Sorting and filter buttons take priority. |
| [SiRan's QoL](https://github.com/SiRanOvO/TinkerlandsQualityOfLife) | Mod Settings tab; pauses during automatic reforging or interaction with its panel. |
| [Chest Network](https://github.com/LOTARLMEN/tinkerlands-mods/tree/main/mods/chest-network) | Uses Chest Network's controls while its storage window is active. |
| [ModList](https://github.com/SiRanOvO/TinkerlandsModList) | Checks whether mods are enabled. |
| [Storage Items](https://github.com/Lancerichy/Lancerichy_Tinkerlands_mods/tree/main/storage_items) | Uses standard chest handling. |

## Known limitations

- Multiplayer is disabled.
- Right-drag into empty special slots is incomplete.
- Automatic insertion into some station inputs and endless storage are incomplete.
- Wheel transfers with an item on the cursor are not fully supported.
- Collecting and distributing items still need in-game testing.

Purchases, crafting outputs and item deletion are excluded from automatic transfers.
