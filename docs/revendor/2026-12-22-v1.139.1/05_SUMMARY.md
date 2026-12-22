# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.` and `LibKa0s forever: no.` kept. The prune removed the 7 Forever paths and cut the icon folder back to the declaration, as at v1.139.0. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the search box's re-fire loop is gone (FU-LK-SBLOOP).
- **Blockers:** none (3g).
- **Adopted / declined:** none; no issue filed.
- **Gate:** Retail only (roster Clients: Retail): `ka0s-bounded lua tests/run.lua` 2846 passed, 0 failed, 1 skipped (2847); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 210 files; `tests/perf.lua` exit 0 (56 checks, 0 over); the 1500-line cap holds (no authored file changed).
