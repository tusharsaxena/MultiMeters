# Test and sim mode re-look, 2026-12-14: the inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data`, read-only on addon code, run on branch
`feat/2026-12-14-test-sim` at `606e663` (the merge of the 2026-12-13 issue batch). The focus is what
that batch added, merged on 2026-12-14:

- **Row animations** (MM-62, issue #62, `82d0e3f`, `2da3441`): rows slide to a new rank, fade in and
  out, and a changed cell pulses (`modules/Row_Anim.lua`).
- **The Insights window** (MM-61, issue #61, `3fcb9ac`, `3e0c3dd`): a companion window that explains a
  finished segment, out of combat only (`modules/Insights.lua`, `modules/Insights_View.lua`).
- **Minimize** on the library's stock mark and one `W.Fold` per window (MM-137, LibKa0s#137,
  `863591b`, `4d19978`).
- **The title bar can no longer be hidden** (TB-MM, the owner's ruling D3, `2e7daf8`).

The inventory below still covers the whole addon, as the command asks, but the groups that have not
moved since the last deep re-look point at it rather than repeat it:
[`../2026-12-09/01_INVENTORY.md`](../2026-12-09/01_INVENTORY.md), whose fix list was executed in full
(TS-1 to TS-10 and TS-13 to TS-17 landed; TS-11 and TS-12 deferred; TS-18 declined, `04_PLAN.md`
there). What changed since then is recorded here with `file:line`.

## Inputs read

| Input | What was read |
|---|---|
| The standard | `standards/STANDARDS.md` **v2.132.0 (2026-12-14)**, from the sibling `../WowAddonStandards` checkout, clean and at `origin/master` (`8980ee5`). The raw-GitHub fetch of the section files 404'd on the index's relative links, so the checkout stood in, as the command allows. Sections read whole: `preview-mode`, and the neighbors it leans on (`standalone-windows` for *The minimize mark* and the title-bar ruling D3, `anti-patterns` #97, #112, #118, #126, #128, `testing`). |
| The Sim document | `LibKa0s` tag `v1.133.0` (the provenance line in `CLAUDE.md`), `docs/api/Sim/version-9.3.13.7-docs.md`, matching the vendored `Sim*.lua` minors (Sim 9, SimSeam 3, SimTimeline 13, SimPanel 7). Used: *The host contract (H1–H10)*, H5 (refusals), H8 (the marker), *What the library enforces*. |
| Deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`. No row covers a test or sim marker on the Insights window or on a minimized window. |
| Last re-looks | `docs/test-sim/2026-12-09/` (the last deep re-look). No `docs/automated-tests/<run>/ANALYSIS.md` carries `## Preview and simulation data` yet: the last tag predates the rule's first release (side finding of 2026-12-09, unchanged). |
| Clients | `scripts/roster_clients.py MultiMeters` answers **`retail`**: one column per source. |

## 1.1 What the addon draws (the focus rows)

The rest of the addon's surfaces and states are the 2026-12-09 inventory's §1.1 (grid, header,
tooltips, drill-down, export, visibility, chrome); none of them changed in the batch except the two
header rows the title-bar ruling retired (below).

### Row animations (`modules/Row_Anim.lua`)

Three switches under Windows → Bars → Bar, beside *Animate bar fills*:
`window.bars.animateRank` (on), `animateFade` (on), `animatePulse` (off)
(`settings/Schema_Compose.lua:910-920`, `defaults/Profile.lua:396-398`). Every animation runs for
`RowAnim.Duration(throttle)`, the shorter of 0.2 s and 0.8 of the refresh throttle (`Row_Anim.lua:86`).

| Row | State | Source |
|---|---|---|
| A1 | A row slides to its new rank, keyed on the GUID out of combat | `AnimateRows` `Row_Anim.lua:452`, `RowProto:Slide` `:279` |
| A2 | The slide under Rows growth **Up** | `RowAnim.SlideStart` `:197` |
| A3 | A slide caught mid-flight is retargeted from its residual | `RowAnim.Residual` `:206`, `SlideResidual` `:272` |
| A4 | Mid-pull the key is the plain `identityKey` (class, spec, is-it-me) | `RowAnim.KeyOf` `:108`, `KindOf` `:96` |
| A5 | Mid-pull, a duplicated class and spec animates for neither copy | `FillSnapshot` `:133` |
| A6 | Rows arriving into an empty grid fade in | `RowProto:FadeIn` `:298` |
| A7 | One player arriving into a drawn list fades in at their slot | the same, fate `new` (`RowAnim.Fate` `:174`) |
| A8 | One leaver fades out on a free pool row (a ghost) while the rows below glide up | `AnimateLeavers` `:496`, `RowProto:Ghost` `:317` |
| A9 | Every row leaves at once (a reset) | the same |
| A10 | A ghost takes no mouse and goes back blank | `Ghost` `:317`, `ghostDone` `:259`, `EndGhost` `:342` |
| A11 | A changed cell pulses in the skin's `text.highlight` | `RowProto:PulseChanged` `:356`, `pulseColor` `:349` |
| A12 | The pulse is off under the Combat restriction (secret values) | `RowAnim.PulseAllowed` `:213`, `Secrets.Changed` |
| A13 | Nothing animates across a combat edge, a scroll, a layout change or a test-mode toggle | `RowAnim.Compatible` `:164` (the `preview` flag is one of its keys) |
| A14 | Each switch governs its own animation; all off builds nothing | `AnimateRows` `:452` |
| A15 | Hide, the stand-down and minimize stop every group | `StopRowAnims` `:438`, `Window_Render.lua:92`, `Window_Lifecycle.lua:212` |
| A16 | The animations while test mode is on | the preview pass, `Window_Render.lua:360-361`, `:516` |

### Insights (`modules/Insights.lua`, `modules/Insights_View.lua`)

A companion window (no settings mark, no minimize mark under standalone-windows' companion carve-out),
opened from the segment menu (`Window_Header.lua:1146-1150`, `:1197`) and `/mm insights [window]`
(`settings/Slash.lua:146`, `:759`).

| Row | State | Source |
|---|---|---|
| I1 | Opens from the segment menu on that window's segment | `View.Open` `Insights_View.lua:498` |
| I2 | `/mm insights [window]`, and its missing-window line | `doInsights` `Slash.lua:759` |
| I3 | Eight cards (group DPS, HPS, length, interrupts, dispels, deaths, avoidable, damage) | `Insights.Cards` `Insights.lua:125`, `layoutCards` |
| I4 | Overall's four cards beside a non-Overall segment | `Insights.Build` `Insights.lua:237`, `drawModel` `Insights_View.lua:407` |
| I5 | Overall picked: its own cards, no Overall row | `isOverall` `Insights.lua:227` |
| I6 | Shares at five players | `View.ShareRows` `Insights_View.lua:312` |
| I7 | Shares at ten | the same |
| I8 | Shares at twenty, and a page taller than the window (the scroll) | the same, `View.Scroll` `:482` |
| I9 | Utility vs output, with damage ranks | `Insights.Utility` `Insights.lua:285`, `View.UtilityRows` |
| I10 | Avoidable damage by player, its hover naming the top spells | `avoidableSpellsOf` `Insights.lua:172`, `View.AvoidableRows` |
| I11 | The group's avoidable spells list | `readAvoidable` `Insights.lua:194`, `View.SpellRows` |
| I12 | Deaths, one | `readDeaths` `Insights.lua:208`, `View.DeathRows` |
| I13 | Deaths, several per player, oldest first | the same |
| I14 | Deaths, a wipe (everyone) | the same |
| I15 | The empty segment, *No data for this segment.* | `View.NoticeText` `Insights_View.lua:425` |
| I16 | In combat, *Available after combat*, nothing read | `Insights.Available` `Insights.lua:55` |
| I17 | It refills by itself when the pull ends, once per burst | `View.RefreshSoon` `Insights_View.lua:468`, bus at `:266-270` |
| I18 | The picker: stored segments newest first, Current, Overall | `View.SegmentOptions` `:118` |
| I19 | Class colors on shares and names | `classColor` `:286` |
| I20 | A marker while it draws test-mode placeholder data | none: the frame builds no `TestStrip` (`ensureFrame` `:245`) |
| I21 | A marker while it draws simulated data | none, as I20 |
| I22 | Turning test mode on or off with it open redraws it | none: its bus takes `RESTRICTION_CHANGED`, `METER_SESSION` and `METER_RESET` only (`:266-270`) |
| I23 | The window as the player had it once a session stops | the session's step opens it (`SimScenario.lua:155`), and no stop step closes it (`Sim.lua` `STOP_STEPS`) |
| I24 | The stand-down hides it and `Open` refuses | `standDownInsights` `core/LifecycleSetup.lua:108`, `View.Open` |
| I25 | Skins | `paint` `Insights_View.lua:236` |
| I26 | No LibKa0s Charts | `View.NoticeText` |

### Minimize (`modules/Window_Placement.lua`, `modules/HeaderControls.lua`)

| Row | State | Source |
|---|---|---|
| W1 | Minimized in test mode: the strip goes, the red TEST MODE word shows in the title | `onFold` `Window_Placement.lua:250`, `stripShown` `Window_Header.lua:403`, the word at `:458` |
| W2 | Minimized during a simulation: a marker in the title bar | `ApplyTitle` writes no word while a session runs (`Window_Header.lua:450-453`, OWNER_SCOPE A) |
| W3 | Expanding brings the strip back | `onFold`, `PlaceTestStrip` `Window_Header.lua:857` |
| W4 | A collapsed window aggregates and renders nothing | `tests/test_window_header.lua`, "A collapsed window does not aggregate or render" |
| W5 | The mark keeps the player's control color through a fold | `onFold`, `HC.RedrawControl` |

### The title bar (`modules/Window_Header.lua`, `core/Database_Migrations.lua`)

| Row | State | Source |
|---|---|---|
| B1 | The bar always draws; the test strip sits under it | `ApplyTitle`, `ApplyTestStrip` `Window_Header.lua:871` |
| B2 | The sim strip sits under it | `Window_Frame.lua:395-397` |
| B3 | A stored `header.show = false` comes back shown | `migrations[29]` `Database_Migrations.lua:1120-1126` |
| B4 | A hidden-header layout with test or sim data | retired: no header can be hidden (2026-12-09's H4 row) |

### Event-driven features in the focus

| # | In the player's words | Fired by |
|---|---|---|
| E1 | A player overtakes another and the rows trade places | a meter update with a new order |
| E2 | A mate joins the group and their row fades in | the next segment's first update |
| E3 | A mate leaves and their row fades out | the next segment without them |
| E4 | The meter is reset and every row fades out | `METER_RESET` |
| E5 | A pull ends and Insights fills itself | `RESTRICTION_CHANGED`, then `METER_SESSION` |
| E6 | Insights goes to *Available after combat* when a pull starts | `RESTRICTION_CHANGED` |
| E7 | The meter is reset under an open Insights and it empties | `METER_RESET` |

## 1.2 The inventory of test and sim data

Discovery by both commands of the command's §1.2 found no new data file. The batch added no builder:
the row animations and Insights draw what the existing sets already feed.

### A. Test mode

Unchanged since 2026-12-09 apart from the deltas below. The switch is `State.SetTestMode`
(`core/State.lua:103`), the one sender of `TEST_MODE_CHANGED`; its surfaces are `/mm test`, the
Master-controls row (`settings/Schema_Compose.lua:580`, `:744`), the launcher entry
(`core/LauncherSetup.lua:309`) and the skin picker's eye. The data set is `modules/Aggregator_Preview.lua`:
ten deterministic rows (`TestColumn` `:330`), death recaps (`TestRecap` `:417`), breakdowns
(`TestSourceDetail` `:479`), the enemy column (`enemyColumn` `:233`). The provider substitutes it at its
own seam (`modules/Provider.lua:168`, `:328`, `:414`, `:817` an empty stored list, `:837` a 212 s length,
`:964`). Test mode takes **no state words**.

Deltas from the batch:

- **Insights** reads test mode through the same provider seam (`Insights.lua` header), so a test-mode
  Insights explains the ten placeholder rows. `TestColumn` ignores the session type, and
  `GetSessionDuration` answers 212 for every type, so **Overall answers exactly what Current does**
  (I4's Overall cards repeat the segment's).
- **Row animations**: the preview pass is static by contract (the "DETERMINISTIC" note in the file
  header), so no rank change, arrival, leaver or changed value ever reaches `AnimateRows` under test
  mode. Toggling the mode is gated out by `RowAnim.Compatible`'s `preview` key.
- **Minimize** under test mode: the strip hides and the red title word shows (W1).
- **Title bar**: test mode always has a bar to sit under (B1).

### B. The unlock preview

None: unlocking governs dragging only (`WindowProto:IsTest`, `modules/Window_Render.lua:293`).

### C. The simulator

Setup `core/SimSetup.lua` (the seam, LOAD-BEARING after Compat), descriptor `modules/Sim.lua`
(`Host.Prepare` `:236`, `STOP_STEPS` `:271`), world `modules/SimWorld.lua`, drivers
`modules/SimDrivers.lua`, scenarios `modules/SimScenario.lua`. Retail only.

| Scenario | Steps | Focus features it reaches |
|---|---|---|
| `dungeon` (5) | 1 form 5 · 2 enter Magisters' Terrace · 3 pull Trash · 4 pull Arcanotron Custos (a damage dealer dies at tick 15) · **5 Open Insights on the boss** (new, MM-61) | A6 at #3 (five rows fade in), A1 at #4 after the death (the dead dealer slides down as the others pass), A11 every tick, I3 to I7, I9 to I12, I18 at #5 |
| `raid` (20) | 1 form 20 · 2 enter The Voidspire · 3 pull Imperator Averzian (deaths at ticks 11 and 16) | A6 at #3 (twenty rows), A1 at #3 after each death, A11 |
| `wipe` (5) | 1 form 5 · 2 enter Magisters' Terrace · 3 pull Custos (wipe) · 4 reset · 5 pull Trash | A9 at #4 (every row fades out), A6 at #5 |
| `zone` (5) | 1 form 5 · 2 enter · 3 pull Trash · 4 a mate leaves · 5 Harandar · 6 Windrunner Spire · 7 pull Trash | A8 at #7 (the leaver fades out at the next pull, not at #4) |
| `contexts` (solo) | seven zone steps, no fight | none of the focus |

How a rank change arises: every member's rates are constant for a fight (`World.Tick`,
`SimWorld.lua:320`; `tickMember`), so totals grow in proportion and the order never changes on its own.
The **only** re-rank any scenario plays is a death: the dead member stops growing and the living pass
them. A rise in rank, a re-rank with nobody dead and a single arrival into a drawn list (A7) are played
by no step.

The world never simulates the Combat restriction (the `SimWorld.lua` header; TS-18 of 2026-12-09,
declined), so **`Insights.Available` answers true through a whole simulated pull**: an Insights window
open during a simulated fight redraws live figures every tick (`RefreshSoon` on each
`METER_SESSION`), which the live client never shows (I16, I17).

The insights step opens the window with `View.Open()` and points it at the newest simulated segment
(`View.Pick(newest.sessionID)`, `SimScenario.lua:155-166`). At stop, `resync` sends `METER_SESSION`
(`Sim.lua`), so an open window redraws against the live meter, still pinned to the simulated session
id, and stays open.

### D. One-shot previews and showcases

None new. Insights has no preview of its own.

### E. Sample people

Unchanged: the library's (`Sim.Sample`, `Sim.SampleCrowd`, the sample "you" since `c9ba418`). Insights
and the row animations draw the names the aggregate rows carry (`playerOf`, `Insights.lua:104`), with
`L["Unknown"]` for an unreadable name, so they add no person literal. `tests/test_sample_names.lua`
guards the scan.

### F. Suites

| Suite | What it pins for the focus | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_row_anim.lua` (19 cases) | Keys, duplicates, fates, slides both directions, retarget, arrivals, ghosts, combat edge, each switch, pulse with secrets (`mocks.secret`), stand-down | Yes for the engine; it feeds hand-built passes, never test mode or a scenario |
| `tests/test_insights.lua` | The gate reads nothing while restricted, `Plain` on a secret, identity pass refused, cards, ranks, Overall, shares, utility, avoidable, deaths, nothing saved, one rebuild per burst, the picker, the stand-down, **"test mode explains the placeholder group"** (model non-empty, `model.preview` true), **"the dungeon scenario ends on an Insights step"** (the step exists; it does not play it) | The test-mode case yes; nothing asserts a marker |
| `tests/test_sim_e2e.lua` | Every scenario plays to its end, stepped and auto-run (so the insights step runs headless) | Yes for an erroring step; nothing asserts what Insights drew |
| `tests/test_window_simstrip.lua:98` | **"Sim strip: minimized hides it with no title word"**: pins the absence of a SIM marker on a minimized window | Pins W2's gap as intended behavior |
| `tests/test_window_header.lua:602` | "Test mode: the strip is the marker; the red title word only when minimized" | Yes (W1) |
| `tests/test_header_buttons.lua:122-233` | The fold, the click, the mark's color | Yes (W5) |
| `tests/test_database_migrations.lua`, `tests/test_window_layout.lua` | The v30 step; a stale `header.show = false` hides nothing | Yes (B3) |

### G. Smoke rows

| ID | Checks | Result |
|---|---|---|
| GRID-39 | Rank slide, in the raid scenario "whenever the order changes" | blank |
| GRID-40 | The slide mid-pull, duplicates | blank |
| GRID-41 | Fades, in the zone scenario (a leaver) and the raid scenario (a group forms) | blank |
| GRID-42 | Each switch | blank |
| GRID-43 | The pulse, in the dungeon scenario | blank |
| GRID-44 | Nothing left running | blank |
| INSIGHTS-1 to INSIGHTS-10 | The window; INSIGHTS-8 is test mode and the dungeon scenario's step | blank |
| WIN-62 | Minimize, including test mode's title word | blank |
| WIN-63 | The bar always draws, the test strip under it | blank |
| SIM-10 | "no title carries a SIM word" | pass (owner-marked 2026-10-23) |

GRID-39 expects re-ranks the raid scenario plays only after a death; GRID-41 expects a leaver to fade
out, which `zone` plays only at its last pull, three steps after the leave.

### H. Docs

`README.md:57` (the simulator), `:63` (Insights); `docs/scope.md:61-62` (the five scenarios), `:117`
(Insights); `docs/slash-dispatch.md:49`, `:69`, `:206`; `docs/testing.md:155`; `docs/data-flow.md` §10.
None names a scenario for the row animations; the three settings rows' descriptions name none.

## 1.4 The client split

`retail` only. Every row has one column. No focus feature is client-gated. No new game-content id: the
batch added none to either data set (Insights names spells through `Compat.GetSpellInfo` off the ids
the sets already carry, all checked on 2026-12-09, TS-14).

## 1.5 Secret values and combat

| Surface | Secret in Retail combat | Headless with secrets | Combat transition |
|---|---|---|---|
| Row animations | The GUID (key) and every figure (pulse) | `test_row_anim`: a secret GUID never keys (`KeyOf`), `Secrets.Changed` on secrets answers no change, the pulse on secret cells raises nothing | "entering combat swaps keys and animates nothing" (K); test mode ends on combat; a session refuses combat |
| Insights | Every value it reads | `test_insights`: `Plain` on `mocks.secret`, the restricted gate reads nothing, an identity pass refused whole | "in combat it says 'Available after combat', then fills when the restriction lifts" (K). No scenario reaches it (I16) |
| Minimize, title bar | None: chrome only | — | A fold in combat is allowed (WIN-62) |

Neither mode can show a combat-only state (preview-mode). A4, A5 and A12 are covered by `K` with
secrets and `M` only, and stay so (TS-18 of 2026-12-09, declined, carried forward).

## 1.7 The baseline

Run on `606e663`, outputs in the session scratchpad.

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 208 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 2801 passed, 0 failed, 1 skipped (2802) |

Green. Retail only, so no Forever run.
