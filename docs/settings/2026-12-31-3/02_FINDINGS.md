# Settings review 2026-12-31, third run: findings

## Coverage now

67 lines of elements and knobs, Retail only, with the same marks as in the second run: 33 R, 1 T, 4 L, 27 F, 1 n/a and 1 open.
The open line is the icon art, which issue #8 already tracks.

## Missing (SC)

None. No look, size, threshold or timer was added since the second run.

## Misplaced (SL)

None. No row moved, and every tab is under the density ceilings.

## Badly worded (SR)

None. All 215 rows read as they did in the second run.

## The new rule (options-ui-§36)

Met. *Window name* is the one text box this addon draws on a page. It is AceGUI's own box and stores on Enter or Okay.

## Already with the audit

`docs/audits/2026-12-31-3/` holds two open findings, which this review does not ask again: MM-A-53 (test mode can run in
combat when the addon is turned back on during a fight) and MM-A-52 (the Insights and Export title bars do not name the
addon). Neither needs a setting.

## Upstream items

- The order of the two sentences on *Minimap button* is ruled *report* (first run, SR-1). It goes with LibKa0s#187, which is
  open.

## Side findings

- `modules/Row.lua` still carries a `role` bar color mode that no dropdown offers, and `modules/Tooltip.lua` still falls back to
  `showDeathSpell` on. Noted on 2026-12-30; no player sees either.
- `settings/Schema_Compose.lua` is at 1488 lines, against the cap of 1500. The next block added to it needs a split.

## Taste notes

- **Bar texture** on the Bars and Tooltip tabs says *LibSharedMedia statusbar texture*. Noted in the first run and left.

## For another part

All three parts ran, so nothing is handed over.

## Carried forward

Nothing. Every decision of the earlier reviews is ruled and done.
