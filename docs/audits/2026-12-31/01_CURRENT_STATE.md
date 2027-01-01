# 01 — Current state (Ka0s Multi Meters, 2026-12-31)

## Run identity

- **Repository:** MultiMeters, branch `feat/2026-12-30-pre-release`, HEAD `5b07ab9`, clean tree.
- **Kind:** **Addon** (`dev-copilot-profile`: `kind=addon reason=toc:## Interface`, and a roster row).
- **Standard:** **v2.153.1 (2026-12-30)**, read from the sibling checkout `../WowAddonStandards` at
  `2a41941`: clean tree, and HEAD equals `git ls-remote origin refs/heads/master`. No network copy was
  fetched, so there was none to diff against.
- **Playbook:** `AUDIT.md` from the same checkout.
- **Roster row** (`ADDONS.md:29`): Clients **Retail**; launcher entries Enabled, Locked, Test mode, Sim
  mode, Show window; picker preview `test`.
- **ID prefix:** `MM-A-`. The last bundle, `docs/audits/2026-12-30/`, ended at MM-A-49.
- **Vendored LibKa0s:** **v1.151.1**, test kit revision **84**. The tag is local to `../LibKa0s` so far.

**Why it ran again one day later.** `prerelease.py holds` named code changed outside a chain since the last
audit: the save box for *Window name* (`settings/Windows.lua` and its tests). The standard is the same version.

**How deep the read went.** `AUDIT.md` and `slash-commands-§7` were read in full. The mechanical checks were run
again, not copied. The other sections were read where a check or a change led to them, so a section below
with no finding rests on those checks and on the kit suites.

## Snapshot

| Section | State |
|---|---|
| `layout` | 212 authored Lua files, none over 1500 lines (largest `tests/test_window_header.lua`, 1487; largest shipped `modules/Window_Header.lua`, 1461). |
| `toc-file`, `clients` | `## Interface: 120107`, the Retail gate, version 2.2.0. 77 authored Lua files load. No client check outside the library. |
| `library-stack` | `libs/LibKa0s` is v1.151.1 byte for byte, apart from undeclared icons, the callout sounds and the Forever files the root `CLAUDE.md` declares out. `tests/_kit` is identical. |
| Shared modules | Console, options, slash, perf, lifecycle, launcher, skin, sim, media, export and tests come from the library, each with a descriptor and a stub here. No private copy. |
| Art | No private copy of a library icon. The two `SetAtlas` calls (`modules/HeaderControls.lua:332`, `modules/Window_Header.lua:719`) are fallbacks under a shipped icon. No control draws a letter or symbol where the catalog has a mark. |
| `slash-commands` | The disabled gate answers one line per feature verb. **There is no perf-hold gate** (MM-A-44). |
| Disabled state | A real teardown on one latch with two holds: zero registrations and zero armed timers remain. **Three windows that were open stay on screen** (MM-A-50), two one-frame timers escape (MM-A-45), and two test steps are partial (MM-A-46). |
| `standalone-windows` | Titles use the bare name; meter windows carry close, settings and lock. Insights is built as a companion but outlives its owner (MM-A-48). |
| `skinning`, `frame-layering`, `events-frames-taint` | Kit skin suites green; no absolute strata or level; one combat-gated panel open. |
| `options-ui` | The first settings bundle (`docs/settings/2026-12-30/`) has its rulings, all given today and not yet carried out. They are the settings step's work, so none is filed here. |
| `debug-logging` | The same holds for `docs/debug-coverage/2026-12-30/`. |
| `performance` | 0 budget checks over. |
| `documentation` | Every live doc is in the map. One frozen store has no row (MM-A-47). The hub is 544 lines (MM-A-06). |
| `midnight-quirks.md` | The vendored block is identical to `client-quirks.md`, stamped v2.153.1. |
| README | H1 `# Multi Meters (Retail)`, linked badges, Usage 1184 words, every sub-section under 300, no numbered list. |
| `line-endings`, `packaging`, `lint` | 0 files disagree with the pin; every dot-entry is accounted for; no top-level `ignore`. |
| `versioning-git`, `releasing` | 2.2.0 is tagged `2.2.0-release` on `f6621a1`. The 2026-12-31 pre-release record reads *blocked*, which is what this chain is working through. |

## Gates as run

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 212 files |
| `lua tests/run.lua --jobs 4` | 2876 passed, 0 failed, 1 skipped, 2877 total |
| Complexity suite, no bundle | 0 warnings, 6954 functions, highest CCN 15 |
| `lua tests/perf.lua` | exit 0 |

## Recorded deviations

The nine rows of `docs/ARCHITECTURE.md` § *Documented deviations* were read against v1.151.1 and the
standard. None is counted in `02_DEVIATIONS.md`, and **no re-check trigger has fired** as far as the code can show:

- `lib.ClassColor(unit, standIn)` still takes a unit (`libs/LibKa0s/Core.lua:465`), so the `NS.ClassRGB` row stands.
- `BarBorder` still has no way to decline a skin's real style (`libs/LibKa0s/SkinPaintExtras.lua:941`).
- `settings/ColumnBlocks.lua:53-54` and `modules/Tooltip.lua:107` still hold the art their rows cite.

The decline of `isPerfHeld` still has no row. The owner ruled on 2026-12-31 to fix it instead (MM-A-44).
