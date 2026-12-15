# 02 — Candidates (MultiMeters, LibKa0s v1.134.0 -> v1.135.0)

Sources: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`; the tag's `CHANGELOG.md` block for v1.135.0;
the tag's `docs/releasing.md` step 8 v1.135.0 paragraph; the run's grip brief (Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## Class A — reached the addon on the re-vendor alone (delivered, not offered)

| Item | What arrives |
|---|---|
| OptionsComposeMaster 4 | General > Master controls' Lock frame tooltip reads "Stop the frame being dragged or resized." |
| Core 22, the library's own grips | No change: the library's own windows (debug console, copy window, perf panel, sim panel) build their grips without `isLocked`. |

## Class B — host change required

| Item | What the host does |
|---|---|
| Core 22 `isLocked` + WidgetsHeader 7 | The meter window's grip (`modules/Window_Frame.lua`) passes `isLocked` reading `self.locked`, `ApplyLock` (`modules/Window_Placement.lua`) calls `grip:Sync()` in place of its own `SetShown`, the fold drops its `gripShown`, and `canResize` (lock-only) goes. |

## Class C — whole-module adoption

**None.** No major is new.
