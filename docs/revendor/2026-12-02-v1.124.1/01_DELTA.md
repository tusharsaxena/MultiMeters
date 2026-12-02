Delta: LibKa0s v1.124.0 -> v1.124.1

# 01 — Delta (MultiMeters)

Written 2026-12-02 for item RV1241-MM of the Ka0sAddonsCommonTasks bundle
`docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`, on branch `fix/2026-12-02-libka0s-v1-124-1`, before the copy.
Library tag v1.124.1 (commit `2189d2e0`). The release is a hotfix of private number readers; it adds no
surface, so this bundle covers Steps 0 to 4 and 8 only (no `02`–`04`).

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-01-v1.124.0/`, states base v1.113.0; the provenance line before
its re-vendor `fff06c4` named v1.113.0. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)        # fff06c4 (RV124-MM)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.124.0
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md              # (none)
diff -rq <v1.124.0>/testkit tests/_kit                         # clean
diff -rq <v1.124.0>/LibKa0s libs/LibKa0s                       # only the pruned icons and sounds (1638 "Only in <extract>")
```

The two answers agree. **Base: v1.124.0.** `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` lists 6
commits; `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1 -- LibKa0s testkit` reports 8 files changed,
63 insertions and 18 deletions, all under `LibKa0s/`. The kit is untouched.

## 3b — actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the
library at v1.124.0 file for file (the 3a payload diff is clean). Line and bytes agree.

## 3c — per-file minor delta

Every file in the tag's `LibKa0s.xml`; the eight below moved, every other file is unchanged. No file is
new or removed.

| File | Old | New |
|---|---|---|
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 1` | `PLACE_MINOR = 2` |
| `Feed.lua` | `MINOR = 3` | `MINOR = 4` |
| `FeedModel.lua` | `MODEL_MINOR = 5` | `MODEL_MINOR = 6` |
| `FeedRow.lua` | `ROW_MINOR = 4` | `ROW_MINOR = 5` |
| `FeedRowFit.lua` | `FIT_MINOR = 1` | `FIT_MINOR = 2` |
| `FeedInput.lua` | `INPUT_MINOR = 2` | `INPUT_MINOR = 3` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 1` | `PREVIEW_MINOR = 2` |
| `Callout.lua` | `MINOR = 6` | `MINOR = 7` |

Version keys: Widgets `31.4.7.18.3.8.8.7.3.2.1` -> `31.4.7.18.3.8.8.7.3.2.2`, Feed `3.5.4.1.2.1` ->
`4.6.5.2.3.2`, Callout `6.1.1.6` -> `7.1.1.6`. No consumer file is behind: no cross-major skew. No
`NEEDS_*` floor rises.

## 3d — both diffs

Taken after the copy (Step 4); see below.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'
```

Of the three majors that moved, this addon looks up LibKa0s-Widgets-1.0 (41 sites), LibKa0s-Feed-1.0 (5)
and LibKa0s-Callout-1.0 (3). It is not a place-spec host (`WidgetsDragPlace`), so the reader that raised
in Aura Master is not on any MultiMeters path.

## 3f — kit revision

`grep -n 'Kit.VERSION'`: 68 in the tag and 68 vendored. The pairing rule is satisfied; both payloads are
copied whole anyway.

## 3g — contract delta

Read `docs/api/{Widgets,Feed,Callout}/version-<old>-docs.md` against `version-<new>-docs.md` at the two
tags. Each new document says "No member, field or default changes" and "What a consumer owes at its
re-vendor: nothing" (Widgets adds that the six place-spec hosts re-run their unlock smoke; MultiMeters is
not one). No MUST appeared, no call site moved. The 11 `__Attach*` sites in this addon hand over nothing
these files changed. **Blockers: none.**

## 3h — tags vendored and never recorded

The audit's walk over `libs/LibKa0s`, `tests/_kit` and provenance rolls since the store's first bundle,
minus the tags the store records: empty output. No span bundle.

## 3i — icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` → line 63, directly under the provenance line. Kept unchanged.

## 3j — tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds only
declared-icon reads (`tests/test_mediasetup.lua`, `tests/test_options_panel.lua:889`) and comments, as at
v1.124.0. No blocker.

## Re-pins

`grep -rnE 'MODULES\.(Feed|Callout|Widgets)|PLACE_MINOR|"31\.|"4\.6\.|"7\.1\.' tests` finds no exact
minor or version-key pin of Widgets, WidgetsDragPlace, Feed or Callout. Docs stating the bundled version
as current: `CLAUDE.md:62` (provenance) and `docs/testing.md:235` (kit revision note). The
`docs/ARCHITECTURE.md:339` and `docs/smoke-tests.md:660` mentions date the RV124A-MM adoption to v1.124.0
and stay.

## 3d / Step 4 — after the copy

`cp -r` of both payloads from the v1.124.1 extract, then `diff -r --strip-trailing-cr` and `diff -rq`
against the extract for `LibKa0s/` and `testkit/`: both empty before the prune. The tag's
`tools/prune-icons.lua` then removed 362 files, all under `media/sounds/` (no `LibKa0s sounds:` line);
the declared icons were already the shipped set. After the prune the only differences are the
undeclared icons and the sounds, as `Only in <extract>` lines. `git status` shows exactly the eight
moved files under `libs/LibKa0s/`.
