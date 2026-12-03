# Development status

Baseline: 1.0.10 experimental runtime scanner targeting Seas of Fortune.

| Check | Status |
| --- | --- |
| Static game interface audit | Passed on the supported binary hashes |
| Mock assertions | 719 passed (702 baseline + 17 scanner safety regressions) |
| Package encoding and integrity | Passed |
| Actual Apollo load and world entry | Observed on 1.0.7; 1.0.10 not verified |
| Runtime scanner and actual gameplay | Awaiting live capture |

## Runtime observation

The default passive mode bypasses gesture processing. The scanner enumerates candidate technical globals, relevant object instances, actual struct fields, typed DS references and method metadata, without invoking discovered gameplay methods. The generated catalogue is derived from the audited executable and data file, not a confirmed live registry. Captures are bounded and explicitly mark omissions and errors. See [diagnostics](DIAGNOSTICS.md).

## Known limitations

Empty-slot detection, held-item gestures, even distribution, wheel-up behavior and sound playback still need live evidence. Native function signatures and implementation bodies cannot be recovered from method metadata alone. No new gesture behavior is claimed in this scanner build.

## Scanner safety (1.0.10)

Full reflection is gated by explicit F9 in a loaded world. The scanner follows only typed, live DS references, not raw numeric IDs. Interface changes produce event records rather than automatic recursive snapshots. First entry into higher-risk reflection primitives and each scan stage is checkpointed to the startup log. An executable symbol does not prove availability through the Apollo interpreter, and a native fatal error may bypass script exception handling.
