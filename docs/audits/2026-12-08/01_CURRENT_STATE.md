# 01 — Current state (Ka0s Multi Meters, 2026-12-08)

## Run identity

- **Repository:** MultiMeters, branch `feat/2026-12-08-collection-sweep`, HEAD `8a60c27`, clean tree.
- **Kind resolved:** **Addon** (`dev-copilot-profile`: `profile=wow kind=addon reason=toc:## Interface`;
  `MultiMeters.toc` exists; `standards/ADDONS.md` lists it in the addon table). Audited against the
  whole addon rule set and every section of the standard.
- **Standard:** **v2.127.0 (2026-12-07)**, read from the sibling checkout `../WowAddonStandards` at
  `969d90b`. The sibling passed all three checks: `git status --porcelain` printed nothing, and
  `git rev-parse HEAD` equals `git ls-remote origin refs/heads/master` (`969d90b85ff0…`). No network
  copy was fetched, so the third check (diff against a fetched copy) had nothing to compare.
- **Playbook:** `AUDIT.md` from the same checkout.
- **Roster row:** `| Ka0s Multi Meters | … | Retail | Enabled · Locked · Test mode · Sim mode · Show
  window (its meter windows) | test | next to Test mode |` (`standards/ADDONS.md:29`). Clients is
  **Retail**.
- **Deviation-ID prefix:** `MM-A-` (reused from every earlier bundle; the newest is
  `docs/audits/2026-10-07/`).
- **Vendored LibKa0s:** **v1.124.1**, test kit revision **68** (`tests/_kit/framework.lua:20`
  `Kit.VERSION = 68`).

## Adoption declines, collated

Per the owner's standing request relayed with this run, adoption declines are collated here rather than
filed as issues. None of them is a deviation from a standard rule except where noted.

| Decline | Where it is reasoned | Standard status |
|---|---|---|
| `LibKa0s-Item-1.0` not adopted | issue #20 (`state:will-not-do`) | Optional major; a non-adopter is not a finding (library-stack-§7). |
| `RenderTabbedSchema` `opts.tabs` for the Columns page | issue #53 (`state:will-not-do`) | The strip is library-drawn either way (`H.TabStrip`); no rule binds the choice. |
| `tooltipblock`, `placeor-meter` | `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md` ("Declined (no issue filed)", `05_SUMMARY.md:37`) | Optional adoptions; no rule binds them. |
| `header-mark-state` (WidgetsHeader minor 3) | same bundle, `02_CANDIDATES.md:45-50` | **Tied to MM-A-34.** The decline did not evaluate the standalone-windows register row whose re-check trigger this minor's `hb:Relayout()` and shown flag fire. |

## Snapshot, section by section

### Layout (`layout`)

75 authored `.lua` files outside `libs/` and `tests/` (1 locale, 23 `core/`, 1 `defaults/`, 32 `modules/`,
18 `settings/`), plus 116 `tests/*.lua`. Nothing over 1500 lines; the census heading
`### Files over the 1500-line cap` exists under `## Documented deviations` and says "Nothing is over
the cap today" (`docs/ARCHITECTURE.md:655-657`). The kit gate `test_layout_cap` is declared
(`tests/run.lua:280`). Root holds `Bindings.xml` beside the TOC, not listed in the TOC. No authored
generator (`git ls-files '*.py' '*.sh'` outside `libs/`/`tests/_kit/` is empty).

### TOC (`toc-file`)

`## Interface: 120105`, `## AllowLoadGameType: standard`, `## ExcludeLoadGameType: camelot` (the
Retail shape, `toc-file-§3`, `clients-§2`), `## IconTexture` names
`media\logos\multimeters.logo.128.tga` (header: type 2, 128×128, 32 bpp), `## X-Standard` present,
`## X-Curse-Project-ID: 1690082`, `## OptionalDeps` includes `EllesmereUI`. `libs\LibKa0s\LibKa0s.xml`
is listed once, after Ace3. Load-bearing positions are annotated (the core group header names the
conventional lines); one annotation undercounts (MM-A-39). `test_toc_paths` is declared and green.

### Libraries (`library-stack`)

`diff -r` against the v1.124.1 tag: the ship payload differs only by icons the addon did not declare
and the `media/sounds/callout` folder (no `LibKa0s sounds:` line, so `none`); the test kit is
byte-identical. The provenance line and the icons line sit in root `CLAUDE.md:62-63`; the README
carries no provenance line or library inventory. Declared icons match the files present.

### Shared subsystems (descriptors and stubs)

