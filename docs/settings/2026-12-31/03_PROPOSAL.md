# Settings review 2026-12-31: the proposal

Nothing to build in this addon. One question about the library.

## The target panel

The panel stays as it is: the pages, tabs, sections and rows of `01_INVENTORY.md`, which are the final layout of
`docs/settings/2026-12-30/04_PLAN.md`.

## Decisions

### D-1. Report the minimap button's opening words on LibKa0s

Question id `SETTINGS:words:general/Master controls:followup`. Findings: SR-1. Options: **report**, leave.

The owner approved *Account-wide: shared by every profile. Show this addon's button on the minimap. Default: on.* The addon can
add a note only after the library's sentence, and patching a composed row is anti-pattern #106. So today it reads:
*Show this addon's button on the minimap. Account-wide: shared by every profile. Default: on.*

- **Report** (recommended): a LibKa0s issue asks for the composer to open the row with the scope. Every addon gets it at its
  next re-vendor, and this addon then drops its note.
- **Leave:** the player reads the same facts in another order.

Either way no file of this addon changes now, and the release does not wait for it.
