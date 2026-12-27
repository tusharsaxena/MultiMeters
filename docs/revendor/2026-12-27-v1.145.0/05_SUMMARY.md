# Summary: LibKa0s v1.144.0 -> v1.145.0

- **Moved:** Charts 6, ChartsRender 4. The kit stays at revision 82.
- **For free:** the chart bars reach close to their names and numbers.
- **Owed code, done here:** the Insights context passed no `onReskin`, so an open window kept columns fitted to the
  old font; `View.Redraw` (modules/Insights_View.lua) draws it again. Smoke row INSIGHTS-18, not run yet.
- **Adopted / declined:** nothing to decide; the release adds no member.
- **Gate:** `lua tests/run.lua` 2848,0,1 (passed, failed, skipped) on Retail, its one client; luacheck 0/0.
