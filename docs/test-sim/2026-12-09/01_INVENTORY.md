# Test and sim mode re-look, 2026-12-09: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` against Ka0s Multi Meters at `bbfe655`
(branch `feat/2026-12-09-addon-polish`). This file is frozen once the fix list is approved; only
`04_PLAN.md`'s ledger moves after that.

## Inputs

| Input | Value |
|---|---|
| Standard | v2.128.0 (2026-12-08), read from the sibling `WowAddonStandards` checkout: clean, HEAD `913f5eb` equal to `git ls-remote origin master` |
| Sections read | preview-mode (whole); options-ui-§15; launcher-§2; slash-commands-§7; skinning-§10; events-frames-taint-§11; testing-§12, testing-§13; client-quirks-§2; the section index for the rest |
| LibKa0s | v1.129.0 (the root `CLAUDE.md` provenance line) |
| Sim API document | `docs/api/Sim/version-7.3.12.5-docs.md` at tag `v1.129.0`, matching the vendored minors (`Sim.lua` 7, `SimTimeline.lua` 3, `SimPanel.lua` 12, `SimPanelRender.lua` 5) |
| Clients | `retail` (`scripts/roster_clients.py MultiMeters`), so the matrix has one column per source and no Forever column |
| `## Interface:` | `120105` |
| Ratified deviations | none against preview-mode, events-frames-taint-§11 or testing in `docs/ARCHITECTURE.md` → `## Documented deviations` |
| Previous answers | no `docs/automated-tests/<run>/ANALYSIS.md` carries `## Preview and simulation data`, and this is the first `docs/test-sim/` bundle, so nothing deferred carries forward |
| Newest audit | `docs/audits/2026-12-08/` has no preview-mode or events-frames-taint-§11 finding on these surfaces |

## 1.1 What the addon draws

The addon is one kind of display: the meter **window** (`modules/Window*.lua`), any number of
instances, each a header band, a column strip and a grid of rows (`modules/Row*.lua`). Beside it
are the cell and name **tooltips** (`modules/Tooltip*.lua`, `modules/Targets.lua`), the cell
**drill-down** (`modules/DrillDown.lua`), the **export** modal and CSV window
(`modules/Export*.lua`), the two mode **strips** and the sim **step panel**, chat lines, and the
launcher tooltip. The row list below is the matrix's row axis in `02_COVERAGE.md`; each row's ID
is used there and in `03_FIX_LIST.md`.

### Grid (G)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| G1 | A typical five-player group, one row each, one column per stat | `modules/Window_Render.lua`, `modules/Row.lua` |
| G2 | Full: exactly the rows a default window fits (228 px tall, 16 px rows) | `rows.maxRows = 0` means "as many as fit" (`defaults/Profile.lua`) |
| G3 | Overflow: more rows than fit | the same, with a 20-player group |
| G4 | A row cap below the group size, and *Always show yourself* pinning your row into view | `rows.maxRows`, `rows.alwaysShowSelf`, `modules/Aggregator_Order.lua` |
| G5 | Solo: one row | `modules/Roster.lua` |
| G6 | The empty state (no combat data yet) | `modules/Window_Render.lua`, smoke WIN-39, GRID-21 |
| G7 | The meter-unavailable notice | `Provider.IsAvailable`, smoke GRID-19 |
| G8 | Every class's color and icon (13 on Retail) | `bars.colorMode = "class"`, the class and spec icons |
| G9 | Roles: tank, healer and damage shapes, role color mode | `bars.colorMode = "role"` |
| G10 | Your own row (*Highlight yourself*) | `rows.highlightSelf`, `isLocalPlayer` |
| G11 | A cross-realm name (the realm stripped) | `modules/Row.lua`'s realm strip, smoke GRID-8 |
| G12 | A name truncated at *Max name length* | `text.maxNameLength` (15 by default) |
| G13 | A non-ASCII name | smoke GRID-10 |
| G14 | Pets as their own rows, and folded into the owner under *Merge pets* | `data.mergePets`, `modules/Roster.lua` |
| G15 | An ally nobody in the group owns (a guardian or totem) on its own row | `unownedAllyRow` in `modules/Aggregator.lua`, smoke GRID-14 |
| G16 | A delve companion's row | `realClass` / `companionClass` in `modules/Aggregator.lua`, smoke GRID-15 |
| G17 | The Deaths column with several deaths per player | `modules/Aggregator_Preview.lua` `TestColumn`, the Deaths catalog row |
| G18 | A zero cell | any stat a row did not produce |
| G19 | The largest plausible numbers (an Overall segment in the billions) | `modules/Format.lua` |
| G20 | Number format and the two text slots (total, rate, percent, smart) | `text.numberFormat`, `text.leftSlot`, `text.rightSlot` |
| G21 | Sort modes (value, provider, roster), ascending, the sort column | `data.sortMode`, `data.sortAscending`, `data.sortColumn` |
| G22 | Row layout: growth direction, height, spacing, stripe, hover highlight | `rows.*` |
| G23 | Bar color modes, texture, fill direction, background | `bars.*`, `barTexture` |
| G24 | Bar animation (bars sliding as values change) | `bars.animate` |
| G25 | Icons: shown, position, size, the skin's icon border | `icons.*` |
| G26 | Which stats are columns, their widths and the column strip | `columns`, `columnHeader.*` |
| G27 | Fonts and every skin the picker offers | `font`, `skin.*` |
| G28 | A stored column whose stat the catalog no longer has | `Constants.STAT_BY_KEY` drop path |

