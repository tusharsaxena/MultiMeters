Status: closed
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

The owner answered *yes, as recommended* to all 22 questions on 2026-12-31. The answers were read from
`docs/pre-release-checklist/attempt.json` by the question ids below.

| Decision | Question id | Recommended | Ruling | Date |
|---|---|---|---|---|
| D-1 | `SETTINGS:gap:modules/Tooltip.lua:tooltip-contents` | build | build | 2026-12-31 |
| D-2 | `SETTINGS:gap:core/Constants.lua:column-spacing` | build | build | 2026-12-31 |
| D-3 | `SETTINGS:gap:modules/Insights_View.lua:scale` | build | build | 2026-12-31 |
| D-4 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed | fixed | 2026-12-31 |
| D-5 | `SETTINGS:words:windows/General` | fix | fix | 2026-12-31 |
| D-6 | `SETTINGS:words:frame/Size and position` | fix | fix | 2026-12-31 |
| D-7 | `SETTINGS:words:frame/Background and border` | fix | fix | 2026-12-31 |
| D-8 | `SETTINGS:words:frame/Rows` | fix | fix | 2026-12-31 |
| D-9 | `SETTINGS:words:header/Title bar` | fix | fix | 2026-12-31 |
| D-10 | `SETTINGS:words:header/Text` | fix | fix | 2026-12-31 |
| D-11 | `SETTINGS:words:header/Controls` | fix | fix | 2026-12-31 |
| D-12 | `SETTINGS:words:bars/Bar` | fix | fix | 2026-12-31 |
| D-13 | `SETTINGS:words:bars/Text` | fix | fix | 2026-12-31 |
| D-14 | `SETTINGS:words:bars/Icons` | fix | fix | 2026-12-31 |
| D-15 | `SETTINGS:words:tooltip/General` | fix | fix | 2026-12-31 |
| D-16 | `SETTINGS:words:tooltip/Contents` | fix | fix | 2026-12-31 |
| D-17 | `SETTINGS:words:tooltip/Bar` | fix | fix | 2026-12-31 |
| D-18 | `SETTINGS:words:tooltip/Text` | fix | fix | 2026-12-31 |
| D-19 | `SETTINGS:words:visibility/Rules` | fix | fix | 2026-12-31 |
| D-20 | `SETTINGS:words:columns/Column header` | fix | fix | 2026-12-31 |
| D-21 | `SETTINGS:words:general/Master controls` | fix | fix | 2026-12-31 |
| D-22 | `SETTINGS:words:general/Behavior` | fix | fix | 2026-12-31 |

## Final layout

Every decision was ruled as recommended, so the layout is the target panel of `03_PROPOSAL.md`. No page, rail entry or
tab is added, removed, renamed or reordered. Rows per section after the change, in draw order:

| Page and tab | Sections and rows | Rows |
|---|---|---|
| Windows > General | none 1 | 1 |
| Windows > Frame > Size and position | Size 5, Position 2, Layer 1 | 8 |
| Windows > Frame > Quick style | All surfaces 6 | 6 |
| Windows > Frame > Background and border | Background 2, Border 4 | 6 |
| Windows > Frame > Rows | Grid 6 (Column spacing after Row spacing), Highlighting 5 | 11 |
| Windows > Header > Title bar | none 3 (was Layout 1, Background 2) | 3 |
| Windows > Header > Text | none 10 | 10 |
| Windows > Header > Controls | Shown 8, Color 4, Size and opacity 4 | 16 |
| Windows > Bars > Bar | Fill 11, Background 4, Border 7 | 22 |
| Windows > Bars > Text | Content 4, Font 10 | 14 |
| Windows > Bars > Icons | none 4 | 4 |
| Windows > Tooltip > General | none 6 (Show tooltips first) | 6 |
| Windows > Tooltip > Contents | Breakdown 5, Deaths 4 (Maximum deaths first) | 9 |
| Windows > Tooltip > Bar | Fill 7, Background 4, Border 6 | 17 |
| Windows > Tooltip > Text | none 9 | 9 |
| Windows > Visibility > Rules | Show in 7, Hide when 8, Combat 2 | 17 |
| Windows > Columns > Column header | Font 9, Background 3 | 12 |
| General > Master controls | none 9 | 9 |
| General > Behavior | Meter data 2, Simulator 1 | 3 |
| General > Statistic colors | none 8 | 8 |
| General > Window | none 5 (Insights window scale last) | 5 |

No section passes 12 rows and no tab passes 6 sections (options-ui-§34).

## Claude's calls

- The missing default sentences are ruled with each tab's wording, not as a question of their own.
- The one layout finding (the *Layout* heading) is ruled with the Title bar wording, because it is the same edit.
- Issue #8 (icon sets) is not asked: it is open and already triaged.
- The *Quick style* and *Statistic colors* tabs get no wording question. A default sentence would mislead on a
  broadcast row, and a color may leave it out.
- The default sentence is not typed into each string. A hand-written row is stamped the way the library stamps a
  composed one, so the library works the sentence out from the row's own default and the two cannot disagree.
- The five rows under *Show tooltips* also end with *Needs Show tooltips.* The proposal gave them the graying (D-1) and
  their words (D-15) without that tail, and options-ui-§32 asks for both together.
- A *Needs ...* tail on part of a composed block comes from the composer's own `needs` field. The library adds that tail
  to every row of a block, so the block is composed twice and the dependent rows are taken from the second.
