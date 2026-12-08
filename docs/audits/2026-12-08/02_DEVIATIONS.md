# 02 — Deviations (Ka0s Multi Meters, 2026-12-08)

Audited against **v2.127.0 (2026-12-07)**. Severity is **impact**, not rule strength (`AUDIT.md`
step 5). A doc-only or config-only failure is Low or Info even when the rule it fails is a MUST, and
every entry names the rule it fails.

## Tally, with its basis stated

- **Headline tally (roots only): 16.** Medium 1 · Low 12 · Info 3. High 0.
- **Total including `derived from` dependents: 17.** Medium 1 · Low 13 · Info 3. The one dependent
  is MM-A-38a, derived from MM-A-38.
- **MUST failures, roots only: 12** — MM-A-24, -31, -32, -33, -34, -35, -36, -37, -38, -39, -40, -43.
  MM-A-06 fails a SHOULD. MM-A-41 names a MUST but is recorded as an observation pending a standard
  ruling (see its entry). MM-A-26 and MM-A-42 are observations. Counting MM-A-38a, which also fails a
  MUST, gives 13 including dependents.
- **One entry is reachable by a player:** MM-A-31 (Medium). A combat-deferred skin notice's
  `C_Timer.After` retry can fire after the player disables the addon and write `db.global.skinNotice`.
  Everything else is a record, a doc, a test or a release-process gap.

**Previous run:** 2026-10-07 against v2.76.1, 9 roots and 10 total.

- **Closed (7 roots, 8 entries):** MM-A-19 and MM-A-19a (the re-vendor walk resolves 82 vendored tags
  and 82 recorded, none unrecorded), MM-A-23 (`core/LifecycleSetup.lua:117` now reads
  `architecture-§4`), MM-A-27 (`core/EnvSetup.lua` has no bare-global rung; `:79` says so), MM-A-28
  (the 1.1.0 history row now carries the minimap path sentence, `README.md` Version History), MM-A-29
  (`DEPENDENCIES.md:37` reads "any recent"; no raw `lizard` gate line remains), MM-A-30
  (`tests/test_disabled.lua:519` "Disabled 8b" drives the right click).
- **Still open:** MM-A-24 (its old items are fixed; new drift of the same kind is filed under the same
  ID), MM-A-06 (grown, 578 to 766 lines), MM-A-26 (Info, updated).
- **New:** MM-A-31 to MM-A-43. Five rest on text added since v2.76.1: the `C_Timer.After` clause
  (v2.127.0), the `probe` verb (v2.127.0), `forever-probes.md` (v2.127.0), the composed-words rule
  (v2.88.0) and the trigger-evaluation duty applied to a library minor that shipped on 2026-12-01.

**Register read first.** Nine rows in `docs/ARCHITECTURE.md` → `## Documented deviations`. Eight are
**accepted** (their rules still say what the rows claim, their triggers have not fired, their evidence
resolves; see `03_EVIDENCE.md` §R) and do not count. The ninth is MM-A-34.

---

## MM-A-31 *(new)* — Two `C_Timer.After` callbacks outlive the stand-down, and one writes SavedVariables

- **Section:** `slash-commands-§7` (**MUST**, v2.127.0): "A callback that can fire after a stand-down
  **MUST** be armed on a cancelable timer … and that timer **MUST** be canceled at stand-down." The
  section names this addon's `core/SkinSetup.lua` retry as the measured case.
- **Grade:** **Medium.** Reachable and degrading: a player who disables the addon within five seconds
  of a combat-deferred skin notice gets `db.global.skinNotice` written while disabled, which marks the
  notice seen so it never shows. Not High because the window is five seconds wide and the one value
  written is a one-time notice record, not a setting.
- **What:**
  - `core/SkinSetup.lua:680` arms `_G.C_Timer.After(NOTICE_RETRY, function() … NS.MaybeShowSkinNotice() end)`
    (`NOTICE_RETRY = 5`, `:655`). Its stood-down branch (`:671-674`) calls
    `O.SkinNotice(nil, noticeStore, true)`, and `noticeStore.set` writes `g.skinNotice` (`:665`).
  - `modules/Export.lua:912` arms one `after(Export.SendDelay(i), …)` per queued chat line. The stand-down
    bumps a generation (`core/LifecycleSetup.lua:97-99` → `Export.CancelSend`, `modules/Export.lua:830`)
    so each callback returns at `:913`, but the callbacks still wake: the shape the clause rules out
    "whatever its body checks".
  - Not filed: `settings/OptionsSetup.lua:263`, the 50 ms color-drag throttle, which only a drag on a
    settings control arms and which writes nothing itself.
