# 04 Execution plan

Milestone M2 of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. One item for this addon.

| Item | What | Commit subject |
|---|---|---|
| RV124A-MM | `showlines-glyph`: the Columns page's show/hide glyph tooltip through `Tip.ShowLines(..., "body")` and `Tip.HideFor` | `RV124A-MM: ...` |

Steps, in order:

1. Characterization tests in `tests/test_columnblocks.lua`, green on the old code: the tooltip is exactly one line in
   `NS.SkinPanelColor("gtip.value")` and shown; leaving the glyph hides the tooltip it owns. The existing words and
   placement cases (owner, `ANCHOR_NONE`, `BOTTOM` / glyph / `TOP` / 0 / 2) stay unchanged.
2. The new-behavior test, red on the old code: a tooltip another frame took over survives the glyph's `OnLeave`.
3. `settings/ColumnBlocks.lua`: `OnEnter` calls `ShowLines`, `OnLeave` calls `HideFor`, both feature-detected; the
   hand-written Own / PlaceBeside / attach-above wrapper retired; the AD-92-MM comment reworded.
4. Gate, `docs/test-cases.md` regenerated, the README test badge, smoke check PANEL-60, this bundle.

No icon is drawn, so the `LibKa0s icons:` line and the prune are unchanged.
