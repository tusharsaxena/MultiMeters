# Test and sim mode re-look, 2026-12-31: the inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `16f402c`. A whole-addon look.
What has not moved since an earlier inventory (2026-12-09 to 2026-12-30) is cited there, not repeated.

## What changed since the last re-look

`git log 66aad73..HEAD` on `core/ modules/ settings/ locales/ defaults/ libs/`:

| Commit | Player-visible change | Reaches test or sim mode? |
|---|---|---|
| `13129e3` | Column spacing (px), 0 to 10 | Yes: the same grid draws both modes' rows |
| `b8ec4c1` | Show tooltips; Maximum deaths (0 = all), 12 as shipped | Yes: the same tooltips |
| `917b6e8` | Insights window scale | Yes: the same window |
| `b487be0` MM-A-48 | The settings gear on Insights | Yes: the same window |
| `7f4c4b7` MM-A-44 | One refusal line for a performance capture, on every surface | The two modes' starts refuse with it |
| `92659ae` to `98f1c37` | Debug log lines, a shorter diagnostics report | Log only. `modules/Sim.lua`'s stop line changed |
| `7db2c25`, the settings wording commits, `0f50eb8` | Timers on handles; tooltips, labels and gray rows; a dead export removed | No |
| `288c4cc`, `662b2d4`, `5b07ab9` | LibKa0s v1.151.1 and the save box on Window name | No. `Sim.lua`, the step panel, the strips and the sample people are unchanged since v1.150.0 |

`modules/SimWorld.lua`, `SimDrivers.lua`, `SimScenario.lua` and `Aggregator_Preview.lua` had no change since `66aad73`.

## Inputs read

| Input | What was read |
|---|---|
| The standard | `STANDARDS.md` **v2.153.1**, the sibling checkout, clean, HEAD `2a41941` equal to `git ls-remote origin master`. That is the commit the 2026-12-30 re-look read, so its reading of `preview-mode` stands and the sections were not read again |
| The Sim document | LibKa0s v1.151.1: `Sim.lua` is still minor 9 |
| Deviations | `docs/ARCHITECTURE.md`, `## Documented deviations`: no row about test mode or the simulator |
| Last release answer | `docs/automated-tests/20261226-134104/ANALYSIS.md`: **Refreshed** |
| Clients | `roster_clients.py MultiMeters` prints `retail`: one column per source |

## 1.1 What the addon draws: the rows this re-look adds

| Row | State | Source |
|---|---|---|
| N2 | Column spacing at 0, 2 and 10 | `modules/Window.lua` `columnLayout` |
| N3 | Show tooltips off | `modules/Tooltip.lua` `openTooltip` |
| N4 | A Deaths tooltip with more deaths than Maximum deaths, 12 as shipped, and 0 for all | `modules/Tooltip_Builders.lua` `addDeathList` |
| N5 | Insights at a scale of its own | `modules/Insights_View.lua` `View.ApplyScale` |
| N6 | The settings gear on Insights | the same, `openSettings` |
| N7 | A mode's start refused during a performance capture | `core/LifecycleSetup.lua` `NS.StandDownRefusal` |
| D5 | A deaths breakdown longer than the window | `modules/DrillDown.lua` `deathRows` |

## 1.2 The inventory of test and sim data

- **A. Test mode.** Unchanged: ten deterministic rows, up to **three** deaths each, `PREVIEW_SCALE.Deaths`.
- **B. The unlock preview.** None; the explicit test mode is the preview.
- **C. The simulator.** Eight scenarios. No member dies more than once in any of them, so no Deaths cell passes 2.
- **D. One-shot previews.** The skin picker's, unchanged.
- **E. Sample people.** The library's `Sample`, `SampleCrowd` and `SampleYouAs` only.
- **F. Suites.** New since: Maximum deaths (`tests/test_tooltip_deaths.lua`), Show tooltips
  (`tests/test_tooltip_builders.lua`), Column spacing (`tests/test_window_layout.lua`), Insights scale
  (`tests/test_insights.lua`), the gear (`tests/test_header_buttons.lua`), the refusals (`tests/test_disabled.lua`).
- **G. Smoke rows.** SIM-27 and SIM-28 not run yet. TIP-47 checked the 12-line cap in test mode, where no cell has
  more than three deaths, so it could not have failed.
- **H. Docs.** As on 2026-12-30.

## 1.4 Currency

`## Interface: 120107`. The newest Retail build on wago.tools is still **12.1.7.71586**, the one every id was read
at on 2026-12-30, and no id was added since. Current.

## 1.5 Secret values and combat

Unchanged. Neither mode can show a restricted pull; the secret paths are covered by the headless cases and the
COMBAT smoke rows.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings, 0 errors in 214 files. `lua tests/run.lua --jobs 4`: 2946 passed, 0 failed,
1 skipped. Green.