- **Fix:** move both onto AceTimer (`NS:ScheduleTimer`, which `standDownEvents`' `CancelAllTimers`
  already cancels) or `C_Timer.NewTimer` handles canceled in a stand-down step. Add a `test_disabled`
  case that arms the notice retry, disables, fires timers and asserts zero SV writes.

## MM-A-32 *(new)* — Conformance step 6 discards `__fireUnconditional`'s count and never names the combat-entry event

- **Section:** `slash-commands-§7`, *The conformance test every addon ships*, step 6 (**MUST**), and
  `testing-§12` (a case that cannot go red).
- **Grade:** **Low.** Test coverage; the stand-down itself is correct (step 3 is green by count and
  name).
- **What:** `tests/test_disabled.lua:334` calls `inst.mocks.__fireUnconditional(target, event, "player")`
  and discards the return. The kit documents that "a 0 here means the harness had nothing to fire at,
  not that the addon is quiet" (`tests/_kit/mock_record.lua:620-621`). No assertion shows each event
  reached a handler. `PLAYER_REGEN_DISABLED` is named only in the comment (`:312`), not asserted among
  the fired events.
- **Fix:** sum the returns per event and assert at least 1 each; assert the fired list contains
  `PLAYER_REGEN_DISABLED`; keep the `-- red under:` comment and add the harness-dispatched-nothing
  mutation to it.

## MM-A-33 *(new)* — `db.global.skinNotice` is named non-setting state that no doc names

- **Section:** `architecture-§5`, class (e) (**MUST**, doc-only): named non-setting state is compliant
  when `docs/schema.md` names its key, owner module and every writer; unnamed it is a doc-only MUST
  failure.
- **Grade:** **Low.**
- **What:** `core/SkinSetup.lua:663-666` reads and writes `db.global.skinNotice` through the library's
  `O.SkinNotice` store. `docs/schema.md`'s `db.global` block (`:25-29`) lists `schemaVersion`,
  `roster` and `minimap` only; `grep -rn skinNotice docs/ README.md CLAUDE.md` returns nothing.
- **Fix:** add `skinNotice` to the `db.global` block with one naming sentence (owner
  `core/SkinSetup.lua`, writer `noticeStore.set` via `O.SkinNotice`), and note it under the AceDB
  defaults if it needs none.

## MM-A-34 *(new)* — A register row's re-check trigger fired with LibKa0s v1.123.0 and the re-vendor did not evaluate it

- **Section:** `audit-review-history` (**MUST**, the third binding: every row's re-check trigger is
  evaluated against the tree, and a fired trigger ends the deviation) and `documentation-§3` (the
  register **MUST NOT** be a graveyard).
- **Grade:** **Low.** Register hygiene; nothing a player sees changes.
- **What:** the row against standalone-windows, *Title-bar controls* (`docs/ARCHITECTURE.md:619`)
  ends "`W.HeaderButtons` gains a re-lay for a hidden or resized mark (it could then place this
  strip)". Its Why says "`HeaderButtons` lays a strip once, at build". The vendored `WidgetsHeader`
  minor 3 (LibKa0s v1.123.0) ships `hb:Relayout()` and a per-mark shown flag where "a hidden extra
  takes no slot" (`libs/LibKa0s/WidgetsHeader.lua:436-446`, `:516`). The hidden-mark half of the
  trigger has fired. The resized-mark half (**Control size**, `frame.controlSize`) is not obviously
  answered. The 2026-12-01 re-vendor declined `header-mark-state` because "the shown flag acts only on
  a library-placed strip" (`docs/revendor/2026-12-01-v1.124.0/02_CANDIDATES.md:49-50`), which is the
  row's own premise, and did not open the row.
- **Fix:** the owner re-rules the row. Either adopt (`place = true` with `SetShownState` and
  `Relayout` for the toggles) and narrow the row to what the library still cannot do (Control size,
  the color modes, the hover reveal, the art ladder), with a trigger naming only that; or retire it.
  Correct the Why's "lays a strip once" either way.

## MM-A-35 *(new)* — The Conditional table omits three Tier 2 rows and carries a retired trigger

- **Section:** `documentation-§3`, *Tier 2* and *Not applicable is a valid state* (**MUST**: a Tier 2
  doc whose trigger has not fired is recorded as a row carrying the trigger).
