# Test and sim mode re-look, 2026-12-09: the fix list

Phase 2a. Nothing below is applied until the owner approves it; `04_PLAN.md` then records the
approved rows, the answers and a ledger. Matrix cells are `02_COVERAGE.md`'s. Every row is Retail,
the only client.

## P1: wrong or unsafe

### TS-1: An export under test mode sends the placeholder rows to a real channel

- **Evidence.** `Export.Send` (`modules/Export.lua`) resolves `NS.Compat.ChatSender()` and calls it
  line by line; neither it nor `Compat.ChatSender` (`core/Compat.lua`) checks `NS.State.testMode`,
  and in test mode every column the export reads is `Aggregator.TestColumn`. A player who opens the
  export modal on a test grid and picks Party or Raid posts ten sample names and invented numbers
  as themselves. Under the simulator the same path prints `[sim] …` (the guarded `ChatSender`).
- **Rule.** events-frames-taint-§11: an addon that sends **MUST** print instead of sending under test
  mode, and its conformance line reads "under test mode the line is printed and the sender is never
  called". testing-§12: no case can catch it today.
- **Closes.** E2 under T and P.
- **Fix kind.** Standard finding; code in `modules/Export.lua`: under test mode `Export.Send` prints
  each line locally with a test prefix, mirroring the simulator's `[sim] <chatType>[ -> target]:`
  shape (`[test] …`), and never resolves the sender. SELF is unchanged.
