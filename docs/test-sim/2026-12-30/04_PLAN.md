# Test and sim mode re-look, 2026-12-30: the plan and ledger

Files 01 to 03 are frozen; only the ledger moves.

## Approval

The owner's ruling of 2026-12-28: a `release` run executes its fix list at once, with no stop. Nothing here
needed a change to what the addon draws or stores, to a setting or to the library, so nothing was asked.

## Claude's calls

- **The deferred rows were taken.** TS-11 and TS-12 were deferred on Claude's own recommendation. TS-11 lacked a
  delve, which the `contexts` scenario has brought in since. TS-12 was thought to need a state word for test
  mode; a scenario shows it without one.
- **The helpers belong to the fight, not to the zone.** A fight says `helpers = true` and every other pull clears
  them, so `contexts` still walks through the same delve with nobody extra.
- **One segment stands in for a night.** Live, billions come from Overall after a long evening. One 21 x 720 s
  segment reaches the same width in the usual 10 s of wall time.
- **The guardian makes damage only**, so the grid also shows a row with empty cells.

## What goes red

All seen before the code landed: the two new scenarios and the helpers case failed, and so did the cases that
count scenarios and fights. In a scratch copy, a companion id the addon does not know left one unowned row
instead of two, and `secondsPerTick = 60` left no row in the billions.

## Gate

`ka0s-bounded luacheck .`: 0 warnings, 0 errors in 210 files. `lua tests/run.lua`, serial and `--jobs auto`:
2862 passed, 0 failed, 1 skipped (2857 at the baseline).

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-32 | Done | the `TS-32 + TS-33 + TS-34` commit |
| TS-33 | Done | the same |
| TS-34 | Done | the same |
