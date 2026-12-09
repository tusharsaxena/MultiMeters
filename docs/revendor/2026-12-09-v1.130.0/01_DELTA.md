Delta: LibKa0s v1.129.0 -> v1.130.0

# 01 — Delta (MultiMeters)

Written 2026-12-09 for the MultiMeters re-vendor of the Ka0sAddonsCommonTasks run
`docs/2026-12-09-ADDON_POLISH/` (P4 follow-up), on branch `feat/2026-12-09-addon-polish`. Library tag
v1.130.0 (commit `b59690cd`), extracted with `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools`,
never from the working tree. Written before the copy.

## Step 0 — pre-flight

The roster-wide pre-flight printed `ok` for all 21 addons. MultiMeters' newest single-tag bundle,
`2026-12-08-v1.129.0/`, states base v1.124.1, and the provenance line before its re-vendor `29f350f` named
v1.124.1. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)        # 29f350f (RV-MultiMeters, v1.129.0)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.129.0
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md              # (none)
diff -rq <v1.129.0>/testkit tests/_kit                        # clean
diff -rq <v1.129.0>/LibKa0s libs/LibKa0s                      # only the pruned icons and media/sounds/callout
```

The two answers agree. **Base: v1.129.0.** `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` lists 26
commits (the v1.129.0 merge tail, LG-01 to LG-13 and the LG-REL release commits);
`git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit tools` reports 18 files changed, 506
insertions and 82 deletions.

## 3b — actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the library
at v1.129.0 file for file (the 3a payload diff is clean). Line and bytes agree.

## 3c — per-file minor delta

The loop over the tag's `LibKa0s.xml` (113 files, the same 113 the addon carries). Every file not listed is
unchanged; no file is new and none was removed.

| File | Old | New |
|---|---|---|
| `Callout.lua` | `MINOR = 7` | `MINOR = 8` |
| `WaypointArrow.lua` | `MINOR = 3` | `MINOR = 4` |
| `Options.lua` | `MINOR = 40` | `MINOR = 41` |
| `OptionsWidgets.lua` | `WIDGETS_MINOR = 47` | `WIDGETS_MINOR = 48` |
| `OptionsFlow.lua` | `FLOW_MINOR = 3` | `FLOW_MINOR = 4` |
| `OptionsHeader.lua` | `HEADER_MINOR = 1` | `HEADER_MINOR = 2` |
| `OptionsCompose.lua` | `COMPOSE_MINOR = 21` | `COMPOSE_MINOR = 22` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 1` | `MASTER_MINOR = 2` |
| `Sim.lua` | `MINOR = 7` | `MINOR = 8` |
| `SimPanel.lua` | `SIM_PANEL_MINOR = 12` | `SIM_PANEL_MINOR = 13` |
| `SimPanelRender.lua` | `RENDER_MINOR = 5` | `RENDER_MINOR = 6` |

`Schema.lua` and `SimTimeline.lua` change in comments only, so their minors stay. No consumer file is behind
after the copy: no cross-major skew. No `NEEDS_*` floor rises (CHANGELOG v1.130.0, *Versions in this block*).

## 3d — both diffs, before the copy

```sh
diff -rq --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s | grep -v media/icons
diff -rq                     <tag>/LibKa0s libs/LibKa0s | grep -v media/icons
diff -rq --strip-trailing-cr <tag>/testkit tests/_kit
diff -rq                     <tag>/testkit tests/_kit
```

