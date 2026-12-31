# Summary: LibKa0s v1.151.0 -> v1.151.1

- **Base:** v1.151.0, from the provenance line. Options 44 to 45, OptionsWidgets 50 to 51, OptionsSaveBox and WidgetsSaveBox
  1 to 2. Test kit 84, unchanged. No span bundle and no base correction.
- **Delivered by the copy:** the green edge on Window name outlives a later redraw, and an unchanged refresh makes no garbage.
- **Blocker, fixed:** the options descriptor's `applyDefault` answers true or false, with a case.
- **Adopted, declined, asked:** nothing. No candidate.
- **Declarations:** icons and forever lines kept. The prune kept 26 icon files and removed 5,816, all 362 sound files, and
  `LibKa0sForever.xml` with the nine files it loads: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `ForeverDBSources.lua`, `Recipes.lua`, `RecipesForever.lua` and
  `GatherNodes.lua`. No TOC line and no README credit changed.
- **Gate:** `lua tests/run.lua` with `--jobs 4` and with `--jobs 1`, 2876 passed, 0 failed, 1 skipped; `luacheck` 0/0.
- **Open upstream:** both tags are local until the save box run's merge.
