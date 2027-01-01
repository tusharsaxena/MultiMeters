# 02 — Deviations (Ka0s Multi Meters, 2026-12-31, third run)

Measured against v2.154.0. Severity is impact, not rule strength.

| Basis | Total | High | Medium | Low | Info |
|---|---|---|---|---|---|
| **Roots only (headline)** | **6** | 0 | 1 | 2 | 3 |
| Roots and dependents | 6 | 0 | 1 | 2 | 3 |

- **MUST failures:** 2 (MM-A-53 Medium, MM-A-52 Low). There are no dependents, so both bases agree.
- MM-A-06 fails a SHOULD. MM-A-26, 42 and 49 are observations.

**Verdict: minor deviations.** One Medium MUST is open, MM-A-53, and it blocks a release (`releasing-§2.B17`).

---

## MM-A-53 *(new)* — Test mode can run in combat when the addon is turned back on mid-fight

- **Section:** `preview-mode` (**MUST**): test mode is "ended when combat starts and refused during it"; anti-pattern #80
  names "a test mode that survives the start of combat".
- **Grade:** **Medium.** A player can reach it today, but only by an uncommon order of steps, and the amber strip still
  says it is test data.
- **What:** turn Test mode on, turn the addon off, enter combat, then `/mm enable` during the fight. The meter windows
  come back with test mode still on, so they show invented people and numbers in a real fight. It lasts until the player
  turns it off or the next pull starts. A performance capture released during a fight does the same.
- **Why:** test mode ends on `PLAYER_REGEN_DISABLED`, which a stood-down addon rightly no longer hears, and the
  stand-up does not ask whether a fight is under way.
- **Why the suite is green:** no case brings the addon back up in combat with test mode on.
- **Not a finding:** test mode surviving the stand-down itself. `preview-mode` ends it by its own switch, by combat start
  or by *Reset all settings*, and by nothing else.

## MM-A-52 *(new)* — The Insights and Export title bars do not name the addon

- **Section:** `standalone-windows`, *Title text* (**MUST**): the title bar of every window an addon draws, "a companion
  or popup that has a title" included, "reads the addon's name as the player knows it, **without** `Ka0s`". A window that
  shows one view may read `<Name> · <View>`.
- **Grade:** Low. The windows work. With several Ka0s addons open, a player cannot tell from the title bar which addon
  an "Insights" or "Export" window belongs to.
- **What:**

  | Window | Title now | The rule's form |
  |---|---|---|
  | Insights | `Insights` | `Multi Meters · Insights` |
  | Export | `Export` | `Multi Meters · Export` |
  | Export's copy window | `Export — Ctrl+C, then Esc` | `Multi Meters · Export — Ctrl+C, then Esc` |

- **Not anti-pattern #136:** that entry is about the brand word `Ka0s`, and neither title carries it.
- **Why it was missed:** the 2026-12-18 titles run looked for the brand word and fixed the console and the perf panel.
  Earlier audits read "no brand" as compliant. The owner passed INSIGHTS-1, which reads "titled **Insights**", on
  2026-12-16, two days before the ruling.

## MM-A-06 *(recurs)* — `docs/ARCHITECTURE.md` is 546 lines

- **Section:** `documentation-§3`, the hub (**SHOULD** stay under about 400 lines). **Grade:** Low.
- **Owner's answer:** not now.

## Observations *(Info)*

- **MM-A-49 *(recurs)*** — Five code comments say "twenty-one" game events; the addon registers twenty-two. In the same
  file, the comment numbered 7 (`core/LifecycleSetup.lua:104`) describes the visibility step but sits above
  `standDownInsights`.
- **MM-A-42 *(recurs)*** — `NS.DebugSteady` (`core/DebugLogSetup.lua:178`) stays, with its reason written down.
- **MM-A-26 *(recurs)*** — The newest automated-test bundle, `20261226-134104`, is 89 commits behind HEAD. The next
  release run replaces it.

## Looked at and not filed

- **What is left after the skin picker closes.** One timer and one shown 1x1 frame with no children and nothing drawn.
  The timer is LibKa0s' own stepper (`libs/LibKa0s/Stepper.lua:295`), warming the picker's faces once a session. It
  fires once, writes nothing and prints nothing.
- **The save box rule.** Read over every text box in the addon's code; see `03_EVIDENCE.md`.

---

## Closed since the second run of 2026-12-31

| ID | Closed by | How it was checked |
|---|---|---|
| MM-A-50 | `3fdc715` | With the export, its copy window or the idle simulator open, a disable and a capture each leave nothing on screen. "Disabled 5b" to "5d" pin it. |
| MM-A-48:followup | `e94f59e` | `docs/ARCHITECTURE.md:438` has the row, with a date and a trigger. |
