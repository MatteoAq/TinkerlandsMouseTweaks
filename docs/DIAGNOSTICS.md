# Diagnostics (experimental 1.0.8)

Capture is enabled by default. No data is sent over the network.

- F6 pauses/resumes capture and saves a checkpoint when paused.
- F7 inserts a numbered marker and saves a checkpoint.
- F8 copies and writes the report.

Attach `MouseTweaks-trace.txt`, `MouseTweaks-diagnostics.txt`, `MouseTweaks-startup.log` and the game crash log where available. Files are relative to the game's normal file API location. Save them before restarting because a new session may overwrite previous output.

The trace records observed input, GUI phases, route, resolved tooltip slots, cached cursor data, native operation attempts, reported quantity changes and rejection reasons. Item fields are limited to map identifier, item ID, quantity and capacity. No additional inventory getters are issued by diagnostic formatting in draw callbacks. Explicit F7/F8 snapshots retain the existing update-context inventory reads. Native hover probes and anchor interception are disabled, so their geometry is not observed. An event fault requests a trace flush at the next update; fatal native crashes may still lose pending events.

The report retains up to 4096 detailed events. Each record is capped at 1800 characters, with snapshots split into chunks. The session trace is capped at 12 million characters and the pending queue at 512 records. Counters report overwrites, drops and I/O failures. Flush occurs at 128 pending events, explicit checkpoints, initialization and route transitions. File and clipboard export are independent.

Start with only Mouse Tweaks enabled. Verify world entry and opening the inventory before reproducing wheel and shift-drag failures. Use F7 between cases, then F8. Even distribution and unverified empty-slot detection are disabled in this safety build. Apollo/runtime compatibility remains unverified.

Raw wheel direction is captured at update entry. `wheel-target` records a retained or conflicting hover target, and `move-sound` records per-operation feedback requests. The `native-container-fields` record observes container map fields only; these values are not used to authorize a transfer. Sound request counts are not proof of audible playback.
