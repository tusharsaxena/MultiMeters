# Test and sim mode re-look, 2026-12-31: the plan and ledger

Files 01 to 03 are frozen; only the ledger moves.

## Approval

The owner's ruling of 2026-12-28: a `release` run executes its fix list at once, with no stop. Nothing here
needed a change to what the addon draws or stores, to a setting or to the library, so nothing was asked.

## Claude's calls

- **A raise is a flag on the death**, not a driver of its own: the mate is dead for no tick, so their totals still
  pass a billion and the night's widest text stays.
- **Fifteen, on ticks 4 to 18**: three past the shipped 12, so 0 and the default draw different lists.
- **Only a raised death is stamped back in time.** The other scenarios' deaths still read seconds ago (TS-6).

## What goes red

Seen before the code landed: the new driver case (a second mate died instead of the same one), `night` by step
and by run (no deaths) and the fight table case.

## Gate

`ka0s-bounded luacheck .`: 0 warnings, 0 errors in 214 files. `lua tests/run.lua`, with `--jobs 4` and `--jobs 1`:
2947 passed, 0 failed, 1 skipped (2946 at the baseline). `lua tests/perf.lua`: 56 checks, 0 over.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-35 | Done | the `TS-35` commit |
