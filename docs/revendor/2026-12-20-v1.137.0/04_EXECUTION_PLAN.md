# 04 — Execution plan (MultiMeters, LibKa0s v1.135.0 -> v1.137.0)

This step carries only the copy and the blocker fixes (01_DELTA, *Blockers*), in one commit:
`PL-RV-MultiMeters: re-vendor LibKa0s v1.137.0`. Gate: `ka0s-bounded lua tests/run.lua` (and `--jobs auto`),
`ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/perf.lua` exit 0, the 1500-line cap.

Every class-B adoption is planned and implemented in `PL-R-MultiMeters` (steps 2-3 of the run), each with a
characterization or failing test first and its own commit, per the run's `04_EXECUTION_PLAN.md` M4.
