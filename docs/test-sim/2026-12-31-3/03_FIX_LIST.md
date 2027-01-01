# Test and sim mode re-look, 2026-12-31, third run: the fix list

Nothing to fix in the test and sim data, the scenarios or their suites. One P1 row needs a change to the addon's
code, so this step does not build it.

## P1: wrong or unsafe

| ID | Gap | Fix | Files | Test that pins it | Smoke |
|---|---|---|---|---|---|
| TS-36 | N9: Test mode on, the addon off, combat starts, `/mm enable`: the windows come back with invented people and numbers in a real fight, under the test strip. The same after a performance capture released mid-fight | **Left for later**, below | `core/LifecycleSetup.lua` | With the fix | With the fix |

## Left for later

- **TS-36** is the audit's **MM-A-53** (`docs/audits/2026-12-31-3/`), the same finding with the same fix. It
  changes what the addon does, which this step may not do. MM-A-53 is already in the attempt file as an open question
  that blocks the release, and a yes sends it to the `fixes` step, so it is not asked a second time. The code was read
  again here and still behaves as the audit describes: `standUp` never asks about combat, and
  `WindowManager:EndTestModeForCombat` is called at the start of combat only.
- **TS-18 (2026-12-09)**, the restricted mid-pull view, stays declined for the reason given there. Its evidence has
  not changed, so it is not asked again.

## Side findings, reported and left alone

- Leaving test mode drops the strip before the window's fade-out (carried from 2026-12-16).

## Upstream items

None.
