# 03 — Evidence (Ka0s Multi Meters, 2026-12-08)

Every command below was run from the repo root at `8a60c27`, clean tree. Every `file:line` cited in
this bundle was re-read before it was written; the quoted text is what the line holds today. Counts
state their scope.

## §0 Standard source

```
$ git -C ../WowAddonStandards status --porcelain        # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
```

## §1 Gates

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 201 files          (exit 0)
$ ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
2703 passed, 0 failed, 1 skipped, 2704 total        (exit 0)
  SKIP  diagnostics contract: an addon that opts out lands the report and leaves logging off — this addon keeps the default …
```

`.luacheckrc` scope: `exclude_files = { "libs/", "tests/_kit/", "docs/audits/", "docs/reviews/", "_dev/" }`
(the template's set minus `docs/revendor/`, which holds no Lua); no top-level `ignore` (the file's own
comment block explains its removal). Compliant with `lint`.

## §2 Vendored payload (`library-stack-§7`, anti-patterns #45/#48)

Provenance: `CLAUDE.md:62` `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`;
`CLAUDE.md:63` `LibKa0s icons: chat, ph:chat-text, chevron-down, … volume-high.`; no `LibKa0s sounds:` line.

```
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C <scratch>/lk
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep -v media/icons
Only in <scratch>/lk/LibKa0s/media/sounds: callout
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep media/icons | grep -v '^Only in <scratch>'   # (empty)
$ diff -r <scratch>/lk/testkit tests/_kit ; echo rc=$?
rc=0
```

Every `media/icons` line is `Only in <lib>` (icons not declared). `callout` is absent because no
sounds line means `none`. Files under `libs/LibKa0s/media/icons/`: the 23 declared names plus
`CREDITS.txt`, `LICENSE-open-iconic.txt`, `phosphor/LICENSE-phosphor.txt`. README is clean:

```
$ grep -n 'Bundles \[LibKa0s\]' README.md                       # (empty)
$ grep -nE '^## (Libraries|Bundled libraries|…)' README.md       # (empty)
$ grep -n 'WoW_Addon_Standard' README.md
6:![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
$ grep -inE 'font|OFL' README.md                                 # (empty)
$ grep -nE '^[[:space:]]*[0-9]+[.)][[:space:]]' README.md outside fences   # (empty)
```

## §3 Line endings (`line-endings`)

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'
26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'
36:*.sh text eol=lf
37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'
20
$ diff <line-endings.md lines 164-247> <(tr -d '\r' < .gitattributes) && echo IDENTICAL
IDENTICAL
$ git ls-files -z | xargs -0 sh -c '<the (e) loop from the agent spec>' sh | tr -cd '\0' | wc -c
0
```

Scope of (e): the whole tracked set, no exclusions. The kit gate `test_eol` is declared
(`tests/run.lua:475`).

## §4 Packaging (`packaging`)

The three loops from `AUDIT.md` step 4 printed nothing but `done-pkgmeta` (no `NOT IGNORED`, no
`UNACCOUNTED`, no `FALSE CLAIM`). `.pkgmeta:17` "are listed because packaging.md:28 MUSTs every root
dot-entry present in the"; `:20` `  - .claude        # untracked; listed under packaging.md:28`;
`:21` `  - .superpowers   # untracked; listed under packaging.md:28` (MM-A-24).

Generators: `git ls-files '*.py' '*.sh' | grep -v '^libs/\|^tests/_kit/'` — empty.

## §5 TOC (`toc-file`)

`MultiMeters.toc:1-3` `## Interface: 120105` / `## AllowLoadGameType: standard` /
`## ExcludeLoadGameType: camelot`. `:8` `## IconTexture: Interface\AddOns\MultiMeters\media\logos\multimeters.logo.128.tga`.

```
$ od -An -tu1 -N18 media/logos/multimeters.logo.128.tga
   0   0   2   0   0   0   0   0   0   0   0   0 128   0 128   0  32   8
```

Type 2, 128×128, 32 bpp. `grep -n Bindings MultiMeters.toc` — empty.

MM-A-39: `MultiMeters.toc:92-93` "# `/mm diagnostics`. Last in the block: it reads modules at CALL
time and owns no / # state, so nothing depends on where it loads."; `:95-97` "# The long-lived probes
peeled out of core\Diagnostics.lua (layout-§1). LOAD-BEARING: / # each resolves NS.Diagnostics and
that file's print helpers at FILE SCOPE, so all three / # must load AFTER it."; `:98-101` list four
files, the last `core\Diagnostics_Runtime.lua`. `core/Diagnostics_Runtime.lua:47`
`local Diagnostics = NS.Diagnostics`.

## §6 Citation sweep (`documentation-§6`)

Scope: `git ls-files`, excluding `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`,
`docs/revendor/`, `docs/superpowers/`, `docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`,
and binary art. 233 files.

```
$ <live list> | xargs grep -oHnE '\b[a-z][a-z-]*-§[0-9]+' | wc -l
1156
# range-check each distinct citation against grep -c '^### [0-9]' standards/standards/<file>.md:
NOFILE pre-§15 x1                 # tests/test_reports.lua:60
# (no OUT line; no filename-§N against any of the eleven unnumbered files)
$ git ls-files -z -- '*.md' ':!:docs/audits/**' ':!:docs/reviews/**' ':!:docs/automated-tests/*/**' \
  ':!:docs/perf-analysis/*/**' ':!:docs/revendor/*/**' ':!:docs/seed-research/*/**' \
  ':!:docs/superpowers/**' ':!:docs/investigations/**' ':!:libs/**' ':!:tests/_kit/**' \
  | xargs -0 grep -nE '§[0-9]+\.[0-9]' | wc -l
0
```

`tests/test_reports.lua:60` "-- red under: streaming the body to chat line by line (the pre-§15
route), or printing the". In-repo `path:line` citations in live docs (same scope, `.md` only,
`midnight-quirks.md`'s vendored block excluded): 4, all in `docs/ARCHITECTURE.md:614-618`, all the two
citations the ratified `documentation-§6` row covers (`settings/ColumnBlocks.lua:61` holds
`local ENABLED_TEX  = "Interface\\RaidFrame\\ReadyCheck-Ready"`; `modules/Tooltip.lua:107` holds
`local TARGET_ICON = [[Interface\ICONS\Ability_Hunter_FocusedAim]]`).

