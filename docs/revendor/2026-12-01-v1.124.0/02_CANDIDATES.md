# 02 Candidates: LibKa0s v1.113.0 -> v1.124.0

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry
`"addon": "MultiMeters"` (a scan and a skeptic pass, both read-only), re-verified against the code after RV124-MM.
Line numbers are as of RV124-MM, before RV124A-MM.

| Id | Surface | Both passes | Effort |
|---|---|---|---|
| showlines-glyph | Tooltip minor 2: `ShowLines` (with `PlaceOr`) and `HideFor` | adopt | S |
| tooltipblock | TooltipBlock 1: `LineFont` / `RestoreFonts`, `Hang`, `MinWidth` / `ResetWidth` | skip | L |
| placeor-meter | Tooltip minor 2: `PlaceOr` / `FollowGrowth` for the meter row tooltip | skip | M |
| header-mark-state | WidgetsHeader minor 3: mark badge, texCoord crop, shown flag | skip | L |

## showlines-glyph

- **Evidence.** `settings/ColumnBlocks.lua:182-196`, the Columns page's show/hide glyph: a hand-written wrapper
  (`Tip.Own`, else `SetOwner(self, "ANCHOR_NONE")`; one `AddLine` in `NS.SkinPanelColor("gtip.value")`; `Show`; then
  `PlaceBeside(GameTooltip, self)`, else `BOTTOM` on the glyph's `TOP`, `TIP_GAP or 2` up). `OnLeave` hid
  `GameTooltip` unconditionally. The library's `ShowLines` (`libs/LibKa0s/Tooltip.lua` `lib.ShowLines`) is
  Own, lines, Show, then `PlaceOr`, whose body chain is PlaceBeside, PlaceAttached, then the same attach-above
  fallback. `HideFor` hides only while the owner still owns the tooltip.
- **Change.** `OnEnter` becomes `Tip.ShowLines(self, nil, { { left = words, color = { NS.SkinPanelColor("gtip.value") },
  wrap = false } }, "body")`; `OnLeave` becomes `Tip.HideFor(GameTooltip, self)`. The explicit color keeps the
  Ignore-panel fallback in `NS.SkinPanelColor` (`core/SkinSetup.lua`).
- **Risk.** Low. With live geometry where PlaceBeside writes nothing, PlaceOr now tries PlaceAttached (an absolute,
  screen-solved point) before the relative attach-above. HideFor must not reach the meter tooltip
  (`modules/Tooltip.lua` `Tooltip:Hide` hides unconditionally on purpose).

## tooltipblock

- **Evidence.** `docs/api/TooltipBlock/version-1-docs.md:190-193` names Multi Meters for the font, hang and width
  helpers; `:136` says `LineFont` varies only the size and never calls `SetFont`. `modules/Tooltip.lua:1015-1038`
  (`applyLineFont`) applies the player's face, size, flags, shadow and color through `S.HudFont`; `:1085-1119` the
  post-Show reapply and `restoreFonts`; `:1152-1182` `releaseLines`.
- **Why skip.** `LineFont` cannot carry a user-chosen face, flags or shadow, so the font machinery would stay host-side;
  only `ResetWidth` / `MinWidth` map, and taking them would split the shared tooltip's teardown between two owners.

## placeor-meter

- **Evidence.** `modules/Tooltip.lua:650-668`: PlaceBeside with a nudged `opts.rect`, then `besideBlind`, then
  attach-above carrying the player's X/Y offset. Library PlaceOr's fallback has no offset and adds a PlaceAttached step.
- **Why skip.** A visible behavior change (the offset dropped, a new placement step), and `besideBlind` could only go in
  as a kind function, keeping the chain host-side. FollowGrowth has nothing to follow.

## header-mark-state

- **Evidence.** `modules/HeaderControls.lua:60-78` builds HeaderButtons with `place = false` (a recorded deviation);
  `:148-200` is the host art ladder painting over the library icon.
- **Why skip.** The shown flag acts only on a library-placed strip, the crop is overpainted by the host ladder, and no
  mark has a badge state. Adopting retires nothing.

## Arrived with no host change

Recorded in `01_DELTA.md` and the discovery `notApplicable` note: Core.PixelSize, WidgetsDragPlace and Widgets 31's
`dock = "anchor"`, `shownWhen { all = }`, the icon chooser, the banner's fourth act, Feed / FeedPreview, ForeverDB,
Verdict, Sim:Cover and the kit mock argument. None has a consumer here.
