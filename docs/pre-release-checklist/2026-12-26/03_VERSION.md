# MultiMeters: version proposal, 2026-12-26

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Helper's proposal: minor, 2.2.0
- **Proposed: patch, 2.1.1** (lowered from the commit words). The owner confirmed it, and the bump wrote it
  (7732df3, TOC 2.1.0 -> 2.1.1).
- `proposal.flags`: none (no default key removed over the range)

## Levels lowered from the commit words

- 548db7c2 "README: Usage in feature sub-sections": helper read minor; the diff only moves and tightens README
  text, nothing new a player can use. Patch (wording).
- 67d1971a "PL-R-MultiMeters: VIRT + CACHE: deaths panel page and redraw only on a new model": helper read minor;
  the commit body and diff show a performance change (Insights reads recaps for the first page of 10 only and
  redraws on a new model), no new surface. Patch.

## Commits that set the level (patch)

- 0a6cd49e export modal moved onto LibKa0s-Export-1.0's window (same feature, library window).
- 1eb1bee5 Columns block editor on the pooled reorder list; b3109e4c CSV by the library serializer.
- 70e46eb7, f9aa5fc8, 451dffdd, 6009d88e, 449f6583, 67d1971a, 9fb15023: perf and loads.
- bf24efdc icon art cropped 0.08 through the library; 29a78a26 window titles without "Ka0s".
- aa5dbfbb README names `/mm config`, .luacheckrc comment; df8202d1 TS3-31 test/sim re-look (tests and docs).
- e2f4027b `bindRow` split for the complexity gate (behaviour unchanged); 7732df31 the release commit itself.
- Re-vendors: LibKa0s v1.137.0 to v1.142.0.
- Commits touching only `.pkgmeta`-ignored paths set no level.

No settings row, slash verb or `NS.API.v1` member was added or removed, so nothing reaches minor or major.
