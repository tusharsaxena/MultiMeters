# 05 — Summary (MultiMeters, LibKa0s v1.130.0 -> v1.130.1)

## The tag

v1.130.0 -> **v1.130.1** (commit `0fb3ee3e`, pushed to origin), base from the `CLAUDE.md` provenance line
(3a), confirmed by the last payload commit `2f87daa` and a clean payload diff against v1.130.0. Kit
revision 73 -> **74**. **No file moves a minor**: all 113 files in the tag's `LibKa0s.xml` keep their
v1.130.0 minors, no file is added or removed, no `NEEDS_*` floor rises, and there is no cross-major skew.
Step 0 printed `ok` for all 21 roster addons. No base correction is owed, and 3h found all 84 vendored tags
recorded, so no span bundle was written.

## The copy

Both payloads copied whole from the tag in `0fd20cf`. Before the prune, the content and byte diffs were
empty in both directions on both payloads. After it, `libs/LibKa0s` differs from the tag only by the
`Only in <tag>/…/media/icons` lines (the undeclared icons) and `Only in <tag>/LibKa0s/media/sounds: callout`
(no `LibKa0s sounds:` line). `tests/_kit` matches the tag exactly; three kit files changed in git
(`README.md`, `framework.lua`, `run-automated-tests.sh`). The provenance line moved to v1.130.1, and the
`LibKa0s icons:` line under it was **kept** (23 names, unchanged). The tag's `tools/prune-icons.lua` re-ran:
kept 26 icon files of the tag's 5842 (5816 removed) and removed 362 sounds, exactly the set the addon
already shipped without, so git sees no media change. A second run reported `removed 0` for both. No
provenance split, no README provenance line, no credit change, no dead stub mirror. `docs/testing.md`'s
kit note now names revision 74 with LibKa0s v1.130.1.

## Class A — delivered by the copy

SF-LIB (KC-AT-1), kit revision 74: the automated-test runner counts and tables perf rows wider than five
columns. This addon's `tests/perf.lua` prints five, so its recorded figures come out the same.

## Contract blocker

**None.** No LibStub minor moved, so no library contract moved; the kit runner is the only changed
contract, and no host suite pins `KIT_VERSION`.

## Adopted

Nothing. No class B or class C candidate exists in this range.

## Declined

Nothing. No GitHub issue owed (and this run makes no GitHub writes).

## Skipped or unreached

Nothing.

## Gates

Retail only (`CLAUDE.md` names no `KA0S_KIT_CLIENT=forever` run), in the foreground. Every changed file
stays under 1500 lines. Line endings follow `git check-attr eol`: CRLF on the touched docs and
`CLAUDE.md` (CR count equal to line count), LF on `tests/_kit/run-automated-tests.sh` (0 CR).

| Point | luacheck | tests |
|---|---|---|
| `0fd20cf` re-vendor | 0/0 in 202 files | 2746 passed, 0 failed, 1 skipped (count unchanged; `docs/test-cases.md` and badge stay at 2746) |

The owner's in-client smoke stays the backstop for the icon declaration, unchanged by this tag.
