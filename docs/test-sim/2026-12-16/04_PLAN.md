# Test and sim mode re-look, 2026-12-16: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, all three rows (TS-27 to TS-29).** The owner's instruction of 2026-12-16, *"update
test/sim mode data (we'll be releasing changes soon) for all addons that support it"*, as the run lead
recorded it in 03_FIX_LIST.md's *Owner approval*: every P1 row, and every P2 or P3 row that closes a gap
on a feature changed since `2.0.0-release`. The owner reviews this bundle and the smoke rows before
merge, and can reverse any call below.

| Row | Recommendation | Answer |
|---|---|---|
| TS-27 (P1) | Fix: `P.close = "session"` | Take it |
| TS-28 (P3) | Fix: a `tests/test_fade.lua` case and WIN-67 | Take it |
| TS-29 (P3) | Fix: a `tests/test_window_header.lua` case, no new smoke row | Take it |

## Claude's calls

03_FIX_LIST.md's *Claude's calls* stand. Calls made during execution are added here as each row lands.

- **Commit ids.** The run's id is `TS2`, so each fix commits as `TS2-<n>` and names its row: TS2-1 is
  TS-27, TS2-2 is TS-28, TS2-3 is TS-29.
- **TS-27: the docs that described the mid-run close move with it.** `docs/scope.md`,
  `docs/slash-dispatch.md`'s `sim` row and `docs/ARCHITECTURE.md`'s *What `/mm sim` does not simulate*
  say the panel is pinned while a session runs. That last bullet still said a minimized window shows no
  sim marker, which TS-21 made untrue on 2026-12-14; it now names the SIM word as well.
- **TS-28: a turn-off by hand under Never does not fade the windows out.** The fix list expected
  `SetTestMode(false)` to start a fade-out. It does not: the manual turn-off's Show (leaving test mode is
  not closing the window, `modules/WindowManager.lua`'s `applyTestMode`) reverses the fade-out the
  `TEST_MODE_CHANGED` re-check starts, so the window stays up until the next visibility re-check, which
  General visibility *Never* then answers with a fade-out (`UNFORCEABLE` in `modules/Window_Placement.lua`).
  The case pins that as it is, and the fade-out is pinned on combat ending test mode, which takes no Show.
  WIN-67 says so. Raised for the owner's eye, not changed: the keep-shown rule is documented and older
  than this run.
- **TS-28: three cases, not one.** Test mode on and combat's end; the turn-off by hand; the `contexts`
  arena step and the next. Each was seen red in a scratch copy of the repo, never in it: a
  `RefreshVisibility` that showed and hid the frame directly turned the first and third red, and a
  turn-off whose Show bypassed the fader turned the second red.
- **TS-29: one case for both words.** The case checks the three alignments and a rename once under test
  mode (the header suite's `scene()`) and once in a session (an injected one-step scenario), so the SIM
  half the fix list named is pinned too. Seen red in a scratch copy whose `PlaceFoldMarker` ignored the
  title's justify. `tests/test_window_header.lua` is now 1486 lines, 14 under the cap: its next case
  should go in a peeled suite.

## Result

All three rows landed, each test first and seen red, each gated at 0 warnings / 0 errors and 0 failed
(Retail, the only client). Final gate: `ka0s-bounded luacheck .` 0 / 0 in 209 files;
`ka0s-bounded lua tests/run.lua --jobs auto` 2834 passed, 0 failed, 1 skipped (2829 at the baseline).
Smoke owed, every Result blank: SIM-26 and WIN-67; SIM-16 re-opened, SIM-17 (unsigned) reworded.

## Left for later

Nothing of this list. The 2026-12-09 carry-overs (TS-11, TS-12 deferred; TS-18 declined) stay as that
bundle left them. Side findings 1 and 2 of 03_FIX_LIST.md, and TS-28's call on the turn-off by hand
under *Never*, are left for the owner.

## Gate

Retail only (`roster_clients.py MultiMeters` prints `retail`). Baseline on `2308a9a`:
`ka0s-bounded luacheck .` 0 warnings / 0 errors in 209 files; `ka0s-bounded lua tests/run.lua --jobs auto`
2829 passed, 0 failed, 1 skipped.

## Ledger

| ID | Priority | Fix | Status | Commit |
|---|---|---|---|---|
| TS-27 | P1 | The step panel is pinned while a session runs (`P.close = "session"`); SIM-26, SIM-16 re-opened, SIM-17 reworded | Done | 3427573 |
| TS-28 | P3 | Test mode's and a session's fades pinned with the fader live; WIN-67 | Done | 9bb494d |
| TS-29 | P3 | The folded mode word's placement by alignment and after a rename pinned | Done | TS2-3 (this commit) |