- **Grade:** **Low.** Doc register.
- **What:** `docs/ARCHITECTURE.md:562-571` has rows for eight Tier 2 docs. There is no row for
  `known-limitations.md` (hub section `:485-534`, 50 lines), `taint.md` (hub section `:233-291`, 59
  lines, right at the threshold) or `forever-probes.md` (new in v2.127.0; Clients is Retail). The
  `midnight-quirks.md` row (`:566`) states the trigger as "required in every addon from v2.102.0";
  since v2.117.0 the trigger is "Clients includes Retail".
- **Fix:** add three *Not applicable* rows with the measured line counts and the Clients value, and
  restate the `midnight-quirks.md` trigger. Consider spilling *Taint notes* to `taint.md` now, since it
  sits at 59 lines.

## MM-A-36 *(new)* — The host rewrites the words of the rows `MasterControls` composes

- **Section:** `options-ui-§15`, *The composed rows' words are the composer's* (**MUST**), anti-pattern
  #106. "A host override shipped before v2.88.0 moves onto these at the addon's next release on
  `LibKa0s v1.77.0`."
- **Grade:** **Low.** The words a player reads are this addon's own, which are accurate. The
  requirement commences at the next release (the last, 1.2.0, was on 2026-10-09, before LibKa0s
  v1.77.0), so it is owed, not yet breached.
- **What:** `settings/Schema_Compose.lua:604-613` passes `labels = { enabled = …, visibility = …,
  scale = …, locked = …, debugConsole = …, testMode = …, minimap = …, simMode = … }`, and
  `dress(MASTER_ROWS, { … })` (`:637` onward) writes a `desc` onto composed rows and clears their
  `tooltip` (`dress`, `:395-404`).
- **Fix:** drop `labels`; move each needed sentence into `notes = { <leaf> = "One sentence." }`, and
  the Reset position text into `resetPositionTooltip`. Keep `dress` for `onChange`, `get`/`set`,
  `values` and validators, which the rule does not touch. Do it before the next tag.

## MM-A-37 *(new)* — The addon's three client probes have no top-level `probe` verb

- **Section:** `slash-commands-§2` (**MUST**, v2.127.0): "`probe` is the in-game check of what this
  client offers the addon, reserved always and registered when the addon ships one, as a **top-level**
  verb … `/<slash> debug probe` **MAY** stay as an alias".
- **Grade:** **Low.** The probes work; only the spelling is off-collection.
- **What:** `docs/debug.md:4` calls them "the three probes that print a report of their own", and
  `:321` says they measure "the client behaviors". They are reachable only as `/mm debug recap`,
  `/mm debug identity` and `/mm debug feign` (`settings/Slash.lua:105`, the `debug` row; `doDebug`,
  `:821-850`). `NS.COMMANDS` has no `probe` row.
- **Judgment stated:** the rule was written for a single probe per addon. These are topic probes,
  and one reading says they are diagnostics captures rather than "the" client probe. The standard's
  own wording ("eight addons shipped an in-game client probe under two spellings") favors filing.
  If the owner reads it the other way, the fix is a harvest note, not a register row.
- **Fix:** add a top-level `probe` row dispatching `probe recap|identity|feign` to the same acts,
  keep the `debug` words as aliases, add it to `liveVerbs` (a MAY), and update `docs/debug.md` and
  `docs/slash-dispatch.md`.

## MM-A-38 *(new)* — Six functions sit above CCN 15, so the next tag is blocked, and the record names two

- **Section:** `automated-tests-§3`, *The release gate* (**MUST**: the tag is gated on zero functions
  above CCN 15).
- **Grade:** **Low.** Release process. No commit is gated, and no player is affected.
- **What:** the sighted suite today reports 6 warnings, max CCN 19. A scratch-clone bundle run names
  them: `besideBlind` 19 (`modules/Tooltip.lua`), `lineStyle` 17 (`modules/Tooltip_Lines.lua`),
  `barColor` 16 (`modules/Row.lua`), `loadInstance` 16 (`tests/run.lua`),
  `WindowProto.ApplyMinimized` 16 (`modules/Window_Header.lua`), `HeaderControls.Apply` 16
  (`modules/HeaderControls.lua`). The committed watch list (`docs/automated-tests/RESULTS.md:122-127`)
  carries the last two only, each "owed before the next tag".
- **Fix:** peel or rule on all six before the next release run; the two already dispositioned name
  their seams. `besideBlind` and `lineStyle` are the largest and newest.

### MM-A-38a — The hub's `## Complexity register` reads "None" *(derived from MM-A-38)*

