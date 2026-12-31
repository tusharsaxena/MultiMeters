-- tests/run.lua — the headless runner (testing-§1).
--
--   lua tests/run.lua            -- from anywhere; exits non-zero on any failure
--   lua tests/run.lua --list     -- emit docs/test-cases.md's body and exit 0
--
-- The registry, the assertion set, the skip status, the suite-inventory gate, the
-- `--list` renderer and the source loader all belong to the VENDORED KIT
-- (tests/_kit/, from LibKa0s — never edited here; tests/test_vendor_sync.lua is
-- the byte-identity gate). What stays in this file is only what is genuinely Ka0s
-- Multi Meters': the two load lists, the instance factory, the lifecycle kick,
-- and the suite list.
--
-- COLLECT-THEN-RUN. The kit's `test()` only RECORDS; nothing executes until
-- Kit.run. That is why `--list` cannot disagree with the run it enumerates —
-- it is a pure filter over the same registry rather than a second code path.

-- Resolve the repo root from this script's path so it runs from anywhere.
local root = (arg and arg[0] and arg[0]:match("^(.*)/tests/run%.lua$")) or "."
package.path = root .. "/tests/?.lua;" .. package.path

local Kit    = dofile(root .. "/tests/_kit/framework.lua")
local Loader = dofile(root .. "/tests/_kit/loader.lua")
-- loadfile-and-call rather than dofile, so the mock builder is handed `root` and
-- can resolve tests/_kit/mock_base.lua — the base it layers over — without
-- assuming the process's working directory.
local mockmod = assert(loadfile(root .. "/tests/wow_mock.lua"))(root)

-- Every addon chunk is called as chunk("MultiMeters", NS), reproducing the
-- client's `local addonName, NS = ...` header. Library chunks ignore the varargs.
Loader.addonName = "MultiMeters"

-- ---------------------------------------------------------------------------
-- The vendored library load list
-- ---------------------------------------------------------------------------
--
-- Every file of libs/LibKa0s/LibKa0s.xml, in the XML's own order — DERIVED FROM
-- THE XML, never typed here (testing-§9).
--
-- The TOC pulls the whole library in through that one `.xml`, which
-- Loader.tocFiles deliberately skips, so every runner in the collection used to
-- re-type the same eight-entry list. Eight hand-typed copies of one list is eight
-- chances to drop an entry, and one of them did: a sibling addon's runner named
-- six of the eight and NOTHING NOTICED, because a short load list does not raise.
-- It leaves the dependent major unregistered, the host's setup file falls back to
-- its degradation stub, and the suite happily measures the stub — green, and
-- testing nothing (testing-§9).
--
-- Order comes out of the XML and matters: Core.lua registers first because the
-- other majors `return` before LibStub:NewLibrary without it, and the two Options
-- attachment files must follow their shell. Loader.xmlFiles preserves XML order
-- and RAISES on a missing XML rather than returning an empty list, which would
-- load nothing at all and read exactly like a clean run.
--
-- The assertion below is the belt to that braces. It names the majors this addon
-- actually reaches for — core/CoreSetup.lua, core/PerfSetup.lua,
-- core/DebugLogSetup.lua, settings/Slash.lua and settings/OptionsSetup.lua each
-- take a degradation branch when theirs is missing — so a re-vendor that drops a
-- file fails HERE, with a name, rather than silently downgrading five seams.
local LIB_FILES = Loader.xmlFiles(root .. "/libs/LibKa0s/LibKa0s.xml")