### Header (H)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| H1 | Title and the segment's duration | `modules/Window_Header.lua`, `Provider.GetSessionDuration` |
| H2 | The segment picker: Current, Overall and the stored fights | `Provider.GetAvailableSessions`, `modules/HeaderControls.lua` |
| H3 | A pinned segment, and a stale pin dropped | `window.data.sessionID`, `WindowProto:DropStaleSegment` |
| H4 | The header hidden while rows show | `header.show` |
| H5 | Minimized | `frame.minimized` |
| H6 | The title-bar controls (export, reset, lock, segment, settings, minimize, close; hover reveal) | `frame.show*`, `frame.hoverReveal` |

### Tooltips (TP)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| TP1 | A cell's spell breakdown | `modules/Tooltip_Lines.lua` `addSpellLine` (names and icons from `Compat.GetSpellInfo` off the spell id) |
| TP2 | The name tooltip's all-statistics summary | `tooltip.showAllStatsOnName` |
| TP3 | Avoidable and deadly markers on Avoidable Damage lines | `isAvoidable`, `isDeadly` |
| TP4 | The death list, with its caster and spell | `tooltip.showDeathCaster`, `tooltip.showDeathSpell`, `modules/Tooltip_Builders.lua` |
| TP5 | The Targets section (which enemies this player hit) | `tooltip.showTargets` (off by default), `modules/Targets.lua` |
| TP6 | A spell the client cannot name (`#id`, fallback icon) | `addSpellLine` |
| TP7 | Tooltip styling: anchor, scale, offsets, bar colors, spacing, max spells | `tooltip.*` |
| TP8 | *Hide in combat* | `tooltip.hideInCombat`, read through `NS.Compat.UnitAffectingCombat` (`modules/Tooltip.lua`) |

### Drill-down (D)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| D1 | A player's per-spell breakdown | `DrillDown:Enter` |
| D2 | The deaths list, labeled by wall clock | `deathClock`, `text.deathTimeFormat = "clock"` |
| D3 | The deaths list labeled *ago* | `text.deathTimeFormat = "ago"`, `Format.DeathTime` |
| D4 | A death row handing off to Blizzard's own recap | `openDeathRecap` → `Compat.OpenDeathRecap` |

### Export (E)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| E1 | The export modal and the CSV window | `modules/Export_Modal.lua` |
| E2 | Print to Chat to a channel (Party, Raid, Whisper, Say) | `Export.Send` → `Compat.ChatSender` |
| E3 | A send refused while its payload can be secret | `modules/Export.lua`, smoke COMBAT and EXPORT rows |