- **Files.** `modules/Export.lua`, `locales/enUS.lua` if the prefix is a new key, `tests/test_export.lua`.
- **Characterization test.** `tests/test_export.lua`, "Export: under test mode a channel send prints
  and never calls the sender". It turns test mode on, stubs the sender to count calls, sends to RAID,
  and asserts zero sender calls and one printed `[test] RAID: …` line per row. `-- red under:` an
  `Export.Send` with no test-mode branch (today's).
- **Smoke row owed.** EXPORT-59: in test mode, Print to Chat on Party prints `[test]` lines and
  nobody in the group sees them.

### TS-2: A test-mode death row hands a made-up recap id to Blizzard's recap

- **Evidence.** A test death's `deathRecapID` is `100 + index * 10 + n`
  (`Aggregator.TestColumn`, `modules/Aggregator_Preview.lua`). A click on a death row in the
  drill-down (`DrillDown:OnRowClick`), or on a Deaths cell where the client cannot read recaps
  (`climbDeathsLadder`), calls `openDeathRecap` → `Compat.OpenDeathRecap` → the client's
  `OpenDeathRecapUI(recapID)` (`core/Compat.lua`). The client opens its recap frame on an id it
  never issued: an empty frame, or another death the client happens to hold under that number. The
  simulator guards exactly this member (`guardedOpenDeathRecap`, `core/SimSetup.lua`), which prints
  one line and answers false so the drill-down falls back to its own breakdown.
- **Rule.** None names it. preview-mode's no-act contract is written for the simulator, and
  events-frames-taint-§11's test-mode clause for chat. The fix follows the simulator's precedent; a
  gap row records the standard's silence.
- **Closes.** D4 under T and P.
- **Fix kind.** Code: under test mode `openDeathRecap` (`modules/DrillDown.lua`) prints the same
  line the simulator prints and answers false, so the click falls through to the drill-down's own
  breakdown. Test mode never reaches the client's recap UI.
- **Files.** `modules/DrillDown.lua`, `tests/test_drilldown.lua`; the locale key exists
  (`Blizzard’s death recap cannot open a simulated death.`). If the owner wants test-mode wording,
  a sibling key is added.
- **Characterization test.** `tests/test_drilldown.lua`, "DrillDown: under test mode a death row
  never opens Blizzard's recap". It turns test mode on, spies `_G.OpenDeathRecapUI`, clicks a test
  death row, and asserts the spy was not called and the result is not `"recap"`. `-- red under:`
  today's `openDeathRecap`, which calls the client.
- **Smoke row owed.** TIP-42: in test mode, drill into a Deaths cell and click a death row. One
  line prints and no Blizzard recap opens.

### TS-3: The simulator's zones and bosses are last expansion's

- **Evidence.** `ZONES` in `modules/SimWorld.lua` (*The Rookery*, *Priory of the Sacred Flame*,
  *Liberation of Undermine*, *Isle of Dorn*) and `FIGHTS` in `modules/SimScenario.lua` (*Speaker
  Shadowcrown*, creature 211290; *Vexie and the Geargrinders*, 225821) are The War Within content.
  The TOC's `## Interface: 120105` is a Midnight patch. The `dungeon` and `wipe` scenarios also fight
  *Speaker Shadowcrown* inside *The Rookery*, where he is not a boss. The names reach the player in
  the step panel's labels, the segment picker, the death tooltip's caster and the zone step's tip.
- **Rule.** preview-mode, *Kept current at every release*, *Currency*: data naming game content
  (encounter and instance names, the season's dungeon list) matches the season and patch the
  `## Interface:` names (toc-file-§3).
- **Closes.** The currency count. No matrix cell changes, because the scenarios already play.
- **Fix kind.** Data: the current season's dungeon with one of its own bosses, a current raid boss,
  a second current dungeon for the `zone` scenario, and a Midnight open-world zone. Each name and
  creature id is checked at execution against wago.tools' Retail DB2 (`JournalInstance`,
  `JournalEncounter`) for the build `120105` names, and the check is recorded in `04_PLAN.md`.
  Creature ids are addon data the client never resolves, so a wrong one draws nothing wrong; the
  names are what the player reads.
- **Files.** `modules/SimWorld.lua`, `modules/SimScenario.lua`, `tests/test_sim_e2e.lua` (its
  segment-name and step-label asserts), `docs/smoke-tests.md` (SIM-5, SIM-8, SIM-14),
  `docs/data-flow.md` §10 if it names them, `docs/superpowers/specs/2026-10-23-simulator-design.md`
  is a dated design and stays as written.
- **Characterization test.** `tests/test_sim_e2e.lua`, "Sim e2e: every zone and fight names current
  content". It pins the zone and boss names against the approved list and asserts each boss's
  dungeon is the zone its scenario enters. `-- red under:` today's War Within names.
- **Test churn.** Four asserts in `tests/test_sim_e2e.lua` name *Speaker Shadowcrown*, *The
  Rookery*, *Isle of Dorn* and *Priory*. They move with the data.
- **Smoke rows.** SIM-5 and SIM-8 are signed off and their expected names change, so their Results
  are cleared and they owe a new sign-off. SIM-14 is unsigned and its text is updated.

### TS-4: The test breakdown's spell names and icons have no reader, and the test recap misnames a spell

- **Evidence.** `TestSourceDetail` writes `name` and `spellIcon` on each breakdown spell
  (`modules/Aggregator_Preview.lua`), but the tooltip (`addSpellLine`, `modules/Tooltip_Lines.lua`)
  and the drill-down (`modules/DrillDown.lua`) name and draw a spell off its `spellID` through
  `Compat.GetSpellInfo`; nothing reads either field. The live provider's breakdown carries neither.
  `TestRecap`'s `spellName` is read (`modules/Tooltip_Builders.lua`, the death list), and its literal
  *Immolation* names spell 348, which the client calls *Immolate*. A live recap carries the client's
  own name.
- **Rule.** preview-mode, *Kept current*, *Fidelity*: no field the display stopped reading.
- **Closes.** The fidelity count. TP1 and TP4 stay covered.
- **Fix kind.** Data: drop `name` and `spellIcon` from `TestSourceDetail`'s spells, keeping the ids
  `PREVIEW_SPELLS` holds; correct the recap literal to the client's name.
- **Files.** `modules/Aggregator_Preview.lua`, `tests/test_aggregator_preview.lua`.
- **Characterization test.** `tests/test_aggregator_preview.lua`, "Preview: a breakdown spell
  carries the provider's fields and no others". It asserts the spell's key set equals the live
  breakdown's (`spellID`, `totalAmount`, `amountPerSecond`, and the avoidable pair on Avoidable
  Damage). `-- red under:` today's extra `name` and `spellIcon`.
- **Smoke row.** None of its own; TS-14's row reads the names in game.

## P2: a player-visible gap

### TS-5: The Targets section shows in neither test mode nor a simulation