- **Section:** `documentation-§5` (**MUST**).
- **Grade:** Low.
- **What:** `docs/ARCHITECTURE.md:695` "None. On 2026-09-09 the last of this addon's twenty-three
  warned functions came under CCN 15". Six are above it today.
- **Why derived:** one cause (the six crossings since 2026-11-04), not reachable, not graded above its
  root. It closes when MM-A-38 does, or when the section is reworded to point at `RESULTS.md`.

## MM-A-24 — Docs and comments contradict the tree in new places *(recurs, re-scoped)*

- **Section:** `documentation-§5` (**MUST** "keep the doc set in sync with code"); `documentation-§6`
  for the citation form (SHOULD).
- **Grade:** **Low.**
- **What (the 2026-10-07 items are all fixed; these are new):**
  - **Compat shim counts disagree three ways.** `docs/ARCHITECTURE.md:59` says "All 47 shims … Four of
    them, the spell and spec readers, are bound to `LibKa0s-Compat-1.0`"; the Conditional row (`:565`)
    says "8 bound"; `core/Compat.lua:78-91` binds eight. `docs/compat-layer.md:13` says "Forty-seven
    shims, counted the way `documentation-§3` counts them", but that grep returns **39** (it counts
    `function X.` forms only; the eight bound shims are assignments). The trigger fires at either
    figure.
  - **The quirks preamble states a retired trigger.** `docs/midnight-quirks.md:7` "It is required in
    every addon (`documentation-§3`, Tier 2, from v2.102.0)".
  - **`.pkgmeta` cites the standard by file and line, for a rule that has changed.** `.pkgmeta:17`,
    `:20`, `:21` cite `packaging.md:28` (the SHOULD form is `packaging`), and the claim that it MUSTs
    every root dot-entry "tracked or not" is no longer the rule: since v2.124.0 an untracked, ignored
    dot-directory owes no line, and since v2.127.0 a line for an absent one is not a false claim.
- **Fix:** one doc-sync pass: say "eight bound" in the hub, state the count method in
  `compat-layer.md` (39 `function` shims plus eight bound assignments), restate the quirks trigger as
  Clients-based, and reword the `.pkgmeta` comments to cite `packaging` and keep the lines as optional.

## MM-A-39 *(new)* — A TOC annotation undercounts the load-bearing lines it covers

- **Section:** `toc-file-§5` (**MUST**: every load-bearing position carries a comment naming what
  resolves; a vague one is the same failure in weaker form).
- **Grade:** **Low.** Comment only.
- **What:** `MultiMeters.toc:95-97` "The long-lived probes peeled out of core\Diagnostics.lua … each
  resolves NS.Diagnostics … at FILE SCOPE, so all three must load AFTER it" sits above **four** lines
  (`:98-101`). The fourth, `core\Diagnostics_Runtime.lua`, captures `NS.Diagnostics` at file scope
  (`core/Diagnostics_Runtime.lua:47`) and is not one of "the probes". The note above
  `core\Diagnostics.lua` (`:92-93`) still says "Last in the block".
- **Fix:** reword to "all four" (naming Runtime as the addon-state sections, not a probe) and drop
  "Last in the block".

## MM-A-40 *(new)* — Issue #60 is closed under an open-state label

- **Section:** `audit-review-history` (the issue store's `state:` label carries the decision; a
  closed issue carries `state:done` or `state:will-not-do`).
- **Grade:** **Low.** Store hygiene.
- **What:** #60 "In-game simulator (like Drop Watcher's /dw sim)" is `CLOSED` (2026-10-23) with
  `state:triaged`. The simulator shipped (`modules/Sim.lua`), so `state:done` is the label.
- **Fix:** relabel #60 `state:done`.

## MM-A-43 *(new)* — One citation of the standard does not parse

- **Section:** `documentation-§6`, *Citing the standard* (**MUST**: a malformed reference is a MUST fix).
- **Grade:** **Low.** A code comment.
- **What:** `tests/test_reports.lua:60` "(the pre-§15 route)". It names no file. The per-match sweep
  over the live tracked set (scope in `03_EVIDENCE.md` §6) finds 1156 `filename-§N` hits with **no**
  out-of-range one and no `filename-§N` against an unnumbered file. The retired dotted form returns
  **0** in live `.md` files. Two dotted hits in code comments cite a design spec, not the standard
  (`modules/SimDrivers.lua:3`, `modules/SimScenario.lua:3`), and are not filed.
