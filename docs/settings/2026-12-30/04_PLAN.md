Status: awaiting rulings
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

None yet. Each decision is saved as a question of the `settings` step in `docs/pre-release-checklist/attempt.json`, under
the id below.

| Decision | Question id | Recommended | Ruling | Date |
|---|---|---|---|---|
| D-1 | `SETTINGS:gap:modules/Tooltip.lua:tooltip-contents` | build |  |  |
| D-2 | `SETTINGS:gap:core/Constants.lua:column-spacing` | build |  |  |
| D-3 | `SETTINGS:gap:modules/Insights_View.lua:scale` | build |  |  |
| D-4 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed |  |  |
| D-5 | `SETTINGS:words:windows/General` | fix |  |  |
| D-6 | `SETTINGS:words:frame/Size and position` | fix |  |  |
| D-7 | `SETTINGS:words:frame/Background and border` | fix |  |  |
| D-8 | `SETTINGS:words:frame/Rows` | fix |  |  |
| D-9 | `SETTINGS:words:header/Title bar` | fix |  |  |
| D-10 | `SETTINGS:words:header/Text` | fix |  |  |
| D-11 | `SETTINGS:words:header/Controls` | fix |  |  |
| D-12 | `SETTINGS:words:bars/Bar` | fix |  |  |
| D-13 | `SETTINGS:words:bars/Text` | fix |  |  |
| D-14 | `SETTINGS:words:bars/Icons` | fix |  |  |
| D-15 | `SETTINGS:words:tooltip/General` | fix |  |  |
| D-16 | `SETTINGS:words:tooltip/Contents` | fix |  |  |
| D-17 | `SETTINGS:words:tooltip/Bar` | fix |  |  |
| D-18 | `SETTINGS:words:tooltip/Text` | fix |  |  |
| D-19 | `SETTINGS:words:visibility/Rules` | fix |  |  |
| D-20 | `SETTINGS:words:columns/Column header` | fix |  |  |
| D-21 | `SETTINGS:words:general/Master controls` | fix |  |  |
| D-22 | `SETTINGS:words:general/Behavior` | fix |  |  |

## Final layout

Written from the rulings, before any code. Until then `03_PROPOSAL.md` holds the target panel.

## Claude's calls

- The missing default sentences are ruled with each tab's wording, not as a question of their own.
- The one layout finding (the *Layout* heading) is ruled with the Title bar wording, because it is the same edit.
- Issue #8 (icon sets) is not asked: it is open and already triaged.
- The *Quick style* and *Statistic colors* tabs get no wording question. A default sentence would mislead on a
  broadcast row, and a color may leave it out.

## Ledger

Filled once the rulings are in.

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
