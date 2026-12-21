# 05 — Summary (MultiMeters, LibKa0s v1.137.0 -> v1.138.0)

- **Tag:** v1.137.0 -> v1.138.0. The base comes from the provenance line, and the tag is local (not yet pushed).
  28 existing files moved a minor (five of them the pruned Forever files), and six payload files are new (CoreIcon, TooltipBlockRoles,
  WaypointArrowProvider, SkinPaintTitle, WidgetsReorderPool, WidgetsVirtualBand). The kit moved 78 -> 81.
  There is no skew, no span bundle and no base correction.
- **Delivered free (A):** kept Options tab bodies and a first visit drawn above the fold, and the stepped
  `/mm diagnostics` report (this console already opts in).
- **Blockers fixed in the re-vendor commit:**
  - The diagnostics suites drain the stepped report, and the chat-line case is re-pinned to `DIAG_QUEUED`'s
    count.
  - The Options stub gains `KeepProbe`.
  - `tests/perf_budgets.lua` drains the report after `reportDiagnostics`, and `reportWindowList` bytes are
    re-pinned 3100 -> 3200.
- **Forever opt-in:** `LibKa0s forever: no.` under the icons line. The prune removed `LibKa0sForever.xml` and
  its six files, and the TOC does not list the aggregate.
- **Icons:** the declaration is kept (23 names). The prune removed 5816 undeclared icon files and 362 sound
  files. The credits are unchanged. There was no README provenance line and no dead stub mirror.
- **Adopt in this run (IR-R-MultiMeters):** B1 icon crop 0.08, B2 the deviation drop, B3 Export.Window/Job,
  B4 ReorderPool, B5 ViewSwitch/KeepProbe. **Deferred, out of scope:** the whole-module class C list.
  **Declined:** none, and no issues were filed.
- **Gate:** before the fixes, 2807 passed / 53 failed / 1 skipped, and perf exited 1. After the fixes,
  2860 passed / 0 failed / 1 skipped (also with `--jobs auto`, 16 shards), luacheck 0 warnings / 0 errors in
  211 files, and `tests/perf.lua` exits 0 (55 checks, 0 over). This addon is Retail-only, so only the default
  kit profile applies.