- **Fix:** write `(the route before debug-logging-§15)`.

## MM-A-06 — `docs/ARCHITECTURE.md` is 766 lines *(recurs, grown)*

- **Section:** `documentation-§3`, *`ARCHITECTURE.md` is a hub* (**SHOULD** stay under ~400 lines).
  The spill MUST is met: no mandated content section passes ~60 lines.
- **Grade:** **Low.**
- **What (shape only):** 578 lines on 2026-10-07, 766 now. The non-mandated sections hold most of the
  growth: `## Skins` (`:349-484`, 136 lines), `## Tooltip placement` (`:313-348`), `## Load order`
  (`:713` to end, 54 lines, a copy of `module-map.md`'s load order). *Taint notes* (`:233-291`) and
  *Event subscriptions* (`:174-232`) each sit at about 59 lines.
- **Fix:** move `## Skins` into a Tier 3 doc (or `settings-panel.md` / `data-flow.md` where each part
  belongs) with one link; trim `## Load order` to the link it already carries; spill *Taint notes*.

## MM-A-41 *(Info, new)* — The AceDB profile callbacks stay registered while disabled

- **Section:** `slash-commands-§7` (v2.127.0 extends the census to callback registrations: "one on a
  registry that offers an unregister and is not unregistered is the finding").
- **Grade:** **Info.** Recorded as an observation, not counted as a MUST, because removing them would
  break the latch: a profile switch while disabled must re-read `enabled` and may stand the addon up.
- **What:** `core/Database.lua:436-438` registers `OnProfileChanged`, `OnProfileCopied`,
  `OnProfileReset`; the stand-down (`core/LifecycleSetup.lua`) does not unregister them. They fire
  only on a player's profile act, never on a game event.
- **Fix:** the owner chooses one: a register row citing `slash-commands-§7` with a trigger ("the
  standard carves the latch's own re-evaluation callbacks out of the census"), or a harvest note
  asking the standard for that carve-out. Treat it as setup, like the dispatcher.

## MM-A-42 *(Info, new)* — A host change gate is kept beside the console's `DebugChanged`

- **Section:** `debug-logging-§9` (SHOULD; `AUDIT.md` step 4 "noted", item 4).
- **Grade:** **Info.**
- **What:** `NS.DebugSteady` (`core/DebugLogSetup.lua:178-209`) is a hand-rolled log-on-change gate.
  Its reason is written (`:220-226`: the library's gate has no run count), and `onClear` re-arms it
  (`:428-430`), so a Clear does not leave it silent.
- **Fix:** none owed. Raise a library request for a counted `DebugChanged` if the owner wants the host
  copy gone.

## MM-A-26 *(Info, recurs, updated)* — The newest automated-test record is 90 commits behind HEAD

- **Section:** `automated-tests-§4`/`§6`. The checkpoint is the release; the record **MUST NOT** gate
  commits.
- **Grade:** **Info.**
- **What:** `20261104-042118` measured `8f63e8a`, clean, `git rev-list --count 8f63e8a..HEAD` = 90. It
  is sighted (kit 68). Drift since: warnings 2 → 6 (MM-A-38); max CCN 16 → 19; one file entered the
  1000–1500 band (`core/Diagnostics.lua`, 1033); none left.
- **Fix:** none before the next release run, which writes a fresh bundle.

---

## Closed since 2026-10-07

| ID | 2026-10-07 finding | Status today |
|---|---|---|
| MM-A-19 / 19a | v1.69.0 and v1.70.0 vendored with no bundle; three stale tag stamps | **Closed.** 82 vendored tags, 82 recorded, none unrecorded (`03_EVIDENCE.md` §19). `docs/testing.md:235` names kit 68 and v1.124.1. |
| MM-A-23 | `(architecture-4)` | **Closed.** `core/LifecycleSetup.lua:117` reads `architecture-§4`. |
| MM-A-27 | Dead `GetAddOnMetadata` rung | **Closed.** `core/EnvSetup.lua:79` "There is no bare-global rung below". |
| MM-A-28 | 1.1.0 notes silent on the minimap path | **Closed.** The 1.1.0 row's last highlight carries the sentence. |
| MM-A-29 | Raw `lizard` command and a pinned version | **Closed.** `DEPENDENCIES.md:37` "any recent (verified with 1.24.0)"; `docs/testing.md:623` quotes the runner. |
| MM-A-30 | Step 8 drove the left click only | **Closed.** `tests/test_disabled.lua:519` "Disabled 8b". |
