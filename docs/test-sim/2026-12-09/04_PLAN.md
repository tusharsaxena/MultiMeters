# Test and sim mode re-look, 2026-12-09: Phase 2b plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, executing [03_FIX_LIST.md](03_FIX_LIST.md). Files 01 to 03
are frozen from this approval on; only the ledger below moves.

## Approval

**Decision: approved, with the fix list's recommendations.** The run lead made this call on the owner's
behalf, under the owner's ruling in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/00_PLAN.md` that
this run executes each addon's test-and-sim fix list with the run lead approving. Recorded 2026-12-09,
before any addon code changed. The owner reviews this bundle and the smoke rows before merge, and can
reverse any call below.

The fix list asked no open questions of its own. Its recommendations, taken as the answers:

| Row | Recommendation | Answer |
|---|---|---|
| TS-1 to TS-4 (P1) | Fix | Take all four |
| TS-5 to TS-7 (P2) | Fix | Take all three |
| TS-8, TS-9, TS-10, TS-13 | Fix | Take |
| TS-11 | Defer | Deferred |
| TS-12 | Defer | Deferred |
| TS-14 | Smoke row | Take, with the offline check below added |
| TS-15, TS-17 | Doc | Take |
| TS-16 | Step | Take, with the placement correction below |
| TS-18 | Decline | Declined |
| TS-2 wording | The existing simulator line, unless a test-mode sibling is wanted | A sibling key, so the line names test mode rather than a simulated death |

## Claude's calls

- **TS-1 prints a `[test]` line per row and never resolves the sender.** The shape mirrors the simulator's
  guarded `ChatSender` (`[sim] <chatType>[ -> target]: <line>`), so a player who has seen one recognizes
  the other. SELF is untouched: it never leaves the client. The check sits in `Export.Send`, the one path
  the modal and `/mm export` share, not in `Compat.ChatSender`, so Compat stays a client seam.
- **TS-2 answers false from `openDeathRecap`, so the drill-down draws its own breakdown.** The printed
  line is a sibling key, *Blizzard’s death recap cannot open a test-mode death.*, beside the simulator's.
- **TS-3: the content, checked against wago.tools for build 12.0.5.67823** (the newest 12.0.5 build,
  matching the TOC's `## Interface: 120105`), tables `JournalInstance`, `JournalEncounter`,
  `JournalTierXInstance` (tier 505, *Current Season*), `Map`, `MapDifficulty` and `UiMap`:
  - `dungeon` and `wipe` enter **Magisters' Terrace** (JournalInstance 1300, a Current Season dungeon) and
    fight its first boss, **Arcanotron Custos** (JournalEncounter, instance 1300, order 0).
  - `raid` enters **The Voidspire** (JournalInstance 1307, a Current Season raid) and fights its first boss,
    **Imperator Averzian**.
  - `zone` hops to the open world at **Harandar** (UiMap 2413, a Midnight zone under Quel'Thalas) and
    then into **Windrunner Spire** (JournalInstance 1299, a Current Season dungeon).
  - **Creature ids could not be checked.** wago.tools' `Creature` table is the client's partial cache (it
    holds no boss of either instance). The ids are addon data no reader resolves (they key the enemy row
    of `EnemyDamageTaken` and nothing else), so the bosses take invented ids in the `299001`+ range,
    commented as invented, rather than real-looking numbers nobody verified. Trash already uses the
    invented `200000 + n`.
- **TS-7's four contexts, checked the same way:** arena **Cage of Carnage** (Map 2759, InstanceType 4, the
  newest arena the 12.0.5 `Map` table holds; Midnight adds none), battleground **Slayer's Rise** (Map 2799,
  InstanceType 3, Midnight), delve **The Shadow Enclave** (Map 2952, InstanceType 5, MapDifficulty 208,
  the delve difficulty `core/Compat.lua` probes), scenario **Daggerspine Point** (Map 3074, InstanceType 5,
  MapDifficulty 12, a normal scenario, Midnight). The delve's zone row carries a fourth field, and the
  world's `IsInDelve` answers it.