## §19 Re-vendor bundles (`audit-review-history`)

The `AUDIT.md` step 4 script, verbatim, horizon from `ls docs/revendor | sort | head -1`:

```
horizon=2026-08-25
82            # vendored tags (from CLAUDE.md at each commit touching libs/LibKa0s or tests/_kit)
82            # recorded tags
UNRECORDED:   # (empty)
```

## §21 Bus and events

```
$ grep -rnE '(Send|Register)Message\("Ka0s_' --include='*.lua' . | grep -v -e /libs/ -e /tests/_kit/   # (empty)
$ grep -rnoE '"Ka0s_[A-Za-z]+_[A-Za-z0-9_]+"' … | sort -u
core/Constants.lua: 15 distinct PascalCase wire strings; one SCREAMING tail
  "Ka0s_MultiMeters_METER_UPDATED" at core/Constants.lua:525 is inside a comment
  ("-- into the wire string ("Ka0s_MultiMeters_METER_UPDATED"); the wire strings were").
```

Every registration goes through `NS.SafeRegisterEvent` (`core/MultiMeters.lua:248`
`local register = NS.SafeRegisterEvent`), bound to the library at `core/CoreSetup.lua:249`.

Hooks (`events-frames-taint-§9`): `HookScript` only, on the addon's own frames, the library's sim
panel (`modules/Sim.lua:379-380`) and `GameTooltip`'s `OnHide` (`modules/Tooltip.lua:1202`,
`tip:HookScript("OnHide", releaseLines)`). No `hooksecurefunc` on a Blizzard global, so no
wow-ui-source lookup is owed. Chat (`events-frames-taint-§11`): one sender, the Export path through
`NS.Compat.ChatSender` (`core/Compat.lua:914-915`); the suite's export cases cover it.

## §31 Disabled-state census (`slash-commands-§7`)

Scope: the TOC-derived load list, 75 files (`loadlist` from the agent spec).

