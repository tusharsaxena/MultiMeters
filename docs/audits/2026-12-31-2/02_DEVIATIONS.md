# 02 — Deviations (Ka0s Multi Meters, 2026-12-31, second run)

Measured against v2.153.1. Severity is impact, not rule strength.

| Basis | Total | High | Medium | Low | Info |
|---|---|---|---|---|---|
| **Roots only (headline)** | **6** | 0 | 1 | 2 | 3 |
| Roots and dependents | 6 | 0 | 1 | 2 | 3 |

- **MUST failures:** 2 (MM-A-50 Medium, MM-A-48:followup Low). There are no dependents, so both bases agree.
- MM-A-06 fails a SHOULD. MM-A-26, 42 and 49 are observations.

**Verdict: minor deviations.** One Medium MUST is open. The owner has already answered every entry that needs an answer.

---

## MM-A-50 *(recurs)* — Three open windows stay on screen after the addon is turned off

- **Section:** `slash-commands-§7`, *What MUST stand down*: "Every frame the addon owns is hidden, and stays
  hidden" (**MUST**).
- **Grade:** **Medium.** A player can reach it today, by turning the addon off with one of these windows open.
- **What:** the stand-down hides the meter windows, Insights and the skin picker, and leaves these up:

  | Window | What it does while the addon is off |
  |---|---|
  | Export | Still works: **Print to Chat** printed 6 lines of rankings. |
  | Export's copy window | Stays up with its text. |
  | Simulator, opened but not started | Stays up. |

  The same happens under a performance capture's hold.
- **Why:** `standDownExport` only cancels queued chat lines, and `Sim:Stop` does not hide an idle simulator window.
- **Why the suite is green:** "Disabled 5" (`tests/test_disabled.lua:468`) opens only the meter windows.
- **Not a finding:** the debug console stays too, because `debug` keeps answering while disabled.
- **Owner's answer (2026-12-31):** yes. It waits for the fixes step.

## MM-A-48:followup — Insights has no minimize mark, and no register row says why

- **Section:** `standalone-windows`, *The minimize mark* (**MUST**): "Every standalone window with a title bar carries
  the stock minimize/expand mark" (anti-pattern #133).
- **Grade:** Low. The player loses a shortcut; Escape and the close mark still put the window away.
- **What:** `modules/Insights_View.lua:211` builds the title bar with the settings and close marks. It stopped being a
  companion when MM-A-48 gave it the gear, so the companion carve-out no longer covers it.
- **Owner's answer (2026-12-31):** yes, record it as an accepted deviation. The row is not written yet, and until it is
  the deviation is not ratified. It keeps the ID the fixes step asked it under.

## MM-A-06 *(recurs)* — `docs/ARCHITECTURE.md` is 545 lines

- **Section:** `documentation-§3`, the hub (**SHOULD** stay under about 400 lines). **Grade:** Low.
- **Owner's answer:** not now.

## Observations *(Info)*

- **MM-A-49 *(recurs)*** — Five code comments say "twenty-one" game events; the addon registers twenty-two.
- **MM-A-42 *(recurs)*** — `NS.DebugSteady` (`core/DebugLogSetup.lua:178`) stays, with its reason written down.
- **MM-A-26 *(recurs)*** — The newest automated-test bundle, `20261226-134104`, is 78 commits behind HEAD. The next
  release run replaces it.

## Looked at and not filed

- **The `windowsTab_frame2` byte ceiling.** It measured 249219 bytes against 254200, so it holds. The attempt file has
  a "yes" to raise it, on a reading of 254307. This run gives no reason to raise it.
- **One library timer** is still queued after the skin picker closes: LibKa0s' once-a-session face warm. It fires once,
  writes nothing and prints nothing, and it serves every addon, so it is not this addon's to cancel.
- **`insights.scale` on the General page's *Window* tab.** It follows the four library rows, which are unchanged and in
  order. `options-ui-§24` does not forbid a row after them, and the owner approved the setting.

---

## Closed since the first run of 2026-12-31

| ID | Closed by | How it was checked |
|---|---|---|
| MM-A-44, 44a | `7f4c4b7` | Under the perf hold alone, nine feature verbs each print the capture line. |
| MM-A-45 | `7db2c25` | Both one-frame timers use `C_Timer.NewTimer`; none stays armed after a disable. |
| MM-A-46 | `2544cc2` | "Disabled 8b" includes *Sim mode*; "Disabled 9" pins the exact set. |
| MM-A-47 | `c6fbab1` | `docs/ARCHITECTURE.md:411` has the row. |
| MM-A-48 | `b487be0` | Insights passes `settings = openSettings`. |
| MM-A-51 | `0ef1221` | No live file cites `options-ui-§36` any more. |
