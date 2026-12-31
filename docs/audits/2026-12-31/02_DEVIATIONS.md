# 02 — Deviations (Ka0s Multi Meters, 2026-12-31)

Measured against v2.153.1. Severity is impact, not rule strength.

| Basis | Total | High | Medium | Low | Info |
|---|---|---|---|---|---|
| **Roots only (headline)** | **11** | 0 | 2 | 5 | 4 |
| Roots and dependents | 12 | 0 | 2 | 6 | 4 |

- **MUST failures:** 6 roots (MM-A-44 and MM-A-50 Medium; MM-A-45, 46, 47 and 48 Low). With the dependent MM-A-44a, 7.
- MM-A-06 fails a SHOULD. MM-A-26, 42, 49 and 51 are observations.

**Verdict: minor deviations.** Two Medium MUSTs are open. One is new, and yesterday's audit missed it.

---

## MM-A-50 *(new)* — Three open windows stay on screen after the addon is turned off

- **Section:** `slash-commands-§7`, *What MUST stand down*: "Every frame the addon owns is hidden, and stays
  hidden" (**MUST**).
- **Grade:** **Medium.** A player can reach it today, by turning the addon off with one of these windows open.
- **What:** the stand-down hides the meter windows, Insights and the skin picker, and leaves these up:

  | Window | What it does while the addon is off |
  |---|---|
  | Export | Still works: **Print to Chat** printed 6 lines of rankings. |
  | Export's copy window | Stays up with its text. |
  | Simulator, opened but not started | Stays up. Its Start button correctly refuses. |

  The same happens under a performance capture's hold.
- **Why:** `standDownExport` only cancels queued chat lines, and `Sim:Stop` does nothing when no session runs.
- **Why the suite is green:** step 5 opens only the meter windows, so nothing asks about these three.
- **Not a finding:** the debug console stays too, because `debug` keeps answering while disabled.
- **Fix:** hide all three in the stand-down, with a case for each.

## MM-A-44 *(recurs)* — A performance capture's hold has no refusal of its own, and two sites give false advice

- **Section:** `slash-commands-§7`, *Which refusal, by hold* (**MUST NOT** print the disabled line under the
  `perf` hold alone; **MUST NOT** re-spell the capture line; one helper for every refusal site).
- **Grade:** **Medium.** Reachable, but only during a capture's suspended arm.
- **What:** `settings/Slash.lua:340` passes `isEnabled` and no `isPerfHeld`. With only the `perf` hold taken:
  `/mm sim start` says the addon is disabled; `/mm insights` says it is turned off; `/mm toggle` uses its own
  words; `test`, `lock`, `window new`, `reset-positions`, `export` and `skin` run as usual.
- **Fix:** pass `isPerfHeld`, and route every refusal site through one helper that reads the holds in order.
- **Owner's answer (2026-12-31):** yes. Not carried out yet.

### MM-A-44a — The suites and docs pin the wrong lines *(derived from MM-A-44)*

- **Section:** `slash-commands-§7`, conformance steps 7 and 8 (**MUST**). **Grade:** Low.
- **What:** `tests/test_disabled.lua:1093` and `tests/test_launchersetup.lua:417` pin the addon's own wording, and
  `docs/slash-dispatch.md:206` and `docs/disabled-state.md:56` describe it.

## MM-A-45 *(recurs)* — Two one-frame timers cannot be canceled at stand-down

- **Section:** `slash-commands-§7`, *What MUST stand down* (**MUST**: a feature-path callback that can fire
  after a stand-down is armed on a cancelable timer). **Grade:** Low; neither callback does anything while stood down.
- **What:** `C_Timer.After(0, …)` at `core/MultiMeters.lua:440` and `modules/Insights_View.lua:600`.
- **Not a finding:** `settings/OptionsSetup.lua:271` throttles a settings drag, which the rule exempts.
- **Owner's answer:** yes. Not carried out yet.

## MM-A-46 *(recurs)* — Two conformance steps check less than the rule asks

- **Section:** `slash-commands-§7`, *The conformance test every addon ships*, steps 8 and 9 (**MUST**).
  **Grade:** Low; the behavior is right.
- **What:** `tests/test_disabled.lua:754` leaves out *Sim mode*; `:830` checks that nothing is missing after
  re-enable, and not that nothing is extra.
- **Owner's answer:** yes. Not carried out yet.

## MM-A-47 *(recurs)* — `docs/pre-release-checklist/` has no row in the Documentation map

- **Section:** `documentation-§3`, *`## Documentation map`* (**MUST**). **Grade:** Low; documentation.
- **What:** the store now holds 12 tracked files and `docs/ARCHITECTURE.md` never names it.
- **Owner's answer:** yes. Not carried out yet.

## MM-A-48 *(recurs)* — The Insights window is built as a companion but outlives its owner

- **Section:** `standalone-windows`, *A companion window carries no settings mark*, and *Settings is on every
  window but a companion* (**MUST**). **Grade:** Low; the player loses a shortcut, nothing more.
- **What:** `modules/Insights_View.lua:200` passes `companion = true`. With every meter window hidden, Insights stays up.
- **Owner's answer:** Option A, give it the settings gear. Not carried out yet.

## MM-A-06 *(recurs)* — `docs/ARCHITECTURE.md` is 544 lines

- **Section:** `documentation-§3`, the hub (**SHOULD** stay under about 400 lines). **Grade:** Low.
- **Owner's answer:** not now.

## Observations *(Info)*

- **MM-A-51 *(new)*** — Ten live files cite `options-ui-§36` (the save box). The published standard, v2.153.1, ends
  at `options-ui-§35`, so the citation leads nowhere until the version that adds §36 is published. Nothing is owed here.
- **MM-A-49 *(recurs)*** — Five code comments say "twenty-one" game events; the addon registers twenty-two.
- **MM-A-42 *(recurs)*** — `NS.DebugSteady` (`core/DebugLogSetup.lua:178`) stays, with its reason written down.
- **MM-A-26 *(recurs)*** — The newest automated-test bundle, `20261226-134104`, is 37 commits behind HEAD. The next
  release run replaces it.

---

## Closed since 2026-12-30

None. No fix from that audit has been carried out yet.
