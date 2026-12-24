# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (pushed tag, `fbbd6953`). The base comes from the CLAUDE.md
  provenance line. Kit revision 81 unchanged. Callout 8 -> 9 (CalloutSettings 7 -> 8),
  WaypointArrow 5 -> 6 (WaypointArrowSettings 3 -> 4), Toast 5 -> 6, Feed 5 -> 6 (FeedModel 9 -> 10,
  FeedInput 3 -> 4). No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed what the
  copy brought back: undeclared icons, 362 sound files and the 8 Forever files. No TOC change, no
  README credit change, no dead stub mirror.
- **Delivered free (class A):** nothing visible; the moved majors are not consumed.
- **Blockers:** none (3g).
- **Adopted / declined:** none. Deferred: the four modules' new settings, to the next settings
  coverage pass, should one of them ever be adopted. No issue filed.
- **Gate:** `lua tests/run.lua` (Retail; MultiMeters ships Retail only) 2846 passed, 0 failed,
  1 skipped (2847); `luacheck .` 0 warnings / 0 errors in 210 files; `tests/perf.lua` exit 0. No
  authored Lua changed, so the 1500-line cap, `docs/test-cases.md` and the README test badge are
  unaffected.
