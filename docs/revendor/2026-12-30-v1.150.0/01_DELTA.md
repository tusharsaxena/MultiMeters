Delta: LibKa0s v1.149.0 -> v1.150.0

Written by the `/dev-copilot:wow-pre-release` chain, step `libka0s`. The payload comes from the tag (`git -C ../LibKa0s
archive v1.150.0 LibKa0s testkit tools`), never from the library's working tree.

## Base

`grep -n '[Bb]undles' CLAUDE.md` named v1.149.0. The last commit that touched either payload
(`git log -1 --format=%H -- libs/LibKa0s tests/_kit`) is `8275967`; its `CLAUDE.md` names v1.149.0 and its parent's v1.148.0,
which is the base the bundle `2026-12-29-v1.149.0` states. No correction is owed.

The vendored-and-unrecorded listing printed nothing (104 tags vendored since the store's first bundle, 104 recorded), so no
span bundle is owed.

## Payload before the copy

`diff -rq`, with and without `--strip-trailing-cr`, of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the
undeclared icons and sounds, `LibKa0sForever.xml` and the nine files it loads are missing here. Nothing had forked.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.149.0 v1.150.0 -- LibKa0s testkit` names three files.

| File | Old | New | Here |
|---|---|---|---|
| `LibKa0s/ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |
| `testkit/framework.lua` | 83 | 84 | Copied (`Kit.VERSION`) |
| `testkit/degradation.lua` | | | Copied: a ForeverDB stand-in's `RecipeTaught` is held to nil |

Every other shipped file is at the same minor in both. After the prune `libs/LibKa0s/` is byte for byte what it was.

## Kit pairing

Kit 84 lands in the same commit as the library, as the rule for v1.9.0 and newer asks.

## Majors this addon looks up

Bus, Charts, Compat, Core, DebugLog, Env, Export, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash,
Stepper, Tooltip, Widgets. None of them moved.

## Contract changes under those majors

None: the one major that moved, ForeverDB, is not looked up here.

## Blockers

None. No suite pins `KIT_VERSION` 83 or `ForeverDBCreatures` 5, and no suite holds a ForeverDB stand-in to the surface
(`tests/test_disabled.lua` only asks LibStub whether the major is there).

## Declarations

- **Icons:** kept, 23 names. `tests/test_mediasetup.lua` holds the drawn names against the line, the set the tag's
  `docs/releasing.md` says the library draws is all in it, and `ph:chat-text` is `modules/HeaderControls.lua:200`.
- **Forever:** `no.` kept. No addon code reads ForeverDB, Recipes or GatherNodes. `MultiMeters.toc:28` loads `LibKa0s.xml`,
  and no TOC line names `LibKa0sForever.xml`.
