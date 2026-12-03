# Seas of Fortune interface audit

Game files supplied December 2, 2026.

| File | SHA-256 |
| --- | --- |
| tinkerlands.exe | `03d7850a3a9387a76be094271d1bf8a8966bad039e69b5d70f402a1061a10bd2` |
| data.win | `7f994dd255f2bd00f8c4303b5ef3fd6a5cecb8f3f98825724db01e8256611be1` |
| Apollo_x64.dll | `19f7cb9bb21701b11067f2dfd4d1cb45e5cd44069dcda104e29285c8cedc4f86` |

20 native script symbols and 32 currently referenced GUI object names were found (static audit of 1.0.4). `objGUICodexController_New` is absent and was removed from the modal list. The executable contains `gui_chest_view_full`, `__CONTAINER_SURFACE_ITEM_QUEUE`, `__PLAYER_INFO`, and both hotbar selection pulses.

## Item maps

| Field | Key |
| --- | ---: |
| Item ID | 0 |
| Stack capacity | 6 |
| Current quantity | 125 |

The native `container_item_drop_one` function references integer constants at RVAs `0xbb3a610` (125) and `0xbb3a5a0` (6), including at instruction RVAs `0x10ef3be`, `0x10ef4b2`, `0x10ef7cf`, and `0x10ef7e8`. The old quantity key 114 and Classic UI selection are removed. A missing current inventory API or required transfer function disables the mod. This guard is capability-based, not an exact version lock.

Native navigation anchor calls are observed through a temporary script-level method wrapper, preserving the original call and restoring it after drawing. Rectangular grids are checked against occupied native tooltip slots before use. Native hover coordinates remain a fallback after the same validation. No gamepad mode switching or game file modification. The wrapper and grid mapping have not been verified in the Windows game.

## Coverage

- Inventory, hotbar, native chest, NPC storage, backpack and bank routes retained.
- Occupied personal equipment slots: resolve using `__PLAYER_INFO.container`.
- Special station extraction: existing guarded controller routes retained.
- Empty special slots, some station inputs and endless storage: incomplete.
- Multiplayer: disabled.

Static symbol checks do not prove all native argument contracts, GUI event order or Apollo parser acceptance. Live validation is pending.

## 1.0.4 input changes

`get_gamepad` returns `__GAMEPADNAV`. The constructor registers the static `anchor_add` method (constructor at `0x147D1F720`, implementation at `0x147D19B00`). The wrapper checks the constructor static struct before falling back to instance fields, and restores the original method after GUI drawing. A separate pre-GUI instance brackets native drawing with the existing post-GUI instance. Grid matching still requires an occupied native tooltip slot for validation. Unknown and ambiguous grids are not intercepted. The crafting controller no longer blocks ordinary inventory gestures; a separate recipe input grid has not been verified.

F8 reports hook installations, actual anchor calls, confirmed layouts and pre-GUI instance status. Runtime behavior of the wrapper and these drawing callbacks is not verified in the Windows game.

## 1.0.7 safety changes

The navigation-method replacement described above is historical and has been removed. The native hover getters are not invoked until their receiver and argument contracts can be established. Their asset indices may be logged for identification only. Geometry-dependent distribution is disabled. Symbol existence alone does not establish a callable method or its instance context.

## 1.0.8 sound and hover fields

The audited `container_get_sound_pickup` and `container_get_sound_drop` implementations (RVAs `0x10be0f0` and `0x10be320`) read container map keys 45 and 46. Native `container_item_move` invokes the pickup-sound getter on the destination and calls `sound` (RVA `0x93fb590`) at three statically verified call sites. The game sound wrapper checks SFX state and uses native audio playback. The mod requests it after successful logical operations only; playback and any duplicate audio behavior require live testing. `container_get_cell_hover_i/j` read keys 9 and 10; `container_get_global_hover_container` reads `__CONTAINER__HOVER_CONTAINER`. These are observed directly for diagnostics, not used as a verified slot geometry contract. The audit script verifies the instruction references against the exact supported executable.

## 1.0.9 runtime discovery

`tools/generate_scan_catalog.py` extracts candidate technical globals, script names and object names from the audited executable and data file. `variable_global_get_names` was not found in the target executable. Runtime scanning checks candidate existence and reads actual fields using the available reflection and data structure primitives. Accessible GMLive registries are examined as data rather than called. Static presence is not a verified receiver, signature or runtime contract.

## 1.0.10 scanner audit

The 27 catalogue built-in names occur in the audited executable; their actual availability and semantics in Apollo remain unverified. The scanner now requires typed live DS references and explicit F9 before recursive discovery; first-use reflection checkpoints precede invocation. A symbol match or a JavaScript mock assertion is not a live runtime contract.