do
    local EXPECTED = {
        "Core.lua", "DebugLog.lua", "Slash.lua", "Options.lua",
        -- OptionsCompose.lua is not optional decoration: settings/Schema.lua
        -- COMPOSES the master controls tab and every font, border and bar group
        -- out of it (options-ui-§15, §16), so a re-vendor that dropped it would
        -- take 50-odd schema rows with it rather than merely losing a widget.
        "OptionsWidgets.lua", "OptionsCompose.lua", "OptionsScroll.lua",
        -- v1.84.0 peeled these off their shells, and each is loaded only when present, so a payload
        -- missing one raises nothing: OptionsFlow.lua is the two-column flow engine every page
        -- draws through, OptionsTabbed.lua the tabbed page, OptionsSkinPickerRows.lua the Skin
        -- tab's rows, SkinDefsOthers.lua the eight skins past Ka0s Default, SkinOwnerTokens.lua
        -- the HUD owner's tokens and SimPanelRender.lua the step panel's renderer.
        "OptionsFlow.lua", "OptionsTabbed.lua", "OptionsSkinPickerRows.lua",
        "SkinDefsOthers.lua", "SkinOwnerTokens.lua", "SimPanelRender.lua",
        -- The tab strip and page banner, peeled off Options.lua in v1.39.0. It adds and renames
        -- no member, so nothing here calls it BY NAME -- which is exactly why it is listed: a
        -- re-vendor that dropped it would leave every page tab-less with nothing to read.
        "OptionsTabs.lua",
        -- The media pickers (v1.83.0): the Skin tab's Font and Texture rows are Ka0sMedia_* types, and an
        -- attachment raises nothing when it is absent, so the suite would go on green without them.
        "OptionsMedia.lua",
        -- Three more attachment files the shell calls only when present (`if lib.__AttachX
        -- then`), so a payload missing one raises nothing and the suite would go on green:
        -- OptionsRegistry.lua (v1.62.0) defines RegisterOptionsPage, CreateOptionsPanel and
        -- OpenOptionsPanel, which settings/OptionsSetup.lua and every page file reach for;
        -- OptionsCombat.lua (v1.62.0) is the tab strip's combat lock and its cover; and
        -- OptionsNav.lua (v1.61.0) is O.NavRail, which the Windows page draws. OptionsIds.lua
        -- and OptionsIdList.lua are not listed: this addon draws no id widget.
        "OptionsRegistry.lua", "OptionsCombat.lua", "OptionsNav.lua",
        -- core/LauncherSetup.lua takes its degradation stub without this one, so the whole
        -- launcher suite would measure the stub and pass.
        "Launcher.lua",
        "Perf.lua", "PerfPanel.lua",
        -- v1.66.0 peeled four secondary files off their shells, each loaded only when present, so a
        -- payload missing one raises nothing: without SlashParse.lua every `/mm set` refuses with a
        -- line naming it; without PerfSampler.lua or PerfCommands.lua `/mm perf` answers one line
        -- and the brackets are inert; without WidgetsReorder.lua settings/ColumnBlocks.lua has no
        -- reorder engine for its ReorderPool to draw.
        "SlashParse.lua", "PerfSampler.lua", "PerfCommands.lua", "WidgetsReorder.lua",
        -- THE LATCH. Perf.lua RETURNS BEFORE NewLibrary without it from minor 12, so a payload
        -- missing this file loses the perf probe outright rather than finding out mid-run -- and
        -- core/LifecycleSetup.lua would take its degradation stub, which would make every case in
        -- tests/test_disabled.lua a statement about the stub instead of about the addon.
        "Lifecycle.lua",
        -- settings/Schema_Paths.lua takes its degradation stub without this one, so every settings
        -- read and write in the suite would measure the stub instead of LibKa0s-Schema-1.0.
        "Schema.lua",
        -- The simulator major and its two attachment files (MM-12, MultiMeters#60). Without them
        -- core/SimSetup.lua takes its stub and every sim suite measures the stub: Sim.lua is the seam
        -- and the session, SimTimeline.lua the step machine and verbs, SimPanel.lua the step panel,
        -- and the two attachment files are loaded only when present, so a payload missing one raises
        -- nothing.
        "Sim.lua", "SimTimeline.lua", "SimPanel.lua",
        -- v1.91.0 peeled four files off their shells, in LibKa0s.xml order, each loaded only when
        -- present, so a payload missing one raises nothing: without CorePixel.lua every Widgets edge and
        -- line draws in UI units instead of one physical pixel; without SkinPaintHud.lua the skin has no
        -- BarGloss or HudFont; without SkinAceConfirm.lua the profile delete box stays stock; and
        -- without WidgetsDropdown.lua there is no W.Dropdown, W.ContextMenu or shared menu, which the
        -- Export modal and the segment menu draw.
        "CorePixel.lua", "SkinPaintHud.lua", "SkinAceConfirm.lua", "WidgetsDropdown.lua",
        -- v1.109.0 peeled the Master controls block off OptionsCompose.lua: OptionsCompose's attach
        -- calls lib.__AttachComposeMaster only when the file loaded, so a payload missing it raises
        -- nothing and has no O.MasterControls -- and settings/Schema_Compose.lua composes the
        -- General tab's Master controls out of it.
        "OptionsComposeMaster.lua",
        -- v1.151.0's save box, both loaded only when present: without WidgetsSaveBox.lua, or its
        -- settings-page half OptionsSaveBox.lua, a settings text box still stores on Enter but shows no
        -- state, and settings/Windows.lua's name box has no H.SaveBox to be handed to.
        "WidgetsSaveBox.lua", "OptionsSaveBox.lua",
    }
    local present = {}
    for _, path in ipairs(LIB_FILES) do
        present[path:match("([^/]+)$") or path] = true
    end
    local missing = {}
    for _, name in ipairs(EXPECTED) do
        if not present[name] then missing[#missing + 1] = name end
    end
    assert(#missing == 0,
        "libs/LibKa0s/LibKa0s.xml is missing " .. table.concat(missing, ", ")
        .. " — the vendored library is incomplete, and every LibKa0s seam in this "
        .. "addon would silently take its degradation stub")
end

-- The addon's own files, in TOC order. Repo-relative (`core/Compat.lua`), because
-- that is what the TOC says; only the loader needs them resolved. DERIVED, so the
-- runner cannot drift from what the client loads.
local ADDON_FILES = Loader.tocFiles(root .. "/MultiMeters.toc")

--- Repo-relative paths resolved against the root this script was invoked through.
local function rooted(list)
    local out = {}
    for i, rel in ipairs(list) do out[i] = root .. "/" .. rel end
    return out
end

-- ---------------------------------------------------------------------------
-- Instance factory: a fully-loaded, isolated addon environment
-- ---------------------------------------------------------------------------

-- The store, in OnInitialize's order: InitDB, the profile's skin, the
-- migrations, then the launcher. Split out of loadInstance below so that
-- function stays under the collection's complexity limit.
local function initStore(NS)
    if NS.InitDB then NS:InitDB() end
    -- The profile's skin, right after the store exists, as OnInitialize applies it
    -- (core/SkinSetup.lua): the owner registered at file load and wore Ka0s Default until now.
    if NS.ApplySkinChoice then NS.ApplySkinChoice() end
    -- The fade's durations, as OnInitialize registers them right after the skin (LibKa0s#98).
    if NS.RegisterFade then NS.RegisterFade() end
    if NS.RunMigrations then NS:RunMigrations() end
    -- AFTER the store exists, as OnInitialize does it: LibDBIcon keeps the button's position
    -- in the table it is registered against, and a registration ahead of AceDB would hand it
    -- one that is thrown away.
    if NS.Launcher and NS.Launcher.Register then NS.Launcher:Register() end
end

--- Load a fresh, isolated addon instance under its own mock.
---
--- @param opts table|nil {
---   initDB   = boolean,   run NS:InitDB() + NS:RunMigrations() (default true)
---   options  = boolean,   run NS.CreateOptionsPanel()          (default true)
---   enable   = boolean,   run every module's OnEnable, then the addon's
---   mutate   = function(mocks), applied to the fresh mock BEFORE any source
---              loads — for suites that must change the simulated client before
---              a load-time read happens (the enum fallbacks in
---              core/Constants.lua and core/Secrets.lua are resolved at LOAD,
---              so `Enum` has to be wrong before the file runs, not after)
---   afterLibs = function(mocks), applied once the libraries have loaded and BEFORE
---              the addon's first file: for a suite that must change what a library
---              answers at the addon's file load (Skin:DefaultSkin, read once into
---              NS.DEFAULT_SKIN by core/SkinSetup.lua, skinning-§2)
---   libFiles = table,     overrides LIB_FILES. Pass `{}` to load the addon with
---              LibKa0s ABSENT — the degraded scenario testing-§8 requires to be
---              exercised by a real load rather than by hand-stubbing the member
---              under test.
--- }
--- @return table inst  { NS = ..., mocks = ... }
---
--- Isolation is per-instance and comes from the mock, not from the process: the
--- kit's loader resolves every WoW global through THIS instance's `mocks` table,
--- and every symbol the addon publishes lands on THIS instance's `NS`. There is no
--- `_G.MultiMeters` rebind to share — the namespace stays private
--- (architecture-§1) — and no source file in this addon writes a global other
--- than its two SavedVariables tables, which are cleared below.
local function loadInstance(opts)
    opts = opts or {}
    local mocks = mockmod.build()
    if opts.mutate then opts.mutate(mocks) end

    -- `_G` MUST resolve to a table that answers from THIS instance's mocks.
    -- Nearly every client-API read in this addon is written `_G.C_DamageMeter`,
    -- `_G.canaccessvalue`, `_G.UnitGUID` — explicit, because architecture-§1
    -- forbids the deprecated bare globals and the `_G.` prefix is what makes a
    -- Compat-bypassing read visible in review. The kit's loader gives each chunk
    -- an environment whose `__index` falls through to the REAL `_G`, and the real
    -- `_G` has none of the client API in it, so an unbound `_G.X` would read nil
    -- and every secret-value case would silently measure the absent-API fallback
    -- instead of the API. Publishing that environment AS `mocks._G` closes it.
    mocks._G = Loader.makeEnv(mocks)

    -- The SavedVariables globals are process-wide (the loader's __newindex sends
    -- writes to the real _G, deliberately, so a migration path behaves as it does
    -- in the client). Clearing them per instance is what keeps two instances from
    -- inheriting each other's database.
    _G.MultiMetersDB     = nil
    _G.MultiMetersPerfDB = nil

    local NS = {}
    Loader.loadAll(opts.libFiles or LIB_FILES, NS, mocks)
    if opts.afterLibs then opts.afterLibs(mocks) end
    Loader.loadAll(rooted(ADDON_FILES), NS, mocks)

    -- ── the lifecycle kick, in the client's own order ──────────────────────
    --
    -- core/MultiMeters.lua's OnInitialize does exactly this: InitDB, then
    -- RunMigrations, then the launcher, then the options panel, then the
    -- slash registration. It is spelled out here rather than called through
    -- OnInitialize so a suite can stop after any step — and so the standard's four
    -- lifecycle steps are visible in the runner rather than implied by one call.
    if opts.initDB ~= false then initStore(NS) end
    if opts.options ~= false and NS.CreateOptionsPanel then
        NS.CreateOptionsPanel()
    end

    -- Module OnEnable is the client's job and there is no client here. Opt-in,
    -- because most suites want the modules loaded but NOT subscribed — a bus
    -- subscription made during load is one more thing every unrelated case has to
    -- reason about. The cascade is the kit's AceAddon (kit revision 17), run the
    -- way the client's PLAYER_LOGIN runs it: the addon's OnEnable first, then
    -- every module in creation order. `NS.name` is what NewAddon stamps, so a
    -- load that never reached core/MultiMeters.lua has nothing to enable.
    if opts.enable and NS.name then
        mocks.LibStub("AceAddon-3.0"):EnableAddon(NS)
        if mocks.__flushTimers then mocks.__flushTimers() end
    end

    return { NS = NS, mocks = mocks }
end

-- The shared instance most suites use: fully loaded, DB built, options panel
-- created, modules NOT enabled.
local shared = loadInstance()

-- ---------------------------------------------------------------------------
-- Suites
-- ---------------------------------------------------------------------------
--
-- BASENAMES, no extension — the kit appends it. Kit.run asserts this list against
-- tests/ IN BOTH DIRECTIONS before it loads a single case: a declared suite with
-- no file on disk is a hard error, and a `tests/test_*.lua` that is not declared
-- here is one too. Neither is a skip. A suite that is still being written is
-- declared as `{ name = "test_foo", pending = "why" }` and MUST lose that field
-- the moment its file lands.
local SUITES = {
    -- structure and the shared vocabulary
    "test_loadorder",
    -- Retail only by the owner's decision (clients-§7): the TOC gating, the recorded reason.
    "test_clients",
    -- The two size registers, side by side because they are the same bargain twice:
    -- both read a table out of docs/ARCHITECTURE.md, both check membership and
    -- disposition rather than the figures beside them, and neither runs the tool that
    -- produced the measurement -- `wc` in one case, `lizard` in the other. A suite that
    -- ran lizard would be the commit-time complexity gate performance-§10 forbids.
    -- The cap gate is the KIT's since revision 25 (layout-§1); the hand-written
    -- tests/test_layout_cap.lua it replaced was retired in the same commit. Declared by
    -- the pair (basename, directory), so a bare name can no longer shadow it. It takes
    -- no Kit.layoutCap: the hub is the default docs/ARCHITECTURE.md and nothing tracked
    -- here is generated data.
    { name = "test_layout_cap", dir = "tests/_kit/" },
    "test_complexity_register",
    "test_deviation_register",
    -- The third register, and the same bargain a third time: it reads the
    -- "Hard-coded texture paths" table out of docs/texture-paths.md and checks
    -- membership both ways. It differs from the two above in ONE thing, and the
    -- difference is deliberate: its scope drops `tests/` entirely, because
    -- library-stack-§8 is about what a player sees drawn and a path in a fixture
    -- is an assertion about a string. layout-§1's cap binds test files and this
    -- rule does not.
    "test_texture_paths",
    "test_docmap",
    "test_doc_structure",
    -- The suppression gate, beside the two doc registers because it is the same bargain a
    -- third time: it reads `.luacheckrc` as Lua and refuses the blanket `ignore` `M4c-06`
    -- removed, so a 0/0 lint stays a statement about the code.
    "test_lintconfig",
    { name = "test_prose", dir = "tests/_kit/" },
    "test_constants",
    "test_secrets",
    "test_compat",
    "test_state",
    "test_locale",
    -- database and defaults
    "test_database",
    "test_database_migrations",
    "test_migrations",
    "test_diagnostics",
    "test_diagnostics_deathrecap",
    "test_diagnostics_identity",
    "test_diagnostics_feign",
    "test_diagnostics_runtime",
    "test_defaults",
    -- the seven LibKa0s seams and the addon lifecycle
    "test_coresetup",
    "test_perfsetup",
    "test_debuglogsetup",
    "test_mediasetup",
    "test_envsetup",
    -- The simulator's answer seam (core/SimSetup.lua, MM-12): pure, guarded, the stubs.
    "test_sim_seam",
    -- The simulator's invented world and its providers (modules/SimWorld.lua, MM-13).
    "test_sim_world",
    -- The simulator's drivers (modules/SimDrivers.lua, MM-14).
    "test_sim_drivers",
    -- The simulator's session host (modules/Sim.lua, MM-15): refusals, auto-stop, the stores.
    "test_sim_session",
    -- The four #60 scenarios end to end, stepped and auto-run (modules/SimScenario.lua, MM-16).
    "test_sim_e2e",
    -- The Sim mode checkbox on Master controls (R6-SIM, LibKa0s compose minor 19).
    "test_sim_checkbox",
    -- Every start of a simulation shows the step panel (FB2-MM-01, LibKa0s Sim minor 5).
    "test_sim_start_panel",
    -- Every named sample person comes from the library (FB2-MM-01, LibKa0s#104).
    "test_sample_names",
    -- The sim draws the sample "you", never the player's real name (LibKa0s#138, Sim minor 9).
    "test_sim_sample_you",
    "test_launchersetup",
    "test_launcher_skin_entry",
    "test_lifecycle",
    "test_dispatch",
    "test_vendor_sync",
    -- the data path
    "test_format",
    -- A secret number follows the number format (R3): the formatter refuses one.
    "test_format_secret",
    "test_provider",
    "test_provider_recap",
    "test_provider_fields",
    "test_roster",
    "test_feign",
    "test_aggregator",
    "test_aggregator_identity",
    -- Only what is certain mid-fight (R4): the sort column and the local row.
    "test_aggregator_certain",
    "test_aggregator_preview",
    "test_aggregator_sort",
    -- the display
    "test_window",
    "test_window_layout",
    "test_window_static",
    "test_window_header",
    "test_window_header_sort",
    "test_window_placement",
    "test_window_lifecycle",
    "test_window_segment",
    "test_window_simstrip",
    "test_layers",
    "test_headercontrols",
    -- Every header glyph drawn at one visual size, the export bubble included (R6-MM2).
    "test_header_glyph_size",
    "test_row",
    "test_row_namecell",
    "test_row_cells",
    "test_row_mouse",
    "test_row_anim",
    "test_targets",
    "test_tooltip",
    "test_tooltip_lines",
    "test_tooltip_builders",
    "test_tooltip_deaths",
    "test_tooltip_place",
    "test_drilldown",
    "test_export",
    "test_export_modal",
    -- The Insights view (issue #61): nothing read in combat, the model, the window and its entries.
    "test_insights",
    -- The window fade (LibKa0s#98): meter windows, Insights and the Export modal, General > Window.
    "test_fade",
    -- A menu's selected row reads apart from its plain rows (FB2-MM-01, WidgetsDropdown minor 4).
    "test_menu_selected",
    "test_visibility",
    "test_windowmanager",
    -- settings and the CLI
    "test_schema",
    "test_schema_paths",
    "test_schema_batch",
    "test_schema_defaults",
    "test_settings_pin",
    "test_settings_layout",
    -- What each settings row says (options-ui-§32): its words, its default, its tail, what grays it.
    "test_settings_words",
    "test_slash",
    "test_slash_diagnostics",
    -- debug-logging-§15: the report verbs on D:Report (LibKa0s#79).
    "test_reports",
    "test_slash_refusal",
    "test_slash_profile",
    -- slash-commands-§7's conformance suite: the disabled state is TOTAL. It asserts on
    -- the REGISTRATION SET rather than on a handler's return value, because an early
    -- return is what a draw gate does and a suite written that way certifies the shape
    -- it exists to catch (testing-§12).
    "test_disabled",
    -- The lines LibKa0s v1.65.0 writes through the sinks this addon hands it
    -- (debug-logging-§4): Slash refusals, Lifecycle edges, Options combat-lock
    -- refusals, the at-enable queue and the Clear re-arm.
    "test_library_lines",
    -- The addon's own trace lines (docs/debug-coverage/), beside the library's.
    "test_trace_coverage",
    "test_options_panel",
    "test_options_tabs",
    -- The LibKa0s-Skin-1.0 seam (core/SkinSetup.lua): the owner, the skin rows, the Skin tab,
    -- the profile events and the degraded facade.
    "test_skinsetup",
    -- The font outline (LibKa0s v1.82.0): skin.outline stored through the write seam and
    -- applied with Skin:SetOutline at load, on the profile events and on its own row.
    "test_skin_outline",
    -- The reserved `skin` verb (LibKa0s v1.82.0, O.SkinVerb): the row after config, the spec,
    -- combat, disabled and the library absent.
    "test_skin_verb",
    -- The chrome painted through that facade: the meter window's Shell, its header escapes, the
    -- empty state and the export modal, under Ka0s Default and across a skin switch.
    "test_skin_chrome",
    -- The HUD following the skin: the companions, the cell / header / tooltip media through
    -- them, a skin switch, the meta pair, and the one-time v20 reset.
    "test_skin_hud",
    -- The colors, borders and shadows on the skin: the companions, Ka0s Default's pixels, a skin
    -- switch on the drawing setters, and the one per-profile step.
    "test_skin_flip",
    -- The cell and tooltip swatches on the skin (R-2, LibKa0s v1.108.0): the companions, the
    -- classless neutral, the tooltip lines and the v27 step.
    "test_skin_swatches",
    -- The addon's own gaps: gloss, the header band and unit icon, the segment menu, the Columns
    -- glyph, the small misses and the title bars.
    "test_skin_fix",
    -- The font settings' minimum set, their From skin flags (S.FontFlags), the one-time v22 move
    -- and the HUD size scale (S.HudFontSize), LibKa0s v1.82.0.
    "test_skin_fonts",
    -- The meter window's chrome on the skin: the five `skin` modes and the title bar companion,
    -- following live under two skins, the player's own picks, and the one-time v21 reset.
    "test_skin_window",
    -- Every title-bar control this addon draws itself (smoke round 1, SR-MM): the meter window's
    -- seven and the Export modal's close, a tooltip on each and the skin's rest and hover colors.
    "test_titlebar",
    -- Every window title bar reads the bare name, without Ka0s (WT-MM, owner ruling 2026-12-18).
    "test_window_titles",
    -- The same two title bars, and Insights', on LibKa0s-Widgets-1.0's HeaderButtons (AD-86-MM, LibKa0s#86):
    -- extras · settings · close, the library's pitch, and each settings mark opening the settings.
    "test_header_buttons",
    -- The meter window's title band (R5-MM1, R5-WIN): flush inside the edge at the edge's own inset,
    -- the title gradient, every header child on its middle, a collapsed window the band alone.
    "test_header_band",
    -- The first-run skin picker: its spec, when it shows (login, profile events, combat, the
    -- stand-down) and that only the player's close marks it seen.
    "test_skin_picker",
    -- The AceGUI widgets this addon acquires itself, painted for its skin, and the column blocks'
    -- label colors.
    "test_skin_settings",
    -- The tool surfaces painted for this owner, and the tooltip lines on the skin's gtip tokens.
    "test_skin_tools",
    -- The display-glyph guard (kit revision 45, D-19): no string this addon paints in a skin face
    -- carries a character some shipped face cannot draw.
    "test_glyphs",
    "test_columnblocks",
    "test_columns",
    "test_windows_rail",
    -- Its General entry's name box, the library's save box (options-ui-§36, LibKa0s v1.151.0).
    "test_save_boxes",
    "test_confirm_combat",
    -- and the whole addon with LibKa0s absent
    "test_degraded",
    -- The stub-versus-live gate that sits beside it: test_degraded asks whether the stub
    -- answers the calls this addon makes TODAY; this one asks whether it answers the whole
    -- surface the library publishes. Two directions, and only the second one moves when the
    -- library grows a member the page files have not adopted yet.
    "test_surface_parity",
    -- The kit has shipped one suite of its own since revision 15: the working-tree
    -- line-ending gate, over every path `git ls-files` reports. It lives where the
    -- rest of the kit lives rather than being re-typed into nine repositories, so it
    -- is declared with its own `dir`. Kit.assertSuiteInventory fails the run until it
    -- is declared, so it cannot arrive with a re-vendor and then quietly run nothing.
    { name = "test_eol", dir = "tests/_kit/" },
    -- The diagnostics dump's dispatcher contract (debug-logging-§14), since kit revision
    -- 27: both forms, while disabled, append, ungated, the markers, and `diag` running
    -- nothing. Wired to this addon's own dispatcher through `Kit.diagnostics` below.
    { name = "test_diagnostics_contract", dir = "tests/_kit/" },
    -- The sighted complexity suite's sanitizer and parity reader, since kit revision 35
    -- (automated-tests-§3). It needs no consumer facts; with lizard on PATH it also runs lizard
    -- end to end on a hazard fixture, and is a declared skip without it.
    { name = "test_lizard_sighted", dir = "tests/_kit/" },
    -- Kit revision 50's two skin gates (skinning-§1): the typed-value check and the probe-skin
    -- switch test, fed by Kit.skinValues and Kit.skinSwitch below.
    { name = "test_skin_values", dir = "tests/_kit/" },
    { name = "test_skin_switch", dir = "tests/_kit/" },
    { name = "test_client_globals", dir = "tests/_kit/" },
    -- Kit revision 68 (LibKa0s v1.123.0): every core\, modules\ or settings\ path a root TOC
    -- comment names must resolve to a tracked file (toc-file-§5). The root defaults to ".".
    { name = "test_toc_paths", dir = "tests/_kit/" },
    -- Kit revision 78 (LibKa0s v1.137.0): no ForeverDB load outside the library's scheduler
    -- (performance-§14). This addon reads no ForeverDB data, so the gate has nothing to find.
    { name = "test_foreverdb_loads", dir = "tests/_kit/" },
}

-- ---------------------------------------------------------------------------
-- The diagnostics contract's consumer facts (kit revision 27)
-- ---------------------------------------------------------------------------
--
-- ITS OWN INSTANCE, ENABLED, built on first use. The contract disables and re-enables
-- the addon and writes several reports into the console, and the shared instance is
-- neither enabled nor anybody's to stand down. Built lazily, from the first case's
-- `reset`, so no suite that runs before it sees a second instance's load.
local contractInst
local function contract()
    contractInst = contractInst or loadInstance{ enable = true }
    return contractInst
end

Kit.diagnostics = {
    -- The descriptor's `brandName` in core/DebugLogSetup.lua, which both markers carry.
    brand       = "Ka0s Multi Meters",
    -- Through the real dispatcher, exactly as `/mm <line>` arrives from the client.
    dispatch    = function(line) contract().NS.Slash:OnSlash(line) end,
    console     = function() return contract().NS.DebugLog end,
    -- The flag is NS.State.debug (session-only), written directly: no chat ack.
    setDebug    = function(on) contract().NS.State.debug = on and true or false end,
    -- The `enabled` row, through the one write seam the checkbox and `/mm disable` use.
    setDisabled = function(off) contract().NS.SetByPath("enabled", not off) end,
}

-- ---------------------------------------------------------------------------
-- The two skin gates' facts (skinning-§1, kit revision 50)
-- ---------------------------------------------------------------------------
local skinFacts = assert(loadfile(root .. "/tests/skin_facts.lua"))(loadInstance)
Kit.skinValues = skinFacts.values
Kit.skinSwitch = skinFacts.switch

-- ---------------------------------------------------------------------------
-- The exposed contract
-- ---------------------------------------------------------------------------
--
-- Kit.expose merges the registry and every assertion into this table, so the
-- suites reach `T.test`, `T.assertEqual`, `T.skip`, `T.assertSurfaceParity` and
-- the rest off the same global they reach `T.NS` off.
-- Where Kit.assertSurfaceParity's by-name form looks the LIVE half up (kit 15, vendored by
-- M4-01), for tests/test_surface_parity.lua.
--
-- Registered explicitly, and the explicitness is the point. Kit.expose auto-wires the mock's
-- LibStub, which is right for a repo whose stubs mirror LIBRARY TABLES; this addon's Options stub
-- mirrors an INSTANCE instead -- what `lib:New(descriptor)` returned, decorated in place by the
-- page files. Left to the auto-wiring, "LibKa0s-Options-1.0" resolves the four-member library
-- table (LAYOUT, New, PatchAlwaysShowScrollbar, STRINGS) rather than the surface settings/*.lua
-- actually calls, and the parity case goes red naming three members no stub was ever meant to
-- carry. Watched, exactly that way, before this line existed.
--
-- Set BEFORE Kit.expose, which is what makes it stick: expose registers a source only when none is
-- registered yet, precisely so a runner like this one keeps its own.
--
-- Options, Compat and Bus are named. The other six seams are not compared by name, and
-- tests/test_surface_parity.lua's header gives the reason for each.
Kit.setSurfaceSource{
    ["LibKa0s-Options-1.0"] = shared.NS.Helpers,
    -- A LIBRARY table, unlike the row above, and named here only because a table map
    -- switches Kit.expose's auto-wiring off for every name: without this row the
    -- by-name parity call in tests/test_surface_parity.lua raises "the surface source
    -- answers nil" (LibKa0s docs/api/Compat/version-1-docs.md, "The gate").
    ["LibKa0s-Compat-1.0"]  = shared.mocks.LibStub("LibKa0s-Compat-1.0", true),
    -- The same reason, for the bus stub in core/Namespace.lua.
    ["LibKa0s-Bus-1.0"]     = shared.mocks.LibStub("LibKa0s-Bus-1.0", true),
}

_G.MULTIMETERS_TEST = Kit.expose{
    root  = root,
    -- the shared instance
    NS    = shared.NS,
    mocks = shared.mocks,
    -- a fresh isolated instance, for migration / degradation / load-order cases
    load  = loadInstance,
    -- The three lists testing-§9 makes assertable: the suite list, the derived
    -- library load list exactly as it was fed to the loader, and the TOC-derived
    -- addon list.
    suites           = SUITES,
    libFiles         = LIB_FILES,
    loadedAddonFiles = ADDON_FILES,
    Loader           = Loader,
}

Kit.run{ dir = root .. "/tests/", suites = SUITES }
