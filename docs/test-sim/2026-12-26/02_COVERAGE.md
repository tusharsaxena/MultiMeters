# Test and sim mode re-look, 2026-12-26: coverage and the standards check

Marks as the command defines them: `T` test mode draws it, `S:<scenario>#<step>` a scenario step
drives it, `P` a one-shot preview, `K:<file>:<case>` a headless case only, `M:<ID>` a smoke row, `—`
not covered, `n/a` cannot apply. Retail only. Rows are `01_INVENTORY.md`'s; every older row keeps the
mark the 2026-12-09, 2026-12-14 and 2026-12-16 matrices gave it (no data, scenario or render path
they cover has moved since, except as below).

## The matrix

### The Export window

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| X1 modal in test mode | T (the placeholder grid) | | K:test_export_modal | M:EXPORT-59, EXPORT-65 | Draws; **no marker** (see the standards check) |
| X2 CSV copy window from test data | T | | K:test_export (CSV over the test column) | M:EXPORT-62 (live) | Draws `Sample…` rows; **no marker** |
| X3 modal and copy window in a session | | S: any scenario, window's export mark | K:test_sim_e2e (send only) | M:SIM-9 | Draws simulated rows; **no marker** |
| X4 Print to Chat prints `[test]` | T | | K:test_export_modal:740 | M:EXPORT-59, EXPORT-65 | Covered |
| X5 Print to Chat prints `[sim]` | | S (any) | K:test_sim_e2e | M:SIM-9 | Covered |
| X6 grayed while secret | n/a (test mode ends on combat) | n/a (sessions refuse combat) | K:test_export_modal (secrets) | M:EXPORT-64 | Combat-only, as designed |

### The Insights caches

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| C1 model cached per target, keyed by mode | T | S:dungeon, raid, wipe (Insights steps) | K:test_insights "Insights cache: …" (live only) | M:INSIGHTS-15 (live) | |
| C2 a mode toggle with Insights open never answers the other mode's model | T (toggle with the window open) | S (start or stop with it open) | **—** | M:INSIGHTS-11 (its untick-with-it-open step; signed 2026-12-16, before the cache landed on 2026-12-20) | `mode()` refreshes without invalidating (`Insights_View.lua:367`), so the key alone keeps them apart, and no case toggles a mode over a cached model. Cases 307 and 625 open Insights fresh or only check the strip and the stop. **Gap: TS-31** |
| C3 deaths page cap (10 of ~15) | T (the grid's Deaths column emits about 15 deaths at `PREVIEW_SCALE.Deaths = 3`) | S:raid, wipe (`all` deaths) | K:test_insights:487, :502 | M:INSIGHTS-15 (a raid night, live) | Covered |
| C4 recap cache per mode | T | S | K:test_insights:428 | | Covered |

### The stepped login build

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| L1 pending windows built on demand | n/a (login only) | n/a | K:test_windowmanager:914-940 | M:WIN-68 | |
| L2 test mode on while windows pending | n/a: test mode is session-only and off at login, so it can only start within the build's few frames through the skin picker | n/a | K (via `M.All()` building pending, :916) | | Covered by the shared path |

### The icon crop

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| I1 icons cropped 0.08 | T (every placeholder row's spec icon, the test recap's spell icons) | S | K:test_row_namecell:378 | M:SKIN-60, TIP-45 | Same render path for test and live |

## Totals (rows of this bundle)

| | Rows | T/S/P | K only | `—` | n/a |
|---|---|---|---|---|---|
| Export | 6 | 5 | 0 | 0 | 1 (X6, combat-only) |
| Insights caches | 4 | 3 | 0 | **1 (C2: no case; in game only by a pre-cache sign-off)** | 0 |
| Stepped build | 2 | 0 | 0 | 0 | 2 (login-only; K and M cover them) |
| Icon crop | 1 | 1 | 0 | 0 | 0 |
| **All** | **13** | **9** | **0** | **1** | **3** |

Plus one standards finding on three drawn rows (X1 to X3): drawn, but unmarked.

## Event-driven features with no scenario step

None new. Export is a player act any scenario reaches (the window's export mark mid-run); the Insights
invalidation rides every scenario's fights. The 2026-12-09 declined row (TS-18, the mid-pull identity
view) stands.

## The standards check (v2.142.0)

| Rule | Finding | Verdict |
|---|---|---|
| preview-mode, *A test mode MUST say so on the display*: "A surface the test mode puts on screen counts as test data…"; the rule covers "every other preview that draws placeholder or synthetic data on a display… a one-shot preview verb that fills a window with sample rows"; *Where the strip sits*: "Every window and every HUD display that draws test or simulated data… marks it with `LibKa0s-Widgets-1.0`'s `TestStrip`" (anti-pattern #97) | The Export modal and its CSV copy window are windows (a title bar each). Opened from a test-mode or simulated meter window they draw `Sample…` rows and invented numbers, in the copy window's text and in what Print to Chat prints, with **no strip** in either mode. The modal never had one (`Export_Modal.lua` at `8437fac` built none, and the 2026-12-09 matrix marked E1 `T` without grading the marker); since FU-MM-EXPORT the window is the library's (`LibKa0s-Export-1.0` `ExportWindow.lua` minor 4), whose descriptor has **no marker or strip field**, and the host cannot dock a strip on the library's frames without the private reach the simulator's host-members rule forbids by analogy | **Finding (TS-30)**, pre-existing, now blocked upstream |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | The Export window reads names and numbers only; no id reaches a client read. The recap fix (2026-12-09 TS-2) stands | Compliant |
| preview-mode, the simulator, *MUST NOT send* (events-frames-taint-§11) | Print to Chat in a session goes through `Export.ChatSender` → the seam's swapped `Compat.ChatSender` (pinned by `test_sim_e2e`); in test mode through `printTestMode` (pinned by `test_export_modal:740`) | Compliant |
| preview-mode, the simulator, *MUST NOT write SavedVariables from a simulated event* | Unchanged. `Export.Open` writes `export.metric` from the player's own open, not a simulated event (as the old modal did) | Compliant |
| preview-mode, the simulator, the marker and *every start* (#126), the Master-controls checkbox (#112), `close = "session"` | Unchanged since TS2-1 | Compliant |
| preview-mode, *A display fades in and out* (#134) | The Export window fades through the library (ExportWindow minor 2); meter windows and Insights unchanged | Compliant |
| preview-mode, *Sample characters* rules 1 to 6 (#128), the sample "you" | Unchanged: library people only, `SampleYouAs` in the sim | Compliant |
| preview-mode, *Kept current at every release*: Coverage | One gap on a feature this release changed (C2, the Insights cache's mode key) | TS-31 |
| *Kept current*: Currency | Interface 120107 unchanged; no data changed since the 12.1.7.71423 check | Current |
| *Kept current*: Fidelity | Every field the grid feeds is still read (the Export window reads the same `Aggregator.TestColumn`); no step drives a removed control (`Export_Modal.lua`'s deletion removed no control a step drives: `test_sim_e2e` was moved to the library's `ChatSend` in the same commit); every scenario plays to its end headless (the suite is green) | Current |
| testing, *a test that cannot fail* | C2's guarantee rests on the key alone, and nothing goes red if `modeTag` leaves it | TS-31 |
