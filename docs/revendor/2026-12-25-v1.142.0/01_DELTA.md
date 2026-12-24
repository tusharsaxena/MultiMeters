Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of the collection's second pre-release remediation round (branch
`feat/2026-12-25-pre-release-remediation-2`): a re-vendor only, payload and provenance line.
v1.142.0 is the library's first settings coverage pass: opacity, tag line size and fade-out
settings on the call-out, an opacity setting on the waypoint arrow and on the toast feed, and an
opacity setting plus a sound channel on the toast. MultiMeters looks up none of those four majors,
so nothing it draws changes. A non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`. Before
the v1.141.0 re-vendor (`28c7c39`), the provenance line named v1.140.1 (`28c7c39^`). Result: `ok`.
No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 63:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).
    git log -1 --format=%h -- libs/LibKa0s tests/_kit  -> 28c7c39 (its line names v1.141.0)

Before the copy, `diff -rq` of both payloads against `git -C ../LibKa0s archive v1.141.0 LibKa0s
testkit` showed only extract-side `Only in` lines for files the addon's declarations prune
(undeclared icons, the sound packs, the Forever files). Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, c92eb69c PIL-BLD-LK: release v1.142.0 (settings coverage) and its build items
       (592718af call-out, db0f4b4c arrow, 25bbd0c8 toast, 9b62f339 feed, 256e544a register,
       f238286e review fixes) plus release records
    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit
    -> Callout.lua 53, CalloutSettings.lua 22, Feed.lua 8, FeedInput.lua 12, FeedModel.lua 7,
       Toast.lua 59, WaypointArrow.lua 25, WaypointArrowSettings.lua 17
       (8 files, 177 insertions, 26 deletions); testkit unchanged

The tag is pushed (`git ls-remote --tags origin v1.142.0` -> `fbbd6953`).

## 3b. Actual version

The vendored minors before the copy were v1.141.0's. Line and bytes agreed.

## 3c. Per-file minor delta

Every other file in the tag's `LibKa0s.xml` keeps its minor.

| File | old | new |
|---|---|---|
| `Callout.lua` | `MINOR = 8` | `MINOR = 9` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 7` | `SETTINGS_MINOR = 8` |
| `WaypointArrow.lua` | `MINOR = 5` | `MINOR = 6` |
| `WaypointArrowSettings.lua` | `SETTINGS_MINOR = 3` | `SETTINGS_MINOR = 4` |
| `Toast.lua` | `MINOR = 5` | `MINOR = 6` |
| `Feed.lua` | `MINOR = 5` | `MINOR = 6` |
| `FeedModel.lua` | `MODEL_MINOR = 9` | `MODEL_MINOR = 10` |
| `FeedInput.lua` | `INPUT_MINOR = 3` | `INPUT_MINOR = 4` |

No cross-major skew: the whole folder moved together.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` of both payloads against the
extract: empty. After the prune, only `Only in <extract>/...` lines for the undeclared icons, the
362 sound files and the 8 Forever files.

## 3e. Consumption

    grep -rnE 'LibKa0s-(Callout|Feed|WaypointArrow|Toast)-1\.0' --include='*.lua' . \
      | grep -v -e '^./libs/' -e '^./tests/_kit'
    -> no hits

None of the four moved majors is looked up by the addon's own code.

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the kit is byte-identical, and the
two payloads still move together.

## 3g. Contract delta

The moved majors (Callout, WaypointArrow, Toast, Feed) are not consumed, and the release says every
new setting defaults to the old literal ("nothing a player sees changes until a host stores one").
**Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j / 3k. Declarations and whole-folder tests

`LibKa0s icons:` kept unchanged (no icon changed in the range). `LibKa0s forever: no.` kept.
`MultiMeters.toc` lists only `libs\LibKa0s\LibKa0s.xml`; no TOC change. The tag's
`tools/prune-icons.lua` removed the undeclared icons, 362 sound files (no `LibKa0s sounds:` line)
and the 8 Forever files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
`ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`,
`RecipesForever.lua`). No suite assumes the whole icon folder.
