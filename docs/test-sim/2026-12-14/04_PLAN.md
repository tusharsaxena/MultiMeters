# Test and sim mode re-look, 2026-12-14: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, all eight rows (TS-19 to TS-26).** The owner's instruction of 2026-12-14, *"add test
mode/sim mode data for all the new features you added"*, as the run lead recorded it in 03_FIX_LIST.md's
*Owner approval*: every P1 row, and every P2 and P3 row that closes a gap on the 2026-12-13 batch's
features (the row animations, the Insights window, minimize, the always-drawn title bar). The owner
reviews this bundle and the smoke rows before merge, and can reverse any call below.

| Row | Recommendation | Answer |
|---|---|---|
| TS-19, TS-20, TS-21 (P1) | Fix | Take all three |
| TS-22, TS-23, TS-24 (P2) | Fix | Take all three |
| TS-25, TS-26 (P3) | Fix | Take both |
| TS-21 shape | Fix (a SIM word), or a `## Documented deviations` row keeping OWNER_SCOPE A | Fix |

## Claude's calls

03_FIX_LIST.md's *Claude's calls* stand. Calls made during execution are added here as each row lands.

- **TS-20: the target goes back in both cases.** The fix list closed a window the session opened and put
  a player's window back on its target. A closed window is put back on its old target too, so the next
  `/mm insights` with no window named does not open on a simulated segment id. The recorder takes the
  `session` argument the library already passes to `Play`.
- **TS-21: the SIM word also marks a load without the Widgets library.** The word follows the TEST MODE
  word's own rule (whenever the strip is not shown), so a session on a degraded install, which builds
  no strip, is marked too; `tests/test_window_simstrip.lua`'s no-Widgets case pinned the old blank title
  and now pins the word. `mm.simWord` follows `sem.info` (0.3, 0.8, 1 under Ka0s Default) and keeps the
  strip's own cyan, 0.35, 0.8, 1, as its Ka0s Default pixel. A session outranks test mode, which a
  session refuses to start under anyway.
- **TS-23: the wipe's step opens Insights on Current, not on the wipe's segment id.** A window pinned to
  the wipe's stored id would read *No data for this segment.* after the reset and then stay empty
  through the re-pull, because the re-pull's segment has a new id. On Current it shows the wipe, the
  empty segment, *Available after combat* and the refill in turn, as the fix list describes. The step
  carries `current = true` and its tip says so (one new tip key); the raid's step keeps the dungeon's
  label and the newest segment.
- **TS-24: the surge is the tank's, 6x then 0.1x, not the lowest damage dealer's 3x.** Meter rows rank
  on running totals, and a four-player group holds only one damage-dealer mate, so a 3x surge on ticks 5
  to 12 passes the others and can never fall back by tick 21. The tank (0.36 to 0.54 of a damage dealer's
  base damage, against 0.8 to 1.2) at 6x on ticks 5 to 8 passes every damage dealer by tick 8 on any seed,
  and at 0.1x from tick 9 falls below at least one again by tick 21; `tests/test_sim_drivers.lua` checks
  both bounds on twelve seeds. The surge spec is `{ from, to, role, factor }` on the first living mate of
  the role (the deaths' rule), with no `rank` field. The join is its own step kind, *A mate joins the
  group* (`D.Join`, the crowd's next person), rather than a second *Form a 5-player group*; the leave is
  the zone scenario's (the group's last mate, here the newcomer). The two later pulls reuse the zone
  scenario's `zoneTrash` fight. This commit also carries TS-23's test-case count, which a shared
  scratch helper missed.
- **TS-26: counts scale, deaths and breakdowns do not.** Interrupts and dispels triple with the damage
  (a longer run kicks more); the Deaths column keeps its rows, because each death's recap id
  (`100 + index * 10 + n`, n under 10) is the drill-down's key. `TestSourceDetail` takes no session
  type and stays as it was: its spells never summed to the row. The length lives in the preview file as
  `Aggregator.TestDuration`, which `Provider.GetSessionDuration` asks under test mode.

## Result

All eight rows landed, each test first and seen red, each gated at 0 warnings / 0 errors and 0 failed
(Retail, the only client). Final gate: `ka0s-bounded luacheck .` 0 / 0 in 208 files;
`ka0s-bounded lua tests/run.lua` 2812 passed, 0 failed, 1 skipped (2801 at the baseline). Smoke owed,
every Result blank: INSIGHTS-11, INSIGHTS-12, SIM-22, SIM-23, SIM-24, SIM-25, and SIM-10 re-opened;
GRID-39, GRID-41, GRID-42 and GRID-43 (unsigned) reworded around `/mm sim start ranks`.

## Left for later

Nothing of this list. The 2026-12-09 carry-overs (TS-11, TS-12 deferred; TS-18 declined) stay as that
bundle left them.

## Gate

Retail only (`roster_clients.py MultiMeters` prints `retail`). Baseline on `d585254`: `ka0s-bounded luacheck .`
0 warnings / 0 errors in 208 files; `ka0s-bounded lua tests/run.lua` 2801 passed, 0 failed, 1 skipped.

## Ledger

| ID | Priority | Fix | Status | Commit |
|---|---|---|---|---|
| TS-19 | P1 | Insights window: amber and cyan strips under its title bar, redrawn on TEST_MODE_CHANGED and SIM_CHANGED | Done | d44b21d |
| TS-20 | P1 | A session's Insights step leaves Insights as it found it at stop | Done | 28679bd |
| TS-21 | P1 | A minimized window says SIM in its title during a session (`mm.simWord`) | Done | 5aaad54 |
| TS-22 | P2 | Insights gates on the player's combat too, so a simulated pull says *Available after combat* | Done | 91450b2 |
| TS-23 | P2 | Insights steps in `raid` and `wipe` | Done | 2da0af0 |
| TS-24 | P2 | New `ranks` scenario: a surge re-rank, a join, a leave | Done | 6eabba9 |
| TS-25 | P3 | The three row-animation descriptions name `/mm sim start ranks` | Done | 143e175 |
| TS-26 | P3 | Test mode's Overall is the same group over a longer run (3x totals, 636 s) | Done | this commit |