- **Evidence.** The section (`tooltip.showTargets`, off by default) is built by `modules/Targets.lua`
  from the `EnemyDamageTaken` column: one source per enemy, each enemy's breakdown carrying
  `combatSpellDetails.unitName`. Under test mode `TestColumn("EnemyDamageTaken")` answers the ten
  player rows, and `TestSourceDetail` gives spells with no `combatSpellDetails`, so `casterName`
  finds no caster and the section never draws. In a simulation the world answers enemy rows, but
  `World.SourceDetail` returns nil for `EnemyDamageTaken` (`BASE_RATE` has no such key,
  `modules/SimWorld.lua`), so each enemy is skipped. A player who turns *Show targets* on and tests
  it sees nothing.
- **Rule.** preview-mode, *Kept current*, *Coverage*.
- **Closes.** TP5 under T, P and S.
- **Fix kind.** Data in both sets.
  - Test mode: `TestColumn("EnemyDamageTaken")` answers three enemy sources (a creature id, no player
    GUID, `sourceDisplayType` Enemy). `TestSourceDetail` answers, for an enemy, one spell per member
    that hit it, with `combatSpellDetails.unitName` the member's name and a deterministic amount.
    The enemy names are non-person data, taken from TS-3's current dungeon.
  - Simulator: `World.SourceDetail` answers an enemy's breakdown from the segment's own per-member
    `DamageDone` totals (each member's damage in that segment is the damage that enemy took from
    them), with `combatSpellDetails.unitName` the member's name. No new world state is needed.
- **Files.** `modules/Aggregator_Preview.lua`, `modules/SimWorld.lua`, `tests/test_aggregator_preview.lua`,
  `tests/test_sim_world.lua`, `tests/test_targets.lua` if a shared helper fits.
- **Characterization tests.** "Preview: under test mode a damage dealer's Targets section lists the
  enemies" (`Targets.ForPlayer` on a test member answers a non-empty list ordered biggest first) and
  "SimWorld: an enemy's breakdown names each member who hit it" (after a fight,
  `World.SourceDetail` for the enemy answers one spell per living member with its `unitName`).
  `-- red under:` today's nil.
- **Test churn.** A case asserting the enemy column is empty in test mode, if one exists, moves.
- **Smoke row owed.** TIP-43: with *Show targets* on, in test mode and again mid-`/mm sim start
  dungeon` (between pulls), a damage dealer's Damage cell shows a Targets section.

### TS-6: Death times read *ago* as a hundred thousand minutes

- **Evidence.** Test recaps are stamped `1787380000 + recapID * 37` (`TestRecap`) and the world's at
  `CLOCK_BASE = 1787380000` (`modules/SimWorld.lua`), both fixed in late August 2026.
  `Format.DeathTime(when, "ago")` counts from `time()` (`modules/Format.lua`), so with *Death
  timestamps* on *ago* every test and simulated death reads about 156,000 minutes ago today, and
  more each day. The *clock* style reads a fixed August time of day, which is harmless.
- **Rule.** preview-mode, *Kept current*, *Fidelity* and *Coverage*: the data draws the option wrong.
- **Closes.** D3 under T, P and S.
- **Fix kind.** Data. Anchor each set's clock to now while keeping its offsets fixed: test mode
  stamps a recap at `time()` at test-mode start, minus the same deterministic per-death offset; the
  world sets its clock base from `time()` when `World.New` runs (seeded numbers are unaffected,
  because the clock is not drawn from the generator). Both stay reproducible in what matters for a
  sign-off, the relative spacing; only the wall clock moves.
- **Files.** `modules/Aggregator_Preview.lua`, `modules/SimWorld.lua`, their two suites.
- **Characterization test.** "Preview: a test death reads under an hour ago" and "SimWorld: a
  simulated death reads under an hour ago": `Format.DeathTime(newest.timestamp, "ago")` returns a
  `%ds ago` or `%dm ago` under 60. `-- red under:` the fixed epoch.
- **Test churn.** `tests/test_aggregator_preview.lua`'s determinism case compares two builds; it
  keeps passing when the anchor is captured once per test-mode start. Any case pinning a literal
  timestamp moves.
- **Smoke row owed.** TIP-44: Bars → Text content → *Death timestamps* on *ago*, then in test mode
  and in `/mm sim start dungeon` drill into Deaths. Each death reads seconds or minutes ago.

### TS-7: No scenario reaches an arena, a battleground, a delve or a scenario

