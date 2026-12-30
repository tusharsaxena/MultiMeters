# Test and sim mode re-look, 2026-12-30: the fix list

The ids continue the earlier bundles' (TS-31 was the last). Approved by the owner's standing ruling of
2026-12-28 for `release` runs: every row that data, scenarios, suites, smoke rows and docs can close.

## P1: wrong or unsafe

None. 2026-12-26's TS-30 (the Export window's missing marker) was fixed by `ae039b3`.

## P2: a player-visible gap

| ID | Gap | Fix | Files | Test that pins it | Smoke |
|---|---|---|---|---|---|
| TS-32 (was TS-11, 2026-12-09) | A delve companion's row and an unowned guardian's row (G15, G16) could be seen only live | A `delve` scenario: solo in The Shadow Enclave, one pull with both beside the player, then Insights | `modules/SimWorld.lua`, `SimDrivers.lua`, `SimScenario.lua`, `locales/enUS.lua` | `tests/test_sim_world.lua`, "helpers fight as sources of their own and leave the seeded numbers alone"; `tests/test_sim_e2e.lua`, `delve` by step and by run | SIM-27 |
| TS-33 (was TS-12, 2026-12-09) | No mode drew a total in the billions or a length in hours (G19), the widest text a column holds | A `night` scenario: a twenty-player raid, one 4:12:00 segment, then Insights | `modules/SimScenario.lua`, `locales/enUS.lua` | `tests/test_sim_e2e.lua`, `night` by step and by run | SIM-28 |

## P3: depth

| ID | Gap | Fix |
|---|---|---|
| TS-34 | Comments in the sample data and the currency case named the 12.0.5 build | Comments only: they name 12.1.7.71586, the build this run checked. This was a side finding of 2026-12-16 and 2026-12-26 |

## Left for later

Nothing new. **TS-18 (2026-12-09)**, the restricted mid-pull view, stays declined: plain numbers under a
pretended restriction would prove nothing the secret cases do not. Its evidence has not changed, so it is not
asked again.

## Side findings, reported and left alone

- Leaving test mode drops the strip before the window's fade-out (carried from 2026-12-16).

## Upstream items

None from this run. The simulator's `size nil` start line is already asked by the debug step.

## Trade-offs, and the choice made

| Trade-off | Choice | Why |
|---|---|---|
| Test-mode rows or a scenario | Scenarios | Two more rows would overflow the ten-row grid at its default size, and billions would hide the ordinary widths a player lays columns out against |
| A new scenario or a longer old one | New | The six existing scenarios keep their steps, so their signed-off smoke rows stand |
| Seeded or fixed numbers for the companion | Fixed | A draw from the world's generator would move everyone else's numbers |
| Test churn | Four cases reworded or recounted, five added | The scenario list, the fight counts and the current-content list name what they hold |
