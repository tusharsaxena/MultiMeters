# Test and sim mode re-look, 2026-12-16: the inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), read-only on addon code, run on
branch `feat/2026-12-16-pre-release` at `0a67fcb` (the merge of owner feedback round 9). The owner asked
for it before the next release: *"update test/sim mode data (we'll be releasing changes soon) for all
addons that support it"*.

**What the release carries.** Everything on `master` since the `2.0.0-release` tag
(`git log 2.0.0-release..HEAD`):

| Batch | Commits | Player-visible change | Test/sim state at this re-look |
|---|---|---|---|
| The 2026-12-13 issue batch | `c9ba418` … `2e7daf8` | The sim draws the sample "you" (LibKa0s#138); row animations (MM-62); the Insights window (MM-61); minimize on the library's mark and fold (MM-137); every Header row needs Show title bar, then the title bar can no longer be hidden (TB-MM) | Re-looked on 2026-12-14 ([`../2026-12-14/`](../2026-12-14/)); all eight rows TS-19 to TS-26 landed (`d44b21d` … `34dfb12`) and their smoke rows are signed off (owner-marked 2026-12-16) |
| The 2026-12-14 test/sim run | `d585254` … `8e426fc` | Insights strips, the SIM word when minimized, Insights steps in `raid` and `wipe`, the `ranks` scenario, Overall as a longer run | This is test/sim work itself |
| Fade and folded marker | `eb89a83` FF-1, `04f7422` FF-2, `c6451e2` FF-3, `82bcb7d` FF-REV | **Windows fade in and out** (General → Window, three rows; meter windows, Insights, the Export modal; the library's console, copy, perf and sim panels follow it). **The folded mode word is the fold's marker** (`spec.marker`, WidgetsHeader 6), in the strip's amber or cyan, placed beside the name by `header.align` | **Not re-looked yet.** The focus of this bundle |
| Owner feedback round 8b | `b334544` R8B-RV1, `e0bcb3b` R8B-GRIP | Re-vendor LibKa0s v1.135.0; **a locked window hides its resize grip** through the library (Core 22, `isLocked`) | **Not re-looked yet.** In focus |
| Round 9 | `f56ad14` R9-SMOKE | Smoke sign-offs only | Nothing to re-look |

So this bundle re-looks at the fade, the fold's marker, the grip, and the v1.134.0/v1.135.0 library
deltas that reach test or sim mode (the step panel's fade), and re-checks the whole addon against
standard v2.134.0, which added the fade bullet and the fold's-marker bullet to preview-mode. The
whole-addon rows that have not moved are the 2026-12-09 and 2026-12-14 inventories, which this one
points to rather than repeats.

## Inputs read

| Input | What was read |
|---|---|
| The standard | `standards/STANDARDS.md` **v2.134.0 (2026-12-16)**, from the sibling `../WowAddonStandards` checkout, clean, HEAD `4d318fe` equal to `git ls-remote origin master`. Sections read whole: `preview-mode` (the subject, including the v2.133.0 bullet *A display fades in and out* and the v1.134.0 bullet *A minimized window keeps a marker, and … the marker is the fold's own*), with the neighbors it leans on checked at the rows they bind (`standalone-windows` *Fading in and out* and *The minimize mark*, `anti-patterns` #97, #112, #118, #126, #128, #134, `options-ui-§15`, `testing`). |
| The Sim document | `LibKa0s` tag **v1.135.0** (the `CLAUDE.md` provenance line), `docs/api/Sim/version-9.3.13.8-docs.md`, matching the vendored minors (Sim 9, SimPanel 13, SimPanelRender 8, SimTimeline 3). Used: *What changed at this version: the step panel fades*; *At version 8.3.13.6: `d.panel.close = "session"`*; *The host contract (H1–H10)*, H8; *What the library enforces*. |
| Deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`. No row covers the step panel's pin, the fade or the fold's marker. |
| Last re-looks | `docs/test-sim/2026-12-14/` (executed in full, `04_PLAN.md`), `docs/test-sim/2026-12-09/` (TS-11 and TS-12 deferred, TS-18 declined). The last release answer is `docs/automated-tests/20261210-233553/ANALYSIS.md`, `## Preview and simulation data`: **Refreshed** (2026-12-10, the 2.0.0 release). |
| Clients | `roster_clients.py MultiMeters` answers **`retail`**: one column per source. |

## 1.1 What the addon draws (the focus rows)

The rest of the addon's surfaces and states are the 2026-12-09 inventory's §1.1 (grid, header,
tooltips, drill-down, export, visibility, chrome) and the 2026-12-14 inventory's (row animations A1 to
A16, Insights I1 to I26, minimize W1 to W5, title bar B1 to B4), all covered or recorded there.

### The fade (FF-2, LibKa0s#98)

General → Window holds the library's three rows over `general.fade` (on), `general.fadeIn` and
`general.fadeOut` (0.2 s each, 0 to 1 in 0.05 steps) (`settings/Schema_General.lua:388`,
`defaults/Profile.lua`). The seam is `NS.FadeShow` / `FadeHide` / `FadeShown` / `Fader`
(`core/Namespace.lua:281-359`), each degrading to the plain call without the library.

| Row | State | Source |
|---|---|---|
| F1 | A meter window fades in on show, to Window opacity × Master opacity | `WindowProto:Show` `modules/Window_Placement.lua:449`, the fader `modules/Window_Frame.lua:450` |
| F2 | A meter window fades out on hide; logically hidden at once, its rows kept until the real Hide | `WindowProto:Hide` `Window_Placement.lua:490`, `IsShown` `:516` |
| F3 | A show during a fade-out reverses it; `/mm toggle` and the key binding read the logical state | `RefreshVisibility` `:428`, `IsShown` `:516` |
| F4 | A visibility rule (a context, General visibility) fades a window out or in | `RefreshVisibility` `:428` |
| F5 | **Test mode puts a rule-hidden window on screen through the fader, and its end takes it off** | `NS.ShouldShow` step 1 (`core/MultiMeters.lua:684`), the `TEST_MODE_CHANGED` handler (`modules/Window_Lifecycle.lua:96-107`: `ApplyTestStrip`, then `RefreshVisibility`) |
| F6 | **A simulated context change fades a window out or in, and the stop's resync puts it back** | the session's resync re-asks visibility (`Window_Lifecycle.lua:108-114` note), `RefreshVisibility` |
| F7 | The Insights window fades on open, close mark and hide; `View.IsShown` logical | `modules/Insights_View.lua:192`, `:197`, `:587`, `:594`, `:602` |
| F8 | The Export modal fades on open and from its close mark | `modules/Export_Modal.lua:219`, `:228`, `:925` |
| F9 | The library's windows fade under the same owner: the debug console, copy window, perf panel and **the sim step panel** | `NS.RegisterFade` (`core/Namespace.lua:316`); Sim document 9.3.13.8 |
| F10 | 0 s, or the fade unticked: shows and hides at once; Escape always at once | the fader |
| F11 | An opacity change while shown moves the resting alpha | `ApplyConfig` telling the fader |

### The fold's marker (FF-3, WidgetsHeader 6)

| Row | State | Source |
|---|---|---|
| M1 | Minimized in test mode: the fold shows `TEST MODE` in `strip.test` (amber) | `BuildFold`'s `spec.marker` `modules/Window_Placement.lua:305-313`, `FoldMode` `modules/Window_Header.lua:501`, `FoldWord` `:509` |
| M2 | Minimized in a session: `SIM` in `strip.sim` (cyan); a session outranks test mode | the same |
| M3 | Expanded: no word, the strip is the marker | `onFold`, `ApplyTestStrip` |
| M4 | The word sits after the name (LEFT, CENTER) or before it (RIGHT), never under the controls | `PlaceFoldMarker` `Window_Header.lua:519-541` |
| M5 | A rename, a font or size change, a skin change while minimized move or restyle the word | `ApplyTitle` re-runs `RefreshMarker` and `PlaceFoldMarker` (`:489-494`) |
| M6 | The mode ending while minimized takes the word away | `ApplyTitle` on every mode edge |
| M7 | No Widgets library: no fold, no strip, the word in the title in `mm.testWord` / `mm.simWord` | `ApplyTitle` `:463-472` |

### The resize grip and the lock (R8B-GRIP, Core 22)

| Row | State | Source |
|---|---|---|
| G1 | A locked window hides its grip and its corner refuses the press; unlock brings it back | `NS.MakeResizable` with `isLocked` (`modules/Window_Frame.lua:410-424`), `ApplyLock` → `grip:Sync()` (`Window_Placement.lua:160-170`) |
| G2 | A window locked while hidden shows with no grip; a locked window expanded from a fold keeps it hidden | the same, WidgetsHeader 7 |

### The step panel (library deltas reaching the simulator)

| Row | State | Source |
|---|---|---|
| P1 | The step panel fades on show and hide (SimPanelRender 8) | library; `NS.RegisterFade` points it at this profile |
| P2 | **A running session stays marked when the player closes every meter window** | the panel descriptor `Host.PANEL` (`modules/Sim.lua:346-366`) passes no `close`, so the panel keeps its close mark and Escape through a session |

### Event-driven features in the focus

| # | In the player's words | Fired by |
|---|---|---|
| E8 | A visibility rule admits or refuses a window and it fades in or out | `ZONE_CHANGED_NEW_AREA`, `GROUP_ROSTER_UPDATE`, combat edges (through Compat) |
| E9 | A session's simulated zone hides a window and it fades out, the next zone fades it back | the `contexts` scenario's zone steps |
| E10 | Combat starts, test mode ends, and a window test mode alone was showing fades out | `PLAYER_REGEN_DISABLED` → `M:EndTestModeForCombat` |

## 1.2 The inventory of test and sim data

Discovery by both commands of the command's §1.2 found **no new data file and no new builder** since
2026-12-14. The fade, the fold's marker and the grip draw no data of their own.

### A. Test mode

Unchanged since 2026-12-14 apart from the deltas below. The switch is `State.SetTestMode`
(`core/State.lua:103`, the one sender of `TEST_MODE_CHANGED`); its surfaces are `/mm test`, the
Master-controls row (`settings/Schema_Compose.lua:580`, `:744`), the launcher entry
(`core/LauncherSetup.lua:309`) and the skin picker's eye. The data set is `modules/Aggregator_Preview.lua`
(ten deterministic rows, recaps, breakdowns, the enemy column, Overall as three times the run since
TS-26). Test mode takes **no state words**.

Deltas:

- **Fade.** Test mode overrides every visibility rule out of combat (`NS.ShouldShow` step 1,
  `core/MultiMeters.lua:684`), and its edge re-asks visibility (`Window_Lifecycle.lua:105`), so a
  window a rule hides fades in when test mode turns on and fades out when it ends (F5). The strip is
  hidden first (`ApplyTestStrip`, `:104`), then the fade-out starts (side finding 1 in `03_FIX_LIST.md`).
- **Fold's marker.** A minimized window in test mode shows the fold's amber `TEST MODE` (M1).
- **Grip.** Test mode does not touch the lock; unlocking is not a preview here (G1, G2 are `n/a` to it).

### B. The unlock preview

None: unlocking governs dragging and the grip only (`WindowProto:IsTest`, `modules/Window_Render.lua:293`).

### C. The simulator

Unchanged since 2026-12-14: setup `core/SimSetup.lua`, descriptor `modules/Sim.lua` (`NS.Sim = Lib:New`
at `:370`, `STOP_STEPS` `:275`), world `modules/SimWorld.lua`, drivers `modules/SimDrivers.lua`,
scenarios `modules/SimScenario.lua` (`dungeon`, `raid`, `wipe`, `zone`, `ranks`, `contexts`, listed at
`:250`). Retail only.

Deltas:

- **Fade.** Every step that changes the simulated context re-asks visibility, so the `contexts`
  scenario's arena and delve steps fade a window set to hide there out and the next step fades it in
  (F6, E9). The Insights step's `View.Open` fades in; the stop's close of a window the session opened
  (TS-20) fades out. The step panel fades (P1).
- **The panel's pin (P2).** The descriptor's `panel` table sets `title`, `onShown`, `anchorTo`,
  `check`, `startTip`, `stopTip`, `stepLabel`, `stepTip`, and **no `close`**. During a session the
  player can close every meter window (`/mm toggle`, the close mark, the key binding), which takes
  every cyan strip with it, and then close the step panel with its own close mark or Escape. Nothing
  on screen then marks a running session. The 2026-12-09 bundle recorded this as a side finding
  because the standard's `close = false` clause did not cover it then; standard v2.129.0 now names
  exactly this host ("a host whose only strip rides a window the player can close mid-session"), and
  the vendored Sim 9 (`close = "session"`, since Sim 8 at LibKa0s v1.130.0) is the means.
- **Fold's marker.** A minimized window in a session shows the fold's cyan `SIM` (M2).

### D. One-shot previews and showcases

Unchanged: the skin picker's preview is test mode entered by the picker (`core/SkinSetup.lua`'s
`PREVIEW` table). Nothing new.

### E. Sample people

Unchanged: every person is the library's (`Sim.Sample`, `Sim.SampleCrowd`, the sample "you" since
`c9ba418`). No new literal; `tests/test_sample_names.lua` guards the scan.

### F. Suites

| Suite | What it pins for the focus | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_fade.lua` (9 cases) | F1 to F3, F7, F8, F10, F11 with the fader live (`W.FadeMode("live")`) | Yes for the routing it drives. **No case turns test mode on or off, or plays a sim step** (F5, F6 are not pinned) |
| `tests/test_window_header.lua:602` | M1, M3, M6: "Test mode: the strip is the marker; the fold's TEST MODE word only when minimized", the word's text and `strip.test` color | Yes |
| `tests/test_window_simstrip.lua:104`, `:139` | M2 and M7: the fold's SIM word, the no-Widgets title word | Yes |
| — | **M4, M5: no case lays the word out by `header.align` or re-places it on a rename** | — |
| `tests/test_window_placement.lua` (the seven R8B-GRIP cases) | G1, G2 | Yes; not a mode |
| `tests/test_sim_start_panel.lua`, `tests/test_sim_checkbox.lua` | Every start shows the panel; the box follows the panel | **No case asserts the panel's close mark or Escape during a session** (P2) |
| `tests/test_sim_e2e.lua` | Every scenario plays to its end, stepped and auto-run | Yes for an erroring step |

### G. Smoke rows

| ID | Checks | Result |
|---|---|---|
| WIN-64 | Meter window fade: toggle, opacity, double press, durations, off, a zone that hides it | pass (owner-marked 2026-12-16) |
| WIN-65 | The fold's word: test and sim, alignment, rename, font, skin | pass (owner-marked 2026-12-16) |
| WIN-66 | The locked grip | pass (owner-marked 2026-12-16) |
| WIN-48, WIN-62, SIM-23, SKIN-2 | Amended by FF-3 for the amber word | pass (owner-marked 2026-12-16) |
| INSIGHTS-13, EXPORT-60, DIAG-50, PANEL-66 | Insights, Export, the library windows (the sim step panel among them), the Window tab | pass (owner-marked 2026-12-16) |
| SIM-16 | Sim mode follows the sim window; **"close the panel while it runs → the box stays ticked"** | pass (owner-marked 2026-11-04) |
| SIM-17 | Every start opens the panel; **"with a run going, close the panel, then reopen it"** | blank |
| SIM-19 | The `contexts` walk hides and shows a window per context | pass (owner-marked 2026-12-10); written before the fade, says nothing of it |

No smoke row turns test mode on over a rule-hidden window and watches it fade, and none checks that a
session stays marked with every window closed.

### H. Docs

`README.md` usage (the simulator, the fade rows), `docs/scope.md` (the six scenarios, Insights),
`docs/slash-dispatch.md`, `docs/testing.md`, `docs/data-flow.md` §10, `docs/skins.md` (the fold's
word color), `docs/schema.md` (the fade keys, the grip paragraph). None says the step panel stays
pinned during a session.

## 1.4 The client split

`retail` only. Every row has one column. None of the focus features is client-gated. No game-content
id was added to either data set since 2026-12-14 (the fade, the marker and the grip name none).

**Currency, re-checked for this release.** The 2026-12-09 check (TS-3, TS-14) was made against
wago.tools build 12.0.5.67823, and the TOC moved to `## Interface: 120107` the next day (`3cbc7b7e`,
IF-01). This run re-checked offline against the live Retail build **12.1.7.71423** (wago.tools'
`api/builds`, `wow` channel):

