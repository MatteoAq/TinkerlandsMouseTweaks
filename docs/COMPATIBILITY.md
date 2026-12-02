# Compatibility

**English** · [Русский](COMPATIBILITY.ru.md) · [Home](../README.md)

## Game builds

Version 1.0.0 was developed against the earlier stable and global Playtest builds. Shift-drag and wheel transfer were tested in earlier Playtest versions of the mod. The Seas of Fortune release, the 1.0.0 candidate itself, and simultaneous use with other mods still require in-game validation.

The native game mod loader is used. No replacement game files or additional DLLs are needed.

## Optional integrations

| Mod | Behavior implemented in 1.0.0 |
| --- | --- |
| [Just Enough Items](https://github.com/SiRanOvO/TinkerlandsJustEnoughItems) | Its catalog owns pointer input in its area. Mouse Tweaks suspends gestures while recipe or settings dialogs are open. |
| [Better Organizer](https://github.com/telles0808/Tinkerlands-Mods/tree/main/mods/BO) | Sorting and filter controls take priority. Manual transfers do not change its filters. |
| [SiRan's QoL](https://github.com/SiRanOvO/TinkerlandsQualityOfLife) | Optional Mod Settings API v1 provider; yields to Target Reforge while its panel owns input or reforging is active. |
| [Chest Network](https://github.com/LOTARLMEN/tinkerlands-mods/tree/main/mods/chest-network) | Yields to the active network storage interface. Does not add Mouse Tweaks gestures to the virtual grid. |
| [ModList](https://github.com/SiRanOvO/TinkerlandsModList) | Read-only recognition of disabled mods. |
| [Storage Items](https://github.com/Lancerichy/Lancerichy_Tinkerlands_mods/tree/main/storage_items) | Uses the existing native chest handler. |

All integrations are optional and were checked against simulated APIs, not jointly tested in the game. Third-party sources were consulted as interface references; their code and assets are not bundled.

## Current limitations

Empty special slots, automated insertion into some station inputs, endless storage, wheel transfers while carrying an item, and multiplayer require further implementation or validation. Merchant purchases, item destruction and crafting output are not treated as ordinary transfers.

If a conflict occurs, report it with the game build, mod versions and an F8 diagnostic report. See [bug reports](https://github.com/MatteoAq/TinkerlandsMouseTweaks/issues/new/choose).
