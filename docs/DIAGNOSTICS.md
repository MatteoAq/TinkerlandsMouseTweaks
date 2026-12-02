# Diagnostics (experimental 1.0.6)

Capture is enabled by default in this diagnostic build. No information is sent over the network.

- **F6** pauses/resumes detailed capture. Pausing writes a checkpoint to disk; resuming keeps the previous history.
- **F7** inserts a numbered marker, records the current inventory state, and writes a checkpoint without changing the clipboard.
- **F8** copies the diagnostic report to the clipboard and writes `MouseTweaks-diagnostics.txt`.

`MouseTweaks-trace.txt` contains the chronological event stream and is flushed in batches during the session and on export. Both files are written using the game's normal relative-file API, just like `MouseTweaks.ini` and `MouseTweaks-startup.log`. Save or attach the files before restarting the game (a new session replaces the previous trace when it first flushes).

The report includes native function binding indices, initialization, input and native GUI pulses before/after update and draw callbacks, cursor item and quantity, slot candidates from tooltip/native hover/geometry, observed anchors and layouts, route and item snapshots, wheel search order, rejected operations, and actual pre/post state at inventory API calls. Frame and sequence numbers order events; update-enter uses the previous update frame until the update callback increments it. Item data is limited to inventory IDs, quantities, capacity, type, favorite, numeric affix and data kind; arbitrary player data is not dumped.

The latest 4096 detailed events are retained in a bounded circular buffer. Events are limited to 1800 characters, with larger snapshots split into chunks. The session trace is capped at 12 million characters and the pending write queue at 512 records; the report exposes overwrite, dropped-record, instrumentation and I/O-error counters. Unchanged phase samples are deduplicated; wheel pulses and discrete operations remain distinct. The file is flushed at 128 pending events, or explicitly via F6/F7/F8. The first caught event fault attempts a disk checkpoint. A native crash may still lose unflushed records. If clipboard export fails, use the files. If the file API fails, use the clipboard; review error counters. The startup log remains separate.

For a useful report, start with only Mouse Tweaks enabled, open an inventory, mark each reproduction with F7, reproduce both wheel directions and each drag mode, and export with F8 before leaving the game. Attach the report and full trace, plus the game log if a crash or mod load failure occurred. Avoid posting raw reports publicly without reviewing their contents.

This build adds diagnostics, not confirmed fixes to gesture routing. Actual Apollo loading, performance and gameplay remain to be tested.

1.0.6 simplifies the diagnostic GML control flow after a reported GMLive parse failure at the first complex diagnostic `try` block. The trace and export format are retained. Actual parser acceptance must still be verified in the game.
