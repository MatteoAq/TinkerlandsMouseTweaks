# Runtime diagnostics (experimental 1.0.10)

The default mode observes the game without executing Mouse Tweaks gestures. No data is sent over the network.

- F6 pauses or resumes detailed event tracing.
- F7 records a marker and, after F9, a context snapshot.
- F8 exports the diagnostic report and, after F9, a context snapshot.
- F9 captures the runtime environment and copies the scan to the clipboard.
- F10 toggles experimental gestures after input is released. Leave them disabled when observing native behavior.

Enter a world, open the inventory and press F9. Exercise native inventory controls, hover empty and occupied cells, scroll both directions, and visit other container interfaces. Press F7 in each interface and F8 before leaving the game. After the first explicit full scan, context changes produce trace events. Recursive snapshots are explicit only.

Attach `MouseTweaks-runtime-scan.txt` and `MouseTweaks-trace.txt`; also attach `MouseTweaks-diagnostics.txt`, `MouseTweaks-startup.log` or a crash log when available. The game's relative-file API determines their location. Save before restarting.

The scanner records technical global names and presence, selected technical roots, actual fields of relevant instances and structs, typed DS maps/lists/grids, object and asset indices, method metadata and accessible runtime API registries. It does not invoke discovered gameplay methods or modify game data. It is not a complete process memory dump or native source decompiler. Candidate names from the executable and data file are explicitly distinguished from live observations. String values and sensitive fields are restricted. Recursion, node counts, value sizes and file size are bounded; truncations and errors are reported. Live Apollo parser and runtime compatibility are not yet verified.

The full scan is initiated only by F9 in a loaded world. Raw numeric values are never treated as DS references. The startup log records scan stages and the first entry into each instrumented reflection primitive; include it if the scan stops or crashes. These checkpoints cannot guarantee recovery from a native crash.