### Markers (MK)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| MK1 | The amber test strip under every window's title bar, the title word while minimized | `modules/Window_Frame.lua`, `WindowProto:PlaceTestStrip` |
| MK2 | The cyan sim strip in the same slot | `self.simStrip` |
| MK3 | The step panel, shown on every start | LibKa0s-Sim-1.0 |

### Visibility (V)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| V1 | Context: dungeon | `window.visibility.dungeon`, `modules/Visibility.lua` |
| V2 | Context: raid | `window.visibility.raid` |
| V3 | Context: open world | `window.visibility.world` |
| V4 | Context: arena | `window.visibility.arena` |
| V5 | Context: battleground | `window.visibility.battleground` |
| V6 | Context: delve | `window.visibility.delve`, `Compat.IsInDelve` |
| V7 | Context: scenario | `window.visibility.scenario` |
| V8 | *Hide when solo* | `window.visibility.hideWhenSolo` |
| V9 | *Hide in combat* and *Hide out of combat* | read through `Compat.UnitAffectingCombat` |
| V10 | *Hide when mounted*, skyriding, on a flight path, in housing, in a pet battle, in a vehicle, dead | `modules/Visibility.lua` (`IsMounted`, `UnitIsDeadOrGhost` and the PURE `Compat.IsSkyriding` / `IsInHousing`) |
| V11 | Test mode overriding the context rules | smoke VIS-12 |

### Combat (C)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| C1 | Cells, text and header drawn from secret values mid-pull | `core/Secrets.lua`, `modules/Format.lua` |
| C2 | Identity mode: the engine's own ranking while GUIDs are secret | `modules/Aggregator_Identity.lua` |
| C3 | The Targets section absent mid-pull | `modules/Targets.lua` header |
| C4 | Test mode ending when combat starts, refused in combat | `WindowManager:EndTestModeForCombat`, `SetTestMode` |
| C5 | A simulation refusing in combat and stopping on real combat | `modules/Sim.lua` `CHECKS`, `EVENT_RULES` |
| C6 | A simulated combat edge through the seam (`PLAYER_REGEN_*`, `UnitAffectingCombat`) | `modules/SimDrivers.lua` `Pull` / `EndFight` |

### Skin (SK)

| ID | Feature or state | Where it is drawn |
|---|---|---|
| SK1 | The skin picker's preview over a hidden window | `core/SkinSetup.lua` `PREVIEW` (enters test mode) |

### Event-driven features

In the player's words, each with what fires it:

1. The grid grows as the meter updates (`DAMAGE_METER_CURRENT_SESSION_UPDATED`).
2. A finished fight becomes a stored segment in the picker (`DAMAGE_METER_COMBAT_SESSION_UPDATED`).
3. A meter reset empties the grid, drops pins and closes drill-downs (`DAMAGE_METER_RESET`).
4. A member joining adds a row (`GROUP_ROSTER_UPDATE`).
5. A member leaving keeps their name on Overall through the remembered roster (`GROUP_ROSTER_UPDATE`).
6. A zone change re-asks the visibility context (`PLAYER_ENTERING_WORLD`, `ZONE_CHANGED_NEW_AREA`).
7. Entering and leaving combat shows or hides a window under its combat rules and ends test mode (`PLAYER_REGEN_DISABLED` / `_ENABLED`).
8. The Combat restriction turning on switches the build to identity mode (`ADDON_RESTRICTION_STATE_CHANGED`).
9. A death adds a Deaths row with a recap.
10. A Feign Death is not counted as a death (`modules/Feign.lua`, a cast event).
11. A pet summoned or swapped re-folds into its owner (`UNIT_PET`).
12. A spec change moves a row's role color.
13. A profile change stops a simulation and re-reads every window.

## 1.2 The inventory of test and sim data

