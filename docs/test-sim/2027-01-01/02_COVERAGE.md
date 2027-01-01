# Test and sim mode re-look, 2027-01-01: coverage and the standards check

Marks as in `docs/test-sim/2026-12-31/02_COVERAGE.md`. Retail only. Rows not listed keep the mark the earlier
matrices gave them, because neither the data nor what draws it has changed.

| Row | T | S | K | M |
|---|---|---|---|---|
| N9 stood up mid-fight with test mode on | n/a (a) | n/a (a) | K:test_disabled "Disabled 13: standing up from the ... hold in a fight ends test mode, said once" (two holds), "... out of combat leaves test mode on and says nothing" | STATE-15 |
| N11 the Insights title beside a strip | T (`/mm test`, open Insights) | S:dungeon, its last step | K:test_insights "Insights view: test mode shows the amber strip under the title bar, and only then" | INSIGHTS-11, **with the old title: TS-37** |
| N11 the Export title | T (`/mm test`, the export control) | n/a (b) | K:test_window_titles "window titles: Export and its copy window read the addon's name and the view" | EXPORT-2, EXPORT-22, EXPORT-63 |

(a) A state that must not exist is nothing for a mode to show. Its case and its smoke row exist.
(b) The title does not depend on the data, and no scenario step opens the export window.

**Totals of these rows:** 3 rows, every one with a case and a smoke row; 2 shown by test mode, 1 by a scenario,
1 that neither mode can show.

## Event-driven features with no scenario step

None is new. The declines of 2026-12-09 stand.

## The standards check (v2.154.0)

| Rule | Finding |
|---|---|
| preview-mode, test mode ends when combat starts and is refused during it | Compliant. TS-36 is closed by MM-A-53 |
| preview-mode, one marker per mode on screen | Compliant: the longer titles carry no mode word |
| preview-mode, every other rule the earlier re-looks listed | Compliant, unchanged |
| preview-mode, *Kept current*: Coverage | No new state that a mode could show and does not |
| *Kept current*: Currency | Current at 12.1.7.71586 |
| *Kept current*: Fidelity | Every scenario plays to its end headless, stepped and by run |
