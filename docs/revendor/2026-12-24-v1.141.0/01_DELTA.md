Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of the collection's pre-release remediation run (branch
`feat/2026-12-24-pre-release-remediation`): a re-vendor only. v1.141.0 adds `ForeverDB.IsToy` (ForeverDB 11) and peels the world-to-map spot
tables into the new `ForeverDBSpots.lua` (SPOTS_MINOR 1, loaded by `LibKa0sForever.xml`). Every
changed file is Forever-only, and MultiMeters declares `LibKa0s forever: no.`, so the prune removes
all of them and the shipped tree is unchanged. A non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`, matching the
provenance line before the v1.140.1 re-vendor (`bba626f`^ names v1.140.0). Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 63:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).
    git log -1 --format=%h -- libs/LibKa0s tests/_kit  -> bba626f (line names v1.140.1)

Before the copy, `diff -rq` of both payloads against `git -C ../LibKa0s archive v1.140.1 LibKa0s
testkit` showed only extract-side files the addon's declarations prune. Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC, e26471e9 LK-TOY-REL: v1.141.0, efb3c099 LK-TOY-1: ForeverDB.IsToy, df4c0da9 merge
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDB.lua | 313, LibKa0s/ForeverDBSpots.lua | 324 (new), LibKa0s/LibKa0sForever.xml | 1

The tag is pushed (`git ls-remote --tags origin v1.141.0` -> `10822a12`).

## 3b. Actual version

The vendored minors before the copy were v1.140.1's. Line and bytes agreed.

## 3c. Per-file minor delta

Every file in the tag's `LibKa0s.xml`: no minor moved. In `LibKa0sForever.xml`:

| File | old | new |
|---|---|---|
| `ForeverDB.lua` | `MINOR = 10` | `MINOR = 11` |
| `ForeverDBSpots.lua` | (new) | `SPOTS_MINOR = 1` |

Neither ships in this addon (`forever no`). No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` of both payloads against the
extract: empty. After the prune, only `Only in <extract>/...` lines for the undeclared icons and
sounds and the 8 Forever files.

## 3e. Consumption

No lookup of `LibKa0s-ForeverDB-1.0` outside tests; `tests/test_disabled.lua:142` probes for it with
`true` and expects it absent. The ForeverDB, Recipes and GatherNodes majors are not shipped.

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the kit is byte-identical and the
payloads move together.

## 3g. Contract delta

The only moved major (ForeverDB) is not consumed. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j / 3k. Declarations and whole-folder tests

`LibKa0s icons:` kept unchanged (no icon changed in the range). `LibKa0s forever: no.` kept: no
ForeverDB/Recipes/GatherNodes read outside `libs/` and `tests/_kit`. `MultiMeters.toc:28` lists only
`libs\LibKa0s\LibKa0s.xml`; no TOC change. The prune (`tools/prune-icons.lua` at the tag) removed 362
sound files (no `LibKa0s sounds:` line) and the 8 Forever files (`ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`,
`LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). The test suites that open icon files read
declared names only, and pass.
