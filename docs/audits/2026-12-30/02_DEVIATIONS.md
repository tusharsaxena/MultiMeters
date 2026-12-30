# 02 — Deviations (Ka0s Multi Meters, 2026-12-30)

Measured against v2.153.1. Severity is impact, not rule strength.

| Basis | Total | High | Medium | Low | Info |
|---|---|---|---|---|---|
| **Roots only (headline)** | **9** | 0 | 1 | 5 | 3 |
| Roots and dependents | 10 | 0 | 1 | 6 | 3 |

- **MUST failures:** 5 roots (MM-A-44 Medium; MM-A-45, 46, 47 and 48 Low). With the dependent MM-A-44a, 6.
- MM-A-06 fails a SHOULD. MM-A-26, MM-A-42 and MM-A-49 are observations.

**Verdict: minor deviations.** One Medium MUST is open.

---

## MM-A-44 *(new)* — A performance capture's hold has no refusal, and two sites give the player false advice

- **Section:** `slash-commands-§7`, *Which refusal, by hold* (**MUST NOT** print the disabled line under
  the `perf` hold alone; **MUST NOT** re-spell the capture line; one helper for every refusal site).
- **Grade:** **Medium.** A player can reach it today, but only during a capture's suspended arm.
- **What:** the dispatcher is given `isEnabled` (`settings/Slash.lua:340`) and no `isPerfHeld`. With the
  addon enabled and only the `perf` hold taken:

  | Command | What happens |
  |---|---|
  | `/mm sim start dungeon` | Prints "Ka0s Multi Meters is disabled — enable it with /mm enable". The addon is not disabled. This is the exact line the rule forbids. |
  | `/mm insights` | Prints "Insights is not available while Multi Meters is turned off." It is not turned off. |
  | `/mm toggle` | Refuses, in words of its own. |
  | `/mm test`, `lock`, `window new`, `reset-positions`, `export`, `skin`, bare `/mm sim` | Run as usual. `window new` creates a window; `export` and `skin` open one. |

- **Why it is still open:** the v1.129.0 re-vendor declined the library's `isPerfHeld` as a "behavior
  change". The register has no row for that, so the decline is not ratified (`documentation-§3`).
- **Fix:** pass `isPerfHeld` to the dispatcher, and route the four refusal sites through one helper that
  reads the holds in order.

### MM-A-44a — The suites and docs pin the wrong lines *(derived from MM-A-44)*

- **Section:** `slash-commands-§7`, conformance steps 7 and 8 (**MUST**). **Grade:** Low.
- **What:** `tests/test_disabled.lua:1093` and `tests/test_launchersetup.lua:417` assert "Windows are
  suspended while a performance capture runs." No case asserts `Not available during a performance
  capture.` `docs/slash-dispatch.md:206` and `docs/disabled-state.md:56` document the present lines.

## MM-A-45 *(new)* — Two one-frame timers cannot be canceled at stand-down

- **Section:** `slash-commands-§7`, *What MUST stand down* (**MUST**: a feature-path callback that can
  fire after a stand-down is armed on a cancelable timer and canceled there).
- **Grade:** **Low.** Both windows are one frame long and neither callback does anything while stood down.
- **What:** `core/MultiMeters.lua:440` and `modules/Insights_View.lua:600` call `C_Timer.After(0, …)`,
  which returns no handle. Both came in on 2026-12-20. It is the shape MM-A-31 closed elsewhere.
- **Not a finding:** `settings/OptionsSetup.lua:263` throttles a settings drag, which the rule exempts.
- **Fix:** use `C_Timer.NewTimer` handles and cancel them in the stand-down.

## MM-A-46 *(new)* — Two conformance steps check less than the rule asks

- **Section:** `slash-commands-§7`, *The conformance test every addon ships*, steps 8 and 9 (**MUST**).
- **Grade:** **Low.** Test coverage; the behavior is right.
- **What:**
  - Step 8 requires *every* other menu entry to be grayed. `tests/test_disabled.lua:754` checks Locked,
    Test mode and Show window, and leaves out *Sim mode*. `tests/test_launchersetup.lua` does check it.
  - Step 9 requires the registration set to *equal* the baseline. `tests/test_disabled.lua:830` checks only
    that nothing is missing, so an extra registration after re-enable would pass.
- **Fix:** add the entry; compare both ways.

## MM-A-47 *(new)* — `docs/pre-release-checklist/` has no row in the Documentation map

- **Section:** `documentation-§3`, *`## Documentation map`* (**MUST**: frozen stores are named as
  directories, once each).