```
$ loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent|RegisterCallback|EventRegistry|AddTooltipPostCall'
  core/Database.lua:436-438   db.RegisterCallback(Database, "OnProfileChanged"|"OnProfileCopied"|"OnProfileReset", …)   (MM-A-41)
  core/MultiMeters.lua:248    the game events, through NS.SafeRegisterEvent
  modules/*.lua               module RegisterMessage (Aggregator, DrillDown, Feign, Provider, Roster, Visibility, WindowManager)
  modules/*.lua, settings/Profiles.lua:129   bus-target RegisterMessage (Export_Modal, Format, Targets, Window_Lifecycle)
$ loadlist | xargs grep -nE 'Unregister(All)?Events?|UnregisterMessage|CancelAllTimers|:Cancel\(|SetScript\("OnUpdate", *nil\)'
  core/LifecycleSetup.lua:62  if NS.UnregisterAllEvents then NS:UnregisterAllEvents() end
  core/LifecycleSetup.lua:63  if NS.CancelAllTimers then NS:CancelAllTimers() end
  modules/Window_Lifecycle.lua:196, :209   OnUpdate cleared
  settings/ColumnBlocks.lua:254            ctx.mmReorder:Cancel()
$ grep -rnE 'C_Timer\.(After|NewTimer|NewTicker)|ScheduleTimer' --include='*.lua' core modules settings
  core/MultiMeters.lua:354    self:ScheduleTimer(… MaybeShowSkinPicker …, 2)     AceTimer: canceled by CancelAllTimers
  core/MultiMeters.lua:462    self:ScheduleTimer(settlePlayerState, …)            AceTimer: canceled
  core/SkinSetup.lua:680      _G.C_Timer.After(NOTICE_RETRY, function()          MM-A-31
  modules/Export.lua:959      local after = _G.C_Timer and _G.C_Timer.After       MM-A-31 (used at :912)
  settings/OptionsSetup.lua:263  C_Timer.After(delay, fn)                          drag throttle, not filed
```

Module messages: `core/LifecycleSetup.lua:72-74` loops `NS:IterateModules()` and calls
`m:UnregisterAllMessages()`. Bus targets: `NS.BusStandDown()` (`:147`, the `-- 3.` step).

MM-A-31 lines: `core/SkinSetup.lua:655` `local NOTICE_RETRY = 5   -- seconds between asks while the
player is in combat`; `:665` `set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v
end end,`; `:671-674` `if NS.IsStoodDown and NS.IsStoodDown() then` … `O.SkinNotice(nil, noticeStore,
true)` … `return nil, "standdown"`; `:680` `_G.C_Timer.After(NOTICE_RETRY, function()`. The library
writes the store: `libs/LibKa0s/OptionsSkinPicker.lua:1342` and `:1350` `store.set(v)`.
`modules/Export.lua:912` `after(Export.SendDelay(i), function()`; `:913` `if generation ~=
sendGeneration then return end`; `core/LifecycleSetup.lua:97-99` `local function standDownExport()` …
`export.CancelSend()`.

### Conformance suite walk (`tests/test_disabled.lua`)

| Step | Case and line | Verdict |
|---|---|---|
| 1 Baseline | `:172` "Disabled 1", `assertTrue(count > 0, …)` | covered |
| 2 Disable via seam | `:202` `assertTrue(NS.SetByPath("enabled", false))` | covered |
| 3 Set empty, count and name | `:186`, `:205` `assertEqual(afterN, 0, …)`, `:209-211` by name; `-- red under:` at `:192` | covered |
| 4 No timer | `:256`, red-under `:260` | covered (AceTimer and OnUpdate; the `C_Timer.After` sites are MM-A-31) |
| 5 Frames hidden | `:287`, red-under `:288` | covered |
| 6 Unconditional fires | `:304`; `:334` discards `__fireUnconditional`'s return; `PLAYER_REGEN_DISABLED` only in the comment `:312` | **partial — MM-A-32** |
| 7 Slash surface | `:357` reserved verbs and bare `/mm`; `:401` `profile`; `:424` both diagnostics forms; `:452` feature verbs refuse on one line | covered |
| 8 Launcher and binding | `:492` left click; `:519` right click; `:558` key press | covered |
| 9 Re-enable | `:613`, `:627` (setting changed while disabled) | covered |
| 10 Latch, both orders | `:648`, both orders `:659-676`, red-under `:655`; `:679` hold lifetimes | covered |

## §32 Register read (§R) and issue store

```
$ gh issue list --state all --limit 200 --json number,title,state,labels
62 issues; each carries exactly one state: and one severity: label.
#60  CLOSED  state:triaged,severity:low  In-game simulator (like Drop Watcher's /dw sim)   (MM-A-40)
state:will-not-do: #53, #46, #25, #20, #16, #15
```

Will-not-do issues and the register's inverse rule: #20 (`LibKa0s-Item-1.0`) and #53 (`opts.tabs`) are
optional adoptions; #46 (cap split) is moot, nothing is over the cap; #25, #16, #15 are product rulings
that decline no standard rule. None owes a row.

