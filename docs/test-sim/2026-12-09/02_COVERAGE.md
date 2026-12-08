# Test and sim mode re-look, 2026-12-09: coverage and the standards check

Rows are `01_INVENTORY.md` §1.1's. Columns: **T** test mode (its one data set), **P** the skin
picker's preview (test mode entered by the picker), **S** a scenario step (`dungeon`, `raid`,
`wipe`, `zone`; `#0` is the state a start leaves before step #1: you alone in the open world, the
meter empty), **K** a headless case only, **M** a smoke row. There is no **U** column: unlocking is
not a preview here (inventory group B). Clients is `retail`, so there is one column per source.

Marks as the command defines them. A row is **covered** when T, P or S draws it; **K-only** when
only a case (and perhaps a smoke row) reaches it; **—** when nothing does.

## The matrix

### Grid

| Row | T | P | S | K | M | Note |
|---|---|---|---|---|---|---|
| G1 typical group | T | P | S:dungeon#3 | | M:GRID rows | |
| G2 full at the default size | T (10 rows) | P | S:dungeon#3 (5) | | | ten rows fill a 228 px window |
| G3 overflow | — | — | S:raid#3 (20 rows) | | M:SIM-6 | |
| G4 row cap and the self pin | — | — | — | K:test_aggregator_sort | M:GRID-12 | T's own row is row 3, so a cap below 3 is needed to see the pin; S's own rank is seed-dependent |
| G5 solo | — | — | S:*#0 | | | |
| G6 empty state | — | — | S:*#0, S:wipe#4 | | M:WIN-39, GRID-21 | |
| G7 meter-unavailable notice | n/a | n/a | n/a | K:test_window | M:GRID-19 | T answers available by design (`Provider.IsAvailable`), and so does the world |
| G8 every class | T (10 of 13: no Druid, Monk, Death Knight) | P | S:raid#3 (all 13) | | M:SIM-18 | |
| G9 roles | T | P | S:dungeon#3 | | | |
| G10 your own row | T (row 3) | P | S:*#0 onward (the real player) | | | |
| G11 cross-realm name | — | — | — | K:test_row_namecell | M:GRID-8 | T draws bare `name`, never `fullName`; the world answers no realm |
| G12 truncation | T (with *Max name length* below 12) | P | S (same) | K:test_row | M:GRID-9 | rule 1 caps a sample name at 12 letters, under the default 15 |
| G13 non-ASCII name | n/a | n/a | n/a | K:test_row_namecell | M:GRID-10 | rule 1 forbids a non-ASCII sample name |
| G14 pets, own row and merged | — | — | S:dungeon#3, S:raid#3 | | M:SIM-6, GRID-17 | T has no pet, so *Merge pets* changes nothing in test mode |
| G15 unowned ally row | — | — | — | K:test_aggregator | M:GRID-14 | |
| G16 delve companion row | — | — | — | K:test_aggregator | M:GRID-15 | |
| G17 several deaths | T | P | S:dungeon#4, S:raid#3, S:wipe#3 | | M:SIM-5, SIM-7 | |
| G18 zero cell | T (low Dispels rows floor to 0) | P | S:*#3 (Interrupts, Dispels) | | | |
| G19 billions | — | — | — | K:test_format (the abbreviating path; no billions value) | | T tops at 4.2M, the raid scenario at tens of millions |
| G20 number format, text slots | T | P | S | | | T substitutes the provider only, so every value renders through the live path |
| G21 sort modes | T | P | S | | | |
| G22 row layout | T | P | S | | | |
| G23 bar colors, texture, fill | T | P | S | | | |
| G24 bar animation | — | — | S:*fight steps | | | T's values never move |
| G25 icons | T | P | S | | | |
| G26 columns and widths | T (all eight stats scaled) | P | S | | | |
| G27 fonts and skins | T | P | S | | M:SKIN-29, SKIN-50 | |
| G28 orphan column | — | — | — | K:test_columns | | |

