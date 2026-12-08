# 04 — Execution plan (MultiMeters, LibKa0s v1.129.0)

Each adoption: test first, then code, then `ka0s-bounded luacheck .` 0/0 and `ka0s-bounded lua
tests/run.lua` green, then its own commit; `docs/test-cases.md` and the README badge regenerated when the
count moves. Retail-only TOC, so no second client run.

| # | Files | Test written first | Proving assertion | Commit |
|---|---|---|---|---|
| Re-vendor | `libs/LibKa0s/`, `tests/_kit/`, `CLAUDE.md`, `docs/testing.md`, three stubs, `locales/enUS.lua` | the existing surface-parity suites (red on the copy) | every new public member answered by the stubs | `29f350f` |
| B1 | `core/SkinSetup.lua`, `docs/disabled-state.md` | `tests/test_disabled.lua` Disabled 4b2, 4b3 (green on the old retry, characterization) | one retry per combat run, claimed out of combat; a stood-down ask arms nothing and records the claim; 4b's cancel at stand-down | `f11e8f2` |
| B2 | `settings/Columns.lua`, `settings/General.lua`, smoke PANEL-61 | `tests/test_columns.lua`, `tests/test_options_tabs.lua` (red: gaps 10 and 10 + 8) | `Kit.flushNotes` clean, one library spacer of `ROW_VSPACER` at each site | `35e4e97` |
| B3 | `modules/Sim.lua`, `docs/settings-panel.md` | `tests/test_sim_checkbox.lua` "exactly one page refresh per show and per hide" (green before) and "ShowPanel unwrapped" (red before) | one refresh per edge; `NS.Sim.ShowPanel` is SimPanel.lua's own function | `78b038e` |
