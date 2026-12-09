# Settings rework 2026-12-09: execution plan

Phase 2b of `/dev-copilot:wow-settings-rework` for Ka0s Multi Meters, against standard **v2.128.0** and
LibKa0s **v1.129.0**. [01_INVENTORY.md](01_INVENTORY.md), [02_PROPOSAL.md](02_PROPOSAL.md) and
[APPROVAL.md](APPROVAL.md) are frozen from approval on; only the ledger below moves.

Run on the existing branch `feat/2026-12-09-addon-polish` (the run's fence: no second branch), as one
`SR:` commit. No schema path, default, range or value set moved; nothing migrates.

## The approved layout, as executed

| Change | What was done | Files |
|---|---|---|
| C-1 | General > Behavior: *Meter data* heading over Merge pets and Refresh interval; *Simulator* unchanged | `settings/Schema_General.lua` |
| C-2 | General Defaults tooltip names the unlock, the Test mode and Sim mode stop and the kept minimap row; the Windows Defaults tooltip gains "The General page's Defaults also unlocks every window." No `applyDefault` change | `settings/General.lua`, `settings/Windows.lua` |
| C-3 | Header's *Title text* tab is *Text* | `settings/Schema.lua`, `settings/Schema_Compose.lua` |
| C-4 | Columns' block editor tab is labeled *Column list*; the hidden `window.columns` row is filed under it | `settings/Columns.lua`, `settings/Schema_Paths.lua` |
| C-5 | Header > Controls: Control size joins the reveal and opacity rows under *Size and opacity*, after *Color* | `settings/Schema.lua` |
| C-5b | Tooltip > Contents: Show all statistics on name hover closes *Breakdown* on its own line; *Player name* heading gone | `settings/Schema.lua` |
| C-6 | Frame > Rows > Highlighting: Highlight on mouseover declared last | `settings/Schema.lua` |
| C-7 | Bars > Text > Font: the block's `extra` reordered, companions first, Text opacity last | `settings/Schema_Compose.lua` |
| C-8 | Tooltip > Bar > Background: companion before the opacity, as Bars > Bar > Background | `settings/Schema_Compose.lua` |
| C-9 | Number format's tooltip: "The tooltip's numbers use it too." | `settings/Schema.lua` |
| C-10 | Frame > Size and position: *Size*, *Position*, *Layer* (Layer kept as a one-row heading, amendment 2); Bars > Text and Columns > Column header: *Font* | `settings/Schema.lua`, `settings/Schema_Compose.lua` |
| S-1 | Units on exactly the listed labels: Width, Height, Padding, Row height, Row spacing, Title bar height, Control size, Icon size, X offset, Y offset, Line spacing `(px)`; Refresh interval `(seconds)`; Maximum name length `(characters)`; Maximum spells `(0 = all)` | `settings/Schema.lua`, `settings/Schema_Compose.lua`, `settings/Schema_General.lua` |
| S-2 | The `borderSize` override dropped from the three `BorderGroup` calls, so the composer's *Border thickness (px)* shows | `settings/Schema_Compose.lua` |

## The owner's answers (APPROVAL.md)

- Q1 (a): C-10 taken.
- Q2 (c): C-2 only; the behavior question recorded as an issue-store candidate in the run's gap file
  (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/MultiMeters.md`), for the run's
  issue step.
- Q3 (a): S-1 and S-2 folded in.
- Q4 (a): *Player name* merged into *Breakdown*.
- Amendment 4: each retired locale key was removed only after a grep of `settings/`, `modules/`,
  `core/`, `defaults/`, `locales/` and `tests/` showed no reader but the layout pins this commit
  rewrites: *Title text*, *Player name*, *Geometry*, *Placement*, *Style*, *Opacity*, the General
  Defaults sentence, the old Windows Defaults sentence, and the unitless forms of the S-1 labels and
  *Border thickness*. *Size* stays: Frame's *Size* heading reads it.
- Amendment 5: `tests/test_options_tabs.lua` pins the General Defaults words and, headlessly, the
  effects they name (every window unlocked, Test mode and a running simulation ended, the minimap row
  kept).

## Claude's calls

- The two redundant `BarGroup` `labels` overrides (amendment 3, optional) were **kept**. Dropping them
  leaves the composer's identical English words on the rows, and the locale keys they read would then
  exist only to satisfy the schema's label-key case, which is churn for no visible change.
- The hidden `window.columns` row's `group` moved to *Column list* with the tab, so the tab it is filed
  under still exists (`tests/test_schema.lua`'s hidden-row and one-row-tab cases). Its `label` stays
  *Columns*.
- The strip-order pins are one case per changed page in `tests/test_settings_layout.lua` (General,
  Frame, Header, Bars, Tooltip, Columns), each pinning the page's strip and every touched tab's rows
  in declaration order with their headings; the Columns strip itself stays `tests/test_columns.lua`'s.
- Smoke: PANEL-62 is the rewritten layout row and owes a sign-off; PANEL-52 to PANEL-57 keep their
  sign-offs with a superseding note; step paths that named *Header → Title text*, *Bars → Text style*
  or the Columns tab were updated in the signed rows.
- The `docs/settings-rework/` store gained its row in `docs/ARCHITECTURE.md`'s documentation map.

## Side findings left alone

- `KA0S_KIT_CLIENT=forever` fails 45 cases before and after this change, the identical set. Multi
  Meters is Retail-only (the roster's Clients is Retail), so its CLAUDE.md requires no Forever run;
  the run was made for the brief and is reported, not fixed here.
- Q2's behavior (General's Defaults writing every window's lock) is unchanged and filed as above.

## Upstream gaps

Recorded in the run's gap file at proposal time and unchanged: the `options-ui-§7` one-row merge
against `options-ui-§16`'s *Layer*, and the standard's silence on a session-only view row whose `set`
fans out to another page's stored rows.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | this commit |
| 2 | Rows (C-1, C-3, C-5, C-5b, C-6, C-7, C-8, C-10) | done | this commit |
| 3 | Hooks (none moved; no `afterGroup` anchor changed) | done | this commit |
| 4 | Duplicates (none in scope) | done | this commit |
| 5 | Words (C-2, C-4, C-9, S-1, S-2, locale keys in place) | done | this commit |
| 6 | Tests (layout pins, six strip-order cases, the Defaults measurement case, inventory and badge) | done | this commit |
| 7 | Docs (settings-panel, schema, module-map, ARCHITECTURE map, smoke tests, file headers) | done | this commit |
| 8 | Gate (luacheck 0/0; `lua tests/run.lua` 2726 passed, 0 failed, 1 skipped; Forever 45 pre-existing) | done | this commit |
| 9 | Finish (report; PANEL-62 owed; Q2 issue candidate in the gap file) | done | this commit |