| Row (`docs/ARCHITECTURE.md`) | Rule still says it? | Trigger fired? | Evidence resolves? | Status |
|---|---|---|---|---|
| `:611` skinning-§9 swatch companions | yes | no (owner-only trigger) | schema v29 step, `docs/schema.md` | accepted |
| `:612` options-ui-§17 title-bar bg | yes | no | `settings/Schema_Compose.lua` note | accepted |
| `:613` options-ui-§17 `ClassRGB` | yes | no: `libs/LibKa0s/Core.lua:464` `function lib.ClassColor(unit, standIn)` is still unit-keyed | yes | accepted |
| `:614` library-stack-§8 ReadyCheck pair | yes | no: `../ConsumableMaster/settings/StatPriority.lua:139` `local INCLUDED_TEX = "Interface\\RaidFrame\\ReadyCheck-Ready"` | `docs/audits/2026-09-07/` exists | accepted |
| `:615` library-stack-§8 target icon | yes | no | MM-A-25 in `docs/audits/2026-09-23/` | accepted |
| `:616` options-ui-§15 master lock | yes | no | v13→v14 step | accepted |
| `:617` skinning-§6 bar border | yes | no | owner ruling 2026-11-02 | accepted |
| `:618` documentation-§6 two line numbers | yes | no: `tests/test_texture_paths.lua` still parses them | yes | accepted |
| `:619` standalone-windows title-bar marks | yes | **hidden-mark half fired**: `libs/LibKa0s/WidgetsHeader.lua:436` "--- `hb:Relayout()` (minor 3): place the strip again from its shown marks", `:516` `hb.Relayout = relayout`; LibKa0s `CHANGELOG.md` v1.123.0 "a hidden extra takes no slot … `hb:Relayout()` re-lays on demand" | AD-86-MM | **MM-A-34** |

## §33 Diagnostics, probe, library lines

```
$ grep -n '"diagnostics"' settings/*.lua core/*.lua
settings/Slash.lua:111:    { "diagnostics", "Write the diagnostics report to the debug console",
settings/Slash.lua:828:    if word == "diagnostics" then
$ grep -rniE '"(diag|dump|dx)"' settings core modules
core/Diagnostics_Runtime.lua:51: local TAG = "Diag"      core/Diagnostics.lua:238, :1008   (a log tag, not a verb)
$ grep -n 'diagnosticsEnablesLogging' core/*.lua          # (empty: the default)
```

`settings/Slash.lua:105` the `debug` row's help: "'recap' the death-recap probe, 'identity' the mid-pull
correlation capture, 'feign on|off' the feign recording". `docs/debug.md:4` "the three probes that print
a report of their own". No `probe` row (MM-A-37).

Descriptors passing `debug`: `settings/Slash.lua:354`, `settings/OptionsSetup.lua:156`,
`core/LauncherSetup.lua:394`, `core/LifecycleSetup.lua:247`; `debugAtEnable` at
`core/LauncherSetup.lua:399-401`. Host gate: `core/DebugLogSetup.lua:178`
`local function DebugSteady(key, tag, fmt, ...)`; reason at `:220` "--- WHY THIS SINK IS KEPT RATHER
THAN SWAPPED FOR THE CONSOLE'S `DebugChanged`"; `onClear` at `:428-430` (MM-A-42).

## §34 Settings and storage

MM-A-36: `settings/Schema_Compose.lua:544` `local MASTER_ROWS, MASTER_TAIL = compose("MasterControls", {`;
`:604` `    labels = {` through `:613`; `:395` `local function dress(rows, byPath)`, `:400`
`if fields.desc ~= nil then row.tooltip = nil end`; `:637` `dress(MASTER_ROWS, {`.

MM-A-33: `core/SkinSetup.lua:663-666` (the `noticeStore` table); `docs/schema.md:25-29` (the `db.global`
block with `schemaVersion`, `roster`, `minimap`); `grep -rn skinNotice docs/ README.md CLAUDE.md` — empty.

Direct stored writes outside the seam (`grep -rnE '(db|DB)\.(profile|global|char)… =' core modules settings defaults`):
`core/Database.lua:192`, `:219` (the window registry's load pass and id counter, named in
`docs/schema.md:197`), `modules/Roster.lua:726` (`roster`, named in `docs/schema.md:32-36`).

Frame layering: no `SetFrameStrata("`; no absolute `SetFrameLevel(<n>)`; four relative levels off the
band owner (`modules/Row.lua:1174`, `modules/Tooltip_Lines.lua:73-74`, `modules/HeaderControls.lua:672`,
`modules/Window_Placement.lua:49`); `Constants.LAYERS` at `core/Constants.lua:668`; `SetToplevel(true)`
on both movable windows (`modules/Window_Frame.lua:261`, `modules/Export_Modal.lua:718`).

