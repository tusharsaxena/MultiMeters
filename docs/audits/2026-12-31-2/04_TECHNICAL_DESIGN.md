# 04 — Technical design (Ka0s Multi Meters, 2026-12-31, second run)

## MM-A-50 — hide the export and simulator windows at stand-down

The design in `docs/audits/2026-12-31/04_TECHNICAL_DESIGN.md` still holds; the code it describes has not changed.

**Today:** turning the addon off leaves the export window, its copy window and an idle simulator window on screen.

**After:** all three close with the meter windows, for either hold. None reopens by itself.

1. `modules/Export.lua`: add `Export.Hide()`. When the handle exists, hide the export window, then its copy window,
   each guarded. It builds nothing when no export was opened: `handle:GetCopyWindow()` makes the copy window on first
   use, so check that this is cheap or hide it only when an export built one.
2. `core/LifecycleSetup.lua`: `standDownExport` calls `Export.Hide()` after `Export.CancelSend()`; `standDown` calls
   `NS.Sim:HidePanel()` straight after `NS.Sim:Stop("standDown")`.
3. Tests first, beside "Disabled 5": one case per window, each with a `-- red under:` comment, and one repeated under
   `NS.Perf.Suspend()`. "Disabled 3b" pins the order of the existing steps, so the new calls move none.
4. The teardown table in `docs/disabled-state.md`, and one smoke row with a blank Result.

## MM-A-48:followup — record that Insights has no minimize mark

Add one row to `docs/ARCHITECTURE.md` § *Documented deviations*:

- **Rule:** `standalone-windows`, *The minimize mark*.
- **What differs:** Insights carries the settings and close marks and no minimize mark.
- **Why:** it saves nothing, not even its position, and Escape or the close mark puts it away in one step.
- **Decided:** 2026-12-31.
- **Trigger:** Insights starts to save its position or size, or players ask to keep it open while playing.

## MM-A-49 — the event count in comments

Change "twenty-one" to "twenty-two" in the five comments. `core/LifecycleSetup.lua` is open for MM-A-50 anyway.

MM-A-06, 42 and 26 need no design.
