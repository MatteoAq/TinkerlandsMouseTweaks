# Development status

Baseline: 1.0.6 (diagnostic compatibility build), targeting Seas of Fortune. The source and test harness are available; this is not a verified gameplay release.

| Check | Status |
| --- | --- |
| Static game interface audit | 20 native symbols and 32 GUI object names found on the audited build |
| Mock routing and lifecycle assertions | 599 passed (565 baseline + 24 diagnostic assertions + 10 I/O failure assertions) |
| Package encoding and integrity | Passed |
| Actual Apollo load, gameplay, test-world loading, third-party compatibility | Not run |

## Diagnostic capture

1.0.6 retains bounded input, GUI, slot and transfer tracing, file checkpoints and clipboard export. It does not claim to fix the unverified gesture mechanisms. See [diagnostics](DIAGNOSTICS.md). A game startup parse failure was reported for 1.0.5 at the first complex diagnostic try block. 1.0.6 simplifies diagnostic syntax and file handling; actual parser acceptance, runtime instrumentation and overhead have not been verified in Apollo.

## Known limitations

- Slot lookup depends on unverified native navigation anchor interception and layout validation; previous-frame hover fallback is unreliable during fast movement. Empty special slots and several station inputs lack confirmed mapping.
- Pre-GUI input interception order is unverified in-game. A controller name or route alone does not establish support.
- Spread validates slots before applying native drop-one operations but is not atomic if an operation fails mid-commit. Preserve quantities and record partial results.
- Multiplayer is disabled. Optional integration adapters are not verified in joint gameplay.

See the [interface audit](INTERFACES.md) and [gameplay matrix](TEST_MATRIX.ru.md) for reproduction and validation requirements. Prioritize a verified slot/input contract across applicable interfaces before calling the gesture set complete.
