# Test and sim mode re-look, 2026-12-26: the inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), read-only on addon code, run on
branch `feat/2026-12-26-release` at `aa5dbfb`. The owner's request (2026-12-26): *"regenerate test/sim
mode data for all addons in the roster"*, ahead of a release of every addon.

**What changed since the last re-look.** The last deep re-look is `docs/test-sim/2026-12-16/` (TS2,
executed in full on 2026-12-17: TS-27 to TS-29), and the last release answer is
`docs/automated-tests/20261217-222709/ANALYSIS.md` (2.1.0, **Refreshed**). Since `2.1.0` (`8437fac`),
`git log` on `core/ modules/ settings/ locales/`:

| Batch | Commits | Player-visible change | Reaches test or sim mode? |
|---|---|---|---|
| Window titles | `29a78a2` WT-MM | The debug console and perf panel read "Multi Meters" | No (library windows, no sample data) |
| Perf, loads and windows | `7957f26` … `2eb9d87` PL-R | Login builds the first meter window, the rest stepped (`modules/WindowManager.lua` `ensure`, `stepPending`); the **Insights model, segment and recap caches**, keyed by mode (`modules/Insights.lua:248-264`); the deaths panel reads and draws only its first page (`Insights.DEATH_BLOWS`, `:80`); Export open re-applies no meter window; `[TIMING]` lines | **Yes**: the Insights cache key carries test mode and a session (`modeTag`); the deaths page cap is a state test mode reaches |
| IR run | `bf24efd` … `69c09d7` IR-R | Icon art cropped 0.08 through the library (`modules/Row_NameCell.lua:269` `cropIcon`, `modules/Tooltip_*.lua` `NS.IconText`); CSV by the library's serializer; the Columns block editor on the pooled reorder list (settings only); `/mm diagnostics` stepped | Render path only: test data draws through the same crop |
| IR follow-ups | `0a6cd49` FU-MM-EXPORT, `42daaf4` | **The Export modal is the library's window** (`LibKa0s-Export-1.0` `Window`, minor 4); MultiMeters keeps the dataset, chat lines, memory, test-mode printer and sender seam (`modules/Export.lua:560-947`); `Export_Modal.lua` deleted | **Yes**: the window drawn from test or simulated data, and the test-mode and sim send paths |
| Re-vendors and doc runs | v1.137.0 … v1.142.0, std v2.136.0 … v2.140.1, SD-FIN-10, README | No behavior change in test or sim code | Library deltas below |

`modules/Sim*.lua`, `core/SimSetup.lua` and `modules/Aggregator_Preview.lua` have not changed since
`3427573` (TS2-1). So the data sets, the scenario table and the sample people are as the 2026-12-16
inventory left them; this bundle re-looks at the changes above and re-checks the whole addon against
standard v2.142.0. The unmoved rows are the 2026-12-09, 2026-12-14 and 2026-12-16 inventories, which
this one points to rather than repeats.

## Inputs read