Discovery ran both of the command's patterns over tracked files outside `libs/`, `tests/_kit/`
and `docs/`. The name pattern lists `core/SimSetup.lua`, `modules/Aggregator_Preview.lua` and the
four `modules/Sim*.lua` files; the code pattern adds the test-mode readers below. No `Mock*` data
file exists.

### A. Test mode

- **The switch.** `WindowManager:SetTestMode` (`modules/WindowManager.lua`) is the one handler. It is
  reached from `/mm test [on|off]` (`doTest`, `settings/Slash.lua`), the Master-controls *Test mode*
  row (`["state.testMode"]` in `settings/Schema_Compose.lua`), the launcher's right-click entry
  (`toggleTestMode` in `core/LauncherSetup.lua`), and the skin picker's preview and eye
  (`core/SkinSetup.lua`, passing `keepShown = false`).
- **What turns it off.** Its own switch; combat start (`EndTestModeForCombat`, called at
  `PLAYER_REGEN_DISABLED`); *Reset all settings* (smoke PANEL, General Defaults). A start is refused in
  combat and while a simulation runs. Re-locking does not clear it (`WindowProto:IsTest` reads only
  `NS.State.testMode`).
- **Where it lives.** `NS.State.testMode` (`core/State.lua`), session-only, never SavedVariables.
- **The read path.** Test mode substitutes the data source and nothing else: `Provider.IsAvailable`
  answers true, `Provider.GetColumn` answers `Aggregator.TestColumn`, `Provider.GetSourceDetail`
  answers `Aggregator.TestSourceDetail`, `Provider.GetRecap` answers `Aggregator.TestRecap`,
  `Provider.GetSessionDuration` answers 212 (`modules/Provider.lua`), and `modules/Roster.lua`'s
  `cacheTestModeGroup` answers `Aggregator.TestGroup`. Everything downstream is the live engine.
  `Provider.GetAvailableSessions` has no test branch and answers the real client's list.
- **The one data set**, `modules/Aggregator_Preview.lua`:
  - `TestGroup`: ten members, `Player-9999-TEST0001` to `0010`, party tokens, member 3 the local player.
  - `TestColumn`: one source per member per stat, scaled by `PREVIEW_SCALE` (4.2M damage down to 3
    deaths) and `ROLE_SHAPE`, falling 8.5% a row; Deaths emits one source per death with
    `deathRecapID = 100 + index * 10 + n`. It carries no `sourceDisplayType`, `classification`,
    `creatureID` or `deathTimeSeconds`, and no pet, guardian or enemy source.
  - `TestSourceDetail`: six Destruction Warlock spells (`PREVIEW_SPELLS`) per row, with
    `amountPerSecond`, and avoidable or deadly flags on Avoidable Damage. No `combatSpellDetails`.
  - `TestRecap`: six events newest first, `maxHealth` 700000, caster `Preview Trash` or hidden,
    timestamps `1787380000 + recapID * 37` (late August 2026).
- **Deterministic:** yes. Every number comes from the row index and the column; the people come
  from `Sim.Sample("retail")` and `Sim.SampleCrowd("retail", 13, 1)`.
- **State words:** none. `/mm test` takes `on`, `off` or nothing.

### B. The unlock preview

