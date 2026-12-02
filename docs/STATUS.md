# Development status

Baseline: 1.0.7 safety/diagnostic build targeting Seas of Fortune.

| Check | Status |
| --- | --- |
| Static game interface audit | 15 remaining bound native script symbols, 32 GUI object names; game hashes unchanged |
| Mock assertions | 602 passed |
| ZIP encoding and integrity | Passed |
| Actual Apollo load, gameplay, fixture loading, third-party compatibility | Not run |

## Crash isolation

A native Draw Event crash (`current self is not an instance`) was reported with 1.0.6. The precise failing call is not established by the crash message. 1.0.7 removes the native navigation-method replacement, disables speculative native hover calls and leaves unresolved slot geometry inactive. Diagnostics record existing values rather than issuing extra inventory getters inside draw callbacks. Automatic fault capture schedules a flush in the update callback. F6/F7/F8 remain available.

## Known limitations

- Tooltip-based occupied-slot detection and the previous-frame hover fallback remain limited. Even distribution is disabled until a safe geometry contract is available. Empty-slot gesture support is incomplete.
- Native transfer receiver/argument contracts and input event order still need live confirmation. Wheel-up failure is unresolved.
- Multiplayer is disabled. Optional integration adapters have not been verified together in-game.

See [diagnostics](DIAGNOSTICS.md), [interface audit](INTERFACES.md) and [gameplay matrix](TEST_MATRIX.ru.md).
