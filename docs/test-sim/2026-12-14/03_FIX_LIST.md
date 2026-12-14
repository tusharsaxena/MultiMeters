# Test and sim mode re-look, 2026-12-14: the fix list

Phase 2a. Matrix cells are `02_COVERAGE.md`'s. Every row is Retail, the only client.

**The ids continue the 2026-12-09 bundle's** (TS-1 to TS-18), so this run's commit subjects
(`TS-<n>: …`) never collide with that run's in `git log`. This bundle itself is committed as `TS-0`.

## Owner approval

The owner's instruction in this conversation, 2026-12-14: *"add test mode/sim mode data for all the new
features you added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs"*. The new
features here are the 2026-12-13 issue batch's: the row animations, the Insights window, minimize and
the always-drawn title bar. Under that instruction, as the run lead recorded it:

- **APPROVED:** every P1 row, and every P2 or P3 row that closes a gap on one of those features (data,
  a state word, a scenario or a step, a characterization case, a smoke row, a doc line). That is
  **TS-19 to TS-26, all eight rows of this list**.
- **DEFERRED:** rows about older features, for the owner to choose later. This list proposes none of
  its own; the 2026-12-09 carry-overs below stay as that bundle left them.

The open decisions the command would have asked (scenario names, step labels, state words, which
rows to take) are settled under *Claude's calls*, below.

## P1: wrong or unsafe

### TS-19: The Insights window draws test and simulated data with no marker, and goes stale when test mode turns

- **Evidence.** `ensureFrame` (`modules/Insights_View.lua:245`) builds a title bar, a picker and a
  body, and no `TestStrip`. Under test mode `Insights.Build` explains the ten placeholder rows
  (`tests/test_insights.lua`, "test mode explains the placeholder group", which asserts
  `model.preview` and nothing on screen); in a session the dungeon scenario's last step opens it on a
  simulated segment. Neither shows a word or a strip. Its bus (`:266-270`) takes `RESTRICTION_CHANGED`,
  `METER_SESSION` and `METER_RESET` only, so turning test mode on or off with the window open leaves
  the other mode's model drawn until a meter message arrives: placeholder figures with test mode off,
  unmarked.
- **Rule.** preview-mode, *A test mode MUST say so on the display* and *Where the strip sits* (a
  window drawing test or simulated data carries the library's strip directly under its title bar,
  amber for test mode, cyan for a simulation); Sim document H8; anti-pattern #97.
- **Closes.** I20, I21, I22.
- **Fix kind.** Standard finding; code. Build the two strips on the Insights frame exactly as the
  meter window does (`modules/Window_Frame.lua:220`, `:395`): `W.TestStrip(f, { dock = "title",
  titleBar = f.titleBar, window = f })` amber, and a `kind = "sim"` one. One `placeStrips` shows the
  sim strip while `NS.Sim:IsActive()`, else the test strip while `NS.State.testMode`, and moves the
  picker and the scroll frame down by `TEST_STRIP.HEIGHT` while either shows. The bus also takes
  `TEST_MODE_CHANGED` and `SIM_CHANGED`, each placing the strips and booking `RefreshSoon`. The
  title carries no word while a strip shows (one marker per mode). The strip text reuses the meter
  window's keys.
