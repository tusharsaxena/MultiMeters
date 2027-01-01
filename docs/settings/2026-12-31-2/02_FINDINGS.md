# Settings review 2026-12-31, second run: findings

## Coverage now

67 lines of elements and knobs, Retail only:

| Mark | Lines |
|---|---|
| R | 33 |
| T | 1 |
| L | 4 |
| F | 27 |
| n/a | 1 |
| — | 1 |

The one open line is the icon art, which issue #8 already tracks. The new line is the export window closing with the addon.

## Missing (SC)

None. No look, size, threshold or timer was added since the first run. The only new behavior a player sees is that the export
and simulator windows close when the addon is turned off, and *Enable Multi Meters* already decides that.

## Misplaced (SL)

None. No row moved, and every tab still passes the density rules.

## Badly worded (SR)

None new. The dump of all 215 rows equals the first run's. *Window name* is a plain text box again, and its tooltip never
mentioned the save box, so no word is wrong now.

## Upstream items

- SR-1 of the first run (the order of the two sentences on *Minimap button*) is ruled *report*.
  LibKa0s#187 already covers that row (it does not say the setting is shared by every profile), but not that the sentence comes
  first, so that detail is still to be added there.

## Side findings

- `modules/Row.lua` still carries a `role` bar color mode that no dropdown offers, and `modules/Tooltip.lua` still falls back to
  `showDeathSpell` on. Both were noted on 2026-12-30 and nobody asked for a change.
- `settings/Schema_Compose.lua` is at 1488 lines, against the cap of 1500. The next block added to it needs a split.

## Taste notes

- **Bar texture** on the Bars and Tooltip tabs says *LibSharedMedia statusbar texture*. Noted in the first run and left.

## For another part

All three parts ran, so nothing is handed over.

## Carried forward

Nothing. Every decision of the earlier reviews is ruled and done.