- `SpellName`: all **52** spell ids resolve, each to the name the data carries: the six
  `PREVIEW_SPELLS` (`modules/Aggregator_Preview.lua:186-193`), the 39 class spells, 3 pet spells and 4
  enemy spells of `modules/SimWorld.lua:85-111`.
- `Map`: every simulated zone name exists with the instance type the world answers
  (`modules/SimWorld.lua:57-69`): Magisters' Terrace (2811, party), Windrunner Spire (2805, party),
  The Voidspire (2912, raid), Harandar (2694, none), Cage of Carnage (2759, arena), Slayer's Rise
  (2799, battleground), The Shadow Enclave (2952) and Daggerspine Point (3074), both scenario-type.
- The bosses (`modules/SimScenario.lua:52-53`) are names on invented creature ids that no client read
  receives (TS-5, 2026-12-09), so they are data, not currency.

SIM-20 (signed off) remains the in-game read of the same ids.

## 1.5 Secret values and combat

| Surface | Secret in Retail combat | Headless with secrets | Combat transition |
|---|---|---|---|
| Fade | None: alpha and shown state only | — | E10: combat ends test mode, and a window test mode alone was showing fades out under its stored rule. In combat the fader runs (the addon has no secure frame). Covered `K` by the generic fade cases only; `M:WIN-64` (a zone hide) |
| Fold's marker | The title's string width is read for placement, guarded against a secret (`PlaceFoldMarker`, `Window_Header.lua:526`) | Not driven with `Kit.secret` | A fold in combat is allowed (WIN-62) |
| Grip | None | — | A lock in combat is the same call |
| Step panel pin | None | — | A session refuses combat; the pin only matters out of it |

Neither mode can show a combat-only state (preview-mode). The 2026-12-09 declines and deferrals (TS-18:
the mid-pull view cannot be simulated) stand.

## 1.7 The baseline

Run on `0a67fcb`, outputs in the session scratchpad.

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 209 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 2829 passed, 0 failed, 1 skipped (2830) |

Green. Retail only, so no Forever run.
