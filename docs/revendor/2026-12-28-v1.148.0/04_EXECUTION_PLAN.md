# Execution plan

One commit, RV-MM.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Tests first, red without the row: two cases in `tests/test_fade.lua` (the fourth row, its default and its unit, a write
   through the settings seam, `W.ToolScale`, and an open console resized at once), and the pins in
   `tests/test_settings_pin.lua` and `tests/test_schema.lua`.
3. `toolScale = true` and the two words through `L` in `settings/Schema_General.lua`, `toolScale = 1` in
   `defaults/Profile.lua`. An added key, so no schema step. The loop that stamps the fades' seconds leaves this row a plain
   factor.
4. Docs, and smoke rows PANEL-69 and PANEL-70.
