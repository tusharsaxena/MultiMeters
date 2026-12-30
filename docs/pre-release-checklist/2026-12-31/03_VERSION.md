# MultiMeters: version proposal, 2026-12-31

- Base: 2.2.0 (2.2.0-release)
- Level: minor
- **Proposed: 2.3.0.** The owner confirms it.
- `proposal.flags`: none (no default key removed). No setting, slash verb or `NS.API.v1` member was removed.
- W4 does not hold: player files changed.

## Commits since the tag

| Commit | Level | Reason |
|---|---|---|
| 137a724 README: How the grid works heading (documentation-§1 item 6), the segment menu's order, and two questions | patch | player files changed, nothing new named |
| 1e53b52 DOCS: sync docs with the code (36 addon-wide rows, observed perf nesting, WebP showcase deck), and two dead-export questions | none | touches only paths .pkgmeta ignores |
| 66aad73 TS-32 + TS-33 + TS-34: test/sim re-look 2026-12-30, with a delve and a raid night scenario | minor | raised from patch: adds `/mm sim start delve` and `/mm sim start night`, two options a player can use |
| 6d9aaa3 DEBUG: debug coverage check of 2026-12-30, and its 18 questions | none | touches only paths .pkgmeta ignores |
| b5805ea SETTINGS: settings panel review of 2026-12-30, and its 22 questions | none | touches only paths .pkgmeta ignores |
| 2485377 AUDIT: standards audit of 2026-12-30 against v2.153.1, and its six questions | none | touches only paths .pkgmeta ignores |
| 14632f9 Re-vendor LibKa0s v1.150.0 (test kit revision 84) | none | touches only paths .pkgmeta ignores |
| ffb44e6 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 56ca66e MM-64: new ceilings for four Insights perf checks, for the secret checks of the fitted chart columns | none | touches only paths .pkgmeta ignores |
| 8275967 R2-MM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 5d783a3 Smoke: the owner passed the 4 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| a8bd0f6 RV-MM-F: a re-dressed composed row says its default | patch | player files changed, nothing new named |
| ae039b3 MM-171: mark sample exports | patch | player files changed, nothing new named |
| c5c5e35 RV-MM: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds the Tool window scale setting |
| 3db5f58 Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 9ed23da Re-vendor LibKa0s v1.145.0: the chart bars reach close to their names and numbers, and an open Insights window follows a new font | patch | lowered from minor: chart columns fitted to their text and a redraw on a new font, no new option |
| f3bb8de Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| a0cc4a4 Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 03871c2 Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 0f358cf Re-vendor LibKa0s v1.143.0: the Insights cards take the figure box look | patch | reads as a fix, re-vendor or wording change |

## Drafted highlights for the next version

Drafted by this chain's version step, which checked them for AI phrasing with the humanize skill; not the owner's words. They cover what is committed at
137a724. Accepted code, settings or debug work needs a new draft.

- Added a Tool window scale slider on General > Window, from 0.5 to 2. It sizes the debug console and the copy, export, simulator, performance and skin picker windows. Your meter windows keep their size<br>
- Insights cards now show a small label over a larger white figure, and the chart bars reach close to their names and numbers where there used to be a wide gap<br>
- In test mode or a simulation, the export window and its CSV copy window now carry a strip saying the rows aren't real. The exported text is unchanged<br>
- Added two Sim mode fights. `/mm sim start delve` puts Valeera beside you, and `/mm sim start night` plays a raid night of over four hours with totals in the billions<br>
- More settings tooltips now state their default value

Perf sentence: none. The addon ships tests/perf.lua, and the suite ran in the trial.