| Input | What was read |
|---|---|
| The standard | `standards/STANDARDS.md` **v2.142.0 (2026-12-26)**, from the sibling `../WowAddonStandards`, clean, HEAD `10ff37b` equal to `git ls-remote origin master`. `preview-mode` read whole (test mode, the marker and *Where the strip sits*, the invented-id bullet, the simulator, *Sample characters*, *Kept current at every release*); neighbors consulted for the rows they bind |
| The Sim document | `LibKa0s` tag **v1.142.0** (`CLAUDE.md:63`), `docs/api/Sim/version-9.3.13.8-docs.md`, matching the vendored Sim 9. Used: the sample "you" (`SampleYouAs`, Since 9), *At version 8.3.13.6* (`close = "session"`), the host contract |
| Deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`: no row covers the export window's marker, the Insights cache or the stepped login build |
| Last re-looks | `docs/test-sim/2026-12-16/` (all three rows Done), `2026-12-14/` (Done), `2026-12-09/` (TS-11, TS-12 deferred; TS-18 declined) |
| Clients | `roster_clients.py MultiMeters` → **`retail`**: one column per source |

## 1.1 What the addon draws (the rows this re-look adds)

### The Export window on the library (FU-MM-EXPORT, LibKa0s#163)

| Row | State | Source |
|---|---|---|
| X1 | The Export modal (Data set, Metric, Lines, Channel, Whisper to, status, [Export] [Print to Chat]) opened from a meter window **in test mode**: its Print to Chat and the CSV read the placeholder grid | `Export.Open` `modules/Export.lua:903`, `descriptor` `:815`, `segmentTable` `:747`, `chatLines` `:760` |
| X2 | The CSV copy window (`MultiMetersExportCopyWindow`) showing the placeholder rows (`Sample…` names) | the library's `CopyWindow` through `Export.Handle` `:874` |
| X3 | The same modal and copy window **in a session**, drawing the simulated segment | as X1, X2 |
| X4 | Print to Chat in test mode prints `[test] <CHANNEL>: …` and sends nothing, at the real pacing | `Export.ChatSender` `:738`, `printTestMode` `:726` |
| X5 | Print to Chat in a session prints `[sim] …` (the seam's swapped `Compat.ChatSender`) | `Export.ChatSender` → `NS.Compat.ChatSender()` |
| X6 | The status line grays both buttons while the payload can be secret (a pull with the modal open) | descriptor `available` → `Export.Available` `:144` |

### The Insights caches (PL-R, perf audit W10)

| Row | State | Source |
|---|---|---|
| C1 | The model cache answers per target, **keyed by mode** (`s` session, `t` test, `l` live) and Merge pets | `modeTag` `modules/Insights.lua:248`, `targetKey` `:260`, `Insights.Model` `:359` |
| C2 | **Test mode turned on or off with Insights open** re-draws the other mode's model: `TEST_MODE_CHANGED` and `SIM_CHANGED` book `View.RefreshSoon` without `Insights.Invalidate`, so only the key keeps the two apart | `modules/Insights_View.lua:367-369` |
| C3 | The deaths panel lists every death and resolves the killing blow of the first `DEATH_BLOWS` (10, Charts' `LIST_MAX`) only; rows stop at that page | `Insights.lua:80`, `:280-293`; `Insights_View.lua:467` `listMax` |
| C4 | The recap cache per mode (`modeTag() .. id`) | `blowOf` |

### The stepped login build (PL-R STEP + NOSTACK)

| Row | State | Source |
|---|---|---|
| L1 | Windows after the first are built a step a frame at login; `M.All()` and `M.Get()` build a pending window on demand | `modules/WindowManager.lua:74` `ensure`, `:170` `All` |
| L2 | Test mode turned on while windows are still pending reaches every window (`applyTestMode` iterates `M.All()`) | `:741` |

### The icon crop (IR-R, owner R10)

| Row | State | Source |
|---|---|---|
| I1 | A row's spec or class icon, a tooltip's spell icon and the death and target marks cropped 0.08 through the library | `Row_NameCell.lua:269`, `Tooltip_Builders.lua`, `Tooltip_Lines.lua` |

### Event-driven features in the focus

- Opening Export from a test-mode or simulated window, and Print to Chat from it (X1 to X5): a player
  act, not an event; `/mm sim start <scenario>` plus the window's export mark reaches it in a session.
- A meter event dropping the Insights model (`core/MultiMeters.lua` `invalidateInsights`): the
  scenarios' fights fire it (S:dungeon, S:raid, S:wipe).
- Nothing else new is event-driven.

## 1.2 The inventory of test and sim data

Discovery re-run (the command's two greps). Results unchanged from 2026-12-16 apart from
`modules/Export_Modal.lua` gone and `modules/Export.lua`'s test-mode printer moved within the file.

- **A. Test mode.** Unchanged: `NS.WindowManager:SetTestMode` / `applyTestMode`
  (`modules/WindowManager.lua:741`), `NS.State.testMode`, the placeholder grid
  `modules/Aggregator_Preview.lua` (10 members, `PREVIEW_SEED = 1`, the library's five plus its crowd,
  deterministic), its recap, breakdown and enemy column; the Insights preview model
  (`Insights.lua:340` `preview`). New reader: the Export window (X1, X2) reads the same columns.
- **B. The unlock preview.** None (the explicit test mode is the preview).
- **C. The simulator.** Unchanged since `3427573`: `core/SimSetup.lua` (seam), `modules/Sim.lua`
  (descriptor, `P.close = "session"`, the sample "you" `sampleYouName` `:206`), `SimDrivers.lua`,
  `SimScenario.lua` (six scenarios: `dungeon`, `raid`, `wipe`, `ranks`, `contexts`, `zone`),
  `SimWorld.lua`. All scenarios Retail.
- **D. One-shot previews.** The skin picker's `PREVIEW` (`core/SkinSetup.lua`); the showcase deck
  (`media/screenshots/`). Unchanged.
- **E. Sample people.** `Sim.Sample("retail")`, `Sim.SampleCrowd("retail", 13, 1)`,
  `Sim.SampleYouAs` (the sim's "you"). No person literal in shipped code (`tests/test_sample_names.lua`).
- **F. Suites.** New or changed since 2.1.0 and touching the modes: `tests/test_export_modal.lua:740`
  (*under test mode a channel send prints and never calls the sender*), `tests/test_sim_e2e.lua`
  (the mid-run RAID export through the library's `ChatSend` with `Export.ChatSender`),
  `tests/test_insights.lua:307`, `:320`, `:348`, `:398-511` (the cache and page cases, all on live
  data), `tests/test_windowmanager.lua:914-940` (pending windows). **No case toggles test mode or a
  session with Insights open after a model is cached** (C2).
- **G. Smoke rows.** EXPORT-59 (test mode reaches nobody), **EXPORT-65** (test mode keeps the real
  pacing, FU-MM-EXPORT), SIM-9 (an export during a simulation), INSIGHTS-14 to INSIGHTS-16 (PL-R, IR-R),
  EXPORT-61 to EXPORT-64, WIN-68, WIN-69: owner reported pass 2026-12-25 (`7ff9028`). No row looks
  for a marker on the Export window or its copy window in either mode.
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, `docs/ARCHITECTURE.md` (*What `/mm sim`
  does not simulate*), README Usage. Unchanged in substance.

## 1.4 The client split

Retail only. Currency: the TOC reads `## Interface: 120107`, unchanged since the 2026-12-16 check, which
re-read every zone, map and spell id against 12.1.7.71423 (all current). No sample data or scenario
changed since, so nothing new to check. `modules/SimWorld.lua:62-65` still names "the 12.0.5 Map
table" in a comment (2026-12-16 side finding 2, carried; the ids are current).

## 1.5 Secret values and combat

Unchanged rows as 2026-12-09/14. New: X6 (the Export window grays while the payload can be secret) is
the library's `available` over `Export.Available`, pinned by `tests/test_export_modal.lua` with the
kit's secrets and checked in game by EXPORT-64. Test mode ends on combat and a session refuses it, so
neither mode shows X6: `K` and `M` only, as designed.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings / 0 errors in 210 files. `ka0s-bounded lua tests/run.lua --jobs
auto`: **2846 passed, 0 failed, 1 skipped** (2847). Retail only. Green.