### Header

| Row | T | P | S | K | M | Note |
|---|---|---|---|---|---|---|
| H1 title and duration | T (212 s) | P | S:*fight steps | | | |
| H2 segment picker | T (the real client's list) | P | S:dungeon#4 (two segments), S:zone#6 (three) | | M:SIM-5 | under T the list is real and every pick draws the same test grid (TS-13) |
| H3 pin and stale pin | — | — | S (pins snapshotted, restored at stop) | K:test_window_segment, test_sim_session | M:SIM-4, GRID-26 to 31 | |
| H4 header hidden | T (strip at the top edge) | P | S | K:test_window_simstrip | M:WIN-41, SIM-10 | |
| H5 minimized | T (title word) | P | S | K:test_window_simstrip | M:WIN-44, WIN-48 | |
| H6 title-bar controls | T | P | S | | | |

### Tooltips

| Row | T | P | S | K | M | Note |
|---|---|---|---|---|---|---|
| TP1 spell breakdown | T (`TestSourceDetail`) | P | S:*fight steps | | | names and icons come from the client off the id in both |
| TP2 all statistics on the name | T | P | S | | | |
| TP3 avoidable and deadly markers | T | P | — | | M:TIP-3 | |
| TP4 death list, caster, spell | T (`TestRecap`) | P | S:dungeon#4 | | M:SIM-5 | |
| TP5 Targets section | **—** | **—** | **—** | K:test_targets | M:TIP-32 to 36 | T's enemy column is player rows with no caster names; the world answers no enemy breakdown (TS-5) |
| TP6 unnamed spell | — | — | — | K:test_tooltip_deaths | | |
| TP7 tooltip styling | T | P | S | | | |
| TP8 *Hide in combat* | — | — | S:*fight steps | | | |

### Drill-down

| Row | T | P | S | K | M | Note |
|---|---|---|---|---|---|---|
| D1 spell breakdown | T | P | S | | | |
| D2 deaths list, clock | T | P | S:dungeon#4 | | | |
| D3 deaths list, *ago* | **wrong** | **wrong** | **wrong** | | M:TIP-11 | both data sets stamp deaths at a fixed epoch in August 2026, so *ago* reads about 156,000 minutes (TS-6) |
| D4 hand-off to Blizzard's recap | **unsafe** | **unsafe** | S (guarded: prints, falls back) | K:test_sim_seam | | under T a made-up recap id reaches `OpenDeathRecapUI` (TS-2) |

### Export

| Row | T | P | S | K | M | Note |
|---|---|---|---|---|---|---|
| E1 modal and CSV window | T | P | S | | | |
| E2 Print to Chat to a channel | **unsafe** | **unsafe** | S (guarded: `[sim]` lines) | K:test_sim_seam | M:SIM-9 | under T the placeholder lines are sent for real (TS-1) |
| E3 secret payload refused | — | — | — | K:test_export | M:COMBAT and EXPORT rows | |

### Markers, visibility, combat, skin

| Row | T | P | S | K | M | Note |
|---|---|---|---|---|---|---|
| MK1 test strip, title word | T | P | n/a | K:test_window_header | M:WIN-40 to 48, WIN-59 | |
| MK2 sim strip | n/a | n/a | S | K:test_window_simstrip | M:SIM-10 | |
| MK3 step panel on every start | n/a | n/a | S | K:test_sim_start_panel | M:SIM-17 | |
| V1 dungeon | — | — | S:dungeon#2 | | M:SIM-8 | |
| V2 raid | — | — | S:raid#2 | | | |
| V3 open world | — | — | S:*#0, S:zone#4 | | M:SIM-8 | |
| V4 arena | — | — | **—** | K:test_visibility | | (TS-7) |
| V5 battleground | — | — | **—** | K:test_visibility | | (TS-7) |
| V6 delve | — | — | **—** | K:test_visibility | M:VIS-4 | the world's `IsInDelve` always answers false (TS-7) |
| V7 scenario | — | — | **—** | K:test_visibility | M:VIS-4 | (TS-7) |
| V8 *Hide when solo* | — | — | S:*#0 to #1 | | | |
| V9 combat rules | — | — | S:*fight steps | | | |
| V10 player-state rules | n/a | n/a | n/a | K:test_visibility | M:VIS-6 | they read the real character (PURE members and `_G`), which a simulation must not fake |
| V11 test mode overrides context | T | P | n/a | K:test_visibility | M:VIS-12 | |
| C1 secret cells, text, header | n/a | n/a | n/a | K (with secrets, inventory §1.5) | M:COMBAT-3 | |
| C2 identity mode | n/a | n/a | n/a | K:test_aggregator_identity (secrets) | M:COMBAT rows | |
| C3 Targets absent mid-pull | n/a | n/a | n/a | K:test_targets (secrets) | M:COMBAT-22 | |
| C4 test mode and combat | n/a | n/a | n/a | K:test_windowmanager, test_window_lifecycle | M:STATE-10, STATE-11, WIN-45 | |
| C5 sim and real combat | n/a | n/a | n/a | K:test_sim_session | M:SIM-2, SIM-3 | |
| C6 simulated combat edge | n/a | n/a | S:*fight steps | K:test_sim_drivers | M:SIM-14 | |
| SK1 the picker's preview | T | P | n/a | K:test_skin_picker | M:SKIN-50 | |

In the C rows, `n/a` in T, P and S is the mode's own rule: both end or refuse in combat. Each has
a case with secrets, so each is marked K rather than `—` (the command's §1.5).

## Totals

70 rows, one client (Retail):

| Covered by T, P or S | K only | `—` or wrong | n/a |
|---|---|---|---|
| 48 | 15 | 6 | 1 |

- **Covered (48):** G1 to G3, G5, G6, G8 to G10, G12, G14, G17, G18, G20 to G27; H1 to H6; TP1 to
  TP4, TP7, TP8; D1, D2, D4; E1, E2; MK1 to MK3; V1 to V3, V8, V9, V11; C6; SK1. D4 and E2 are
  covered by the simulator and **unsafe** under test mode (TS-1, TS-2).
- **K only (15):** G4, G7, G11, G15, G16, G19, G28; TP6; E3; V10; C1 to C5.
- **`—` or wrong (6):** TP5; D3; V4 to V7.
- **n/a (1):** G13.

### Event-driven features with no scenario step

| Feature | The step that would exercise it, or why not |
|---|---|
| 5. A member leaving keeps their Overall row | `D.Disband` exists (`modules/SimDrivers.lua`) and no scenario calls it: a `leave` step after a fight would play it (TS-16) |
| 8. The restriction turning on (identity mode) | not by a scenario: `core/Secrets.lua` reads the restriction and the secret checks from `_G`, so the seam cannot answer them, and plain numbers under a pretended restriction would prove nothing a secret case does not (TS-18) |
| 10. A Feign Death not counted | not by a scenario: `modules/Feign.lua` keys on a cast by the real player's GUID; the sim's people cast nothing. Covered by `tests/test_feign.lua` with secrets |
| 11. A pet swap re-folding | could be a step (`UNIT_PET` with a renamed pet); judged not worth a scenario: `tests/test_roster.lua` and GRID-18 cover it |
| 12. A spec change moving a role color | not by a scenario: the role is the real player's live spec (`GetSpecializationRole` is PURE) |
| 13. A profile change stopping a session | not a scenario's job: the stop is the session ending; `tests/test_sim_session.lua` covers it |

Features 1 to 4, 6, 7 and 9 each have a step (inventory group C).

## The standards check

Against standard v2.128.0 as fetched. **C** compliant, **F** a finding (its fix-list row named).

### preview-mode, the test mode

| Rule | Result | Evidence |
|---|---|---|
| A positionable display ships a test mode, independent of the lock, session-only, ended by combat, refused in it | C | `WindowManager:SetTestMode` refuses in combat; `EndTestModeForCombat`; `NS.State.testMode`; `WindowProto:IsTest` reads the flag alone |
| The Master-controls *Test mode* row (options-ui-§15) | C | `["state.testMode"]` in `settings/Schema_Compose.lua`; `tests/test_sim_checkbox.lua` places *Sim mode* after it |
| A text marker on every display, in every layout that shows placeholder data | C | the strip under the title (`PlaceTestStrip`), kept when the header hides, the title word while minimized (`modules/Window_Header.lua`); `tests/test_window_simstrip.lua`; WIN-41, 44, 47, 48 |
| *Where the strip sits*: the library's `TestStrip`, docked under the title bar (anti-pattern #118) | C | `W.TestStrip` with the library's docking (`modules/Window_Frame.lua`); WIN-59 |
| One marker per mode on screen (anti-pattern #97 for a missing one) | C | the title word only while the strip is not shown and no simulation runs |
| The launcher's *Test mode* entry drives the same handler (launcher-§2) | C | `toggleTestMode` in `core/LauncherSetup.lua` |
| The skin picker enters test mode (skinning-§10) | C | `core/SkinSetup.lua` `PREVIEW`, `keepShown = false`; SKIN-50 |
| The same render path as live data (SHOULD) | C | substitution at `modules/Provider.lua` only; `tests/test_aggregator_preview.lua` "the render path stays one path" |
| Cleared by its own switch, combat or *Reset all settings*, not by re-locking | C | as above; PANEL's General Defaults row |

### events-frames-taint-§11, sends under test mode

| Rule | Result | Evidence |
|---|---|---|
| An addon that sends **MUST** print instead of sending under test mode; conformance: "under test mode the line is printed and the sender is never called" | **F (TS-1)** | `Export.Send` (`modules/Export.lua`) resolves `NS.Compat.ChatSender()` and sends with no test-mode branch; `Compat.ChatSender` (`core/Compat.lua`) has none either; no case in `tests/test_export.lua` runs a send under test mode |
| The same under the simulator | C | `ChatSender` is GUARDED (`core/SimSetup.lua`); `tests/test_sim_seam.lua`; SIM-9 |

### preview-mode, the simulator

| Rule | Result | Evidence |
|---|---|---|
| Built on `LibKa0s-Sim-1.0` (first shipped after v1.75.0) | C | `Sim:NewSeam`, `Lib:New` |
| Every client read and outward action through `NS.Compat`; the seam straight after the Compat files; `seam:Unwrapped()` asserted empty | C | the TOC slot and its LOAD-BEARING comment; `tests/test_sim_seam.lua` "Unwrapped() is EMPTY" and the TOC case |
| Refuses while stood down, in test mode, in combat, in an instance, in a group, on every surface | C | `CHECKS` in `modules/Sim.lua`; `tests/test_sim_session.lua`'s refusal loop; SIM-2 |
| Sends nothing, acts on no real player, writes no SavedVariables | C | GUARDED `ChatSender`, `ResetAllCombatSessions`, `OpenDeathRecap`; the byte-identical snapshot case; SIM-4, SIM-9 |
| Leaves the addon as it was at stop | C | seven `STOP_STEPS`; every timer is `sim:After` (`modules/SimDrivers.lua`) |
| The step panel marks the session, shown on every start (anti-pattern #126) | C | the library's start shows it (LibKa0s v1.113.0 and later); `tests/test_sim_start_panel.lua`; SIM-17 |
| The sim strip on every window drawing simulated data | C | `self.simStrip`, `kind = "sim"`; SIM-10 |
| A host whose session no window strip marks pins the panel (`close = false`) | C as written | the windows carry the strip, so the panel keeps its close mark. When the simulated world hides every window (SIM-8's open-world step hides a window set to hide there) and the player closes the panel, nothing marks the session; BankLedger's gap row already records the standard's silence on this |
| Three surfaces onto one handler and the Master-controls *Sim mode* checkbox (anti-pattern #112) | C | `NS.ToggleSim` behind the verb, the launcher's `toggleSim` and the row; `tests/test_sim_checkbox.lua` |
| Host members off the library instance | C | `NS.SimHost`, `session.mm`, `session.mmPins` |

The Sim API document's H7 and C.11 still say the simulator is slash-only and that the step delay
is never a schema row; the standard (v2.99.0) and the owner's R3-SIM ruling overtook both. KickCD's
and BankLedger's gap rows already carry it, so it is not repeated here.

### preview-mode, the sample characters

| Rule | Result | Evidence |
|---|---|---|
| Rules 1 to 5 for every sample identity | C | the library's rows; bare names in the grid, no realm in the world |
| Rule 6: every named person from the library (binds at the re-vendor of LibKa0s v1.113.0; vendored v1.129.0; anti-pattern #128) | C | `Sim.Sample` and `Sim.SampleCrowd` in `modules/Aggregator_Preview.lua` and `modules/SimWorld.lua`; `tests/test_sample_names.lua`'s literal scan |
| Library absent: no named person of the addon's own | C | `FALLBACK_CLASSES` names rows by class; the world's crowd is empty |
| The suite asserts no `Sample…`/`Mock…` person literal outside `tests/` (SHOULD) | C | `tests/test_sample_names.lua`, with a falsifiability case |

### preview-mode, *Kept current at every release*, in depth

| Count | Result | Evidence |
|---|---|---|
| **Coverage** | F (TS-5, TS-6, TS-7) | the matrix: the Targets section, the *ago* label and four visibility contexts are drawn by no data set or step |
| **Currency** | **F (TS-3)**; unverified (TS-14) | the simulator's zones and bosses are The War Within content at a Midnight `## Interface:`; spell ids cannot be checked offline |
| **Fidelity** | **F (TS-4)** | `TestSourceDetail`'s `name` and `spellIcon` have no reader (`addSpellLine` and the drill-down name a spell off its id through `Compat.GetSpellInfo`); the test recap's literal *Immolation* names spell 348, which the client calls *Immolate*. Every option a data set or step sets is still in the schema; every control a step drives exists; every scenario plays to its end headless (`tests/test_sim_e2e.lua`) |
| The answer recorded at release | — | no release record yet carries `## Preview and simulation data`; the next `/dev-copilot:bump-version` asks it, and this bundle is its evidence |

### Neighbors

| Rule | Result | Evidence |
|---|---|---|
| slash-commands: `test` and `sim` rows; `sim` refused while disabled | C | `settings/Slash.lua` (`sim` is not in `liveVerbs`) |
| savedvariables: session-only stores | C | `NS.State.testMode`; the sim's world and panel position; the pin snapshot |
| localization: labels through `L`, names never | C | scenario and step labels in `locales/enUS.lua`; sample names never pass `L`. The world's English class names (`CLASSES[...].name`, answered by the simulated `UnitClass`) are addon data drawn nowhere a non-English client would read them differently from a live English one; the addon ships English only |
| testing-§12, a test that cannot fail | F (TS-1) | no case can catch a test-mode send |
| documentation: the re-look's record | owed in Phase 2 | `docs/test-sim/` is not yet in `docs/ARCHITECTURE.md`'s `## Documentation map` |

### Something no rule names

The test-mode death recap hand-off (TS-2) passes a made-up recap id to Blizzard's recap UI. No
clause of preview-mode or events-frames-taint-§11 covers a placeholder reaching a client action
other than chat. The simulator guards the same member for the same reason. A gap row records it.