- **Evidence.** The world's `ZONES` hold a party dungeon, a raid and the open world
  (`modules/SimWorld.lua`), and its `IsInDelve` always answers false. Visibility's seven contexts
  (`modules/Visibility.lua`) include four no step reaches. A player who unticks *Arena* or *Delve* on
  a window cannot watch the rule work before meeting it live.
- **Rule.** preview-mode, *Kept current*, *Coverage* ("every event-driven feature … that a scenario
  could exercise is in a scenario step, or the scenario list says why it is not").
- **Closes.** V4 to V7 under S.
- **Fix kind.** Scenario. A fifth scenario, `contexts` (*Every visibility context (solo)*): one zone
  step per context (open world, dungeon, raid, arena, battleground, delve, scenario), no fights, so
  each window's visibility rules can be watched in turn. The world gains four `ZONES` rows with the
  client's instance types (`arena`, `pvp`, `scenario`, and a delve flagged so `IsInDelve` answers
  true) and current names (TS-3's check). The alternative, extending `zone`, makes a 10-step
  scenario that mixes fights with context hops.
- **Files.** `modules/SimWorld.lua`, `modules/SimScenario.lua`, `locales/enUS.lua` (the label, in key
  order), `tests/test_sim_e2e.lua` (the scenario list case counts four today), `docs/scope.md` and the
  README's scenario list, `docs/data-flow.md` §10.
- **Characterization test.** "Sim e2e: the contexts scenario walks all seven visibility contexts":
  after each step `Visibility.Context()` (or the token `ShouldShow` returns) equals that step's
  context. `-- red under:` no such scenario.
- **Test churn.** "SimScenario lists the four #60 scenarios" becomes five.
- **Smoke row owed.** SIM-19: with a window set to hide in arenas and delves, `/mm sim start
  contexts` hides it on those two steps and shows it on the other five.

## P3: depth

| ID | Gap | Fix kind | Files | Test that pins it | Smoke |
|---|---|---|---|---|---|
| TS-8 | **The self pin needs a cap below 3 to show in test mode** (G4). `isLocalPlayer` is row 3 (`TestGroup`, `TestColumn`). | data: make the last row (10) the local player, so any *Maximum rows* below 10 shows the pin | `modules/Aggregator_Preview.lua`, `tests/test_aggregator_preview.lua` | "Preview: with Maximum rows 5 the local player is pinned as the sixth row"; red under row 3 | WIN or GRID row: set Maximum rows 5 in test mode, your row shows pinned |
| TS-9 | **No pet in test mode** (G14): *Merge pets* changes nothing on a test grid. | data: the protagonist Hunter's `pet` (from `Sim.Sample`) as its own source, owned through `TestGroup`'s pet map | `modules/Aggregator_Preview.lua`, `modules/Roster.lua` (`cacheTestModeGroup`'s pet map), suites | "Preview: Merge pets folds the test pet into its Hunter" | GRID row in test mode |
| TS-10 | **No cross-realm row in test mode** (G11). The library's Mockrealm people carry `fullName`; the grid uses the bare `name`. | data: a Mockrealm person's source `name` is their `fullName`, so the realm strip runs | `modules/Aggregator_Preview.lua`, `tests/test_aggregator_preview.lua` | "Preview: a Mockrealm row draws without its realm" | STATE-12 text gains it |
| TS-11 | **Unowned ally and delve companion rows** (G15, G16) are K only. | defer recommended: a guardian needs a non-person name, and the companion needs the delve context (TS-7) and a classed `None` source | — | — | — |
| TS-12 | **No number in the billions** (G19). | defer recommended: the native abbreviating formatter draws it, and a held state word for it is the only clean shape | — | — | — |
| TS-13 | **Test mode's segment picker lists the real client's fights** (H2): `Provider.GetAvailableSessions` has no test branch, and every pick draws the same test grid while pinning a real segment. | data: under test mode answer an empty stored list, so the picker offers Current and Overall only | `modules/Provider.lua`, `tests/test_aggregator_preview.lua` | "Preview: test mode's segment list is empty"; red under the real list | WIN row |
| TS-14 | **Spell id currency is unverified** (39 class spells, 3 pet, 4 enemy and 6 test spells, resolved by the client). No seed contract; wago.tools was not reachable here. | smoke | `docs/smoke-tests.md` | — | SIM-20: in test mode and in `/mm sim start raid`, hover every class's Damage and Healing cells and an Avoidable Damage cell. No `#id` caption and no question-mark icon anywhere |
| TS-15 | **A stale comment**: `settings/Slash.lua`'s `sim` row says "No launcher entry and no binding", but the launcher has had *Sim mode* since Launcher minor 7 (`core/LauncherSetup.lua` `toggleSim`). | doc (comment-only) | `settings/Slash.lua` | — | — |
| TS-16 | **A member leaving is never played** (event 5). `D.Disband` exists and no scenario calls it. | step: in `wipe`, after the reset, a `leave` step (one mate leaves, `GROUP_ROSTER_UPDATE`) before the re-pull, so Overall keeps the departed mate's named row | `modules/SimDrivers.lua` (a one-member leave), `modules/SimScenario.lua`, `locales/enUS.lua`, `tests/test_sim_e2e.lua` | "Sim e2e: a mate who leaves keeps a named Overall row" | SIM-7 text changes, so its Result is cleared |
| TS-17 | **`docs/test-sim/` is not in the Documentation map.** | doc: one row in `docs/ARCHITECTURE.md` → `## Documentation map`, as a repo-own frozen store named as a directory | `docs/ARCHITECTURE.md`, and `tests/test_docmap.lua` if it pins the rows | the existing doc-map case | — |
| TS-18 | **The mid-pull view cannot be simulated** (C1 to C3, event 8). | decline recommended: `core/Secrets.lua` reads the restriction and the secret checks from `_G`; routing them through `NS.Compat` would let a simulation pretend, but plain numbers under a pretended restriction prove nothing the secret cases do not, and `Secrets` is the addon's one inspector by rule | — | — | — |

## Side findings, reported and left alone

- **No release record carries `## Preview and simulation data` yet.** The last tag, `1.2.0-release`
  (2026-10-09), has none. The next release owes the section, and this bundle is its evidence.
- **SIM-13 reads *not run*, and SIM-14, SIM-15, SIM-17 and SIM-18 have blank Results.** They are the
  owner's to run; this command never fills a Result.
- **A session can go unmarked.** With the simulated world hiding every window (SIM-8's open-world
  step hides a window set to hide there) and the step panel closed by its own mark, nothing on screen
  marks a running session. The standard's `close = false` clause does not cover it; BankLedger's gap
  row records that silence.

## Upstream items

- **LibKa0s-Sim-1.0's API document** still says the simulator is slash-only (H7, C.11) and that the
  step delay is never a schema row. Already recorded by KickCD's and BankLedger's gap rows for P4.
- Nothing else: the step panel, the strip, `Sim.Sample` and `SampleCrowd` and the kit's secret
  simulator behave as documented for every use here.

## Deferred carry-overs

None. This is the first `docs/test-sim/` bundle, and no release analysis recorded a *Deferred*
answer.

## Trade-offs, and the choice made

| Trade-off | Choice | Why |
|---|---|---|
| One data set against many states | Keep one data set; add held states only where a default sample cannot show the state | Test mode takes no state words today. TS-8 (the pin) and TS-10 (cross-realm) fit the default grid at no visual cost; TS-12's billions would need a state word and is deferred |
| Overflow without noise | The ten-row grid stays tuned to the default 228 px window (full, not overflowing) | Overflow is the `raid` scenario's (twenty rows). A test grid that overflowed by default would hide rows a player lays columns out against |
| Determinism | Keep every number deterministic; anchor only the death clock to now (TS-6) | Sign-offs compare names, order and numbers, which stay fixed. A fixed epoch makes the *ago* option unreadable, and an *ago* label is relative by nature |
| A scenario against a suite case | One new scenario (TS-7) and one new step (TS-16); everything else as data or a case | The visibility contexts are a thing a player wants to watch; a departing mate is one step in an existing scenario. Identity mode stays a case (TS-18) |
| Per-client scenarios | Not applicable | Retail only |
| Test churn | Named per row | TS-3 moves four `tests/test_sim_e2e.lua` asserts; TS-7 moves the scenario-count case; TS-8 moves any case pinning row 3 as the local player; TS-16 moves the `wipe` step count |
