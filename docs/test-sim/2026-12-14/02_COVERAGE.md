# Test and sim mode re-look, 2026-12-14: coverage and the standards check

Rows are `01_INVENTORY.md` §1.1's focus rows. Columns: **T** test mode (its one data set; the skin
picker's preview is test mode entered by the picker and draws the same, so it has no column of its
own here), **S** a scenario step (`#n` is the step), **K** a headless case only, **M** a smoke row.
There is no **U** column: unlocking is not a preview here. Clients is `retail`, one column per source.

A row is **covered** when T or S draws it; **K-only** when only a case (and perhaps a smoke row)
reaches it; **—** when nothing does; **n/a** with its reason.

## The matrix

### Row animations

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| A1 rank slide, GUID key | — | S:raid#3, S:dungeon#4 (after a death only) | K:test_row_anim "a re-rank slides each row…" | M:GRID-39 | Only a death re-ranks: rates are constant per fight. No rise in rank without a death. |
| A2 slide with growth Up | — | S (as A1) | K "both growth directions" | M:GRID-39 | |
| A3 retargeted mid-flight | — | — | K "caught mid-flight is RETARGETED" | — | A sim tick is 0.5 s and a slide at most 0.2 s, so no scenario lands mid-flight. An edge path: a case is the right cover. |
| A4 identity key mid-pull | n/a | n/a | K (secret GUID) | M:GRID-40 | Neither mode can be in combat; the restriction is not simulated (2026-12-09 TS-18, declined) |
| A5 duplicate class and spec | n/a | n/a | K | M:GRID-40 | as A4 |
| A6 arrivals into an empty grid | — | S:dungeon#3, S:raid#3, S:wipe#5 | K | M:GRID-41 | |
| A7 one arrival into a drawn list | — | — | K "an arrival fades in…" | M:GRID-41 (expects it) | **Gap.** No step adds a mate to a list already drawn. |
| A8 one leaver, rows glide up | — | S:zone#7 (at the pull after the leave) | K | M:GRID-41 | GRID-41's wording puts it at the leave |
| A9 every row leaves | — | S:wipe#4 | K | — | |
| A10 ghost takes no mouse | — | S (as A8) | K | M:GRID-41 | |
| A11 change pulse | — | S:every fight tick, with Flash on | K | M:GRID-43 | |
| A12 pulse off in combat | n/a | n/a | K (secrets) | M:GRID-43 | as A4 |
| A13 no animation across an edge | — | — | K "a pass is animated only against a compatible one" | M:GRID-39, GRID-40 | Gating logic, not a look; a case is the right cover |
| A14 each switch alone | — | S (any fight) | K | M:GRID-42 | |
| A15 stops on hide, stand-down, minimize | — | S (GRID-44 runs it mid-sim) | K | M:GRID-44 | |
| A16 the animations in test mode | — (static by contract) | | | | **Gap by design.** The placeholder never changes, so nothing can move. Preview-mode's *Coverage* lets a scenario draw it, and asks the setting to name that scenario. None is named today. |

