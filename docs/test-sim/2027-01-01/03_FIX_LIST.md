# Test and sim mode re-look, 2027-01-01: the fix list

Nothing to fix in the test and sim data, the scenarios or their suites. One smoke row to correct.

## P3: depth

| ID | Gap | Fix | Files | Test that pins it | Smoke |
|---|---|---|---|---|---|
| TS-37 | N11: INSIGHTS-11 says the title beside the strip "reads just **Insights**". It reads *Multi Meters · Insights* since MM-A-52, so a correct window would fail the check | Smoke: name the new title and drop the old result | `docs/smoke-tests.md` | None new: the strip case in `tests/test_insights.lua` already asserts the new title | INSIGHTS-11, re-opened |

## Closed since the last re-look

- **TS-36 (2026-12-31, third run), a P1**, test mode coming back in the middle of a fight: built as MM-A-53 in `a68ca82`.
  STATE-15 is its smoke row.

## Left for later

Nothing new. **TS-18 (2026-12-09)**, the restricted mid-pull view, stays declined for the reason given there. Its
evidence has not changed, so it is not asked again.

## Side findings, reported and left alone

- Leaving test mode drops the strip before the window's fade-out (carried from 2026-12-16).
- The log says `[Test] off` without naming the fight when a stand-up ends test mode. It is DC-1 in
  `docs/debug-coverage/2027-01-01/`, recorded there.

## Upstream items

None.
