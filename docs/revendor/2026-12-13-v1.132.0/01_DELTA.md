Delta: LibKa0s v1.131.1 -> v1.132.0

# 01 — Delta (MultiMeters)

Written 2026-12-13 on branch `feat/2026-12-13-issue-batch` (item RV-MM of Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`), following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0).
Library tag v1.132.0 (commit `0c70eaf4`), a **local** tag cut on the run branch and pushed only at
finalize (`git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing). Extracted with
`git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools`, never from the working tree. Written before
the copy.

The run brief pre-decides the scope: the whole-folder re-vendor, the LibKa0s#138 sample "you" where test
or sim draws the player, and this addon's open LibKa0s#135 rows. The header fold (LK-137) is **not**
adopted here; it is item MM-137, after this one. There is no owner interview.

## Step 0 — pre-flight

Run for this addon. Its newest single-tag bundle, `2026-12-10-v1.131.0/`, states base v1.130.1, and the
provenance line before its re-vendor `61ae476` named v1.130.1
(`git show 61ae476^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). **ok**, no correction
owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # b961afa RV-1311: re-vendor LibKa0s v1.131.1
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.131.1
diff -rq <v1.131.1>/LibKa0s libs/LibKa0s   # only the undeclared icons and media/sounds/callout
diff -rq <v1.131.1>/testkit tests/_kit     # clean
```

The two walks agree and the payload is v1.131.1's. **Base: v1.131.1.**
`git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` lists 10 commits (`173ca1e1` LK-138, `a5e713a3`
LK-137, `b517dfd6` LK-136, `3f6c5604` LK-135, `8a432870` LK-FP, `534096c5` LK-TABS, `05ef2fc2` LK-EUI,
`af5e44a2` LK-REV, `9371f3da` and `0c70eaf4` LK-TAG). Under the two payload folders
`git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit` moves 11 files: `LibKa0s.xml`,
`OptionsComposeMaster.lua`, `OptionsTabs.lua`, `Perf.lua`, `Sim.lua`, `SkinEUI.lua`,
`WidgetsFramePick.lua` (new), `WidgetsHeader.lua`, and the kit's `README.md`, `framework.lua` and
`real_name.lua` (new).

## 3b — actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches v1.131.1 file
for file (the 3a payload diff is clean). Line and bytes agree.

## 3c — per-file minor delta

The spec's loop over the tag's `LibKa0s.xml`; every file not listed here is unchanged.

| File | old | new |
|---|---|---|
| `OptionsTabs.lua` | `TABS_MINOR = 18` | `TABS_MINOR = 19` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | `MASTER_MINOR = 3` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | `HEADER_MINOR = 5` |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR = 1` |
| `SkinEUI.lua` | `EUI_MINOR = 4` | `EUI_MINOR = 5` |
| `Sim.lua` | `"LibKa0s-Sim-1.0", 8` | `"LibKa0s-Sim-1.0", 9` |
| `Perf.lua` | `"LibKa0s-Perf-1.0", 18` | `"LibKa0s-Perf-1.0", 19` |

One file is new (`WidgetsFramePick.lua`, loaded after `WidgetsDragPlace.lua`), none is removed. No
cross-major skew, no `NEEDS_*` floor rises.

## 3d — both diffs, before the copy

Content and bytes against the tag differ only in the files above, the icons this addon does not declare
(`Only in <tag>/LibKa0s/media/icons`) and `media/sounds/callout` (no `LibKa0s sounds:` line, so none, by
the kit's rule). The kit differs only in the three kit files above. No fork.

## 3e — consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`:
28 majors, unchanged from v1.131.1. Among those that moved: `LibKa0s-Options-1.0` (27 sites),
`LibKa0s-Widgets-1.0` (41), `LibKa0s-Skin-1.0` (45), `LibKa0s-Sim-1.0` (15), `LibKa0s-Perf-1.0` (4).
No new major in the payload.

## 3f — kit revision

`Kit.VERSION = 75` in the tag, `74` in `tests/_kit/framework.lua`. Both payloads move in one commit.
No suite here pins `KIT_VERSION`.

## 3g — contract delta

Every major that moved is consumed here. Read against each document's predecessor:

- **OptionsTabs 19** (`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`):
  an opt-in `muted` on a tab spec. Nothing moves for a host that passes none (this addon passes none).
- **OptionsComposeMaster 3** (same document): the `lockIsPreview` Lock frame sentence. This addon does
  not set `lockIsPreview` (`grep -rn lockIsPreview` finds it only under `libs/`), so its tooltip is
  unchanged.
- **WidgetsHeader 5 / WidgetsFramePick 1** (`docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`):
  `HeaderButtons`' `spec.minimize` is opt-in; `modules/HeaderControls.lua` passes its minimize mark as
  an `extras` entry and no `minimize` field, so no stock mark is built and the strip is unchanged.
  `W.Fold` and the frame picker are new members nothing here calls yet.
- **SkinEUI 5** (`docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`): under `eui`, a
  checkbox's `borderInset`/`hover` reach EllesmereUI. Additive.
- **Sim 9** (`docs/api/Sim/version-9.3.13.7-docs.md`): three lib-level members. No instance member moves;
  no suite here stubs the Sim library table by name.
- **Perf 19** (`docs/api/Perf/version-19.1.1.14-docs.md`): the record's `context.client` and the report's
  leading `client:` line. No suite here counts a report's context lines or matches a `who:` line
  (`grep -rn 'who:\|ContextLines' tests` finds nothing outside the kit).

Host-supplied members (`grep -rn '__Attach[A-Za-z]*'`): only `settings/Schema_Compose.lua`'s
`__AttachCompose` hook, whose contract did not move in this range.

**Blockers: none.**

## 3h — tags vendored and never recorded

The spec's listing (vendored versus recorded since the store's horizon, 2026-08-25) prints:

```
v1.131.1
```

v1.131.1 was vendored by `b961afa` (RV-1311, the v1.131.1 hotfix sweep, 2026-12-12) with no bundle. The
consolidated span bundle `../2026-12-13-v1.131.1-v1.131.1/` records it.

## 3i — the icon declaration

Kept unchanged, directly under the provenance line:
`LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.`
It already names `minimise` and `expand`, the two arts LK-137's stock minimize mark draws, so MM-137
needs no declaration change. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`,
WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j — tests that assume the whole icon folder

`tests/test_mediasetup.lua` and `tests/test_options_panel.lua:889` open declared icons only; they passed
on v1.131.1 with the same declaration. Not a blocker.
