# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 83 -> 84.
- **For free:** nothing the player sees; the shipped library files are unchanged.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune removed 5816 undeclared icon files, 362 sound files and the ten
  Forever files (`LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSources.lua`,
  `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `Recipes.lua`, `RecipesForever.lua`), the same set as before.
- **README credits:** unchanged. Open Iconic and Phosphor ship, and both are credited.
- **Docs:** `docs/testing.md` said kit revision 82 with v1.145.0; it now says 84 with v1.150.0.
- **Adopted:** nothing. **Declined:** nothing. With nothing to build there is no `04_EXECUTION_PLAN.md`.
- **Gate:** `lua tests/run.lua` 2857 passed, 0 failed, 1 skipped, and the same with `--jobs auto`. `luacheck` 0/0 in 210
  files.
