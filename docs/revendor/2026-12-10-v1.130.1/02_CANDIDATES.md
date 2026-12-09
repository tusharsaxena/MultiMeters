# 02 — Candidates (MultiMeters, LibKa0s v1.130.0 -> v1.130.1)

Sources, in order: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (4 commits: the v1.130.0 merge,
`67f4cb8f` kit revision 74, `8fbfb952` v1.130.1, `0fb3ee3e` its release record); the tag's `CHANGELOG.md`
block `## v1.130.1`; and the `Since` markers of every major whose minor moved, of which there are none
(`01_DELTA.md` 3c). The one document that moved is `docs/api/testkit/version-74-docs.md`, read against
`version-73-docs.md`. There was no contract blocker (`01_DELTA.md` 3g).

## Class A — reached the addon on the re-vendor alone (delivered, not offered)

| Item | What arrives | Evidence |
|---|---|---|
| SF-LIB (KC-AT-1), kit revision 74 | `tests/_kit/run-automated-tests.sh`'s perf suite counts and tables scenario rows wider than five columns. This addon prints five (`tests/perf.lua:874-877`), so its recorded figures and `RESULTS.md` Perf table come out the same; the change protects a sixth column added later | CHANGELOG `## v1.130.1`; `docs/api/testkit/version-74-docs.md` *What changed* |

## Class B — host change required

**None.** v1.130.1 adds no public surface, descriptor field, row type or seam. The kit doc says "no kit
suite is added, removed or renamed, and no public member moves", and no library file changed.

## Class C — whole-module adoption

**None.** No major is new in this range.
