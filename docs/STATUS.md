# Development status

Baseline: 1.0.8 experimental build targeting Seas of Fortune.

| Check | Status |
| --- | --- |
| Static game interface audit | 16 bound native script symbols, 32 GUI object names; game hashes unchanged |
| Mock assertions | 654 passed (602 baseline + 52 regressions) |
| ZIP encoding and integrity | Passed |
| Actual Apollo load and world entry | Observed on 1.0.7; 1.0.8 unverified |
| Gameplay | Shift-drag observed on 1.0.7; other gestures not confirmed; 1.0.8 pending |

## Changes in 1.0.8

Request native container sound after successful logical transfers, reject redundant first-press dispatch when the pre-press snapshot indicates native inventory changes, and retain a same-position validated wheel target if the GUI does not refresh its tooltip. Sample the raw wheel directions before processing input. Read native hover container fields for diagnostics only. No native navigation-method replacement or speculative hover getter invocation.

## Known limitations

- Tooltip-based occupied-slot detection and the previous-frame hover fallback remain limited. Even distribution is disabled until a safe geometry contract is available. Empty-slot gesture support is incomplete.
- Collection, matching shift-drag and right-drag with held items remain unverified. The native tooltip is not sufficient in those states.
- Wheel-up failure is unresolved in live gameplay; the available 1.0.7 diagnostic session contained no wheel pulses. Sound playback is not yet verified in-game.
- Multiplayer is disabled. Third-party compatibility is unverified.

See [diagnostics](DIAGNOSTICS.md), [interface audit](INTERFACES.md) and [gameplay matrix](TEST_MATRIX.ru.md).
