# 02 — Candidates (MultiMeters, LibKa0s v1.137.0 -> v1.138.0)

Sources: CHANGELOG v1.138.0 (each section's *To adopt*), the `Since` markers in the consumed majors' documents
at the tag, and Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/04_EXECUTION_PLAN.md:110`, which
names this addon's adoptions.

## A — delivered on the copy

- Options 43: the first visit is drawn above the fold, and tab bodies are kept across every switch (LibKa0s#160).
- DebugLog 27: this console already sets `stepReports = true`, so `/mm diagnostics` now fills a step a frame
  (LibKa0s#154).
- Kit 81: the stepped-report drain in `test_diagnostics_contract.lua`, and the mask textures in the paint
  recorder.

## B — host change required

| # | Candidate | Evidence | Touches | Blast radius |
|---|---|---|---|---|
| B1 | Icon crop 0.08 through `Core.CropIcon` / `Core.SetIcon` (R18) | CHANGELOG v1.138.0 *The icon crop at 0.08* | `modules/Row_NameCell.lua:267,408,418,430` | replaces host crop constants |
| B2 | Drop the performance.md deviation "RunDiagnostics not stepped" (#154) | CHANGELOG v1.138.0 *The diagnostics report fills a step a frame* | `docs/performance.md` | docs only |
| B3 | Move the Export modal onto `Export.Window` / `Export.Job` (#159) | CHANGELOG v1.138.0 *The stepped export job* | `modules/Export*.lua` | replaces host code |
| B4 | `ReorderList` -> `ReorderPool`, `IsDragging()` (#161, R17) | CHANGELOG v1.138.0 *A pooled reorder list* | `settings/ColumnBlocks.lua:279-283` | replaces host wiring |
| B5 | `O.ViewSwitch` / `O.KeepProbe` where a kept page needs it (#160, R17) | Options 43 document, line 36 | `settings/*.lua` | additive |

## C — whole-module adoption

TooltipBlock (roles), Feed, WaypointArrow (provider), IconBrowser, VirtualBand, ForeverDB and Recipes: not
consumed here, and the run names none of them for this addon.
