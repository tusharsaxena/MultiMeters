# Test and sim mode re-look, 2026-12-16: coverage and the standards check

Rows are `01_INVENTORY.md` §1.1's focus rows. Columns: **T** test mode (its one data set; the skin
picker's preview is test mode entered by the picker and draws the same), **S** a scenario step (`#n` is
the step), **K** a headless case only, **M** a smoke row. There is no **U** column: unlocking is not a
preview here. Clients is `retail`, one column per source.

A row is **covered** when T or S draws it; **K-only** when only a case (and perhaps a smoke row)
reaches it; **—** when nothing does; **n/a** with its reason. A row about chrome that every mode draws
the same (a fade, a grip) is covered by T or S where test mode or a step actually drives it on screen.

## The matrix

### The fade

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| F1 window fades in on show | T (`/mm test` over a hidden window) | S (any step that shows one) | K:test_fade "fades in on show, to its opacity setting" | M:WIN-64 | |
| F2 fades out on hide, rows kept | T (test mode off) | S:contexts#4, #6 | K:test_fade "fades out on hide…" | M:WIN-64 | |
| F3 reversal; toggle reads logical state | n/a | n/a | K:test_fade (two cases) | M:WIN-64 | An input edge, not data |
| F4 a visibility rule fades it | — | S:contexts (every zone step) | K (generic hide) | M:WIN-64 (a city zone) | |
| F5 test mode shows a rule-hidden window through the fader, and its end takes it off | T | n/a | **—** (no case toggles test mode with the fader live) | **—** | **Gap, P3.** Drawn, but neither pinned nor smoke-checked |
| F6 a simulated context fades a window out and back; the stop puts it back | n/a | S:contexts#4, #6 | **—** (`test_sim_e2e` plays `contexts`, nothing reads the fader) | M:SIM-19 (says hide/show, not fade) | **Gap, P3**, as F5 |
| F7 Insights fades | T (open under test mode) | S:dungeon#5, raid#4, wipe#4; the stop's close (TS-20) | K:test_fade "the Insights window fades…" | M:INSIGHTS-13 | |
| F8 Export modal fades | T | S | K:test_fade "the Export modal fades…" | M:EXPORT-60 | |
| F9 library windows fade, the sim step panel among them | n/a | S (every start shows the panel) | library's own suite | M:DIAG-50 | The library's surface |
| F10 0 s and the fade off; Escape at once | n/a | n/a | K:test_fade "0 s is instant…" | M:WIN-64, INSIGHTS-13 | Settings, not data |
| F11 opacity change while shown | n/a | n/a | K:test_fade "an opacity change…" | M:WIN-64 | Settings, not data |

### The fold's marker

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| M1 minimized, test: amber `TEST MODE` | T | n/a | K:test_window_header:602 | M:WIN-65, WIN-48 | |
| M2 minimized, session: cyan `SIM`, outranks test | n/a | S (any step) | K:test_window_simstrip:104 | M:WIN-65, SIM-23 | |
| M3 expanded: no word, strip is the marker | T | S | K (both cases) | M:WIN-65 | |
| M4 placement by `header.align` (after, after centered, before for RIGHT) | T | S | **—** | M:WIN-65 | **K-less.** The one row of the marker no case lays out; a RIGHT-justified word under the controls would pass every suite. P3 |
| M5 rename, font, skin while minimized | T | S | — (the color is pinned for the default skin only) | M:WIN-65 | Folded into M4's case |
| M6 mode ends while minimized: word goes | T | S (stop) | K (both cases) | M:WIN-65, SIM-23 | |
| M7 no Widgets: title word in owner tokens | n/a | n/a | K:test_window_simstrip:139, test_window | — | A degraded install; no smoke row reads the word there |

### The grip

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| G1 locked: no grip, no resize | n/a | n/a | K:test_window_placement (R8B-GRIP) | M:WIN-66 | The lock is not a preview here and neither mode touches it |
| G2 locked while hidden, or through a fold | n/a | n/a | K | M:WIN-66 | as G1 |

### The step panel

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| P1 the panel fades | n/a | S (every start) | library | M:DIAG-50 | |
| P2 a session stays marked with every window closed | n/a | **—** | **—** | **—** (SIM-16 and SIM-17 close the panel mid-run on purpose) | **Gap, P1.** No `close` in the panel descriptor |

## Totals

| | Rows | Covered (T or S) | K only | — | n/a |
|---|---|---|---|---|---|
| The fade | 11 | 8 | 3 | 0 | 0 |
| The fold's marker | 7 | 6 | 1 | 0 | 0 |
| The grip | 2 | 0 | 2 | 0 | 0 |
| The step panel | 2 | 1 | 0 | 1 | 0 |
| **All** | **22** | **15** | **6** | **1** | **0** |

Every count is Retail; there is no Forever column. "K only" here counts F3, F10, F11 (input and
settings edges a case is the right cover for), M7 (a degraded install) and G1, G2 (not a mode). The
cells marked **—** inside covered rows (F5, F6, M4) are the depth gaps TS-28 and TS-29 close. The
whole-addon rows of 2026-12-09 and 2026-12-14 carry forward as those bundles left them: everything
closed except 2026-12-09's TS-11 and TS-12 (deferred) and TS-18 (declined).