- **TS-14: the 52 spell ids were checked offline after all.** wago.tools' `SpellName` at 12.0.5.67823
  names every one: the 39 class spells and 3 pet spells of `modules/SimWorld.lua`, its 4 enemy spells, and
  the 6 of `PREVIEW_SPELLS`. A name in `SpellName` is not proof of an icon, so SIM-20 is still added and
  owed.
- **TS-4: spell 348 is *Immolate*** (`SpellName`, 12.0.5.67823), which is what the recap literal now reads.
- **TS-16 goes in `zone`, not in `wipe`.** The fix list put the leave step in `wipe` after the reset, but
  the reset empties every segment, so no Overall row of the departed mate could survive it. In `zone`,
  after the first fight and before the hop to the open world, one mate leaves (`GROUP_ROSTER_UPDATE`), and
  Overall after the last fight still carries that mate's named row from the first. SIM-8 (signed off)
  then changes text, so its Result is cleared; SIM-7 is untouched.
- **TS-6: test mode anchors at its start, the world at each death.** Test mode stamps recaps back from
  `time()` read once per test-mode start (`State.testModeSince`, set by `State.SetTestMode`), 30 s apart
  per id. The fix list anchored the world at `World.New`, but a simulated fight models minutes of combat
  in ten wall seconds, so a death stamped from the build time would land minutes in the future and read
  *0s ago* on a clock showing a time not yet reached. The world reads `time()` in `World.Die` instead.
  Neither clock is drawn from the seeded generator, so the people and numbers do not move.
- **TS-8: the local player becomes row 10, the last.** With *Maximum rows* below 10 the pin draws; at the
  default it is the last row as before. STATE-12 (unsigned) names the marked row.
- **TS-10: a person from another realm than the local player is named `Name-Realm`, in the roster and
  the column both.** The fix list named the source name only, but a row takes its name from the roster
  first (`modules/Aggregator.lua`'s `newRow`), so a source-only change never reached the grid. The live
  grid's names keep the realm where the CSV shows it (EXPORT-31, signed off), so the test roster carries
  it too. Cross-realm is decided against the local player's own library realm (the last row,
  *Sampleiron*), with no realm literal in addon code (the sample-name scan). Three cases that compared
  bare names now compare the person before the realm.
- **TS-13 answers an empty stored list under test mode,** so the picker offers Current and Overall only.
- **Commits.** This plan first, then one commit per fix (TS-14, TS-15 and TS-17 with the docs pass), each
  updating the ledger.

## Rows left for later

| ID | Why |
|---|---|
| TS-11 | Deferred, as recommended. An unowned guardian needs a non-person name, and a delve companion needs a classed `None` source and the delve context. Both are pinned headless (`tests/test_aggregator.lua`, `tests/test_aggregator_identity.lua`). |
| TS-12 | Deferred, as recommended. Billions draw through the client's own abbreviating formatter, and the only clean shape for them is a held state word test mode does not have. |
| TS-18 | Declined, as recommended. Routing `core/Secrets.lua`'s restriction reads through `NS.Compat` to let a simulation pretend would feed plain numbers under a pretended restriction, which proves nothing the secret cases do not, and `Secrets` stays the one inspector by rule. |

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | fd9b452 |
| TS-2 | Done | 0afdab5 |
| TS-3 | Done | 17b87c4 |
| TS-4 | Done | 759fea9 |
| TS-5 | Done | 37afd21 |
| TS-6 | Done | a7e1e19 |
| TS-7 | Done | 55a30b9 |
| TS-8 | Done | 2c793df |
| TS-9 | Done | 40e29e4 |
| TS-10 | Done | 7c55c12 |
| TS-13 | Done | 9e06b50 |
| TS-14 | Done | 72eb08a |
| TS-15 | Done | 72eb08a |
| TS-16 | Done | 4ea0d56 |
| TS-17 | Done | 72eb08a |
