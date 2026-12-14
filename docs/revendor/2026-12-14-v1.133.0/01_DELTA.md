Delta: LibKa0s v1.132.0 -> v1.133.0

# 01 — Delta (MultiMeters)

Written 2026-12-14 on branch `feat/2026-12-13-issue-batch` (item RV133-MM of Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`), following `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.30.0) with no owner interview, as the run brief orders. Library tag v1.133.0 (commit
`07813e50`), a **local** tag cut on the run branch and pushed only at finalize
(`git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing). Extracted with
`git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools`, never from the working tree. Written before
the copy.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-13-v1.132.0/`, states base v1.131.1, and the provenance line
before its re-vendor `c9ba418` named v1.131.1. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).
git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit   # c9ba418 RV-MM: re-vendor LibKa0s v1.132.0 ...
diff -rq <v1.133.0>/LibKa0s libs/LibKa0s   # DebugLogWindow.lua, plus the undeclared icons and sounds
diff -rq <v1.133.0>/testkit tests/_kit     # clean
```

**Base: v1.132.0.** `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` lists 4 commits, all LK-139
(`183b1cdf` characterization, `cd765532` the fold, `39231f1e` v1.133.0, `07813e50` the release record).
Under the two payload folders `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit`
moves one file: `LibKa0s/DebugLogWindow.lua` (+93 / -10).

## 3b — actual version

The payload matches v1.132.0 file for file outside `DebugLogWindow.lua`. Line and bytes agree.

## 3c — per-file minor delta

| File | old | new |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR = 5` | `WINDOW_MINOR = 6` |

`LibKa0s-DebugLog-1.0` key 24.17.2.6. No file added or removed, no cross-major skew, no `NEEDS_*` floor
rises.

## 3d — both diffs, before the copy

Content differs only in `DebugLogWindow.lua`, the icons this addon does not declare and
`media/sounds/callout` (no `LibKa0s sounds:` line). The kit is identical. No fork.

## 3e — consumption map

`LibKa0s-DebugLog-1.0` is consumed (4 `LibStub(..., true)` sites outside `libs/` and `tests/`); the
console is built by the library through `core/DebugLogSetup.lua`.

## 3f — kit revision

`Kit.VERSION = 75` in the tag and in `tests/_kit/framework.lua`. Unchanged.

## 3g — contract delta

**DebugLogWindow 6** (`docs/api/DebugLog/version-24.17.2.6-docs.md`): the console's title bar passes the
stock `spec.minimize` and one `W.Fold`, so it reads Copy | Clear | minimize | settings | close and Clear
and Copy move one slot inward (Clear -54 to -78, Copy -78 to -102); its minimum width grows by a slot.
The fold is the session's (no `get`/`set`), so no SavedVariables row. The run brief names the known
consumer re-pins (`titleBarOffsets`, `MODULES.DebugLogWindow` 5, the title-bar order).
`grep -rn 'titleBarOffsets\|DebugLogWindow\|WINDOW_MINOR' tests --include='*.lua'` outside `tests/_kit/`
finds none here. **Blockers: none.**

## 3h — tags vendored and never recorded

None. v1.132.0 is recorded in `../2026-12-13-v1.132.0/`.

## 3i — the icon declaration

Kept unchanged, directly under the provenance line:
`LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.`
The console's new mark draws `minimise` and `expand`, both already declared (MM-137's mark draws the same
pair). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke (DIAG-49) is the backstop.

## 3j — tests that assume the whole icon folder

Declared icons only, as at v1.132.0. Not a blocker.
