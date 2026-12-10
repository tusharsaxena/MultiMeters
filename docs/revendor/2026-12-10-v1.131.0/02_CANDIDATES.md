# 02 — Candidates (MultiMeters, LibKa0s v1.130.1 -> v1.131.0)

Sources, in order: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (8 commits, `01_DELTA.md` 3a); the
tag's `CHANGELOG.md` block `## v1.131.0`; and the documents of every major whose minor moved:
`docs/api/Perf/version-18.1.1.14-docs.md` against `version-17.1.1.14-docs.md`,
`docs/api/TooltipBlock/version-3-docs.md` against `version-2-docs.md`, and the Options document keyed
`41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2` against its predecessor. No contract blocker
(`01_DELTA.md` 3g).

## Class A — reached the addon on the re-vendor alone (delivered, not offered)

| Item | What arrives | Evidence |
|---|---|---|
| PF-LK-01, Perf 18 | `/mm perf` reports print `(no bucket fired)` under an empty bucket table instead of a bare header | CHANGELOG `## v1.131.0`, *An empty bucket table says so*: "What a consumer owes: nothing in code" |
| PF-LK-04, OptionsSkinPicker 13 / Queue 3 | A player close of the first-run picker settles a store with no skin on `Skin:DefaultSkin()`. Here `NS.SkinChoice` already answers `NS.DEFAULT_SKIN` (`core/SkinSetup.lua:126`, `:465-467`), so the close already wore the client default; the settle is a no-op that now backs it. Pinned by a new case in `tests/test_skin_picker.lua` (both clients, close control and Escape) | CHANGELOG `## v1.131.0`, *A skin picker closed with no choice leaves the client's default skin* |

## Not applicable

| Item | Why |
|---|---|
| PF-LK-02, TooltipBlock 3 (`perfParent`) | This addon does not look up `LibKa0s-TooltipBlock-1.0` (`01_DELTA.md` 3e). The optional field would be a class B candidate only for a host with a block |

## Class B — host change required

**None** that this addon could take: the only new surface, TooltipBlock's `perfParent`, is on a major this
addon does not consume.

## Class C — whole-module adoption

**None.** No major is new in this range. (TooltipBlock is in the payload and unconsumed, as it was at
v1.130.1; nothing in this range changes the premise, and the run brief adopts nothing beyond the delta.)
