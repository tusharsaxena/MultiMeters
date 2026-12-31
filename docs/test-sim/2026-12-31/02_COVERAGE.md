# Test and sim mode re-look, 2026-12-31: coverage and the standards check

Marks: `T` test mode draws it, `S:<scenario>#<step>` a scenario step drives it, `K` a headless case, `M:<ID>` a
smoke row, `—` not covered. Retail only. The cells are as the run found them; **After** is what the fix in
`03_FIX_LIST.md` left. Rows not listed keep the mark the earlier matrices gave them.

| Row | T | S | K | M | After |
|---|---|---|---|---|---|
| N2 Column spacing | T | S: any fight | K:test_window_layout | PANEL-73 | same |
| N3 Show tooltips off | T | S: any fight | K:test_tooltip_builders | TIP-46 | same |
| N4 more deaths than Maximum deaths as shipped | — (three at most) | — (one at most) | K:test_tooltip_deaths | TIP-47, which could not fail | S:night#3, TIP-47, SIM-29 |
| N5 Insights window scale | T | S: any Insights step | K:test_insights | INSIGHTS-20 | same |
| N6 the Insights gear | T | S: any Insights step | K:test_header_buttons | INSIGHTS-19 | same |
| N7 a start refused during a capture | n/a (a) | n/a (a) | K:test_disabled | STATE-13 | same |
| D5 a deaths breakdown longer than the window | — | — | — | — | S:night#3, SIM-29 |

(a) A refusal means neither mode is on, so neither can show it.

**Totals of these seven rows:** before, 4 drawn by a mode, 1 by a case only, 1 not covered, 1 n/a; after, 6 drawn by
a mode, 1 n/a.

## Event-driven features with no scenario step

None is new. The declines of 2026-12-09 stand.

## The standards check (v2.153.1)

| Rule | Finding |
|---|---|
| preview-mode, *A test mode MUST say so on the display* and *Where the strip sits* | Compliant, unchanged |
| preview-mode, the invented-id bullet | Compliant. No game content id was added |
| preview-mode, the simulator: refusals, sends, SavedVariables, a clean stop, the panel on every start | Compliant. `night` still runs the shared checks: nothing sent, the stores byte-identical, the live meter back after the stop |
| The refusal's wording during a performance capture | Closed by MM-A-44 (`7f4c4b7`): 2026-12-30's open remark is gone |
| slash-commands-§7, an open simulator window when the addon is turned off | The audit's MM-A-50, already asked; not repeated here |
| preview-mode, *Sample characters* | Compliant. No person was added |
| preview-mode, *Kept current*: Coverage | Two states a player meets live and no mode showed: TS-35 |
| *Kept current*: Currency | Current at 12.1.7.71586 |
| *Kept current*: Fidelity | Every field fed is read, every step drives a control that exists, every scenario plays to its end headless |