Not a preview. Unlocking governs dragging only (`WindowProto:IsTest`'s comment: the coupling of
unlock to placeholder rows was the addon's first bug). The addon ships an explicit test mode, so
the preview-mode exception does not apply.

### C. The simulator

- **Seam:** `core/SimSetup.lua`, TOC slot straight after `core/Compat.lua` with its LOAD-BEARING
  comment. `Sim:NewSeam(NS.Compat, { pure, guarded })`. PURE: spell info and texture, the player's
  spec, the recap probes, the number formatters, menu and art helpers, `IsSkyriding`, `IsInHousing`,
  the identity keys. GUARDED: `ResetAllCombatSessions` (clears the world, replies by timer),
  `ChatSender` (prints `[sim] …`), `OpenDeathRecap` (prints, answers false).
- **Descriptor** (`modules/Sim.lua`): `name`, `seam`, `slash = "/mm sim"`, `deliver` →
  `NS.DeliverEvent`, `isStoodDown`, `scenarios`, `prepare` (`Host.Prepare`: the world with the real
  player, a pin snapshot, the real-event filter, `SIM_CHANGED`, a simulated `DAMAGE_METER_RESET`),
  `play`, `refusal` (`CHECKS`: stood down, test mode, combat, instance, group, General visibility
  *Never*), `gate` (closed while fight ticks are booked), `stepDelay` (the `sim.stepDelay` setting),
  `stopText`, `L.STARTED`, `panel` (title, `onShown`, `anchorTo`, `check`, start and stop tips, step
  label and tip; no `close = false`), `statusLine`. Seven `STOP_STEPS`. `EVENT_RULES` classify real
  events.
- **World** (`modules/SimWorld.lua`): the real player plus `SampleCrowd("retail", 39, seed)`, roles
  tank, healer, damage ×3 in turn; a seeded Park-Miller generator; four zones (`rookery` party,
  `priory` party, `undermine` raid, `dorn` open world); per-class spec icon and three spell ids; pet
  spells `17253`, `16827`, `3110`; enemy spells `6603`, `133`, `589`, `8921`. `IsInDelve` always answers
  false. `World.SourceDetail` answers nothing for `EnemyDamageTaken` (`BASE_RATE` has no such key).
  Recap timestamps start at `CLOCK_BASE = 1787380000`.
- **Drivers** (`modules/SimDrivers.lua`): `FormGroup`, `Disband` (used by no scenario), `Zone`,
  `Pull`, `Tick`, `EndFight`, `Reset` (down `Provider.Reset` to the guarded member), `Fight` (21 ticks
  0.5 s apart).
- **Scenarios** (`modules/SimScenario.lua`), all Retail, the only client:

| Scenario | Label | Steps (kind: what it fires) |
|---|---|---|
| `dungeon` | *Dungeon: pull and boss (5)* | #1 form 5 (`GROUP_ROSTER_UPDATE`); #2 zone `rookery` (`PLAYER_ENTERING_WORLD`, `ZONE_CHANGED_NEW_AREA`); #3 fight *Trash*; #4 fight *Speaker Shadowcrown*, one damage dealer dies |
| `raid` | *Raid boss (20)* | #1 form 20 raid; #2 zone `undermine`; #3 fight *Vexie and the Geargrinders*, a damage dealer and a healer die |
| `wipe` | *Wipe and reset (5)* | #1 form 5; #2 zone `rookery`; #3 fight *Speaker Shadowcrown (wipe)*, everyone dies; #4 reset (`DAMAGE_METER_RESET`); #5 fight *Trash* |
| `zone` | *Zone change between segments (5)* | #1 form 5; #2 zone `rookery`; #3 fight *Trash*; #4 zone `dorn`; #5 zone `priory`; #6 fight *Trash* |

  Every fight fires `PLAYER_REGEN_DISABLED`, ticks of `DAMAGE_METER_CURRENT_SESSION_UPDATED`, then
  `PLAYER_REGEN_ENABLED` and one `DAMAGE_METER_COMBAT_SESSION_UPDATED` per stat. The state before
  step #1 (call it #0) is the real player alone in the open world with an empty meter.

### D. One-shot previews and showcases

- The skin picker's preview (`core/SkinSetup.lua` `PREVIEW`): over a hidden window it turns test
  mode on through `WindowManager:SetTestMode`, the eye toggles it, every close puts it back. It
  draws test mode's data set, nothing of its own.
- No `debug hold`, no showcase screen.

### E. Sample people

| Data set | People | Source |
|---|---|---|
| Test mode | Samplehunter, Sampleblade, Mockflame, Samplemender, Mockshield; then Samplecliff, Mockcopper, Samplecoal, Samplepalm, Sampleiron (seed 1) | `Sim.Sample("retail")` and `Sim.SampleCrowd("retail", 13, 1)`, the first crowd person of each class the grid lacks; bare `name`, never `fullName` |
| Test mode, library absent | ten rows named by their class as the client spells it | `FALLBACK_CLASSES`, no names of the addon's own |
| Simulator | the real player and 4 or 19 mates | `Sim.SampleCrowd("retail", 39, seed)`; the real player's pet reads `Wolf` or `Imp` |
| Non-person literals | `Preview Trash` (test recap caster), `Trash`, `Speaker Shadowcrown`, `Vexie and the Geargrinders` (sim segments and recap casters) | addon data |

No `Sample…`/`Mock…` person literal lives outside `tests/` (`tests/test_sample_names.lua`, a
falsifiable scan). No real realm and no real-looking `Name-Realm` pair: the test grid draws bare
names and the simulator answers no realm (`UnitCharacterName` in `modules/SimWorld.lua`).

### F. Suites

| Suite | What it asserts | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_aggregator_preview.lua` (11 cases) | substitution at the provider, the tooltip finding a breakdown, no meter API reached, determinism, several deaths, rates on breakdown spells, the five protagonists in order, the convention, one people set | yes for the grid and breakdown; no case reaches Targets, a recap's *ago* label or the segment list |
| `tests/test_sample_names.lua` (6) | the crowd draws, seed determinism, the library-absent grid, the literal scan and its falsifiability | yes |
| `tests/test_window_simstrip.lua` (4) | the sim strip on every window, minimized and header-hidden layouts, no Widgets library | yes |
| `tests/test_sim_e2e.lua` (6) | the four scenarios, panel rows, the gate, dense ticks, labels, auto-run timing; the per-scenario segment names and zone contexts | yes |
| `tests/test_sim_session.lua` (20 declarations, one a loop over the refusals) | each refusal, start, gate, status, every `EVENT_RULES` stop, the stand-down, profile change, test-mode exclusion, the byte-identical SavedVariables snapshot, the step delay | yes |
| `tests/test_sim_seam.lua` (10) | `Unwrapped()` empty, PURE and GUARDED membership, the three guarded answers, the TOC slot, the stub parity | yes |
| `tests/test_sim_world.lua` (17), `tests/test_sim_drivers.lua` (9) | the world's answers and the drivers' events | yes; no case asks an enemy's source detail |
| `tests/test_sim_start_panel.lua` (8), `tests/test_sim_checkbox.lua` (12) | the panel on every start route; the Master-controls box | yes |
| test-mode readers in `test_windowmanager`, `test_window`, `test_window_header`, `test_state`, `test_launchersetup`, `test_skin_picker`, `test_visibility`, `test_roster` | the switch, the strip, the refusals, the picker's preview, the context override, the test group | yes |
| `tests/test_export.lua` | the sender, staggering, the hardware-event rule, secret payloads | **no case runs a send under test mode**: the sender is called today, and nothing would go red |

### G. Smoke rows

| Theme | Rows | Signed off |
|---|---|---|
| STATE | STATE-6, STATE-8 to STATE-12 (test mode and its people) | STATE-6, 8, 10, 11 pass; STATE-9 and STATE-12 open |
| WIN | WIN-40, 41, 43 to 48, 55, 59 (the test strip, minimized word, one marker) | WIN-41, 43 to 48 pass; WIN-40, 55, 59 open |
| VIS | VIS-12 (test mode overrides context) | pass |
| TIP | TIP-3 (Avoidable lines in test mode) | pass |
| SIM | SIM-1 to SIM-18 | SIM-1 to 12 and SIM-16 pass; SIM-13 *not run*; SIM-14, 15, 17, 18 blank |
| SKIN | SKIN-16 to 19, 27, 29, 45, 46, 50 (the picker's preview, skins over test data) | per row |

### H. Docs

`docs/scope.md` (In scope: Test mode, A simulator), `docs/slash-dispatch.md` (`test`, `sim`),
`docs/data-flow.md` §10 (the simulator path), `docs/debug.md` (the diagnostics `-- sim --` section),
`docs/module-map.md` (the `Sim*` and `Aggregator_Preview` rows), `docs/testing.md`, the README's
usage lines, and the design `docs/superpowers/specs/2026-10-23-simulator-design.md`.

## 1.4 The client split

Clients is `retail`. Every data set and scenario is Retail-only by construction
(`Sim.Sample("retail")`, `SampleCrowd("retail", …)`), and no scenario is gated by client. There is no
Forever column.

**Currency of game content at `## Interface: 120105`:**

| Data | Content | Check |
|---|---|---|
| Sim zones and fights | *The Rookery*, *Priory of the Sacred Flame*, *Liberation of Undermine*, *Isle of Dorn*; *Speaker Shadowcrown*, *Vexie and the Geargrinders* | **Stale.** These are The War Within content; the TOC names a Midnight patch. *Speaker Shadowcrown* is not a boss of *The Rookery*, where the `dungeon` scenario fights him. Names and creature ids are addon data the client never resolves, so nothing draws *Unknown*; they are a currency finding (TS-3), not a resolution error. |
| Sim class spells (39 ids), pet spells (3), enemy spells (4) | resolved by the client through `Compat.GetSpellInfo` in the tooltip and drill-down | **Not checkable offline.** The addon has no seed contract (`docs/validate-seeds.md` is absent) and the wago.tools DB2 export was not reachable from this session. Owed as a smoke row (TS-14). |
| Test-mode spells (6 ids) | the same resolution path | the same; the literal `name` beside each is unread (TS-4) |
| Spec icon file ids (13 per data set) | handed to the texture directly | file ids, not content ids; the in-game check is the same smoke row |

## 1.5 Secret values and combat

Test mode ends at combat start and refuses during it; a simulation refuses in combat and stops on
real combat. Neither can show a combat-only state.

| Surface rendering in combat | Values that arrive secret on Retail (client-quirks-§2) | Headless cases with secrets |
|---|---|---|
| Grid cells and text | `totalAmount`, `amountPerSecond`, `deathTimeSeconds`, `name`, `sourceGUID`, `sourceDisplayType` | `test_aggregator`, `test_aggregator_identity`, `test_aggregator_sort`, `test_row`, `test_row_namecell`, `test_format_secret` (the addon's own simulator, `tests/mock_secrets.lua`, which the kit's `tests/_kit/secrets.lua` sits beside) |
| Header duration | the session duration | `test_format_secret` |
| Tooltips and the death list | breakdown amounts, recap fields | `test_tooltip_lines`, `test_tooltip_deaths`, `test_tooltip_place` |
| Targets | caster names, amounts, enemy identifiers | `test_targets` (abandon on a secret amount, a secret guid or creature id) |
| Drill-down | breakdown amounts | `test_drilldown` |
| Export | the payload | `test_export` |

- **The combat transition.** Test mode ending on combat start and its refusal are headless
  (`test_windowmanager`) and in game (STATE-10, STATE-11, WIN-45). A simulation refusing in combat
  and stopping on real combat are headless (`test_sim_session`) and in game (SIM-2, SIM-3). A
  simulated combat edge plays in every fight step: `PLAYER_REGEN_*` fired through the seam and
  `UnitAffectingCombat` answered from the world, which drives the visibility and tooltip combat rules.
- **The restriction model.** The simulator never simulates the Combat restriction
  (`modules/SimWorld.lua`'s header): `core/Secrets.lua` reads `C_RestrictedActions`, `issecretvalue`
  and `canaccessvalue` from `_G`, not through `NS.Compat`, so the seam cannot answer them. Identity
  mode and the restricted build are reached only by cases with secrets and by the COMBAT smoke rows.

## 1.7 The baseline

Run once before any change, output in the session scratchpad:

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 201 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 2726 passed, 0 failed, 1 skipped (2727) |
| Forever run | not applicable: Clients is `retail`, and `CLAUDE.md` names no Forever run |

The baseline is green, so Phase 2 does not wait on it.
