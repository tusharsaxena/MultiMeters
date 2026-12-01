Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.112.0 v1.113.0)

# 01 — Delta: the consolidated span bundle (MultiMeters)

Written 2026-12-01 with item RV124-MM of the Ka0sAddonsCommonTasks bundle
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, on branch `feat/2026-12-01-revendor-libka0s-v1-124`, before
that item's copy. This bundle re-vendors nothing. It records three tags that this addon vendored inside
cross-repo runs without writing a bundle of its own:

- `0d2b29a` (2026-11-21) `FU-RV-MM: Re-vendor LibKa0s v1.109.0 (kit revision 59)`, then `437b9b5`, which
  re-copied `Compat.lua` and `Sim.lua` from the re-cut tag
- `e23107e` (2026-11-24) `FB-MM-01: Re-vendor LibKa0s v1.112.0 (kit revision 60)`
- `b53a09a` (2026-11-24) `FB2-MM-01: Re-vendor LibKa0s v1.113.0 (kit revision 60)`, then `ee2a010`, which
  took the re-cut tag

v1.110.0 and v1.111.0 were never vendored here: the provenance line goes from v1.109.0 straight to
v1.112.0. The span's base is **v1.108.0**, the newest recorded bundle (`2026-11-20-v1.108.0/`) and the
provenance line before `0d2b29a`.

## The listing (the standards audit's re-vendor check)

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)     # 2026-08-25
# vendored: tag_at over `git log --since="$horizon 00:00" -- libs/LibKa0s tests/_kit`, plus the
# CLAUDE.md commits that roll the provenance line; recorded: every bundle's tag(s)
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.109.0
v1.112.0
v1.113.0
```

## Per-file change, per step

From `git -C ../LibKa0s diff --name-only <a> <b> -- LibKa0s testkit`:

| Step | Files touched | New files |
|---|---|---|
| v1.108.0 -> v1.109.0 | 12 | `CalloutRoute.lua`, `CalloutSound.lua`, `OptionsComposeMaster.lua`, `SkinPaintNav.lua` |
| v1.109.0 -> v1.112.0 | 11 | none |
| v1.112.0 -> v1.113.0 | 2 | none |
