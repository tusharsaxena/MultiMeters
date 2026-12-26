# Test and sim mode re-look, 2026-12-26: the plan and ledger

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from approval on; only the
ledger below moves.

## Approval

The owner asked for every roster addon's test and sim data to be regenerated and said "use your best
judgement for this, dont wait for my approval". The run lead recorded the rulings in
Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`: for MultiMeters, TS-31 taken and
TS-30 Deferred to LibKa0s#171. Branch: the release run's `feat/2026-12-26-release`.

## Rulings

| ID | Ruling | Note |
|---|---|---|
| TS-30 | Deferred to LibKa0s#171 | The Export window and its copy window carry no test or sim strip. The fix needs an `ExportWindow` descriptor field in the library first, then a re-vendor; the gap predates 2.1.0. |
| TS-31 | Taken, done | One case in `tests/test_insights.lua`. |
| TS-11, TS-12, TS-18 (2026-12-09) | Carried | Unchanged, for the reasons 03 gives. |

## Claude's calls

- **TS-31's live marker.** The case checks for Gamma, a live party member, rather than Alpha: the
  placeholder and simulated groups name the local player, so Alpha shows in test mode too.
- **TS-31's session half runs solo.** A session refuses to start in a group, so the second instance
  sets the live segment with no group and the rows are named by their GUIDs.
- **What goes red.** Seen in a scratch copy of the repo (never the working tree). With the mode tag
  removed from `targetKey`, the new case goes red on its test-mode half, and so does the 2026-12-14
  TS-19 strip case ("the open window did not redraw on the placeholder group"), so 03's "pinned by
  nothing" was too strong: TS-19 already held one direction. The new case adds the way back to live
  and the session. With only the session's "s" tag removed it stays green, because a session's start
  and stop also drop the cache through the meter's own reset; its comment says so. It pins what the
  player sees there, not the key alone.

## Smoke rows

None new, none cleared. INSIGHTS-11 already unticks test mode with Insights open and expects the live
redraw; its steps are unchanged, so it keeps its sign-off.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-30 | Deferred (LibKa0s#171) | none |
| TS-31 | done | the TS3-31 commit |
