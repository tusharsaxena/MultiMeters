# MultiMeters: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 9d34a15e. The owner confirmed it on 2027-01-02.
- Set by:
  - b8ec4c1 SETTINGS D-1: Add Show tooltips and Maximum deaths
  - 917b6e8 SETTINGS D-3: Add Insights window scale
  - 13129e3 SETTINGS D-2: Add Column spacing beside Row spacing
  - c5c5e35 RV-MM: re-vendor LibKa0s v1.148.0 and add Tool window scale

The whole proposal is in the ready record: `git show 9d34a15e^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added Show tooltips, which can switch off a window's tooltips, and Maximum deaths, which sets how many deaths the Deaths tooltip lists (0 lists them all)
- Added Column spacing for the gap between columns, and Insights window scale and Tool window scale on General > Window
- The Insights window has a settings button, and the Insights and Export title bars now say Multi Meters
- The export window says when its rows are test mode samples or come from a simulation
- Turning the addon off now closes the export and simulator windows, and turning it back on during a fight no longer brings back test mode's made-up players
