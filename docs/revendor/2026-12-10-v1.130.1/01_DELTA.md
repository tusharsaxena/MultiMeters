Delta: LibKa0s v1.130.0 -> v1.130.1

# 01 — Delta (MultiMeters)

Written 2026-12-10 on branch `feat/2026-12-10-side-findings`, following `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.13.1). Library tag v1.130.1 (commit `0fb3ee3e`, on origin:
`git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints `871239e8… refs/tags/v1.130.1`), extracted with
`git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools`, never from the working tree. Written before the
copy.

v1.130.1 is a kit-only release: SF-LIB, KickCD's side finding KC-AT-1 of the 2026-12-09 addon polish, fixed
in the kit's runner. CHANGELOG `## v1.130.1`: "every file at its v1.130.0 minor, and the test kit at
revision **74**. No payload file changes, no major is new, and no `NEEDS_*` floor rises."

## Step 0 — pre-flight

The roster-wide pre-flight (the spec's Step 0 script, run from this repo's root) printed `ok` for all 21
addons. MultiMeters' newest single-tag bundle, `2026-12-09-v1.130.0/`, states base v1.129.0, and the
provenance line before its re-vendor `2f87daa` named v1.129.0. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)        # 2f87daa (LG: re-vendor LibKa0s v1.130.0)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.130.0
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md              # (none)
diff -rq <v1.130.0>/testkit tests/_kit                        # clean
diff -rq <v1.130.0>/LibKa0s libs/LibKa0s                      # only the pruned icons and media/sounds/callout
```

The two answers agree. **Base: v1.130.0.** `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` lists 4
commits (`97540632` the v1.130.0 merge, `67f4cb8f` kit revision 74, `8fbfb952` v1.130.1, `0fb3ee3e` the
release record). `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1` reports 22 files changed; under the two
payload folders only `testkit/README.md`, `testkit/framework.lua` and `testkit/run-automated-tests.sh`
move. Nothing under `LibKa0s/` changes.

## 3b — actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the library
at v1.130.0 file for file (113 constants; the 3a payload diff is clean). Line and bytes agree.

## 3c — per-file minor delta

```sh
for f in $(git -C ../LibKa0s show v1.130.1:LibKa0s/LibKa0s.xml | grep -oE 'file="[^"]+\.lua"' | cut -d'"' -f2); do
  ... compare old and new MINOR constants ...
done
```

All 113 files the tag's `LibKa0s.xml` lists: **no minor moved**, no file is new, none was removed. No
cross-major skew, no `NEEDS_*` floor rises.

## 3d — both diffs, before the copy

```sh
diff -r --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s   # content
diff -r                     <tag>/LibKa0s libs/LibKa0s   # bytes
diff -r --strip-trailing-cr <tag>/testkit tests/_kit
diff -r                     <tag>/testkit tests/_kit
```

- `libs/LibKa0s`: content and bytes both report only `Only in <tag>/LibKa0s/media/icons…` (the undeclared
  icons) and `Only in <tag>/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line). The library payload
  is already the tag's.
- `tests/_kit`: content and bytes agree, three files differ (`README.md`, `framework.lua`,
  `run-automated-tests.sh`), exactly the diffstat's three.
- No `Only in libs/LibKa0s` or `Only in tests/_kit` line: nothing removed upstream survives here. No
  line-ending drift.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'
```

Unchanged from v1.130.0: Core 66, Skin 44, Widgets 41, Options 27, Compat 21, Tooltip 18, Sim 15, Media 15,
Verdict 10, Pool 7, Slash 5, Feed 5, Perf 4, IconBrowser 4, DebugLog 4, Bus 4, Schema 3, Item 3, Env 3,
Callout 3, Recipes 2, Lifecycle 2, Launcher 2, WaypointArrow 1, Role 1, ForeverDB 1, Export 1, Charts 1.
No major moved, so the intersection 3g reads is empty.

## 3f — kit revision

```sh
grep -n 'Kit.VERSION' <tag>/testkit/framework.lua tests/_kit/framework.lua
# <tag>/testkit/framework.lua:20:Kit.VERSION = 74
# tests/_kit/framework.lua:20:Kit.VERSION = 73
```

**73 -> 74.** Both payloads are copied whole in one commit, so the pairing rule is met by construction.
Revision 74 (`docs/api/testkit/version-74-docs.md`, *What changed*) changes one file,
`run-automated-tests.sh`: the perf suite now counts and tables a scenario row with more than five fields
(every field from the third on a number), where revision 73 took only `NF==5` rows. A five-column table
renders byte for byte as before. No kit suite is added, removed or renamed, and no public member moves.
No host suite pins `KIT_VERSION` or `Kit.VERSION`
(`grep -rnE 'KIT_VERSION|Kit\.VERSION' tests --include='*.lua' | grep -v /_kit/` is empty), so nothing
re-pins.

This addon's `tests/perf.lua` prints five columns (`tests/perf.lua:874-877`, `%-22s %8s %11s %10s %12s`,
the second an integer), so its automated-test bundles already counted every scenario under revision 73,
and their `## Perf` table renders the same under 74.

## 3g — contract delta

No LibStub minor moved, so no library major's contract can have moved: there is no API document pair to
read for any major this addon drives. The one changed contract is the kit's runner (3f), which is a
consumer-side tool, not a seam this addon hands members to. The `__Attach*` site in host code
(`settings/Schema_Compose.lua:326-354`, `optlib.__AttachCompose`) is untouched by this tag.

### Blockers

**None.**

## 3h — tags vendored and never recorded

The listing from `AUDIT.md`'s re-vendor check, horizon `2026-08-25` (the store's first bundle), walking
`libs/LibKa0s`, `tests/_kit` and the `CLAUDE.md` commits that roll the line: 84 tags vendored, every one
recorded. **Empty output, no span bundle.**

## 3i — the icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md
# 63:LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.
```

The next non-blank line after the provenance line (62), which the provenance sentence ends. **Kept
unchanged.** v1.130.1 changes nothing under `LibKa0s/`, so it adds no library-drawn icon, and its
CHANGELOG *What a consumer owes* names only the whole-folder `tests/_kit/` re-vendor. As before: hand
lists have drifted (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and
the owner's in-client smoke is the backstop, since a pruned icon still resolves to a path and draws blank.

## 3j — tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
```

`tests/test_mediasetup.lua:90-126` and `tests/test_options_panel.lua:889-890` open declared names only;
`tests/prose_waivers.lua:16` and `tests/test_headercontrols.lua:612` are comments. **None is a blocker.**

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` is empty.
