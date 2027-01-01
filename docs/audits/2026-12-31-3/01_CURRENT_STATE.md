# 01 — Current state (Ka0s Multi Meters, 2026-12-31, third run)

## Run identity

- **Repository:** MultiMeters, branch `feat/2026-12-30-pre-release`, HEAD `8fd5962`, clean tree.
- **Kind:** **Addon** (`dev-copilot-profile`: `kind=addon reason=toc:## Interface`, and a roster row).
- **Standard:** **v2.154.0 (2026-12-31)**, fetched from raw GitHub: the index and all 33 section files. They are
  identical to the sibling checkout `../WowAddonStandards` at `e0d5927`, which is `origin/master`.
- **Playbook:** `AUDIT.md`, from the same fetch.
- **Roster row** (`ADDONS.md:29`): Clients **Retail**; launcher entries Enabled, Locked, Test mode, Sim mode, Show
  window; picker preview `test`.
- **ID prefix:** `MM-A-`. The last bundle, `docs/audits/2026-12-31-2/`, ended at MM-A-51.
- **Vendored LibKa0s:** **v1.152.0** (published; the tag is `dab58d1`), test kit revision **84**.

**Why a third run on one day.** The standard moved from v2.153.1 to v2.154.0. Its one new rule is the save box
(`standalone-windows`, `options-ui-§36`, anti-pattern #151).

**How deep the read went.** `AUDIT.md` was read in full, and so were the change between the two standard versions and the
change to this addon since the last audit (`24635b4..8fd5962`). The mechanical checks and the disabled-state
measurements were run again, not copied. The other section files were read where a check needed them. A row below
with no finding rests on those checks, on the kit suites, and on the earlier read of code that has not changed.

## Snapshot

| Section | State |
|---|---|
| `layout` | 212 authored Lua files, none over 1500 lines (largest `settings/Schema_Compose.lua`, 1488). |
| `toc-file`, `clients` | `## Interface: 120107`, version 2.2.0, both Retail gating lines. 77 authored Lua files load. No client check in the addon's code. |
| `library-stack` | `libs/LibKa0s` is v1.152.0: no file differs. Only undeclared icons, the callout sounds and the Forever files are absent, as root `CLAUDE.md` declares. `tests/_kit` is identical. |
| Shared modules | Console, options, slash, perf, lifecycle, launcher, skin, sim, media, export and tests come from the library, each with a descriptor and a stub here. No private copy. |
| Art | `media/` holds logos and screenshots only. The two `SetAtlas` calls (`modules/HeaderControls.lua:332`, `modules/Window_Header.lua:719`) are fallbacks under a shipped icon. |
| Save boxes | **Compliant.** No window of this addon builds a stored text box. The *Window name* box is a settings page row on AceGUI's own EditBox, stored on Enter. The export dialog's whisper box is the library's, in a dialog with its own send button. |
| `slash-commands` | Feature verbs refuse on one line under either hold, each with the right words. Reserved verbs, `config`, the bare slash and the schema CLI answer. |
| Disabled state | A real teardown on one latch with two holds. With every window open: 0 registrations, 0 windows, 0 `OnUpdate`, and no write from an event. |
| `preview-mode` | Test mode ends at combat start and is refused in combat, **except when the addon was stood down as combat began** (MM-A-53). |
| `standalone-windows` | Meter windows carry close, settings and lock. Insights carries close and settings, and its missing minimize mark is a register row. **The Insights and Export title bars do not name the addon** (MM-A-52). |
| `skinning`, `frame-layering`, `events-frames-taint` | Kit skin suites green; no absolute strata or level; one combat-gated panel open. |
| `debug-logging` | Refusals from the menu, the key, Insights and the settings pages now reach the log. One answered question waits for the debug step. |
| `performance` | 56 budget checks, 0 over. |
| `documentation` | Every live doc and frozen store is in the map. The hub is 546 lines (MM-A-06). |
| `midnight-quirks.md` | The vendored block is identical to `client-quirks.md`, stamped v2.154.0. |
| README | H1 `# Multi Meters (Retail)`, linked badges, Usage 1198 words, no numbered list, no library inventory. |
| `line-endings`, `packaging`, `lint` | 0 files disagree with the pin; every dot-entry is accounted for; no top-level `ignore`. |
| `versioning-git`, `releasing` | 2.2.0 is released. This chain is preparing the next version. |

## Gates as run

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 212 files |
| `lua tests/run.lua --jobs 4` | 2946 passed, 0 failed, 1 skipped, 2947 total |
| Complexity suite, no bundle | 0 warnings, 7060 functions, highest CCN 15 |
| `lua tests/perf.lua` | 56 checks, 0 over |

## Recorded deviations

`docs/ARCHITECTURE.md` § *Documented deviations* has ten rows. None is counted in `02_DEVIATIONS.md`, v2.154.0 changed no
rule they cite, and **no re-check trigger has fired** as far as the code can show:

- `lib.ClassColor(unit, standIn)` still takes a unit (`libs/LibKa0s/Core.lua:465`), so the `NS.ClassRGB` row stands.
- `settings/ColumnBlocks.lua:53-54` and `modules/Tooltip.lua:107` still hold the art their rows cite.
- The new row, Insights without a minimize mark, stands: Insights still saves no position or size.
