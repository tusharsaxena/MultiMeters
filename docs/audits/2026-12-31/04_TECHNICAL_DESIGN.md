# 04 — Technical design (Ka0s Multi Meters, 2026-12-31)

## MM-A-50 — hide the export and simulator windows at stand-down

**Today:** turning the addon off leaves the export window, its copy window and an idle simulator window on screen, and
Print to Chat still works.

**After:** all three close with the meter windows, for the disabled hold and the perf hold alike. None reopens by
itself when the addon comes back.

1. `modules/Export.lua`: add `Export.Hide()`. When the window handle exists, it calls `handle:Hide()` and then
   `handle:GetCopyWindow():Hide()`, each guarded. It builds nothing when no export was ever opened.
2. `core/LifecycleSetup.lua`: `standDownExport` calls `Export.Hide()` after `Export.CancelSend()`; `standDown` calls
   `NS.Sim:HidePanel()` straight after `NS.Sim:Stop("standDown")`. The simulator's stub already answers `HidePanel`.
3. Tests first, in `tests/test_disabled.lua` step 5: one case per window, opened before the disable and asserted hidden
   after it, each with a `-- red under:` comment. Repeat one of them under `NS.Perf.Suspend()`.
4. Add the new steps to the teardown table in `docs/disabled-state.md`, and one smoke row with a blank Result.

**Risk:** small. `win.Hide` also cancels a CSV build under way, which the latch already did. "Disabled 3b" pins the
order of the existing steps, so the new calls go beside them and move none.

## The other rows

The designs in `docs/audits/2026-12-30/04_TECHNICAL_DESIGN.md` still hold for MM-A-44, 44a, 45, 46, 47, 48 and 06: the
code they describe has not changed. Two notes:

- **MM-A-44:** do it in the same stretch as MM-A-50, because both touch the stand-down's docs and suite. Once it lands,
  `/mm export` and `/mm skin` no longer open during a capture.
- **MM-A-45:** `View.Hide` must also clear `sectionsBooked`. A canceled timer never clears it itself, and the next
  first open would then wait for a draw that never comes.

MM-A-51 needs no change here: the citation resolves when the standard publishes `options-ui-§36`.