- **Files.** `modules/Insights_View.lua`, `tests/test_insights.lua`, `docs/smoke-tests.md`,
  `docs/module-map.md` (the file's row).
- **Characterization tests.** `tests/test_insights.lua`:
  - "Insights view: test mode shows the amber strip under the title bar, and only then": open under
    test mode → the test strip is shown and the sim strip is not; `SetTestMode(false)` → the strip
    hides and the next refresh's model has `preview == false`. `-- red under:` today's frame, which
    has no `testStrip`.
  - "Insights view: a session shows the cyan strip": start a session headless, open → the sim strip
    shows, the test strip does not; stop → both hidden. `-- red under:` no `simStrip`.
- **Smoke row owed.** INSIGHTS-11: `/mm test`, open Insights → an amber strip under its title bar;
  untick Test mode with it open → the strip goes and the window redraws on live data; `/mm sim start
  dungeon` to its last step → a cyan strip; no title word in any of these. Result blank.

### TS-20: A session leaves the Insights window it opened open, pointed at a simulated segment

- **Evidence.** `PLAY.insights` (`modules/SimScenario.lua:155-166`) calls `View.Open()` and
  `View.Pick(newest.sessionID)`, a simulated id (`SIM_ID_BASE + n`). No entry of `STOP_STEPS`
  (`modules/Sim.lua`) touches the view; `resync`'s `METER_SESSION` redraws it against the live meter,
  still pinned to an id the client never issued, so it shows *No data for this segment.* or whatever
  the provider answers for that id, in a window the player never opened.
- **Rule.** preview-mode, *The in-game simulator*: "MUST leave the addon exactly as it was at stop";
  every module the session touched registers its cleanup.
- **Closes.** I23.
- **Fix kind.** Code. `PLAY.insights` records on the session whether Insights was hidden before the
  step and the target it had (`session.mmInsights = { wasShown, sessionType, sessionID }`, the first
  insights step only). A stop step (`sim:OnStop`, after `resync`) hides the window when the session
  opened it, and otherwise puts the target back and refreshes it. Host fields stay on the session
  table (preview-mode, host members).
- **Files.** `modules/SimScenario.lua`, `modules/Sim.lua`, `tests/test_insights.lua` or
  `tests/test_sim_session.lua`, `docs/smoke-tests.md`.
- **Characterization test.** "Sim: a session's Insights step leaves Insights as it found it": with the
  window hidden, play `dungeon` to its end and stop → hidden, target Current. With it open on Overall
  first → still open, on Overall. `-- red under:` today's stop, which leaves it shown on the simulated
  id.
- **Smoke row owed.** SIM-22: play `dungeon` through and stop → the Insights window the last step
  opened closes with the session; open Insights on Overall, then play it again and stop → Insights is
  back on Overall. Result blank.

### TS-21: A minimized window carries no marker during a simulation

- **Evidence.** `ApplyTitle` (`modules/Window_Header.lua:450-458`) writes the red TEST MODE word on a
  minimized window in test mode, but "A simulation never writes a title word, minimized or not"
  (OWNER_SCOPE A, 2026-10-23). Minimized, the sim strip goes with the body (`stripShown`, `:403`), so
  a collapsed window in a session shows its title bar, with the simulated segment's name in the
  session line, and nothing says it is simulated. `tests/test_window_simstrip.lua:98` pins exactly
  that absence. No `## Documented deviations` row ratifies it.
- **Rule.** preview-mode, *Where the strip sits*, *A minimized window keeps a marker* ("hides the strip
  and carries the mode word or a badge in its title bar"); Sim document H8 forbids the word only
  "while the strip shows"; anti-pattern #97.
- **Closes.** W2.
- **Fix kind.** Standard finding; code. While a session runs and the window is minimized, the title
  carries the localized word `SIM` (a new `L["SIM"]` key, in the file's own order) in the simulation's
  color, as a new owner token `mm.simWord` beside `mm.testWord` (`core/SkinSetup.lua:153`), defaulting
  to the cyan the library's sim strip draws. Expanded, no word (the strip shows). The test-mode word is
  unchanged.
- **Files.** `modules/Window_Header.lua`, `core/SkinSetup.lua`, `locales/enUS.lua`,
  `tests/test_window_simstrip.lua`, `docs/smoke-tests.md`, `docs/skins.md` if it lists the owner
  tokens.
- **Characterization test.** `tests/test_window_simstrip.lua`, the case at `:98` becomes "Sim strip:
  minimized hides it and the title says SIM": minimized in a session → strip hidden, the title holds
  the SIM word; expanded → strip shown, no word; stopped → no word. `-- red under:` today's
  `ApplyTitle`.
- **Test churn.** That case's last assertion flips; any title-text pin under a session moves.
- **Smoke.** SIM-10 (signed off) says "no title carries a SIM word"; its text gains "while expanded"
  and a minimized clause, so its Result is cleared and it owes a new sign-off. New SIM-23: minimize a
  window mid-session → its title reads `… SIM` in cyan; expand → the word goes and the strip is back.
  Result blank.

## P2: a player-visible gap

### TS-22: A simulated pull shows Insights live figures mid-fight, and never *Available after combat*

- **Evidence.** `Insights.Available` (`modules/Insights.lua:55`) asks only `Secrets.IsRestricted()`,
  which reads the client and is false through a whole simulated pull (the world never simulates the
  restriction, `modules/SimWorld.lua` header). An Insights window open over a simulated fight redraws
  every tick, figures growing mid-pull, which the live client never draws; *Available after combat*
  and the refill at the pull's end (I16, I17) are played by no step. INSIGHTS-6 can only be checked on
  a real pull.
- **Rule.** preview-mode, *Kept current*, **Coverage** and **Fidelity** (the session should show what
  the live feature shows).
- **Closes.** I16, I17 (with TS-23's steps).
- **Fix kind.** Code, small. The gate also refuses while the player is in combat, read through
  Compat at call time: `NS.Compat.UnitAffectingCombat("player")` (`core/Compat.lua:861`), which the
  seam already answers from the world's combat flag in a session (`SimWorld.lua:655`) and the client
  answers live. Insights' bus also takes `COMBAT_CHANGED`, so a window open on the notice refills when
  combat ends even where no restriction edge fires. This is not 2026-12-09's TS-18: no restriction is
  pretended and no secret path is fed plain numbers; the gate reads nothing either way, which is what
  the cases already pin.
- **Live behavior.** The feature's own words are "out of combat only" (MM-61); live, the restriction
  and combat coincide, so the player sees no change. Recorded as the call below.
- **Files.** `modules/Insights.lua`, `modules/Insights_View.lua`, `tests/test_insights.lua`,
  `docs/scope.md` (the Insights paragraph's gate sentence).
- **Characterization test.** "Insights: a simulated pull says 'Available after combat' and reads
  nothing, then fills at its end": in a headless session, `D.Pull` → `Insights.Build` answers nil and
  `AFTER_COMBAT`, and the aggregate read counter does not move; `D.EndFight` → it answers a model.
  `-- red under:` today's gate, which builds mid-fight.
- **Smoke row owed.** Folded into SIM-24 (TS-23).

### TS-23: Insights steps in the raid and wipe scenarios

- **Evidence.** Only `dungeon` opens Insights (`modules/SimScenario.lua:179-182`). No step shows it
  at twenty players (I8: twenty-segment stacked bars, a utility list taller than the 640 px window),
  on a wipe (I14), on an empty segment (I15), or across a pull (I16, I17, with TS-22).
- **Rule.** preview-mode, *Kept current*, **Coverage**.
- **Closes.** I8, I14, I15, and I16 and I17 with TS-22.
- **Fix kind.** Steps.
  - `raid` ends with the existing *Open Insights on the boss* step (step #4).
  - `wipe` gains *Open Insights on the wipe* after the wipe fight (step #4, before the reset). The
    window then stays open through the reset, which empties it (*No data for this segment.*, I15), and
    the re-pull, which with TS-22 says *Available after combat* mid-fight and fills itself when the pull
    ends (I16, I17).
  - The insights step's builder takes its label, so the two scenarios name what they open.
- **Files.** `modules/SimScenario.lua`, `locales/enUS.lua` (one key, *Open Insights on the wipe*, in
  key order), `tests/test_insights.lua`, `tests/test_sim_e2e.lua`, `docs/scope.md`, `README.md` if it
  lists steps, `docs/smoke-tests.md`.
- **Characterization test.** "Insights: the raid and wipe scenarios open Insights, and the wipe's
  window empties at the reset": play `raid` headless → the model has twenty players; play `wipe` to
  its reset → `View.NoticeText()` answers *No data for this segment.*; through the re-pull's first
  tick → *Available after combat* (TS-22); at its end → a model again. `-- red under:` no such steps.
- **Test churn.** `test_sim_e2e`'s auto-run case for `raid` and `wipe` counts one more step; the
  dungeon-only Insights case keeps passing.
- **Smoke row owed.** SIM-24: `/mm sim start raid` → its last step opens Insights with twenty players,
  the Utility list scrolls; `/mm sim start wipe` → Insights opens on the wipe with every death listed,
  the reset empties it, the re-pull shows *Available after combat* until the pull ends, then it fills.
  Result blank.

### TS-24: A scenario that plays the row animations on purpose

- **Evidence.** Every rate is constant for a fight (`World.Tick`, `modules/SimWorld.lua:320`), so the
  only re-rank any scenario plays is a death letting the living pass the dead (A1). No step plays a
  rise in rank, a re-rank with nobody dead, or one mate arriving into a drawn list (A7, E1, E2); a
  leaver fades out three steps after the leave (A8). GRID-39 and GRID-41 point the owner at the raid
  and zone scenarios for re-ranks and fades those scenarios barely play.
- **Rule.** preview-mode, *Kept current*, **Coverage** (an event-driven feature added since the last
  release is in a scenario step).
- **Closes.** A7, E1, E2; makes A1, A8 and A11 deliberate rather than incidental.
- **Fix kind.** Scenario and a driver. A sixth scenario, **`ranks`**, *Rank changes, joins and leaves
  (5)*:
  1. form 4;
  2. enter Magisters' Terrace;
  3. pull Trash, a **surge** fight: from tick 5 to tick 12 the group's lowest damage dealer deals three
     times their rate, climbing past the others, and falls back after (slides up, then down, with
     nobody dead);
  4. a mate joins (form 5);
  5. pull Trash: the newcomer's row fades in among four drawn rows;
  6. a mate leaves;
  7. pull Trash: the leaver's row fades out at its slot and the rows below glide up.

  The fight shape gains `surges = { { from, to, role, rank, factor } }`, applied by the tick driver
  through one new world edit (`World.Surge`, the rate multiplier set and cleared on the member), so
  the world stays the drivers' and the seeded numbers stay reproducible. Labels and tips go through
  `L` in key order; the newcomer is the crowd's next person (`Sim.SampleCrowd`, as every mate).
- **Files.** `modules/SimWorld.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`,
  `locales/enUS.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_world.lua`, `docs/scope.md` and
  `README.md` (six scenarios), `docs/data-flow.md` §10, `docs/testing.md`, `docs/smoke-tests.md`.
- **Characterization tests.**
  - `tests/test_sim_world.lua`, "SimWorld: a surge re-ranks the group with nobody dead": after tick 4
    the DamageDone order has the surger last; after tick 12 the surger is ahead of at least one mate it
    trailed; with no death booked. `-- red under:` no `World.Surge`.
  - `tests/test_sim_e2e.lua`, "Sim e2e: the ranks scenario adds one row and drops one between pulls":
    the fifth pull's first pass has five rows, one of them a GUID the previous pass lacked; the
    seventh's has four, missing one the previous had. `-- red under:` no such scenario.
- **Test churn.** "SimScenario lists the five scenarios…" becomes six, with `NAMES`; the auto-run case
  gains the scenario.
- **Smoke.** New SIM-25 (`/mm sim start ranks`: a row climbs and falls back with nobody dead, a
  newcomer fades in at the fifth step's pull, a leaver fades out at the seventh's). GRID-39, GRID-41 and
  GRID-43 (all unsigned) name `/mm sim start ranks` and the step in place of `raid`, `zone` and
  `dungeon`.

## P3: depth

| ID | Gap | Fix kind | Files | Test that pins it | Smoke |
|---|---|---|---|---|---|
| TS-25 | **The three animation rows name no scenario** (A16). Test mode is static by contract, so a player judging *Slide rows to new ranks*, *Fade rows in and out* or *Flash changed values* in test mode sees nothing move, and the rows do not say where to look. preview-mode, *Kept current*, **Coverage**: "where only a scenario draws it, the setting's row or section note SHOULD name that scenario". | doc: each row's description ends "Watch it with /mm sim start ranks." (three `L` keys rewritten); `docs/settings-panel.md` notes the same | `settings/Schema_Compose.lua`, `locales/enUS.lua`, `docs/settings-panel.md` | "Schema: every row animation names the scenario that plays it": each of the three `desc` strings contains `/mm sim start ranks`; red under today's text | GRID-42 text gains "the row tooltips name `/mm sim start ranks`" (unsigned) |
| TS-26 | **Test mode's Overall is a copy of Current** (I4). `TestColumn` ignores the session type and `GetSessionDuration` answers 212 for every type, so Insights' Overall cards repeat the segment's under test mode, and an Overall window shows the same numbers as a Current one. | data: under test mode, Overall answers the placeholder at three times each total over 636 s (the same rows, ranks and people, so the grid looks the same; rates match); stored segments stay empty (TS-13) | `modules/Aggregator_Preview.lua` (`TestColumn`'s session type), `modules/Provider.lua` (`GetSessionDuration`'s test branch), `tests/test_aggregator_preview.lua`, `tests/test_insights.lua` | "Preview: Overall is the same group over a longer run": Overall's DamageDone total is three times Current's and its length 636; Insights' Overall cards differ from the segment's length and damage, equal DPS. Red under today's identical answer | INSIGHTS-12: `/mm test`, Insights on Current → the Overall row reads a longer length and bigger totals at the same DPS; a meter window on Overall shows bigger totals than one on Current |

## Side findings, reported and left alone

- **GRID-39 and GRID-41 point at scenarios that barely play what they ask for.** The raid scenario
  re-ranks only after a death, and the zone scenario's leaver fades out at its last pull, not at the
  leave. TS-24 rewrites both rows (unsigned) around `ranks`; until then a tester can misread a correct
  build as failing.
- **The minimize mark's interaction with the sim step panel** was not checked here: the step panel
  carries no minimize mark by ruling D9, which the library owns.
- **No release record carries `## Preview and simulation data` yet** (carried from 2026-12-09). This
  bundle and its Phase 2 commits are the evidence for a *Refreshed* answer at the next bump.

## Upstream items

- None new. The strip (`TestStrip`, `dock = "title"`), the step panel and the sample people behave as
  documented for every use here. If the companion's hand-built title bar does not satisfy the
  strip's `titleBar` docking, that is reported in Phase 2 as a LibKa0s issue, not patched locally.
- Carried from 2026-12-09: the Sim API document's slash-only wording (KickCD's and BankLedger's gap rows).

## Deferred carry-overs

| ID (2026-12-09) | Gap | Why it stays |
|---|---|---|
| TS-11 | Unowned ally and delve companion rows are K only | Deferred then; an older feature. The owner may take it later |
| TS-12 | No number in the billions | Deferred then; an older feature |
| TS-18 | The mid-pull view (identity keys, secrets) cannot be simulated | Declined then. It is why A4, A5 and A12 stay `n/a` for both modes; TS-22 gates Insights on combat without reopening it |

## Trade-offs, and the choice made

| Trade-off | Choice | Why |
|---|---|---|
| One data set against many states | No state word. Test mode stays one static set; the animations are a scenario's (TS-24) and the setting says so (TS-25); Overall becomes a scaled copy of the same rows (TS-26) | A test mode that re-ranks itself would break the determinism its own header makes the point of the set ("Test data that jitters every refresh is unusable for… judging column widths"), and test mode takes no state words today |
| Overflow without noise | Insights' overflow comes from the raid's twenty players (TS-23); test mode's ten rows are unchanged | The page scrolls at twenty; the meter grid stays tuned to the default 228 px window |
| Determinism | The surge is a fixed tick range on a fixed rank, and the newcomer is the crowd's next seeded person | Same seed, same faces, same moves, so GRID and SIM rows can be signed off |
| A scenario against a suite case | One new scenario (`ranks`) and three new steps; the retarget and the compatibility gate stay cases | A player wants to watch rows move and Insights fill; a mid-flight retarget is an edge a case pins better than an eye |
| Per-client scenarios | Not applicable | Retail only |
| Test churn | `test_window_simstrip.lua:98` flips (TS-21); the scenario count case goes to six (TS-24); `raid` and `wipe` step counts grow (TS-23); preview cases pinning an Overall total move (TS-26) | Named per row |

## Claude's calls

- **Ids from TS-19**, so the 2026-12-09 run's `TS-1`…`TS-17` commit subjects stay unambiguous.
- **TS-19 reuses the meter window's strip keys and docking**, and the Insights title carries no word.
  A companion is a window under preview-mode; nothing in it minimizes, so there is no collapsed state
  to mark.
- **TS-20 closes only a window the session opened**; a window the player had open is put back on its
  target. The record lives on the session table.
- **TS-21 fixes rather than ratifies.** OWNER_SCOPE A (2026-10-23) predates the standard's
  minimized-window bullet; the step panel marks the session but not the window. The word is `SIM`,
  matching the strip's own word and the drag-handle tag preview-mode names. If the owner would rather
  keep OWNER_SCOPE A, the alternative is a `## Documented deviations` row citing preview-mode, which
  Phase 2 would write instead of the code.
- **TS-22 gates on combat through Compat, not on a sim-only flag.** A branch in `Insights.lua` asking
  whether a session runs would make the feature know about the simulator; reading the player's combat
  state through `NS.Compat` is the route the seam is built for (H1), and it matches the feature's own
  "out of combat only".
- **TS-23's labels:** the raid reuses *Open Insights on the boss*; the wipe's is *Open Insights on the
  wipe*. The wipe step goes before the reset, so one open window shows the wipe, the empty segment,
  the mid-pull notice and the refill in turn.
- **TS-24's name and label:** `ranks`, *Rank changes, joins and leaves (5)*; listed after `zone` and
  before `contexts`. The surge is 3x from tick 5 to 12 on the lowest-ranked damage dealer at tick 4,
  tuned so the climb crosses at least one mate and the fall back crosses one again by tick 21.
- **TS-25's wording** appends one sentence to each description rather than a section note, because the
  three rows share a heading with the fill slide, which test mode does not need a scenario for.
- **TS-26's factor:** three times the totals over three times the length, so DPS cards match and the
  difference reads as "a longer run", which is what Overall is.
