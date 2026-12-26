# MultiMeters: version proposal, 2026-12-26

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Helper's proposal: minor, 2.2.0 (set by 548db7c2 and 67d1971a)
- **Proposed: minor, 2.2.0.** The owner ruled 2.2.0 for every addon (Ka0sAddonsCommonTasks
  docs/2026-12-26-RELEASE/00_PLAN.md, *Every addon 2.2.0*, 2026-12-26: "for all of the addons, make them a minor
  version increase - so they should all be on 2.2.0 now"), and the bump wrote it (ebe7260, TOC 2.1.1 -> 2.2.0).
- `proposal.flags`: none (no default key removed over the range)

## The owner's ruling and releasing-§3's own reading

Read from the diffs alone, releasing-§3 gives patch (2.1.1, which this record proposed earlier today and the bump
first wrote in 7732df3): the two commits the helper ranked minor do not add anything a player can use.

- 548db7c2 "README: Usage in feature sub-sections": the diff only moves and tightens README text. Patch (wording).
- 67d1971a "PL-R-MultiMeters: VIRT + CACHE: deaths panel page and redraw only on a new model": a performance change
  (Insights reads recaps for the first page of 10 only and redraws on a new model), no new surface. Patch.

The owner then ruled a minor increase for every addon, so the version is 2.2.0. No `X.Y.Z-release` tag had been
cut for 2.1.1, so nothing was deleted; 2.1.0-release stays the base.

## Commits since the tag, by level

- 0a6cd49e export modal moved onto LibKa0s-Export-1.0's window (same feature, library window).
- 1eb1bee5 Columns block editor on the pooled reorder list; b3109e4c CSV by the library serializer.
- 70e46eb7, f9aa5fc8, 451dffdd, 6009d88e, 449f6583, 67d1971a, 9fb15023: perf and loads.
- bf24efdc icon art cropped 0.08 through the library; 29a78a26 window titles without "Ka0s".
- aa5dbfbb README names `/mm config`, .luacheckrc comment; df8202d1 TS3-31 test/sim re-look (tests and docs).
- e2f4027b `bindRow` split for the complexity gate (behavior unchanged); 7732df31 and ebe72602 the release commits.
- Re-vendors: LibKa0s v1.137.0 to v1.142.0.
- Commits touching only `.pkgmeta`-ignored paths (b263c9d, 6bdc384 among them) set no level.

No settings row, slash verb or `NS.API.v1` member was added or removed, so nothing reaches major.
