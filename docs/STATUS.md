# Development status

Baseline: 1.0.9 experimental runtime scanner targeting Seas of Fortune.

| Check | Status |
| --- | --- |
| Static game interface audit | Passed on the supported binary hashes |
| Mock assertions | 702 passed (654 baseline + 48 scanner checks) |
| Package encoding and integrity | Passed |
| Actual Apollo load and world entry | Observed on 1.0.7; 1.0.9 not verified |
| Runtime scanner and actual gameplay | Awaiting live capture |

## Runtime observation

The default passive mode bypasses gesture processing. The scanner enumerates candidate technical globals, relevant object instances, actual struct fields, typed DS references and method metadata, without invoking discovered gameplay methods. The generated catalogue is derived from the audited executable and data file, not a confirmed live registry. Captures are bounded and explicitly mark omissions and errors. See [diagnostics](DIAGNOSTICS.md).

## Known limitations

Empty-slot detection, held-item gestures, even distribution, wheel-up behavior and sound playback still need live evidence. Native function signatures and implementation bodies cannot be recovered from method metadata alone. No new gesture behavior is claimed in this scanner build.
