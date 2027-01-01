# Test and sim mode re-look, 2026-12-31: the fix list

The ids continue the earlier bundles' (TS-34 was the last). Approved by the owner's standing ruling of
2026-12-28 for `release` runs: every row that data, scenarios, suites, smoke rows and docs can close.

## P1: wrong or unsafe

None.

## P2: a player-visible gap

| ID | Gap | Fix | Files | Test that pins it | Smoke |
|---|---|---|---|---|---|
| TS-35 | Maximum deaths ships at 12 and no mode drew a cell with more than three deaths, so the cap, its 0 and a deaths breakdown longer than the window could be seen only live (N4, D5). TIP-47 checked the cap where it could not show | In the `night` scenario one damage dealer dies 15 times over the evening and is raised each time, each death stamped at its own time | `modules/SimWorld.lua`, `SimDrivers.lua`, `SimScenario.lua` | `tests/test_sim_drivers.lua`, "a raised death leaves its mate fighting, each at its own time of the evening"; `tests/test_sim_e2e.lua`, `night` by step and by run | SIM-29; TIP-47 reworded |

## P3: depth

None.

## Left for later

Nothing new. **TS-18 (2026-12-09)**, the restricted mid-pull view, stays declined for the reason given there. Its
evidence has not changed, so it is not asked again.

## Side findings, reported and left alone

- Leaving test mode drops the strip before the window's fade-out (carried from 2026-12-16).
- `lua tests/perf.lua` reads 249219 bytes for `windowsTab_frame2`, inside its ceiling of 254200, in every run made
  here, at `16f402c` too. The 254307 behind the question `PERF:ceiling:windowsTab_frame2` did not come back.

## Upstream items

None.

## Trade-offs, and the choice made

| Trade-off | Choice | Why |
|---|---|---|
| Test mode or a scenario | The scenario | Fifteen deaths on a ten-row sample would make the ordinary grid look wrong, and would move recap ids that signed-off rows rest on |
| A new scenario or an old one | `night` | It already stands for a whole evening, and its smoke row has not been run |
| Deaths stamped now or spread out | Spread out | The ticks are half a second apart, so stamping them now would give pairs of deaths one clock time |
| Test churn | One case added, two changed | `night` had asserted no deaths; the fight table names its death ticks |
