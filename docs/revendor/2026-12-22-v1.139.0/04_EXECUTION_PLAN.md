# 04 — Execution plan (MultiMeters, v1.138.0 -> v1.139.0)

1. **FU-RV-MultiMeters** (this commit): both payloads from tag v1.139.0, the provenance line rolled, the icon
   and Forever declarations kept, the prune, and the 3g blocker (`KeepOwn`, `KeepDefer` in the degraded Options
   stub list, `settings/OptionsSetup.lua`). Gate: `lua tests/run.lua` (and `--jobs auto`), `luacheck .` 0/0,
   `tests/perf.lua` exit 0, all through `ka0s-bounded`.
2. **B1, FU-MM-EXPORT**: built by its own item in the run (Ka0sAddonsCommonTasks
   `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` §2.5), with its own tests first and its own commit. Not part of
   this re-vendor commit.
