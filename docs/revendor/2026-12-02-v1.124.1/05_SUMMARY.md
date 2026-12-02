# 05 — Summary: LibKa0s v1.124.0 -> v1.124.1 (MultiMeters)

Item RV1241-MM of Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`.

- **Tag:** v1.124.0 -> v1.124.1, base taken from the provenance line (3a). Kit revision 68 -> 68. Eight
  files moved one minor each: WidgetsDragPlace 2, Feed 4, FeedModel 6, FeedRow 5, FeedRowFit 2,
  FeedInput 3, FeedPreview 2, Callout 7. None new, none removed, no skew.
- **Span bundle / base correction:** none.
- **Arrived for free:** every payload `finite` number reader now asks `issecretvalue` before comparing.
  MultiMeters looks up Widgets, Feed and Callout but is not a place-spec host.
- **Candidates:** none. The release adds no member, field or default, so there is nothing to adopt and
  no `02`–`04` files.
- **Blockers:** none (3g). No exact minor or version-key pin in the tests moved.
- **Docs re-pinned:** `CLAUDE.md:62` provenance line and `docs/testing.md:235` kit note, both to v1.124.1.
- **Icons:** the `LibKa0s icons:` line is kept unchanged; the prune removed 362 sound files the copy
  brought back, and no icon. README credits unchanged.
- **Dead stub mirrors:** none.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 201 files; `ka0s-bounded lua
  tests/run.lua` 2703 passed, 0 failed, 1 skipped (2704 total), unchanged, so `docs/test-cases.md` and
  the README badge stay; no Lua file over the 1500-line cap (largest `modules/Window_Header.lua`, 1457).
  Retail-only TOC: no second client run.
