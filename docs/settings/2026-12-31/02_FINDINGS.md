# Settings review 2026-12-31: findings

## Coverage now

66 lines of elements and knobs, Retail only:

| Mark | Lines |
|---|---|
| R | 32 |
| T | 1 |
| L | 4 |
| F | 27 |
| n/a | 1 |
| — | 1 |

The one open line is the icon art, which issue #8 already tracks.

## Missing (SC)

None. The three elements added since 2026-12-30 (the save box, the Insights settings mark and the one capture line) are drawn
or said by the library or fixed by the standard, and none has a value a player would change.

## Misplaced (SL)

None. The *Layout* heading over one row is gone, and every tab passes the density rules.

## Badly worded (SR)

The 196 drawn rows were read again after the rewording. Every label fits, every number says its unit, and every row that
needs another grays out and says so. The rows without a *Default: ...* sentence are the swatches, the six *Quick style* rows
and the window name, each on purpose.

| Id | Tab | Severity | What reads badly | Rows re-worded | Where |
|---|---|---|---|---|---|
| SR-1 | General > Master controls | Low | *Minimap button* does not open with *Account-wide: shared by every profile.* (options-ui-§32). It says it second, because the library writes the first sentence and lets the addon add only a note after it. | 1 | `libs/LibKa0s/OptionsComposeMaster.lua:149` |

## Upstream items

- SR-1 is LibKa0s's to fix: the row is composed there and is the same in every addon that has a minimap button. The row (`minimapPath`)
  would open with its scope: *Account-wide: shared by every profile. Show this addon's button on the minimap.*

## Side findings

- `modules/Row.lua` still carries a `role` bar color mode that no dropdown offers, and `Tooltip.lua` still falls back to
  `showDeathSpell` on. Both were noted on 2026-12-30 and nobody asked for a change.
- `settings/Schema_Compose.lua` is at 1488 lines, against the cap of 1500. The next block added to it needs a split.

## Taste notes

- **Bar texture** on the Bars and Tooltip tabs says *LibSharedMedia statusbar texture*. A player reads it as *bar texture*. No rule
  names the word, and the 2026-12-30 round left both rows as they were.

## For another part

All three parts ran, so nothing is handed over.

## Carried forward

- D-21 of 2026-12-30 (`SETTINGS:words:general/Master controls`) is built as far as this addon can. What is left of it is SR-1.
- No other decision of that review is open.