`core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `core/LauncherSetup.lua`, `core/LifecycleSetup.lua`,
`core/PerfSetup.lua`, `core/SkinSetup.lua`, `core/SimSetup.lua`, `core/EnvSetup.lua`,
`core/MediaSetup.lua`, `core/PoolSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`. Each
looks the module up with `LibStub(..., true)` and carries a library-absent branch;
`tests/test_surface_parity.lua` and `tests/test_degraded.lua` pin member coverage and are green. No
removed `__` member is mirrored. One host gate (`NS.DebugSteady`) is kept beside `DebugChanged`, with
its reason and an `onClear` wired (MM-A-42, Info).

### Settings (`options-ui`, `skinning`, `savedvariables`, `architecture-§5`)

Three pages (General, Windows on a nav rail, Profiles). The General page's first tab is Master
controls, composed by `MasterControls` (`settings/Schema_Compose.lua:544`); the host passes a `labels`
key and patches every composed row's `desc` (MM-A-36). Skins adopted (`Skin:RegisterOwner`,
`core/SkinSetup.lua:824`); the kit's `test_skin_values` / `test_skin_switch` are declared and green.
Schema v29; named non-setting state is documented in `docs/schema.md` for `roster`, `minimapPos` and
`frame.position`, but not for `db.global.skinNotice` (MM-A-33).

### Slash (`slash-commands`)

22 rows in `NS.COMMANDS` (`settings/Slash.lua`): the reserved verbs, `skin`, `profile`, and seven
feature verbs (`lock`, `test`, `toggle`, `window`, `reset-positions`, `export`, `sim`). `liveVerbs`
is built from `SlashLib.LIVE_VERBS` plus `profile` (`settings/Slash.lua:335-337`). `enable` and
`disable` write the stored `enabled` path through the seam. Three client probes live under `debug`
only (MM-A-37).

### Disabled state (`slash-commands-§7`)

Adopted: one latch with two holds on `LibKa0s-Lifecycle-1.0` (`core/LifecycleSetup.lua`); the
stand-down unregisters every game event (`NS:UnregisterAllEvents()`, `:62`), cancels AceTimers
(`:63`), unregisters every module's messages (`:72-76`), takes down the bus record, suspends the
windows' `OnUpdate`. Two `C_Timer.After` sites survive a stand-down (MM-A-31). The conformance suite
`tests/test_disabled.lua` is listed (`tests/run.lua:403`) and walks all ten steps; step 6 does not
assert reach (MM-A-32).

### Launcher (`launcher`)

One broker object through `LibKa0s-Launcher-1.0` (`core/LauncherSetup.lua`), label
`L["Ka0s Multi Meters"]`, the five menu pairs the roster column lists, `debug` and `debugAtEnable`
passed, no host `OnTooltipShow`. The Show window binding (`Bindings.xml`, category
`BINDING_HEADER_MULTIMETERS`) clicks a plain button whose `OnClick` is the descriptor's
`toggleWindow`.

### Debug and diagnostics (`debug-logging`)

`diagnostics` is one `COMMANDS` row and the first word the `debug` handler tests
(`settings/Slash.lua:828`); no alias; the library's default turns logging on (no
`diagnosticsEnablesLogging` override). README `## Reporting a bug` is verbatim.

### Tests and lint (`testing`, `lint`)

`luacheck .` (bounded): 0 warnings / 0 errors in 201 files. `.luacheckrc` excludes exactly the
template's set, has no top-level `ignore`. `lua tests/run.lua` (bounded): **2703 passed, 0 failed, 1
skipped, 2704 total** (the skip is the kit's diagnostics opt-out case). README badge `2703/2703`
matches `docs/test-cases.md`.

### Performance and complexity (`performance`, `automated-tests`)

Harness wired (`core/PerfSetup.lua`). The sighted complexity suite today: **6 warnings, max CCN 19,
6301 functions, blindFiles 0, crashedFiles 0**. The newest record, `20261104-042118`, measured
`8f63e8a`, **90 commits** behind HEAD, and lists 2 warnings (MM-A-38, MM-A-26).

### Packaging (`packaging`)

`.pkgmeta` ignores every named dev entry including `CLAUDE.md` and `DEPENDENCIES.md`; the dot-entry
sweep prints nothing; no false `tools` claim. Two comments cite `packaging.md:28` (MM-A-24).

### `.gitattributes` (`line-endings`)

Present; body byte-identical to `line-endings-§5`'s client-bound canonical body (84 lines, pin
`* text=auto eol=crlf`, both shebang carve-outs, 20 `binary` lines). Working-tree agreement: **0**
tracked files disagree. `tests/_kit/test_eol.lua` is declared (`tests/run.lua:475`).

### Root doc set (`documentation-§1/§2/§7`)

`README.md`: H1 `# Multi Meters` (permitted: TOC title and launcher label both carry `Ka0s Multi
Meters`), five badges in order with a bare standard badge, "Retail only." plus a reason, no logo, no
numbered list, `/mm skin` named in Usage, no library inventory, no font text, Credits naming Open
Iconic and Phosphor. `CLAUDE.md` is the stub with the compliance section, the docs pointer list, the
green gate and the provenance and icons lines. `DEPENDENCIES.md` names `lizard` "any recent".

### `docs/` (`documentation-§3`)

Tier 1: all six present under canonical names. Tier 2 present: `perf-analysis/README.md`,
`compat-layer.md`, `midnight-quirks.md` (Retail block stamped v2.127.0, byte-identical to
`client-quirks`), `debug.md`, `slash-dispatch.md`, `message-bus.md`, `profiles.md`; `forever-quirks.md`
recorded *Not applicable*. No row for `known-limitations.md`, `taint.md`, `forever-probes.md`
(MM-A-35). Verification-and-record table holds the six. Tier 3: `disabled-state.md`,
`texture-paths.md`, plus the frozen stores. No orphan, no dangling row, no non-canonical filename, no
retired doc. Hub is 766 lines (MM-A-06).

### Register read

`## Documented deviations` holds nine rows (`docs/ARCHITECTURE.md:611-619`). Eight stand as accepted;
one row's re-check trigger has fired in part (MM-A-34). Issue store: 62 issues, every one carrying one
`state:` and one `severity:` label; #60 is closed under `state:triaged` (MM-A-40). No `LEDGER.md`, no
`[status]` title prefix.
