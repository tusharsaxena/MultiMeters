# Proposed changes — Ka0s Multi Meters review of 2026-12-08

**Standard resolved:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**, read from the sibling checkout `../WowAddonStandards` at `969d90b`. It is clean and equal to `origin/master`, and there was no fetched copy to diff (01, *Standards cross-check*). Every change below was checked against it as a constraint. This is a guardrail on these remedies, not a compliance audit.

No change in this document targets a path under `libs/` or `tests/_kit/`.

---

## HLD

### Theme A — Make the evidence tell the truth again (F-001, F-003)

Two of the addon's own guards still print green but no longer measure what their names say. `Disabled 6` claims to prove a surviving receiver would be caught, and it never confirms its fires arrived (F-001). The restricted-pass byte ceiling has drifted to five times the headroom its comment states (F-003). Both are fixed **in place**. The case keeps its name and gains the per-event assertion the standard requires. The ceiling is re-derived and its two prose figures move with it.

- *Alternative rejected:* deleting `Disabled 6` because `Disabled 3` and `Disabled 11` already cover the stand-down. `slash-commands-§7` makes step 6 one of the ten conformance steps, so the case stays and is made falsifiable (`testing-§12`).
- *Alternative rejected:* leaving the ceiling where it is "because the code got cheaper". `docs/performance.md`'s own rule is that a ceiling is re-derived downward for the same reason it is raised.

### Theme B — Clear the release gate along named seams (F-002)

Six peels, each removing decisions rather than moving them (anti-pattern #52), so the next tag's `suites.complexity.warnings == 0` holds (`automated-tests-§3`). Each peel is a pure move with its existing cases unchanged, plus a characterization case where the function is not already pinned by name.

- *Alternative rejected:* a commit-time complexity gate. That is the documented anti-pattern (`testing-§4`; the CLAUDE.md "two checkpoints" note).
- *Alternative rejected:* raising lizard's threshold or excluding files. That makes the release gate read green while measuring less.

### Theme C — One name per fact (F-004, F-005, F-006)

One brand constant for the eight brand strings. The 20 unrouted verb descriptions routed like the 2 that already are. Three comments corrected to match the code. These are low-risk text and constant changes.

---

## Upstream change-set

None. Vendor sync is clean against `v1.124.1`, and no finding's cause is in `libs/` or `tests/_kit/`.

One note for the library, which is not a defect: F-001's bus half would be fully mechanical if the kit's mocks recorded `RegisterCallback`/`UnregisterCallback`. `slash-commands-§7` already names this under open-evolutions, *Kit gates the audits keep asking for*. Until it lands, the step stays hand-written here, as the standard permits.

---

## LLD

### C-01 — `Disabled 6` asserts each fire reached a handler (F-001)

- **File:** `tests/test_disabled.lua`, the `Disabled 6` case (`:304-345`).
- **Change:**

```lua
-- before (:332-335)
for _, event in ipairs(events) do
    inst.mocks.__fire(event, "player")
    for target in pairs(targets) do
        inst.mocks.__fireUnconditional(target, event, "player")
    end
end

-- after (sketch)
local unreached = {}
for _, event in ipairs(events) do
    inst.mocks.__fire(event, "player")
    local reached = 0
    for target in pairs(targets) do
        reached = reached + (inst.mocks.__fireUnconditional(target, event, "player") or 0)
    end
    if isBusMessage(event) then
        -- Until the kit records RegisterCallback (slash-commands-§7 step 6), reach the
        -- recorded receiver by hand: call the method the addon registered for `event`
        -- on each module that registered it, and count it.
        reached = reached + fireBusReceivers(NS, event)
    end
    if reached < 1 then unreached[#unreached + 1] = event end
end
assertEqual(#unreached, 0, "fired into nothing: " .. table.concat(unreached, ", "))
```

  Correct the red-under note at `:317`. A handler early-return is caught by `Disabled 3`, not here. The mutation that reddens this case is a handler, reached unconditionally, that writes a SavedVariable, prints, or shows a frame. Add that as `-- red under:` with the concrete shape, e.g. "an `OnCombatChanged` that writes `frame.locked` on `PLAYER_REGEN_DISABLED`".
- **`fireBusReceivers`:** a local in the suite that walks the addon's module registry for the method each module registered for `event` (the names the modules' `OnEnable` pass to `RegisterMessage`) and calls it. That is the step-6 "hand-written against the registry the addon calls" fallback.
- **Risk:** the case may go red on first run if a bus receiver was in fact never reached by any registration path. If so, that is a finding, not a test to weaken.
- **Count movement:** none. Same case, same name. `docs/test-cases.md` and the README badge do not move.
- **Standards:** `slash-commands-§7` step 6, `testing-§12`.