## Event-driven features with no scenario step

| # | Feature | The step that plays it, or why not |
|---|---|---|
| E8 | A visibility rule admits or refuses a window and it fades | Played: `contexts` (every zone step), `zone` (Harandar, Windrunner Spire) |
| E9 | A simulated zone hides a window and it fades out, the next fades it back | Played: `contexts#4` (Cage of Carnage), `#6` (The Shadow Enclave) with a window set to hide there |
| E10 | Combat ends test mode and a window test mode alone showed fades out | **Cannot be a step.** A session refuses combat and test mode refuses a session (preview-mode, *The in-game simulator*); a case drives it (TS-28) |

No event-driven feature added since 2.0.0-release is left without a step or a reason: the
2026-12-14 run's E1 to E7 are played since TS-22 to TS-24.

## The standards check (v2.134.0)

| Rule | Where it bites | Verdict |
|---|---|---|
| preview-mode, *The in-game simulator*, the marker bullet: the step panel stays on screen for the whole session, and "a host pins it whenever no strip is certain to stay on screen for the whole session … a host whose only strip rides a window the player can close mid-session", with `close = "session"` (Sim minor 8, `LibKa0s v1.130.0`); Sim document *At version 8.3.13.6* | Every cyan strip rides a meter window the player can close mid-session (`/mm toggle`, the close mark, the key binding), and the panel descriptor (`modules/Sim.lua:346-366`) passes no `close`, so the panel's close mark and Escape take the last marker off screen while the session plays on (P2). No `## Documented deviations` row. Binding: the addon vendors v1.135.0 (Sim 9) | **Not compliant.** TS-27 |
| preview-mode, *A display fades in and out* (MUST from the re-vendor of v1.134.0); anti-pattern #134 | Every meter window show and hide, the test-mode and sim edges included, goes through `NS.FadeShow` / `FadeHide` (`Window_Placement.lua:428-512`); toggles read `IsShown`, logical; Insights and the Export modal too. The only direct `frame:Hide()` calls are the build (`Window_Frame.lua:442`) and `Destroy` (`Window_Lifecycle.lua:197`), neither a show or hide the player meets | Compliant. The test-mode and sim edges are unpinned (F5, F6): TS-28 |
| preview-mode, *A minimized window keeps a marker, and … the marker is the fold's own* (WidgetsHeader 6); `fold:RefreshMarker()` on every mode change | `BuildFold` passes `spec.marker` (`mode`, `word`, `strips`, `owner`, `place`) (`Window_Placement.lua:305-313`); `ApplyTitle` refreshes it on every edge (`Window_Header.lua:489-494`); no hand-built folded word remains on a window with a fold; the library-absent title word is allowed (no `Fold`) | Compliant. Placement unpinned (M4): TS-29 |
| preview-mode, *One marker per mode on screen* | Expanded: the strip and no word; folded: the word and no strip (M3) | Compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* | `NS.ShouldShow` step 1 answers before General and per-window visibility (`core/MultiMeters.lua:684`); combat ends test mode | Compliant |
| preview-mode, *Kept current*, **Coverage** | F5, F6 drawn but unpinned and unchecked; M4 checked in game only; P2 not covered | Gaps: TS-27 to TS-29 |
| preview-mode, *Kept current*, **Currency** | Re-checked against 12.1.7.71423 for `## Interface: 120107`: 52 of 52 spell ids, 8 of 8 zones (`01_INVENTORY.md` §1.4) | Compliant |
| preview-mode, *Kept current*, **Fidelity** | Every scenario plays to its end headless (`test_sim_e2e`); no data set or step reads a removed option (the fade and grip added rows, removed none; `header.show` is read by no step since TB-MM) | Compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | No change since 2026-12-14 | Compliant |
| preview-mode, *Sample characters* rules 1 to 6; anti-pattern #128 | No new person literal | Compliant |
| preview-mode, simulator refusals; Sim H5; *every start shows the panel*, anti-pattern #126; three surfaces, anti-pattern #112 | Unchanged since 2026-12-14; the pin (TS-27) does not touch a start route | Compliant |
| preview-mode, *Keeps its host members off the library instance* | The pin is a `d.panel` field, not a reach into the panel's frame | Compliant once TS-27 lands as written |
| events-frames-taint-§11, sends under either mode | The fade, marker and grip send nothing | Compliant |
| localization | No new string: the fade rows' words are the library's, passed back through `L`; `TEST MODE` and `SIM` are existing keys | Compliant |
| testing, a test that cannot fail | `test_sim_checkbox.lua:158` hides the panel frame while idle, which the pin leaves closable, so it stays valid | Compliant |
| documentation, `docs/test-sim/` in the Documentation map | Registered on 2026-12-09 (TS-17), as a directory | Compliant |
| automated-tests-§5, the release answer | The last release (`20261210-233553`) answered **Refreshed**. The next one owes the section again; this bundle and its Phase 2 commits are its evidence | To be answered at the bump |
