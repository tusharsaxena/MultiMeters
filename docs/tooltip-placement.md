# Tooltip placement

> Ka0s Multi Meters. Part of the doc set mapped in
> [ARCHITECTURE.md](ARCHITECTURE.md#documentation-map). Moved out of the hub on 2026-12-08 to keep
> the hub a hub (`documentation-§3`); the hub's `## Tooltip placement` keeps a summary and a link
> back here.

A meter row is a body element (standalone-windows, *Tooltip placement*; AD-92-MM, LibKa0s#92), so
the cell, name and breakdown-row tooltips (`modules/Tooltip.lua`'s
`openTooltip` and `applyPlacement`) are owned at `ANCHOR_NONE` and, after the Show, placed by
`LibKa0s-Tooltip-1.0`'s `PlaceBeside`: beside the window, right then left (`tooltip.anchor` BESIDE,
the default) or left then right (BESIDE_LEFT, the owner's option A of 2026-11-17), top level with the
hovered row, one absolute point on UIParent. The group is the window's clean `anchor` frame and the
element the hovered cell's row, so no geometry is read off a cell that may hold a secret (rule R3).
The X/Y offsets nudge the measured rects before the point is computed, and the result is still clamped
on screen. The X nudge widens the group on the side it points to rather than moving it, so it pushes a
tooltip on that side further out and leaves one on the other side 2 px off the window: it never carries
the tooltip over the rows (body rule 3). When the placer writes nothing because only GameTooltip's own
size reads back secret (tainted code measuring inside Blizzard's shared tooltip mid-pull),
`besideBlind` still places it beside the window from the window's rect and the row's top, hanging from
TOPLEFT at the right edge + 2 px or TOPRIGHT at the left edge - 2 px, on the side with more room (the
screen-half method the client bags use; the player's side wins a tie). Only when the window or the
row cannot be read either (or the library is absent) does the tooltip attach centered above the row,
`pcall`'d, never on the cursor. The v26 to v27 step moved every stored anchor
to BESIDE. The title-bar controls are chrome, on `AttachTitleTip` ([skins.md](skins.md), AD-86-MM).

**Tooltips this addon does not place, and why** (the rule's *What it does not bind* list, or the
library's own placement):

| Tooltip | Placed by | Why it stays |
|---|---|---|
| The Columns editor's show/hide glyph (`settings/ColumnBlocks.lua`) | `LibKa0s-Tooltip-1.0`'s `ShowLines` with `PlaceOr`'s `body` chain (beside, then attached, then above the glyph), hidden through `HideFor`; without the library, attached above the glyph and hidden outright | The page is on the Settings canvas, which the rule does not bind. It is placed like the `ReorderList` handle beside it, so a row's two tooltips open in one place, and no longer at `ANCHOR_RIGHT`. `HideFor` leaves a tooltip another frame took over (RV124A-MM, LibKa0s v1.124.0). |
| Every other Settings-canvas tooltip (rail entries, row descriptions, Defaults) | LibKa0s Options | Settings canvas pages are options-ui's, not this rule's. |
| The minimap button's status tooltip | LibKa0s Launcher (`PlaceLauncher`) | The library's site. No host tooltip lines. |
| The launcher's right-click options menu | The client's `MenuUtil` | A menu the client's menu system draws places its own entries' tooltips. |
| A LibDataBroker display's bar (Titan Panel and the like) | The display | The display draws the frame and places the tooltip. |
| Title-bar marks, the Export modal's marks, the debug console, the sim panel, the copy window | LibKa0s (`AttachTitleTip`, `W.HeaderButtons`, the library windows) | The library's own sites follow the rule in its code. |
| Blizzard's death recap frame, the fallback for a Deaths click | Blizzard | Blizzard's own frame; this addon writes no line on it. |

In-client checks: [smoke-tests.md](smoke-tests.md) TIP-23, TIP-29 and TIP-38 to TIP-41, and PANEL-41.
