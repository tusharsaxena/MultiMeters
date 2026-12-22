# 02 — Candidates (MultiMeters, v1.138.0 -> v1.139.0)

Sources: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`, the tag's `CHANGELOG.md` block `## v1.139.0`
(lines 13-66) and the consumed majors' API documents at the tag. Contract blocker 3g (the Options stub's
`KeepOwn`/`KeepDefer`) is not a candidate: it is fixed in the re-vendor commit.

## A. Delivered on the re-vendor alone

- **WidgetsReorderPool 2 / WidgetsReorder 9**: a list that passes none of the new options is minor 1's
  (CHANGELOG v1.139.0, *The pooled reorder list*). `settings/ColumnBlocks.lua:272` keeps working unchanged.
- **WidgetsVirtualBand 2**: the band never redraws inside its own pass. This addon draws no band; delivered for
  any later use.
- **ExportWindow 4**: a descriptor with none of the new fields draws minor 3's modal. No change here.

## B. Host change required

| # | Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | Library export window with Print to Chat, host rows, `memory`, `available`, `hideSingleFormat`, `chevron` (ExportWindow 4, ExportChat 1) | CHANGELOG v1.139.0 *The export window prints to chat…*; `docs/api/Export/version-2.4.1-docs.md` | `modules/Export_Modal.lua` (retired), `modules/Export.lua`, its tests, `docs/smoke-tests.md` | Replaces host code (the modal and its send) | Adopt: the run names it (FU-MM-EXPORT, 03_SPEC.md §2.5) |
| B2 | `O.KeepOwn` / `O.KeepDefer` for kept host tab bodies (OptionsTabbed 6) | `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md:39` | settings pages with host-owned objects | Additive | Not named for this addon in 03_SPEC.md §2 |
| B3 | Pool extensions: `kinds`, `height`, `measured`, `firstRows`/`step`, `RowBox` (WidgetsReorderPool 2, WidgetsReorder 9) | CHANGELOG v1.139.0 *The pooled reorder list*; Widgets docs 35.4.9…2.2 | `settings/ColumnBlocks.lua` | Additive | Not named for this addon in 03_SPEC.md §2 |

## C. Whole-module adoption

| # | Candidate | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-TooltipBlock-1.0` (roles, rules, bands; minor 5's show fix) | CHANGELOG v1.139.0 *A tooltip's role fonts survive…*; v1.138.0 *Several rules per tooltip* | Not named for this addon in 03_SPEC.md §2 |
