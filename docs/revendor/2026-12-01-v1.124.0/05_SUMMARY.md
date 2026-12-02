# 05 — Summary: LibKa0s v1.113.0 -> v1.124.0 (MultiMeters)

Item RV124-MM of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/` (milestone M1, the
re-vendor). Milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this
bundle, and extends this summary with what it adopts.

- **Tag:** v1.113.0 -> v1.124.0, base taken from the provenance line (3a). Kit revision 60 -> 68. The
  per-file minor table is in `01_DELTA.md` (12 files moved, 21 new; no skew).
- **Span bundle:** `docs/revendor/2026-12-01-v1.109.0-v1.113.0/` records v1.109.0, v1.112.0 and
  v1.113.0, which were vendored in earlier runs without a bundle. Step 0 found no base to correct.
- **Arrived for free:** Tooltip minor 2 (`PlaceOr`, `FollowGrowth`, `HideFor`, `ShowLines`),
  `Core.PixelSize`, WidgetsHeader 3's badge, crop and shown state, Widgets 31's `dock = "anchor"`,
  WidgetsDragPlace, the Options icon chooser, `shownWhen { all = }`, the banner's fourth act, Media 14's
  `dash` icon (not shipped here), and the new majors ForeverDB, Verdict, Feed and TooltipBlock, which
  this addon does not look up.
- **Blockers fixed in this commit:** the kit 68 suite entry `test_toc_paths` in `tests/run.lua`; the
  five `IconChooser*` members of Options 39 added to the live-only list of
  `tests/test_surface_parity.lua` (no page picks an icon); the provenance line rolled. No TOC comment
  path, test file list or exact minor pin needed a change.
- **Icons:** the `LibKa0s icons:` line is kept unchanged. The tag's `prune-icons.lua` pruned the
  catalog to it and removed every voice pack under `media/sounds/` (no `LibKa0s sounds:` line). The
  copy brings `media/icons/CREDITS.txt`, new in the range. README credits are unchanged: the shipped
  sets are still Open Iconic and Phosphor.
- **Dead stub mirrors:** none.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 201 files; `ka0s-bounded lua
  tests/run.lua` 2700 passed, 0 failed, 1 skipped (2701 total); no file over the 1500-line cap.

## M2: adoptions (RV124A-MM)

Candidates in `02_CANDIDATES.md`, rulings in `03_DECISIONS.md`, the item in `04_EXECUTION_PLAN.md`.

- **Adopted, `showlines-glyph`:** the Columns page's show/hide glyph tooltip (`settings/ColumnBlocks.lua`) now
  goes through LibKa0s-Tooltip-1.0 minor 2: `ShowLines(glyph, nil, { one line in NS.SkinPanelColor("gtip.value") },
  "body")` on enter and `HideFor(GameTooltip, glyph)` on leave. The hand-written Own / PlaceBeside / attach-above
  wrapper is retired; a degraded path without minor 2 keeps the same owner, line and attach-above point. The look is
  unchanged; leaving the glyph no longer hides a tooltip another frame has taken over.
- **Declined (no issue filed):** `tooltipblock`, `placeor-meter`, `header-mark-state`.
- **Tests:** three new cases in `tests/test_columnblocks.lua` (two characterization, one HideFor). No icon drawn.
- **Smoke owed:** PANEL-60 in `docs/smoke-tests.md`.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 201 files; `ka0s-bounded lua tests/run.lua`
  2703 passed, 0 failed, 1 skipped; `tests/perf.lua` runs clean; no file over the 1500-line cap.
  `docs/test-cases.md` regenerated and the README badge set to 2703/2703 (it still read 2698 before this item).
