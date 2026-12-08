# Findings — Ka0s Multi Meters, full-scope review of 2026-12-08

**Verdict: minor issues.** No Critical and no High. The shipped data path holds its two secret-value invariants: `modules/Provider.lua` is the only caller of the `C_DamageMeter` shims, and `core/Secrets.lua` is the only file that inspects a value. The pet-fold order bug from the last review is fixed and covered. The six findings are in the evidence the addon produces about itself and in maintainability. One conformance test cannot prove it reached the handlers it claims to test. Six functions are over the release gate's CCN 15. One perf regression ceiling has gone loose. The other three are naming, locale and comment drift.

**Resolved scope:** the whole repository (`all`), at `8a60c27` on `feat/2026-12-08-collection-sweep`, with a clean tree. The measurement covers the whole addon. `libs/` and `tests/_kit/` were checked for byte identity against their source tag, not reviewed as this addon's code.

**Standards cross-check:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**. Read from the sibling checkout `../WowAddonStandards` at `969d90b`. All three checks passed: `git status --porcelain` was empty, `HEAD` equals `git ls-remote origin refs/heads/master` (`969d90b85ff0…`), and there was no fetched copy to diff. Every section file its Sections list links was available.

---

## Measurement run (Step 0b, measured today, 2026-12-08)

Every run went through `~/.claude/dev-copilot/bin/ka0s-bounded`, from the repo root, with output written to a session scratch directory outside the repo. No committed artifact was touched. Clients: `retail` (from `scripts/roster_clients.py MultiMeters`), so no Forever profile was run. Interpreter: `lua5.1`. `luajit` is not installed.