### C-02 — Six peels under CCN 15 (F-002)

Each peel is a pure move. Existing cases keep their names, and the expected direction is a CCN drop to be confirmed by the next release's regeneration, not regenerated here.

| Function | Seam (removes decisions, named for what it does) | Pinning |
|---|---|---|
| `modules/Tooltip.lua` `besideBlind` (19) | `screenRect()` → `sw, sh` or nil (the `UIParent` presence and plain-number ladder), and `pickSide(prefer, roomLeft, roomRight)` → `"left"`/`"right"`. `besideBlind` keeps the rect reads and the `SetPoint` | `tests/test_tooltip_place.lua` covers the placer. Add a characterization case for the blind path's side choice on a tie under both `prefer` values if none names it |
| `modules/Tooltip_Lines.lua` `lineStyle` (17) | Split the font-and-border resolution (`tooltipFont` plus the border defaults) from the color resolution, as `lineBorder(config)` and `lineColors(config, color)` | `tests/test_tooltip_lines.lua` |
| `modules/Row.lua` `barColor` (16) | A file-scope `COLOR_MODES = { class = …, role = …, stat = …, custom = … }` table of small functions, built **once at load**, never inside `barColor` (anti-pattern #52's per-call-table clause). `barColor` becomes lookup, call, neutral fallback | `tests/test_row.lua`, `tests/test_skin_swatches.lua` |
| `tests/run.lua` `loadInstance` (16) | Lift the option defaulting (`opts.libFiles or LIB_FILES` and the rest) into `resolveLoadOpts(opts)` | the whole suite is its characterization |
| `modules/Window_Header.lua` `WindowProto:ApplyMinimized` (16) | The disposition's own seam: `collapsedHeight(self)` for the `band > 0` block | `tests/test_window_header.lua` |
| `modules/HeaderControls.lua` `HeaderControls:Apply` (16) | The disposition's own seam: `stripAnchor(window, size)` returning `band, y, e` | `tests/test_headercontrols.lua` |

- **Risk:** `modules/Row.lua` and `modules/Tooltip.lua` are on the refresh and hover paths. Any allocation added there by the peel is a regression, so `barColor`'s table is built at load, and C-02 re-runs `tests/perf.lua` to confirm `refresh20x7` bytes/iter does not rise (03, pre-flight).
- **Layout:** `modules/Window_Header.lua` is 1457 lines (`wc -l`). The ApplyMinimized helper stays in the same file, and the column-header seam its watch-list row names is **not** part of this change.
- **Count movement:** a characterization case added to `tests/test_tooltip_place.lua` moves the total by one. If so, `docs/test-cases.md` is regenerated (`lua tests/run.lua --list > docs/test-cases.md`) and the README `Tests-` badge moved **in the same commit** (`testing-§5`).
- **Watch list:** the next release's `RESULTS.md` should show the four new entries gone and the two owed ones retired. `core/Diagnostics.lua` (1033) enters the band list with a disposition at that run. This is a note for the release, not a task now.
- **Standards:** `automated-tests-§3`, anti-pattern #52, `layout-§1`.

### C-03 — Re-derive `RESTRICTED_BYTES_CEILING` (F-003)

- **Files:** `tests/perf.lua:402` (the constant and the run-by-run derivation comment above it, `:380-401`), `docs/performance.md:260-261` and `:328`.
- **Change:** run `ka0s-bounded lua5.1 tests/perf.lua` three times at HEAD and take the highest `refresh20x7Restricted` bytes/iter. Set the ceiling to that figure +3.5% (about 372800 at today's 360212.1). Add a line to the derivation naming the commit that moved it (the R4 identity change, `6aa3d069`, is the candidate; confirm by running the scenario at `6aa3d069^` and `6aa3d069` in scratch worktrees). Update the doc's "36% more" sentence to today's measured ratio and the `:328` line to the new figures.
- **Risk:** none at runtime. A ceiling that is too tight flakes only if the figure is noisy, and the runner already brackets each scenario with a full collect.
- **Standards:** `performance-§9` (deterministic assertions only, no wall-clock).

### C-04 — One brand constant (F-004)

- **Files:** `core/Constants.lua` (add `Constants.BRAND = "Ka0s Multi Meters"` beside the logo constants), then `core/LauncherSetup.lua:166` and `:359`, `core/DebugLogSetup.lua:395` and `:398`, `core/SkinSetup.lua:825`, `core/PerfSetup.lua:84`, `settings/OptionsSetup.lua:147`, `settings/Slash.lua:330`, each reading `NS.Constants.BRAND`.
- **Load order:** `core/Constants.lua` loads before every one of these files, as the TOC's `MediaSetup → Constants` block shows. `core/LauncherSetup.lua` already reads `NS.Constants.LOGO_128` at file scope, so no TOC move is needed.
- **Not routed through `NS.L`:** a brand is a name (`localization-§1`; the overlay's "translating things that shouldn't be translated"). The three `L["Ka0s Multi Meters"]` wrappers go, and their `locales/enUS.lua` key is deleted if nothing else reads it (`localization-§3`: no dead keys).
- **Test:** `tests/test_launchersetup.lua:894` compares `BINDING_HEADER_MULTIMETERS` to the launcher descriptor's `label` (and to `NS.Constants.BRAND`) instead of to a literal, so its red-under note becomes true.
- **Count movement:** none.
- **Standards:** `launcher-§1` (label is the plain brand), `launcher-§6` (header from the one brand constant, file scope).

### C-05 — Route the slash verb descriptions (F-005)

- **Files:** `settings/Slash.lua:86-139` and `locales/enUS.lua`.
- **Change:** wrap each of the 20 bare descriptions in `L[...]` and add the 20 keys. US English (`localization-§5`). Only characters every shipped face draws (`localization-§7`). The `\226\128\148` em dash is already in use in routed strings here.
- **Check:** `tests/test_locale.lua`'s existing key checks cover the new keys. `tests/test_surface_parity.lua` reads the same strings, so run it.
- **Count movement:** none.
- **Standards:** `localization-§1` (routing SHOULD names slash help), `localization-§3` (Routed state).

### C-06 — Correct three comments in `modules/Row.lua` (F-006)

- `:1018-1021`: drop "the shipped default is `rate`". Say the profile's slot setting would otherwise print a figure.
- `:1023`: drop "and the fallback above". Say "after the slot resolution".
- `:1234-1236`: say both row shapes (aggregator and drill-down) carry a **plain** `isLocalPlayer`/`isPlayer`, and that a raw provider row must never reach `RowProto:Update` without going through `Secrets.PlainTruth`.
- **Risk:** none. Comments only.

---

## Standards conformance (per change)

| Change | New deviation? | Rule that shaped it |
|---|---|---|
| C-01 | No | `slash-commands-§7` step 6 (per-event reach), `testing-§12` |
| C-02 | No | `automated-tests-§3` (release gate), anti-pattern #52 (no `part2`, no per-call tables), `layout-§1` |
| C-03 | No | `performance-§9` |
| C-04 | No | `launcher-§1`, `launcher-§6`. Rejected: keeping `L[...]` on the brand, because a translated brand splits the collection's grouping in broker displays (`launcher-§1`) |
| C-05 | No | `localization-§1`, `§3`, `§5`, `§7` |
| C-06 | No | — |
