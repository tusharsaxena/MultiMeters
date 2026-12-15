Delta: LibKa0s v1.134.0 -> v1.135.0

# 01 — Delta (MultiMeters)

Written 2026-12-16 on branch `feat/2026-12-16-owner-feedback-r8b` (item R8B-RV1 of Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`), following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2)
with no owner interview: the run's grip brief (`plan-data/grip-brief.md`) pre-decides the adoption. Library
tag v1.135.0 (commit `ec4c6d03`), a **local** tag (`git -C ../LibKa0s ls-remote --tags origin v1.135.0` prints
nothing). Extracted with `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools`, never from the working
tree.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-15-v1.134.0/`, states base v1.133.0, and the provenance line before
its re-vendor named v1.133.0. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).
diff -rq --strip-trailing-cr <v1.134.0>/LibKa0s libs/LibKa0s   # only the undeclared icons and media/sounds
diff -rq --strip-trailing-cr <v1.134.0>/testkit tests/_kit     # clean
```

**Base: v1.134.0.** `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` lists 4 commits (the fade/fold
merge, R8B-LK1 `c6f27cd2`, R8B-LK2 `07386942` and its release record `ec4c6d03`). Under the two payload
folders `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit` moves 4 files (+103 / -41).

## 3b — actual version

The payload matched v1.134.0 file for file. Line and bytes agree.

## 3c — per-file minor delta

| File | old | new |
|---|---|---|
| `Core.lua` | `MINOR = 21` | `MINOR = 22` |
| `Widgets.lua` | `MINOR = 32` | `MINOR = 33` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 6` | `HEADER_MINOR = 7` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 3` | `MASTER_MINOR = 4` |

No payload file is added or removed, no major is new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d — both diffs, before and after the copy

Before: content differs in the 4 moved files. After the copy, `diff -rq --strip-trailing-cr` is empty for
both payloads; after the prune only the undeclared icons and `media/sounds/callout` (362 files, no
`LibKa0s sounds:` line) remain as `Only in <tag>` lines.

## 3e — consumption map

`LibKa0s-Core-1.0` (through `core/CoreSetup.lua`), `LibKa0s-Widgets-1.0` and `LibKa0s-Options-1.0` are
consumed, so every moved major reaches this addon.

## 3f — kit revision

`Kit.VERSION` stays 76. Both payloads move together.

## 3g — contract delta

- **Core 22, `MakeResizable`'s `isLocked`**: additive. A grip built without it behaves as at Core 21
  (`grip:Sync()` is a no-op, `grip:IsLocked()` answers false). Not a blocker.
- **WidgetsHeader 7, `Fold` with no `gripShown`**: this addon passes `gripShown`, so the fold behaves as at
  minor 6 until R8B-GRIP. Not a blocker.
- **Widgets 33, `Footer`'s right inset**: this addon builds no `W.Footer` with `opts.resize`. Not a blocker.
- **OptionsComposeMaster 4, the Lock frame tooltip** now reads "Stop the frame being dragged or resized.":
  no suite here pins the old sentence (`grep -rn 'being dragged' tests --include=*.lua`, outside `_kit`).
- **`SyncResizeGrips` on the Core table**: `core/CoreSetup.lua` stubs no Core library table (its degraded
  arm publishes flat `NS` members), and `Kit.assertSurfaceParity` is not run against Core here. Nothing owed.
- No suite here pins `Core` 21, `Widgets` 32, `WidgetsHeader` 6 or `OptionsComposeMaster` 3.

## 3h — tags vendored and never recorded

None. v1.134.0 is recorded in `../2026-12-15-v1.134.0/`.

## 3i — the icon declaration

Kept unchanged, directly under the provenance line (23 names). Core 22 draws no new icon; the prune put
`media/icons/` back to the same set. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`,
WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j — tests that assume the whole icon folder

Declared icons only, as at v1.134.0. Not a blocker.