Settings window: the only `OpenToCategory` is the combat-gated page jump at
`settings/OptionsSetup.lua:663-667` (`if lib.__IsCombatLocked() or not (cat and cat.GetID …)` …
`Settings.OpenToCategory(cat:GetID())`). Keybinding grep (`Create("Keybinding")|SetBinding\(|SaveBindings|KeybindListener`) — empty. `LSM30_` — empty; no `libs/AceGUI-3.0-SharedMediaWidgets`.

Close buttons: `core/CoreSetup.lua:295` `return lib.MakeCloseButton(parent, onClick, addonName)` (the
wrapper), one call at `modules/Export_Modal.lua:228`. Tooltip anchors: `modules/Tooltip.lua:721`
`GameTooltip:SetOwner(anchorFrame, "ANCHOR_NONE")` then `Tip.PlaceBeside` (`:657-660`);
`settings/ColumnBlocks.lua:196` is a settings page (out of scope).

## §35 Complexity (`automated-tests-§3/§4`)

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 6 warnings (fun rate 0.00), 57859 NLOC / 6301 funcs, avg NLOC 8.3, avg CCN 2.5 (max 19), …
  record:  newest bundle 20261104-042118 measured 8f63e8a, 90 commit(s) behind HEAD
```

To name the six without writing into the repo, the same runner ran with a bundle in a throwaway
`git clone` at `8a60c27` under the session scratchpad (nothing written here):

```
| `barColor` | 16 | `modules/Row.lua` |
| `WindowProto.ApplyMinimized` | 16 | `modules/Window_Header.lua` |
| `HeaderControls.Apply` | 16 | `modules/HeaderControls.lua` |
| `lineStyle` | 17 | `modules/Tooltip_Lines.lua` |
| `besideBlind` | 19 | `modules/Tooltip.lua` |
| `loadInstance` | 16 | `tests/run.lua` |
manifest: "blindFiles": 0, "crashedFiles": 0
band (1000–1500): 25 files; new since 20261104-042118: core/Diagnostics.lua (1033)
```

Committed record: `docs/automated-tests/RESULTS.md:125-126` list `WindowProto.ApplyMinimized` and
`HeaderControls.Apply` at 16 only. Release bundles: `20261009-191721` is the newest with
`"release": "1.2.0"`; it predates v2.87.0 (2026-10-23), so no `## Preview and simulation data`
re-look is owed. Kit gates declared in `tests/run.lua`: `test_layout_cap` `:280`, `test_eol` `:475`,
`test_lizard_sighted` `:483`, `test_skin_values` `:486`, `test_skin_switch` `:487`, `test_toc_paths`
`:491`.

## §36 Docs shape (`documentation-§3`)

Tracked `.md` under `docs/`, frozen stores excluded: `ARCHITECTURE.md`, `automated-tests/README.md`,
`automated-tests/RESULTS.md`, `common-tasks.md`, `compat-layer.md`, `data-flow.md`, `debug.md`,
`disabled-state.md`, `message-bus.md`, `midnight-quirks.md`, `module-map.md`, `perf-analysis/README.md`,
`performance.md`, `profiles.md`, `schema.md`, `scope.md`, `settings-panel.md`, `slash-dispatch.md`,
`smoke-tests.md`, `test-cases.md`, `testing.md`, `texture-paths.md` (22). Each appears in exactly one
table of `## Documentation map` (`docs/ARCHITECTURE.md:535-593`); no row points at a missing file.

Triggers measured: `NS.COMMANDS` 22 rows (Lua line match over `settings/Slash.lua`); messages 15
(`grep -cE '^\s*[A-Z_]+\s*=\s*"Ka0s_' core/Constants.lua`); compat
`cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` = **39**, plus 8
`Compat.X = CompatLib and …` assignments at `core/Compat.lua:78-91`; Known limitations `:485-534`;
Taint notes `:233-291`. `docs/midnight-quirks.md:17-335` is byte-identical to
`standards/standards/client-quirks.md` (stamp `:16` `<!-- BEGIN VENDORED: quirks catalog v2.127.0
(source: WowAddonStandards) -->`). `docs/midnight-quirks.md:7` "It is required in every addon
(`documentation-§3`, Tier 2, from v2.102.0)." `wc -l docs/ARCHITECTURE.md` = 766.

`docs/superpowers/` files added since 2026-10-07: `specs/2026-10-23-simulator-design.md` only, in shape.