| Suite | Result | Command and figures |
|---|---|---|
| luacheck | **pass** | `ka0s-bounded luacheck .` → `0 warnings / 0 errors in 201 files`, exit 0 |
| Headless test suite | **pass** | `ka0s-bounded lua5.1 tests/run.lua` → `2703 passed, 0 failed, 1 skipped, 2704 total`, exit 0. The skip is the kit's `diagnostics contract: an addon that opts out lands the report and leaves logging off`. It is legitimate: this addon keeps the default `enablesLogging` |
| Fresh `--list` inventory | **pass, matches** | `ka0s-bounded lua5.1 tests/run.lua --list > $scratch/list.txt`, then `diff docs/test-cases.md $scratch/list.txt` → **identical**. Totals row `**Total** \| **2703**`. README badge `Tests-2703%2F2703_passing` agrees |
| Offline perf runner | **ran** (21 scenarios, exit 0) | `ka0s-bounded lua5.1 tests/perf.lua`: `refresh20x7` 297216.1 bytes/iter, 8.00 api/iter; `refresh20x7Restricted` 360212.1; `probeOverheadOff` 297216.1, `probeOverheadOn` 297220.9; `suspended` 0.0; `spellEventOff` 0.0; `applyConfig` 26668.0. These are for orientation only and are not part of the gate |
| Complexity (sighted) | **pass (non-gating), 6 warnings** | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` → `6 warnings (fun rate 0.00), 57859 NLOC / 6301 funcs, avg CCN 2.5 (max 19)`. Kit revision 68 (`tests/_kit/framework.lua:20` `Kit.VERSION = 68`), so the run is sighted. No blind or crashed files were reported. The warned functions were named by repeating the runner's own shadow plus fixed invocation in scratch (F-002) |
| `make test` | **not applicable** | no root `Makefile` |
| Vendor sync | **pass** | `../LibKa0s` is checked out at `v1.128.0-1` (ahead of what this addon vendors), so the diff was taken against the vendored tag `v1.124.1` (`4b3d69b4`), extracted with `git archive` to scratch. `diff -rq libs/LibKa0s $scratch/LibKa0s` reports only the catalog icons this addon prunes (the 25 it names in `CLAUDE.md`'s icon line are shipped) and the absent `media/sounds/callout` directory. Neither is a payload `.lua`/`.xml` difference. `diff -rq tests/_kit $scratch/testkit` printed **nothing** |
| Cross-addon pass (4 classes) | **clean (class 2/3 split is a mid-sweep re-vendor, latent not live)** | Run from `GIT/` over the **21** rows of `WowAddonStandards/standards/ADDONS.md`'s In-scope table, each addon's load list derived from its TOC. **Provenance:** 19 addons vendor `v1.124.1`, LootHistory `v1.128.0`, TradeCraft `v1.127.0`. **Class 1:** 40 roots, `uniq -d` empty, zero raw `SLASH_*` in loaded source (MultiMeters: `mm`, `multimeters`). **Class 2:** two lines. 19 addons read `… Feed:4 ForeverDB:4 …` and the two ahead read `… Feed:5 ForeverDB:5 … Recipes:1 …`; every other major agrees. **Class 3:** reference AbsorbTracker (202 files; MultiMeters ships 212, the difference being catalog icons). Outside `media/`, no `diff -rq` line for any of the 19, and for LootHistory and TradeCraft exactly 8 differing files plus 3 new ones. Every differing file carries a **higher** minor in the newer copy (e.g. `DebugLogDiagnostics` `_MINOR` 15→16, `WidgetsHeader` 3→4, `FeedModel` 6→8, `FeedRow` 5→7, `Feed` 4→5, `ForeverDB` 4→5). LibStub therefore resolves each one to the newer bytes in any load order: same-minor-different-bytes never occurs, so the hazard is latent. **Class 4:** Retail slot `120105` across all 18 addons that carry one, Forever slot `16001` across all 18 that carry one. MultiMeters' one-number Retail line plus both gating lines matches its `retail` Clients value |

**Committed artifacts that disagree with today's run:**

- `docs/automated-tests/RESULTS.md`: the runner itself reports the newest bundle `20261104-042118` "measured 8f63e8a, 90 commit(s) behind HEAD". That bundle records 6039 funcs, max CCN **16**, **2** warnings and 24 band files. Today's run gives 6301 funcs, max CCN **19**, **6** warnings and **25** band files. **Stale, not non-compliant.** It is regenerated at release. The four new warned functions and the new band file are carried in F-002.
- `docs/performance.md`: the restricted-pass prose (`:260`) still reads "about 36% more … 412373.3 bytes against 303415.8", and `:328` re-measures it at 406173.3. Today's run gives 360212.1 against 297216.1, which is +21.2%. This is a dated figure, and it matters only through F-003.
- `docs/test-cases.md`: identical to the fresh `--list`.

**Scratch experiments.** Two probes ran against a `git archive HEAD` copy under the scratch directory. Nothing was written into the repo. The copy has no `.git`, so its 18 git-reading cases (layout cap, eol, texture census, client globals, toc paths and so on) fail for that reason alone.

1. **F-001's probe:** `Disabled 6` was instrumented to tally `__fireUnconditional`'s return per name. Result: `events=37 unreached=15`, every one a bus message (`Ka0s_MultiMeters_*`). The case still printed `PASS`.
2. **A non-finding, recorded so it is not re-raised:** the per-cell temporary table `cellBackground` builds for `barColor` (`modules/Row.lua:362`) was hoisted to a reused upvalue. `refresh20x7` moved from 297216.1 to 295776.1 bytes/iter, which is **−0.5%**. That saving is too small to file.

---

## Medium

### F-001: `Disabled 6` discards `__fireUnconditional`'s count, and 15 of its 37 names reach no handler at all `[tests]`

- **Where:** `tests/test_disabled.lua:304` (`test("Disabled 6: every event fired anyway writes nothing, prints nothing, shows nothing",`). The loop at `:332-335` calls `inst.mocks.__fireUnconditional(target, event, "player")` and throws away the return. The red-under note at `:317` reads `-- red under: giving any handler an early return instead of unregistering it,`.
- **Problem:** `slash-commands-§7` step 6 says "Each fire MUST be shown to have reached at least one handler … assert that the kit's `__fireUnconditional` returned at least 1 for each event fired, per event". This case asserts no count at all. The names come from `eventNames(inst)` (`:68`), which includes the addon's bus messages, and the kit's `__fireUnconditional` does not reach a CallbackHandler message receiver. So for those names the case proves "zero writes after zero dispatches". Its comment (`:306-310`) says it "is what proves a survivor WOULD have been caught", and that is not true for 15 of the 37. The red-under note names a mutation this case cannot catch: a handler that early-returns writes nothing, so the case stays green. Step 3's registration check is what catches it.
- **Impact:** a bus receiver that survived the stand-down and wrote SavedVariables would pass this case green. `Disabled 11` covers bus receivers going down and coming back, so the gap is in this case's claim rather than in the suite as a whole.
- **Reachability:** only the test inventory. The shipped stand-down is correct, and steps 3 and 11 pin it.
- **Measured:** scratch probe 1 above: `PROBE events=37 unreached=15 Ka0s_MultiMeters_CombatChanged, …ConfigChanged, …DrillDownChanged, …EnteringWorld, …MeterReset, …MeterSession, …MeterUpdated, …PlayerStateChanged, …PreviewChanged, …ProfileChanged, …RestrictionChanged, …RosterChanged, …SimChanged, …WindowsChanged, …ZoneChanged`, and the case printed `PASS`.
- **Fix direction:** assert the per-event count (`>= 1`) for every client event. Fire the bus messages by name through the recorded receivers, or hand-write that half against the registry, as step 6 permits until the kit records `RegisterCallback`. Correct the red-under note (`testing-§12`). Do not delete the case.

### F-002: Six functions are above CCN 15 and the release gate requires zero; four crossed after the newest record `[complexity]`

- **Where (fresh sighted run, warned functions named by re-running the runner's shadow plus fixed invocation in scratch):**
  - `modules/Tooltip.lua:606` `local function besideBlind(at, Tip, rect)`: **CCN 19**, 24 NLOC. Added by AD-92 (`d2adf909`, `3dad1f5`, 2026-11-18).
  - `modules/Tooltip_Lines.lua:451` `local function lineStyle(config, color)`: **CCN 17**, 48 NLOC. Last grown by SD-SK-MM (`52c1c12`, 2026-11-20).
  - `modules/Row.lua:294` `local function barColor(bars, entry, statKey, looks)`: **CCN 16**. The skin-fill branch was added by SD-SK-MM (`52c1c12`).
  - `tests/run.lua:186` `local function loadInstance(opts)`: **CCN 16**. CCN 15 at the newest bundle (`complexity.txt`, `loadInstance@170-232`).
  - `modules/Window_Header.lua:902` `function WindowProto:ApplyMinimized()`: **CCN 16**. Already on the watch list, disposition "owed before the next tag".
  - `modules/HeaderControls.lua:681` `function HeaderControls:Apply(window)`: **CCN 16**. Already on the watch list, disposition "owed before the next tag".
- **Problem:** `automated-tests-§3` (*The release gate*) blocks a tag on any function above CCN 15. The first four were each 15 or under at `20261104-042118` and crossed in later commits, so they are **regressions**, not newly measured (the record was sighted too: `blindFiles 0`, kit-sighted). The two owed peels never landed. The layout band also grew from 24 to 25 files: `core/Diagnostics.lua` is 1033 lines and is not on the watch list. Measured with `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>=1000 && $1<=1500'` over the 201 authored Lua files, `tests/` included.
- **Impact:** the next `/dev-copilot:bump-version` will refuse the tag until all six are under the threshold. That is six peels queued behind a release, rather than each landing with the change that caused it.
- **Reachability:** the maintainer at the next release. No runtime effect.
- **Character of the CCN (lizard counts each `and`/`or`):** `besideBlind` is a guard ladder of presence and plain-number checks before one side choice. `barColor` is a four-mode dispatch with per-mode fallbacks. `ApplyMinimized` and `HeaderControls.Apply` are defaulting, as their dispositions already say. None of the six is tangled control flow.
- **Fix direction:** peel each one along a named seam that removes decisions, not along a `part2` (anti-pattern #52). The detail is in 02, C-02. Never gate a commit on complexity (`testing-§4`, `automated-tests-§3`).

### F-003: The restricted-pass allocation ceiling has drifted to 18.5% headroom against the file's own 3.5% rule `[tests]` `[perf]`

- **Where:** `tests/perf.lua:402`, `local RESTRICTED_BYTES_CEILING = 427000   -- measured 412373.3 over 3 runs, 2026-09-08, +3.5%`. Also `docs/performance.md:260`, "A restricted pass costs about 36% more than an unrestricted one — 412373.3 bytes against 303415.8", and `:328`, "the restricted pass 406173.3 … headroom now reads … 5.1%".
- **Problem:** today's `refresh20x7Restricted` is **360212.1** bytes/iter, so the ceiling sits **18.5%** above it. The likeliest cause is the R4 change (`6aa3d069`), which fills far fewer correlated cells mid-pull. `docs/performance.md` states the rule this breaks: "A ceiling three times looser than it reads is not guarding anything", and the dormant ceiling is "re-derived downward too, and for the same reason". This one is about five times looser than its comment says. The restricted-versus-unrestricted gap the doc quotes as 36% is now 21.2%.
- **Impact:** about 67 KB/iter of new mid-pull allocation in identity correlation could arrive with `tests/perf.lua` still exiting 0. That is the exact regression the ceiling exists to catch, on the one path that runs for the whole of every pull.
- **Reachability:** only the offline runner and its write-up. The shipped code allocates less than before, not more.
- **Measured:** today's run, `refresh20x7Restricted 300 1.12855 8.00 360212.1`.
- **Fix direction:** re-derive the ceiling over three runs at the same +3.5%, record the commit that moved it, and correct the two prose figures in the same change (`performance-§9`).

---

## Low

### F-004: The brand `Ka0s Multi Meters` is retyped in eight places with no brand constant, and the binding header reads one of the copies `[naming]`

- **Where:** the census `git ls-files 'core/*.lua' 'modules/*.lua' 'settings/*.lua' | xargs grep -n '"Ka0s Multi Meters"'`, comment lines excluded, gives **8**: `core/LauncherSetup.lua:166` `rawset(_G, "BINDING_HEADER_MULTIMETERS", L["Ka0s Multi Meters"])`, `:359` `label = L["Ka0s Multi Meters"],`, `core/DebugLogSetup.lua:395` `title = "Ka0s Multi Meters",`, `:398` `brandName = "Ka0s Multi Meters",`, `core/SkinSetup.lua:825` `label  = "Ka0s Multi Meters",`, `core/PerfSetup.lua:84` `title   = "Ka0s Multi Meters",`, `settings/OptionsSetup.lua:147` `parentTitle   = "Ka0s Multi Meters",`, `settings/Slash.lua:330` `brandName = L["Ka0s Multi Meters"],`. Scope: loaded authored source, no `libs/`.
- **Problem:** `launcher-§6` requires `BINDING_HEADER_<FOLDERUPPER>` to be "read from the addon's one brand constant (the one its launcher label reads), never a retyped literal". Here the header and the label are two separate literals. Three of the eight also put a proper name through `NS.L`, so a translator could translate the brand on one surface and not on the others. `tests/test_launchersetup.lua:894` asserts the header against a literal, so "header equals the launcher label" is never actually tested, despite its red-under note.
- **Impact:** a rename or a translated locale would leave the Keybindings section, the broker row, the debug console and the settings tree spelling the brand differently. Nothing differs today.
- **Reachability:** nobody today. All eight copies agree.
- **Fix direction:** one `NS.Constants.BRAND` read by all eight, not routed through `NS.L` (a name is not translated), with the binding test comparing the header to the launcher descriptor's `label`.

### F-005: Twenty of the twenty-two slash verb descriptions bypass `NS.L` while two in the same table are routed `[locale]`

- **Where:** `settings/Slash.lua:85-139`, `NS.COMMANDS`. 22 rows, and 2 descriptions are routed: `:92` `{ "skin", L["Choose a skin: open the skin picker"], …` and `:123` `{ "profile", L["List profiles, or switch to one: profile <name>"], …`. The other 20 are bare strings, e.g. `:86` `{ "help", "Show this help", …`.
- **Problem:** `docs/ARCHITECTURE.md`'s `## Documented deviations` has no English-only row, so per `localization-§3` this addon is in the **Routed** terminal state. `localization-§1`'s routing SHOULD names "slash help" explicitly. The generated help index (`/mm help`) and the settings landing page draw these strings.
- **Impact:** a future `deDE.lua` would translate 2 of the 22 help lines.
- **Reachability:** nobody today. Only `enUS.lua` ships.
- **Fix direction:** route the 20 descriptions through `L[...]` and add the keys to `locales/enUS.lua` (`locales/enUS.lua` sits at 1271 lines, within `layout-§1`, and `localization-§6` describes the split if it ever nears the cap).

### F-006: Three comments in `modules/Row.lua` describe behavior the code no longer has `[naming]`

- **Where and what:**
  - `modules/Row.lua:1020-1021`, "the slot the profile happens to prefer — the shipped default is `rate` —". The defaults are `leftSlot = "smart"` and `rightSlot = "none"` (`defaults/Profile.lua:424-425`).
  - `modules/Row.lua:1023`, "Applied AFTER the slot resolution and the fallback above". `slotText`'s own contract, a screen above, says "There is no fallback", and none exists.
  - `modules/Row.lua:1235-1236`, "modules/DrillDown.lua and the API's source rows say `isLocalPlayer`". No raw API source row reaches `RowProto:Update`. The drill-down builds its own rows with `isLocalPlayer = false` (`modules/DrillDown.lua:549`, `:628`), and the aggregator writes a plain `isLocalPlayer = isPlayer` (`modules/Aggregator.lua:185`).
- **Impact:** the third one is the risky one. It invites a future change to pass raw provider rows to `RowProto:Update`, where `(isSelf and selfEdgeOn(...))` would truth-test a secret boolean, which is exactly what `core/Secrets.lua`'s `PlainTruth` exists to prevent.
- **Reachability:** comments only; no runtime effect.
- **Fix direction:** correct the three comments. The third should say the row is always one of the two plain shapes and point at `Secrets.PlainTruth` for anything that is not.

---

No `[upstream]` and no `[cross-addon]` findings. The class 2/3 split is the documented mid-sweep state, and this addon being behind `v1.128.0` is a `/dev-copilot:wow-revendor-libka0s` question, not a defect here.

**Checked and not filed:** the two secret-value invariants (census over the TOC load list: `C_DamageMeter` appears only in `core/Compat.lua`; `issecretvalue`/`canaccessvalue` appear only in `core/Secrets.lua`). The pet-fold order fix (`mergeOwnIntoPetSeeded`). The disabled latch and its seven stand-down steps. The export restriction guards and the staggered-send cancel on stand-down. The frame-layering greps (no literal strata, no numeric level, every relative level off a parent or `GameTooltip` re-applied per draw). The Bindings.xml shape and the kit's `assertBindingsXml` check. The TOC's interface line and gating pair. The load lists in `tests/run.lua` and `tests/perf.lua`, both derived from the TOC and the library XML. The vehicle-pair unit filter (prior F-009, deferred by owner ruling). The feign filter's party-member limitation (recorded in `docs/scope.md:264`).