### Insights

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| I1 opens from the segment menu | T | S (the menu works mid-session) | K | M:INSIGHTS-1 | |
| I2 `/mm insights [window]` | T | S | K | M:INSIGHTS-2 | |
| I3 the eight cards | T | S:dungeon#5 | K | M:INSIGHTS-3 | |
| I4 Overall beside a segment | T (repeats the segment's figures) | S:dungeon#5 (trash + boss) | K | M:INSIGHTS-4 | Under T, Overall is the same ten rows at the same 212 s |
| I5 Overall picked | T | S:dungeon#5 | K | M:INSIGHTS-4 | |
| I6 shares, five | — | S:dungeon#5 | K | M:INSIGHTS-5 | |
| I7 shares, ten | T | — | | | |
| I8 shares, twenty; a page that scrolls | — | — | — | — | **Gap.** The raid scenario has no Insights step |
| I9 utility vs output | T | S:dungeon#5 | K | M:INSIGHTS-5 | |
| I10 avoidable by player, hover | T | S:dungeon#5 | K | M:INSIGHTS-5 | |
| I11 the group's avoidable spells | T | S:dungeon#5 | K | M:INSIGHTS-5 | |
| I12 deaths, one | — | S:dungeon#5 | K | M:INSIGHTS-8 | |
| I13 deaths, several per player | T | — | K | M:INSIGHTS-5 | |
| I14 deaths, a wipe | — | — | — | — | **Gap.** The wipe scenario has no Insights step |
| I15 the empty segment | — | — | — | M:INSIGHTS-7 | **Gap.** Neither mode opens it on an empty segment |
| I16 *Available after combat* | n/a (test mode ends at combat) | — | K (restricted) | M:INSIGHTS-6 | **Gap.** A simulated pull draws live figures mid-fight |
| I17 refills when the pull ends | n/a | — | K | M:INSIGHTS-6, INSIGHTS-10 | **Gap**, as I16 |
| I18 the picker | T (Current, Overall) | S:dungeon#5 (two stored) | K | M:INSIGHTS-7 | |
| I19 class colors | T (ten classes) | S | | | |
| I20 test-mode marker | — | | | | **Gap, P1.** No strip, no word |
| I21 sim marker | | — | | | **Gap, P1** |
| I22 redraw on a test-mode toggle | — | — | | | **Gap, P1.** Stale until a meter message |
| I23 as found at stop | | — | | | **Gap, P1.** Left open, pinned to a simulated id |
| I24 stand-down | n/a | n/a | K | M:INSIGHTS-9 | A mode, not data |
| I25 skins | T | S | K | M:INSIGHTS-9 | |
| I26 no Charts | n/a | n/a | K | | A degraded install |

### Minimize

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| W1 minimized, test mode | T (red word) | | K:test_window_header "…the red title word only when minimized" | M:WIN-62 | |
| W2 minimized, simulation | | — | K:test_window_simstrip "minimized hides it with no title word" (pins the gap) | M:SIM-10 ("no title carries a SIM word") | **Gap, P1** |
| W3 expand brings the strip back | T | S | K | M:WIN-62 | |
| W4 a collapsed window renders nothing | n/a | n/a | K | | Nothing to draw |
| W5 the mark's color through a fold | T | S | K | M:WIN-62 | |

### Title bar

| Row | T | S | K | M | Note |
|---|---|---|---|---|---|
| B1 the bar always draws, test strip under it | T | | K | M:WIN-63 | |
| B2 the sim strip under it | | S (every step) | K | M:SIM-10 | |
| B3 a stored `header.show = false` | n/a | n/a | K | M:WIN-63 | Stored data, not a mode |
| B4 hidden-header layouts | n/a | n/a | | | Retired by TB-MM |

## Totals

| | Rows | Covered (T or S) | K only | — | n/a |
|---|---|---|---|---|---|
| Row animations | 16 | 9 | 2 | 2 | 3 |
| Insights | 26 | 15 | 1 | 9 | 1 |
| Minimize | 5 | 3 | 1 | 1 | 0 |
| Title bar | 4 | 2 | 0 | 0 | 2 |
| **All** | **51** | **29** | **4** | **12** | **6** |

Every count is Retail; there is no Forever column.

## Event-driven features with no scenario step

| # | Feature | The step that would play it, or why not |
|---|---|---|
| E1 | A rise in rank, and a re-rank with nobody dead | A fight in which one damage dealer surges for a few ticks (TS-24) |
| E2 | A mate joins and fades in at their slot | A form step between two pulls, so the next pull draws the newcomer among four drawn rows (TS-24) |
| E5 | Insights fills itself when a pull ends | A pull with Insights open, once a simulated pull gates it (TS-22, TS-23) |
| E6 | Insights goes to *Available after combat* | the same |
| E7 | A reset under an open Insights | The wipe scenario's reset, with Insights opened on the wipe first (TS-23) |

E3 and E4 are played (`zone#7`, `wipe#4`).

## The standards check (v2.132.0)

| Rule | Where it bites | Verdict |
|---|---|---|
| preview-mode, *A test mode MUST say so on the display*, and *Where the strip sits* (a window drawing test or simulated data carries `TestStrip`, amber or cyan, directly under its title bar); anti-pattern #97 | The Insights window draws the placeholder group under test mode and simulated segments in a session, with no strip and no word (I20, I21) | **Not compliant.** TS-19 |
| preview-mode, the same bullet: *A minimized window keeps a marker*, "carries the mode word or a badge in its title bar"; Sim document H8 ("the title bar carries no mode word **while the strip shows**") | A minimized window in a session hides the sim strip and writes no word (`Window_Header.lua:450`, OWNER_SCOPE A of 2026-10-23); no deviation row ratifies it | **Not compliant.** TS-21 |
| preview-mode, *The in-game simulator*: "MUST leave the addon exactly as it was at stop" | The insights step opens a window the stop leaves open, pointed at a simulated session id (I23) | **Not compliant.** TS-20 |
| preview-mode, *Kept current at every release*, **Coverage**: every event-driven feature added since the last release is in a scenario step or the list says why not; a configurable look neither the placeholder nor a scenario draws is uncovered; where only a scenario draws it, the setting's note SHOULD name it | A7, E1, E2 (no step); I8, I14, I15, I16, I17 (no step); A16 (the three animation rows name no scenario) | **Gaps.** TS-22 to TS-25 |
| preview-mode, *Kept current*, **Fidelity** | Every scenario still plays to its end headless (`test_sim_e2e`), the insights step included. No removed option is set by any step: nothing in test or sim data reads `header.show` (TB-MM) | Compliant. The mid-fight Insights redraw (I16) is a fidelity gap in what the session shows rather than a broken step; TS-22 |
| preview-mode, *Kept current*, **Currency** | The batch added no id. Insights names spells off ids checked on 2026-12-09 (TS-14) | Compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Insights reads test recaps through `Provider.GetRecap` (the test branch) and offers no click on a death row | Compliant |
| preview-mode, *Sample characters* rules 1 to 6; anti-pattern #128 | Insights and the animations draw the rows' own names; no new literal | Compliant |
| preview-mode, *the same render path* | Insights reads test mode through the provider's own seam; the animations read the live pass | Compliant |
| preview-mode, *One marker per mode on screen* | Expanded meter windows draw the strip and no word | Compliant (for meter windows); TS-19 and TS-21 must keep it |
| standalone-windows, *The minimize mark* (D3: the title bar is never hideable; companions carry no mark) | The Show title bar row is gone with a v30 migration; Insights, a companion, has no minimize mark | Compliant |
| preview-mode, simulator refusals; Sim H5; anti-patterns #112, #126 | Unchanged since 2026-12-09 | Compliant |
| events-frames-taint-§11, sends under either mode | Insights sends nothing; the animations send nothing | Compliant |
| localization | Every new Insights and animation string is an `L` key; names never are | Compliant |
| testing-§12, a test that cannot fail | `tests/test_window_simstrip.lua:98` asserts the very absence TS-21 removes | Moves with TS-21 |
| documentation, `docs/test-sim/` in the Documentation map | Registered on 2026-12-09 (TS-17) | Compliant |
