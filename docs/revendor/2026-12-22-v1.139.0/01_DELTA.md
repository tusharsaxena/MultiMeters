Delta: LibKa0s v1.138.0 -> v1.139.0

# 01 — Delta (MultiMeters)

Written 2026-12-22 on branch `feat/2026-12-22-ir-followups` (item FU-RV-MultiMeters of
Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`), following `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.31.2) non-interactively. The run's plan decides the adoptions (FU-MM-EXPORT lands after this
commit), so nobody was interviewed and no GitHub issue was filed. Library tag v1.139.0 (commit `d4f23162`), a
**local** tag (`git -C ../LibKa0s ls-remote --tags origin v1.139.0` prints nothing). Extracted with
`git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools`, not from the working tree.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-22-v1.138.0/`, states base v1.137.0. The provenance line before its
re-vendor (`e977a68`) named v1.137.0 (`git show e977a68^:CLAUDE.md`). **ok**, so no correction is owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 63:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).
git show "$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)":CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0
diff -rq --strip-trailing-cr <v1.138.0>/LibKa0s libs/LibKa0s   # only undeclared icons, media/sounds and the 7 pruned Forever files
diff -rq --strip-trailing-cr <v1.138.0>/testkit tests/_kit     # clean
```

**Base: v1.138.0.** `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` lists 10 commits (the merge of
v1.138.0's branch, FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV and three FU-LK-REL).
`git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit` moves 9 files (+2153 / -186), all under
`LibKa0s/`; the kit does not move.

## 3b — actual version

The payload matched v1.138.0 file for file (3a's diff), so the line and the bytes agree.

## 3c — per-file minor delta

Loop over the tag's `LibKa0s/LibKa0s.xml`, old (vendored) against new (tag); only moved files listed.

| File | old | new |
|---|---|---|
| `TooltipBlock.lua` | `MINOR = 4` | 5 |
| `TooltipBlockRoles.lua` | `ROLES_MINOR = 1` | 2 |
| `WidgetsReorder.lua` | `REORDER_MINOR = 8` | 9 |
| `WidgetsReorderPool.lua` | `POOL_MINOR = 1` | 2 |
| `WidgetsVirtualBand.lua` | `BAND_MINOR = 1` | 2 |
| `ExportWindow.lua` | `WINDOW_MINOR = 3` | 4 |
| `ExportChat.lua` | (new) | `CHAT_MINOR = 1` |
| `OptionsTabbed.lua` | `TABBED_MINOR = 5` | 6 |

No file was behind the claimed tag, so there is no cross-major skew. `LibKa0sForever.xml` and its six files did
not move (pruned here under `forever: no`).

## 3d — both diffs

Recorded after the copy in 05_SUMMARY.md: before the prune, the content diffs (`--strip-trailing-cr`) must be
empty for both payloads.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings | awk -F: '{print $NF}' | sort | uniq -c
```

Bus, Charts, Compat, Core, DebugLog, Env, Export (1, `modules/Export.lua:150`), Launcher, Lifecycle, Media,
Options (3), Perf, Pool, Schema, Sim (6), Skin (4), Slash, Stepper, Tooltip (5), Widgets (10). The moved majors
this addon consumes are **Widgets** (Reorder, ReorderPool, VirtualBand), **Options** (OptionsTabbed) and
**Export** (ExportWindow, ExportChat; the addon reads only `Serialize` today, its window is its own
`modules/Export_Modal.lua`). TooltipBlock moved and is not consumed.

## 3f — kit revision

`Kit.VERSION` 81 -> **81** (`tests/_kit/framework.lua:20`, the tag's `testkit/framework.lua:20`). Both payloads
are still copied whole in one commit, which satisfies the pairing rule by construction.

## 3g — contract changes under unchanged signatures

Read against CHANGELOG v1.139.0 (*What a consumer owes*) and the consumed majors' documents at the tag:

- **OptionsTabbed 6** (`docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md:39`):
  a degraded stub checked by `Kit.assertSurfaceParity` adds `KeepOwn` and `KeepDefer`. This addon's
  `settings/OptionsSetup.lua` stub list (KeepProbe at `:423`) is that stub, so this is a **blocker**.
- **WidgetsReorderPool 2 / WidgetsReorder 9** (`docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md`):
  every new option is opt-in, and a list that passes none is minor 1's. `settings/ColumnBlocks.lua:272` passes
  none of `kinds`, `height`, `measured`, `firstRows`, `step`, so nothing moves.
- **WidgetsVirtualBand 2**: internal re-entry guard; no member moves. This addon draws no band.
- **ExportWindow 4 / ExportChat 1** (`docs/api/Export/version-2.4.1-docs.md`): a descriptor with none of the
  new fields draws minor 3's modal; this addon opens no library window yet. A suite pinning the Export
  `MODULES` or hand-typing its files would owe a re-pin; this addon has neither (`grep -rn ExportWindow tests`
  finds nothing).
- `OptionsCompose.lua` did not move, so the `__AttachCompose` site (`settings/Schema_Compose.lua:326`) is
  unaffected.

### Blockers (fixed in the re-vendor commit, only as far as green)

1. **Options stub parity.** `settings/OptionsSetup.lua` adds `KeepOwn` and `KeepDefer` to the degraded no-op
   list. With no library nothing is kept, and no page of this addon calls either.

## 3h — vendored tags never recorded

Run per the spec from the store's horizon (2026-08-25). The listing is empty, so no span bundle was written.

## 3i — icon declaration and the Forever opt-in

Kept as is: `CLAUDE.md:64` (23 names) and `CLAUDE.md:65` `LibKa0s forever: no.` This commit adds no catalog
name. `MultiMeters.toc` lists only `libs\LibKa0s\LibKa0s.xml` (`:28`), as `no` requires. No provenance split.

## 3j — tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
```

Hits: `tests/test_mediasetup.lua:90/115/126` (declared names only), `tests/test_options_panel.lua:890` (`info`,
declared) and two comments. None is a blocker.