Content and bytes agree on both payloads: the 13 library files the diffstat names differ, plus
`Only in <tag>/LibKa0s/media/sounds: callout` (the sound subset, pruned by declaration, no sounds line);
the 5 kit files the diffstat names differ (`README.md`, `framework.lua`, `prose_lists.lua`,
`prose_selftests.lua`, `secrets.lua`). No `Only in libs/LibKa0s` line: nothing removed upstream survives
here. No line-ending drift. The after-copy diffs are in `05_SUMMARY.md`.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'
```

Lookup sites per major: Core 66, Skin 44, Widgets 41, Options 27, Compat 21, Tooltip 18, Sim 15, Media 15,
Verdict 10, Pool 7, Slash 5, Feed 5, Perf 4, IconBrowser 4, DebugLog 4, Bus 4, Schema 3, Item 3, Env 3,
Callout 3, Recipes 2, Lifecycle 2, Launcher 2, WaypointArrow 1, Role 1, ForeverDB 1, Export 1, Charts 1.
As at v1.129.0, the Callout, WaypointArrow, Verdict, Feed, Charts, ForeverDB, Recipes and Export counts come
from the diagnostics report's probe list (`core/Diagnostics_Runtime.lua`), not from a host that drives the
major. Of the majors that moved, the host drives **Options** and **Sim**; it does not drive **Callout** or
**WaypointArrow**.

## 3f — kit revision

`grep -n 'Kit.VERSION'`: **73** in the tag, 72 vendored. Both payloads are copied whole in one commit, so the
pairing rule is met by construction. Revision 73 brings LG-12 (`Kit.installSecretValue(env)` reaches a
mock env, new `Kit.installSecretType(env)`, `Kit.expose` publishes the secret simulator where the runner
left the key nil) and LG-13 (`prose_lists.lua`'s `SKIPPED_DIRS` adds `docs/seed-research/`,
`docs/test-sim/` and `docs/settings-rework/`). No kit suite a consumer must register in `tests/run.lua` is
added. No host suite pins `KIT_VERSION` or `Kit.VERSION`
(`grep -rnE 'KIT_VERSION|Kit\.VERSION' tests --include='*.lua' | grep -v /_kit/` is empty).

## 3g — contract delta

The majors that moved, intersected with the ones the host drives: **Options** (Options 41, OptionsWidgets 48,
OptionsFlow 4, OptionsHeader 2, OptionsCompose 22, OptionsComposeMaster 2) and **Sim** (Sim 8, SimPanel 13,
SimPanelRender 6). Read: `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`
(v1.129.0) against `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md`
(v1.130.0), and `docs/api/Sim/version-7.3.12.5-docs.md` against `version-8.3.13.6-docs.md`. The Options
diff adds 108 lines; none of them carries a new MUST.

- **OptionsFlow 4 (LG-09): the one behavior change under an unchanged surface.** A rendered row with no
  `subgroup` after a subsection in the same group is now reported through `geterrorhandler` (Options doc
  v41 `:20`; `LibKa0s/OptionsFlow.lua` `reportStray`). The headless mock defines no `geterrorhandler`, so
  the gate cannot see it, and the panel suites render only 11 of this addon's groups. Checked two ways in
  a throwaway copy with the tag landed: a `geterrorhandler` that logs the report, through the whole
  harness (no report); and a walk of every page's `NS.SchemaForPage(page)` in order, reporting a drawn
  row with no subgroup after a subsection in its group (none, on all eight pages). **Not a blocker.**
- **OptionsComposeMaster 2 (LG-03):** the composed *Test mode* row declares `default = false`. This addon
  already passes `defaults = { testMode = false, debugConsole = false }` (`settings/Schema_Compose.lua:580`),
  which still overrides it (Options doc v41 `:87-92`). The row comes out the same. Dropping the now-redundant
  override is a candidate (Step 5).
- **OptionsCompose 22 (LG-04, LG-05):** `needs` is opt-in. The *From skin* / *Use the skin's font* /
  *Use the skin's texture* tooltips are reworded (Options doc v41 `:73`). No host test, smoke row or doc
  quotes the old words
  (`grep -rn "this addon's Skin tab\|Font outline setting" --include='*.lua' --include='*.md'` outside libs,
  the kit and the frozen stores is empty).
- **Options 41 (LG-07):** a new instance member, `O.RefuseInCombat` (Options doc v41 `:40-46`, `:2752`). It
  is additive on the live path. It is a stub gap here, though (Blockers below).
- **OptionsWidgets 48, OptionsHeader 2 (LG-08, LG-06):** opt-in `O.Section{ parent }` and
  `O.PageHeader{ layout }`. The host passes neither.
- **Sim 8 / SimPanel 13 / SimPanelRender 6 (LG-02):** `panel.close = "session"` is new; `true`, `false` and
  absent are unchanged (Sim doc 8.3.13.6). `modules/Sim.lua:316-334` passes no `close`, so nothing moves.
  **LG-01** corrects the Sim 7.3.12.5 document in place (H5, H7, H8, C.11). This addon's docs restate none
  of those rows (`grep -rn '\bH[578]\b\|C\.11' docs/*.md core/SimSetup.lua modules/Sim*.lua` is empty).

The one `__Attach*` site in host code (`settings/Schema_Compose.lua:326-354`, `optlib.__AttachCompose`)
hands over `LSMValues` (the deferred `lsmValues` factory), `InlineButtonPair` and the compose descriptor
(`addonName`, `get`, `profilesPage`, `resetProfile`). OptionsCompose 22 changes none of their call sites or
return shapes.

### Blockers

**One, fixed in the re-vendor commit.** The new public member is missing from this addon's library-absent
Options stub, which the surface-parity suite catches on the first gate after the copy. The trial run in a
throwaway copy read 2741 passed, 1 failed:

| Member | Live source (tag) | Stub to fix | Suite that goes red |
|---|---|---|---|
| `O.RefuseInCombat` | `LibKa0s/Options.lua:549` (`O.RefuseInCombat = O.__combatRefused`); Options doc v41 `:2752` | `settings/OptionsSetup.lua` Helpers stub, beside `SkinNoticeArm` | `tests/test_surface_parity.lua` "parity: the Options stub carries every public member of the live Helpers surface" (`RefuseInCombat is missing (live: function)`) |

The stub answers `false`. Without the library there is no settings panel and no combat lock to refuse
through, and the one shared opener a library-absent install keeps (`/mm resetall`, `NS.ShowResetAll`)
follows the addon's own slash rule (options-ui-§2). No suite pins a minor or the kit revision, so there is
nothing to re-pin.

## 3h — tags vendored and never recorded

The listing from `AUDIT.md`'s re-vendor check, horizon `2026-08-25` (the store's first bundle), walking
`libs/LibKa0s`, `tests/_kit` and the `CLAUDE.md` commits that roll the line: 83 tags vendored, every one
recorded. **Empty output, no span bundle.**

## 3i — the icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md
# 63:LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.
```

The next non-blank line after the provenance line (62), on its own line, which the provenance sentence
ends. **Kept unchanged.** v1.130.0 adds no library-drawn icon to a surface this addon wires: WaypointArrow's
`sampleStrip` (a `TestStrip` icon) and Callout's tag line belong to majors the host does not drive, and the
tag's `CHANGELOG.md` *What a consumer owes* lists name no new catalog name for an Options or Sim host. As
before: hand lists have drifted (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`), and the owner's in-client smoke is the backstop, since a pruned icon
still resolves to a path and draws blank.

## 3j — tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
```

`tests/test_mediasetup.lua:90-126` and `tests/test_options_panel.lua:889` open declared names only
(narrowed at the v1.75.0 re-vendor); `tests/prose_waivers.lua:16` and `tests/test_headercontrols.lua:612`
are comments. **None is a blocker**: the trial gate ran them green with the tag landed and pruned.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` is empty.
