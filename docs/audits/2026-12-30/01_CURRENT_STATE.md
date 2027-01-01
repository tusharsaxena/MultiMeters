# 01 — Current state (Ka0s Multi Meters, 2026-12-30)

## Run identity

- **Repository:** MultiMeters, branch `feat/2026-12-30-pre-release`, HEAD `14632f9`, clean tree.
- **Kind resolved:** **Addon** (`dev-copilot-profile`: `profile=wow kind=addon reason=toc:## Interface`;
  listed in `standards/ADDONS.md`).
- **Standard:** **v2.153.1 (2026-12-30)**, read from the sibling checkout `../WowAddonStandards` at
  `2a41941`. Its tree was clean and its HEAD equals `git ls-remote origin refs/heads/master`. No network
  copy was fetched, so there was none to diff against.
- **Playbook:** `AUDIT.md` from the same checkout.
- **Roster row** (`ADDONS.md:29`): Clients **Retail**; launcher entries Enabled, Locked, Test mode, Sim
  mode, Show window; picker preview `test`.
- **Deviation-ID prefix:** `MM-A-`. The last bundle, `docs/audits/2026-12-08/` (v2.127.0), ended at
  MM-A-43, so new IDs start at MM-A-44.
- **Vendored LibKa0s:** **v1.150.0**, test kit revision **84**.

**How deep the read went.** `AUDIT.md`, the changelog since v2.127.0 and `slash-commands-§7` were read
closely. The other section files were read where a check or a change since the last audit led to them, not
all end to end. The sections below without a finding rest on those checks and on the kit suites.

## Snapshot, section by section

| Section | State |
|---|---|
| `layout` | 210 authored Lua files, none over 1500 lines (largest `tests/test_window_header.lua`, 1487; largest shipped `modules/Window_Header.lua`, 1461). |
| `toc-file`, `clients` | `## Interface: 120107`, Retail gate, version 2.2.0, two SavedVariables. 77 authored Lua files load. |
| `library-stack` | `libs/LibKa0s` matches v1.150.0 apart from undeclared icons, the callout sounds and the Forever data the root `CLAUDE.md` declares out. `tests/_kit` is identical. |
| Shared modules | Core, DebugLog, Options, Slash, Perf, Lifecycle, Launcher, Skin, Sim, Media, Charts and Widgets are consumed from the library, with a descriptor and a stub in the addon. No private console, widget maker, dispatcher or test framework. |
| `media` art | No private copy of a library icon. `media/` holds logos and screenshots. The two `SetAtlas` sites (`modules/HeaderControls.lua:332`, `modules/Window_Header.lua:719`) are fallbacks under a shipped icon. |
| `architecture`, `savedvariables` | One write seam (`NS.SetByPath`), 211 schema rows, named non-setting state listed in `docs/schema.md`. |
| `slash-commands` | 24 verbs. The disabled gate works. **There is no perf-hold gate** (MM-A-44). |
| Disabled state | A real teardown on one latch with two holds (`core/LifecycleSetup.lua`), not a draw gate. Two one-frame timers escape it (MM-A-45); the suite has two partial steps (MM-A-46). |
| `launcher` | Left click opens the panel, right click the menu; one key binding. |
| `standalone-windows` | Meter windows carry close, settings and lock. Insights is built as a companion but outlives its owner (MM-A-48). |
| `skinning`, `frame-layering`, `events-frames-taint` | Kit skin suites green; no absolute strata; one combat-gated panel open. |
| `options-ui` | No settings-coverage bundle (`docs/settings/<date>/`) exists, so coverage and wording review are items to do, not findings. |
| `performance` | 56 offline budget checks, 0 over. `DEPENDENCIES.md` declares *Large data: none*. |
| `documentation` | 25 live docs, all in the map. One frozen store has no row (MM-A-47). Hub is 542 lines (MM-A-06). |
| `midnight-quirks.md` | The vendored block is byte-identical to `client-quirks.md`, stamped v2.153.1. |
| README | H1 `# Multi Meters (Retail)`, linked badges, Usage 1171 words, every sub-section under 300. |
| `line-endings`, `packaging`, `lint` | Pin and carve-outs as the standard has them; 0 files disagree with the pin; `.pkgmeta` accounts for every dot-entry. |
| `versioning-git`, `releasing` | 2.2.0 tagged `2.2.0-release` on `f6621a1`; the 2026-12-26 record reads "Verdict: ready". |

## Gates as run

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 210 files |
| `ka0s-bounded lua tests/run.lua` | 2857 passed, 0 failed, 1 skipped, 2858 total |
| Complexity suite, no bundle | 0 functions over CCN 15; 6868 functions, highest 15 |
| `ka0s-bounded lua tests/perf.lua` | 56 budget checks, 0 over |

## Recorded deviations

`docs/ARCHITECTURE.md` § *Documented deviations* holds nine rows. Each was read against LibKa0s v1.150.0
and the standard, and **no re-check trigger has fired**:

- `lib.ClassColor` still takes a unit token, so the `NS.ClassRGB` row stands.
- `S.BarBorder` has no way to decline a skin's real style, so the bar-border row stands.
- The two art citations (`settings/ColumnBlocks.lua:53-54`, `modules/Tooltip.lua:107`) still match the code.

These are accepted and are not counted in `02_DEVIATIONS.md`.

One decline is **not** ratified: `docs/revendor/2026-12-08-v1.129.0/03_DECISIONS.md:17` declined
`isPerfHeld`, with no row in the register. See MM-A-44.
