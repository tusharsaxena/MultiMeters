# Test and sim mode re-look, 2026-12-30: coverage and the standards check

Marks: `T` test mode draws it, `S:<scenario>#<step>` a scenario step drives it, `K` a headless case, `M:<ID>` a
smoke row, `—` not covered. Retail only. The cells are as the run found them; **After** is what the fixes in
`03_FIX_LIST.md` left. Rows not listed keep the mark the earlier matrices gave them.

| Row | T | S | K | M | After |
|---|---|---|---|---|---|
| X1 Export modal in test mode, marked | T | | K:test_export_modal | EXPORT-66 | same |
| X2 copy window in test mode, marked | T | | K:test_export_modal | EXPORT-67 | same |
| X3 both in a session, marked | | S: any scenario, the export mark | K:test_export_modal | EXPORT-66 | same |
| N1 Insights redrawn after a font change | T | S (any Insights step) | K:test_insights | INSIGHTS-18 | same |
| G15 an unowned guardian's row | — | — | K:test_aggregator | — | S:delve#2, SIM-27 |
| G16 a delve companion's row | — | — | K:test_aggregator | — | S:delve#2, SIM-27 |
| G19 a total in the billions, a length in hours | — | — | K (the formatter) | — | S:night#3, SIM-28 |

**Totals of these seven rows:** before, 4 drawn by a mode and 3 by a case only; after, 7 drawn by a mode.

## Event-driven features with no scenario step

None is new. The declines of 2026-12-09 stand: the restriction turning on, a Feign Death, a pet swap and a spec
change, each with its reason in that bundle's `02_COVERAGE.md`.

## The standards check (v2.153.1)

| Rule | Finding |
|---|---|
| preview-mode, *A test mode MUST say so on the display* and *Where the strip sits* | Compliant. The Export modal and copy window now carry the library's strip, so 2026-12-26's TS-30 is closed |
| preview-mode, the invented-id bullet | Compliant. The guardian's creature id is invented and no code path hands a source's creature id to a client read; the simulator's seam answers the meter reads that take it |
| preview-mode, the simulator: refusals, sends, SavedVariables, a clean stop, the panel on every start | Compliant. Both new scenarios run the shared checks: nothing sent, the stores byte-identical, the live meter back after the stop |
| preview-mode, the simulator: refusing while stood down | Holds for `/mm disable`. While only a performance capture holds the addon down, the refusal's wording is wrong; that is the audit's MM-A-44, already asked, and not repeated here |
| preview-mode, *Sample characters* | Compliant. No person was added. *Sample Guardian* is an invented non-person, named as the rule suggests; Valeera Sanguinar is real game content, read from the addon's own table |
| preview-mode, *Kept current*: Coverage | Three rows a player meets live and no mode showed: TS-32, TS-33 |
| *Kept current*: Currency | Current at 12.1.7.71586 |
| *Kept current*: Fidelity | Every field fed is read, every step drives a control that exists, every scenario plays to its end headless |