- *Minimap button* (D-21) is composed by the library. Its host can add a note after the library's sentence and nothing
  before it, so the account-wide words follow that sentence. Moving them to the front is the library's change to make.

## Ledger

One row per decision. A commit is found by its subject, which starts `SETTINGS D-n`.

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-16, SC-17 | build | `settings/Schema.lua`, `modules/Tooltip.lua`, `modules/Tooltip_Builders.lua`, `modules/Tooltip_Lines.lua`, `defaults/Profile.lua` | `test_tooltip_builders`: Show tooltips; `test_tooltip_deaths`: Maximum deaths; `test_settings_words`: governed rows | TIP-46, TIP-47 | done | `SETTINGS D-1:` |
| D-2 | SC-8 | build | `settings/Schema.lua`, `modules/Window.lua`, `core/Constants.lua`, `defaults/Profile.lua` | `test_window_layout`: Column spacing, 2 cases | PANEL-73 | done | `SETTINGS D-2:` |
| D-3 | SC-23 | build | `settings/Schema_General.lua`, `modules/Insights_View.lua`, `defaults/Profile.lua` | `test_insights`: 3 scale cases | INSIGHTS-20 | done | `SETTINGS D-3:` |
| D-4 | the 27 P3 rows of `02_FINDINGS.md` | fixed | `docs/settings-panel.md` | none: a document | none: nothing changed in the client | done | `SETTINGS D-4:` |
| D-5 | SR-1 | fix | `settings/Windows.lua` | `test_confirm_combat`, `test_windows_rail`: the button by its name | PANEL-74 | done | `SETTINGS D-5:` |
| D-6 | SR-2 | fix | `settings/Schema.lua` | `test_settings_words`: Windows > Frame > Size and position | PANEL-75 | done | `SETTINGS D-6:` |
| D-7 | SR-3 | fix | `settings/Schema_Compose.lua` | `test_settings_words`: Windows > Frame > Background and border | PANEL-76 | done | `SETTINGS D-7:` |
| D-8 | SR-4 | fix | `settings/Schema.lua` | `test_settings_words`: Windows > Frame > Rows | PANEL-77 | done | `SETTINGS D-8:` |
| D-9 | SR-5, SL-1 | fix | `settings/Schema.lua`, `settings/Schema_General.lua` | `test_settings_words`: Windows > Header > Title bar | PANEL-78 | done | `SETTINGS D-9:` |
| D-10 | SR-6 | fix | `settings/Schema_Compose.lua`, `settings/Schema.lua` | `test_settings_words`: Windows > Header > Text | PANEL-79 | done | `SETTINGS D-10:` |
| D-11 | SR-7 | fix | `settings/Schema.lua` | `test_settings_words`: Windows > Header > Controls and the governed row | PANEL-80 | done | `SETTINGS D-11:` |
| D-12 | SR-8 | fix | `settings/Schema_Compose.lua` | `test_settings_words`: Windows > Bars > Bar and the governed rows | PANEL-81 | done | `SETTINGS D-12:` |
| D-13 | SR-9 | fix | `settings/Schema.lua`, `settings/Schema_Compose.lua` | `test_settings_words`: Windows > Bars > Text | PANEL-82 | done | `SETTINGS D-13:` |
| D-14 | SR-10 | fix | `settings/Schema.lua` | `test_settings_words`: Windows > Bars > Icons and the governed rows | PANEL-83 | done | `SETTINGS D-14:` |
| D-15 | SR-11 | fix | `settings/Schema.lua` | `test_settings_words`: Windows > Tooltip > General | PANEL-84 | done | `SETTINGS D-15:` |
| D-16 | SR-12 | fix | `settings/Schema.lua` | `test_settings_words`: Windows > Tooltip > Contents and the governed rows | PANEL-85 | done | `SETTINGS D-16:` |
| D-17 | SR-13 | fix | `settings/Schema_Compose.lua` | `test_settings_words`: Windows > Tooltip > Bar | PANEL-86 | done | `SETTINGS D-17 + D-18:` |
| D-18 | SR-14 | fix | `settings/Schema_Compose.lua` | `test_settings_words`: Windows > Tooltip > Text | PANEL-87 | done | `SETTINGS D-17 + D-18:` |
| D-19 | SR-15 | fix | `settings/Schema_General.lua` | `test_settings_words`: Windows > Visibility > Rules | PANEL-88 | done | `SETTINGS D-19 + D-20:` |
| D-20 | SR-16 | fix | `settings/Schema_Compose.lua` | `test_settings_words`: Windows > Columns > Column header | PANEL-89 | done | `SETTINGS D-19 + D-20:` |
| D-21 | SR-17 | fix | `settings/Schema_Compose.lua` | `test_settings_words`: General > Master controls | PANEL-90 | done | `SETTINGS D-21 + D-22:` |
| D-22 | SR-18 | fix | `settings/Schema_General.lua` | `test_settings_words`: General > Behavior | PANEL-91 | done | `SETTINGS D-21 + D-22:` |

The sweep and the raised performance ceilings are the commit `SETTINGS: Sweep the docs and re-pin the page budgets`.

**Performance.** `tests/perf.lua` measured nine settings-tab ceilings again; the reasons stand beside each number in
`tests/perf_budgets.lua`. The new rows cost a widget each, and Title bar's dropped headings moved widgets out of
AceGUI's pool, so two later tabs make their own. One ceiling was over before this pass (`windowsTab_frame2`, since
MM-A-48). No time budget was touched. No per-refresh or per-hover scenario moved.
