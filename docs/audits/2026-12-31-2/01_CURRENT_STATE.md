# 01 — Current state (Ka0s Multi Meters, 2026-12-31, second run)

## Run identity

- **Repository:** MultiMeters, branch `feat/2026-12-30-pre-release`, HEAD `79067c8`, clean tree.
- **Kind:** **Addon** (`dev-copilot-profile`: `kind=addon reason=toc:## Interface`, and a roster row).
- **Standard:** **v2.153.1 (2026-12-30)**, read from the sibling checkout `../WowAddonStandards` at `2a41941`: clean
  tree, and HEAD equals `git ls-remote origin refs/heads/master`. No network copy was fetched.
- **Playbook:** `AUDIT.md` from the same checkout.
- **Roster row** (`ADDONS.md:29`): Clients **Retail**; launcher entries Enabled, Locked, Test mode, Sim mode, Show
  window; picker preview `test`.
- **ID prefix:** `MM-A-`. The last bundle, `docs/audits/2026-12-31/`, ended at MM-A-51.
- **Vendored LibKa0s:** **v1.152.0**, test kit revision **84**. The tag is local to `../LibKa0s` so far.

**Why it ran again the same day.** `prerelease.py holds` named `0ef1221`, which changed code outside a chain. Since
the last audit the branch also carried out that audit's answers and the settings, debug, docs, test/sim and README steps.

**How deep the read went.** `AUDIT.md` and `slash-commands-§7` were read in full, and so was the diff of `core/`,
`defaults/`, `modules/` and `settings/` since `5b07ab9`. The mechanical checks were run again, not copied. A section
below with no finding rests on those checks, on the kit suites, and on the earlier read of code that has not changed.

## Snapshot

| Section | State |
|---|---|
| `layout` | 212 authored Lua files, none over 1500 lines (largest `settings/Schema_Compose.lua`, 1488). |
| `toc-file`, `clients` | `## Interface: 120107`, version 2.2.0. 77 authored Lua files load. No client check outside the library. |
| `library-stack` | `libs/LibKa0s` is v1.152.0 byte for byte, apart from undeclared icons, the callout sounds and the Forever files the root `CLAUDE.md` declares out. `tests/_kit` is identical. |
| Shared modules | Console, options, slash, perf, lifecycle, launcher, skin, sim, media, export and tests come from the library, each with a descriptor and a stub here. No private copy. |
| Art | No private copy of a library icon. The two `SetAtlas` calls (`modules/HeaderControls.lua:332`, `modules/Window_Header.lua:719`) are fallbacks under a shipped icon. |
| `slash-commands` | Feature verbs refuse on one line under either hold, each with the right words. |
| Disabled state | A real teardown on one latch with two holds: zero registrations remain and no timer of this addon stays armed. **Three windows that were open stay on screen** (MM-A-50). |
| `standalone-windows` | Titles use the bare name; meter windows carry close, settings and lock. Insights now has the settings gear, and so owes a minimize mark or a register row (MM-A-48:followup). |
| `skinning`, `frame-layering`, `events-frames-taint` | Kit skin suites green; no absolute strata or level; one combat-gated panel open. |
| `options-ui` | The 2026-12-30 settings rulings are carried out. The new rows are in `docs/schema.md` and `docs/settings-panel.md` and have blank smoke rows. |
| `debug-logging` | The 2026-12-30 rulings are carried out. Two later answers wait for the debug step. |
| `performance` | 56 budget checks, 0 over. |
| `documentation` | Every live doc and frozen store is in the map. The hub is 545 lines (MM-A-06). |
| `midnight-quirks.md` | The vendored block is identical to `client-quirks.md`, stamped v2.153.1. |
| README | H1 `# Multi Meters (Retail)`, linked badges, Usage 1198 words, no numbered list, no library inventory. |
| `line-endings`, `packaging`, `lint` | 0 files disagree with the pin; every dot-entry is accounted for; no top-level `ignore`. |
| `versioning-git`, `releasing` | 2.2.0 is released. The 2026-12-31 pre-release record reads *blocked*; this chain is working through it. |

## Gates as run

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 212 files |
| `lua tests/run.lua --jobs 4` | 2934 passed, 0 failed, 1 skipped, 2935 total |
| Complexity suite, no bundle | 0 warnings, 7029 functions, highest CCN 15 |
| `lua tests/perf.lua` | 56 checks, 0 over |

## Recorded deviations

The nine rows of `docs/ARCHITECTURE.md` § *Documented deviations* were read against v1.152.0 and the standard. None is
counted in `02_DEVIATIONS.md`, and **no re-check trigger has fired** as far as the code can show:

- `lib.ClassColor(unit, standIn)` still takes a unit (`libs/LibKa0s/Core.lua:465`), so the `NS.ClassRGB` row stands.
- `BarBorder` still has no way to decline a skin's real style (`libs/LibKa0s/SkinPaintExtras.lua:941`).
- `settings/ColumnBlocks.lua:53-54` and `modules/Tooltip.lua:107` still hold the art their rows cite.