- **Grade:** **Low.** Documentation.
- **What:** the store holds five tracked files (`2026-12-26/`). `docs/ARCHITECTURE.md:342-409` names every
  other store and not this one.
- **Fix:** add one row beside `audits/` and `reviews/`.

## MM-A-48 *(new)* — The Insights window is built as a companion but outlives its owner

- **Section:** `standalone-windows`, *A companion window carries no settings mark*, test 2, and *Settings
  is on every window but a companion* (**MUST**).
- **Grade:** **Low.** The player loses a shortcut to the settings, nothing more.
- **What:** `modules/Insights_View.lua:200` passes `companion = true`, so the window has no gear. A
  companion "closes, or has nothing to show, when its owner hides". With every meter window hidden,
  Insights stays up and keeps its content, and its own segment picker shows any stored segment.
- **Doubt:** the standard lists Multi Meters' export modal as a companion, and Insights was modeled on it.
  Insights is newer than that list and is not on it, so this is the owner's call.
- **Fix:** drop `companion = true` so it gets the gear, or close it with its meter window.

## MM-A-06 — `docs/ARCHITECTURE.md` is 542 lines *(recurs, shrunk)*

- **Section:** `documentation-§3`, the hub (**SHOULD** stay under about 400 lines).
- **Grade:** **Low.** 766 lines on 2026-12-08, 542 now. No mandated content section passes 60 lines, so
  the spill MUST is met. The deviation register (99 lines) and the map (68) may not spill.
- **Fix:** optional. Shorten the longest register rows and the complexity history.

## Observations *(Info)*

- **MM-A-49 *(new)*** — Five code comments say "twenty-one" game events; the addon registers twenty-two, as
  `docs/disabled-state.md` says. `core/LifecycleSetup.lua:16` and `:59`, `core/PerfSetup.lua:144`,
  `core/MultiMeters.lua:677`, `settings/Schema_Compose.lua:656`. No rule is broken.
- **MM-A-42 *(recurs)*** — `NS.DebugSteady` (`core/DebugLogSetup.lua:178`) stays beside the library's change
  gate, with its reason written down. Nothing owed.
- **MM-A-26 *(recurs, updated)*** — The newest automated-test bundle, `20261226-134104`, is 24 commits
  behind HEAD. It was green and sighted (`blindFiles` 0, `crashedFiles` 0). The next release run replaces it.

---

## Closed since 2026-12-08

| ID | Status today |
|---|---|
| MM-A-24 | **Closed** (MM-12). Compat counts, quirks preamble and `.pkgmeta` citations agree with the tree. |
| MM-A-31, 32 | **Closed** (MM-1, MM-2). Notice retry and export stagger are canceled; step 6 proves each event's reach. |
| MM-A-33 | **Closed** (MM-10). `docs/schema.md:33` names `skinNotice`. |
| MM-A-34 | **Closed** (MM-7). The title-bar row was re-ruled. |
| MM-A-35 | **Closed** (MM-11). The missing Tier 2 rows are in the map. |
| MM-A-36 | **Closed** (MM-6). Master controls wears the composer's words. |
| MM-A-37 | **Closed** (MM-8). `probe` is a top-level verb. |
| MM-A-38, 38a | **Closed** (MM-3, MM-4). No function is over CCN 15. |
| MM-A-39 | **Closed** (MM-13). `MultiMeters.toc:95-97` counts the files right. |
| MM-A-40 | **Closed.** Issue #60 carries `state:done`. |
| MM-A-41 | **Closed by the standard.** v2.128.0 keeps AceDB's profile callbacks as setup. |
| MM-A-43 | **Closed** (MM-14). The citation names its file. |
