-- tests/perf_budgets.lua -- the frame-budget scenarios (performance-§13), run by tests/perf.lua.
--
-- Called by tests/perf.lua AFTER its own hot-path scenarios, with the loaded instance, so those
-- figures are taken on the state they always were. Every check here goes through the kit's
-- tests/_kit/perf_budget.lua and prints one `budget:` line; tests/perf.lua counts a breach as a
-- failure and exits 1.
--
-- WHAT IS JUDGED HOW. Wall clock (`ms`, the largest iteration) is held to the owner's budgets times
-- the kit's machine factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms.
-- The deterministic figures are held strictly to CEIL below, the figures measured when the scenario
-- was added plus about 2%: bytes (gross, the collector stopped), client API calls (`api`, every
-- mock client function), frames created, AceGUI widgets acquired, Provider.GetColumn reads
-- (`columns`), Provider.GetRecap reads (`recaps`) and, for the report verbs, the lines written. The
-- frames are the mock's, so the ms is the Lua logic alone; the counts carry the client cost, and a
-- count that grows is the regression this file exists to catch.
--
-- THE FIXTURE is the worst a player meets: a 40-player raid, every stat on Current and on Overall,
-- three deaths a player (120 recaps) and twelve-spell breakdowns, out of combat and unrestricted.
--
-- WHAT IS COVERED (01_AUDIT's MultiMeters rows, inputs/audit/MultiMeters.md W1-W17):
--   * the meter window: first build (W1), full repaint, drill-down in and out (W4), a sort click, a
--     segment pick, the fold (W17), the lock toggle (W5), a reskin (W7), the cell, name and deaths
--     tooltips (W16);
--   * Insights: first open (W9), refresh, a segment pick (W10);
--   * Export: first open (W12), reopen (W13), the CSV build (W14) and the copy window (W15);
--   * the settings pages this addon builds itself: the Windows page (its rail, the window band, the
--     action dropdown and name box), every Windows entry and each of its tabs (the Columns block
--     editor among them), the General page and its tabs, and Profiles (the AceConfigDialog host);
--   * the report verbs: `/mm diagnostics`, `/mm window list`, `/mm list`;
--   * the test mode and sim mode starts (S-4).
--   * the login build (audit rank 3): the login frame, and the stepped build of the other windows.

local ctx = ...
local root, NS, mocks = ctx.root, ctx.NS, ctx.mocks

local PB = dofile(root .. "/tests/_kit/perf_budget.lua")

-- THE CEILINGS, one row per check: measured 2026-12-20 (default kit profile; this addon is Retail
-- only) plus about 2%, rounded up. A count that has to grow moves its row in the same commit, and the
-- commit says why.
local CEIL = {
    meterWindowFirstBuild   = { bytes = 2563900, api = 3428, columns = 9, frames = 130, widgets = 0 },
    meterRepaint40          = { bytes = 718000, api = 1473, columns = 8, frames = 0, widgets = 0 },
    -- api 28 -> 38 at IR-R-MultiMeters: an icon is cropped by the library's CropIcon (skinning-§11),
    -- whose secret guard reads issecretvalue once per crop, a client call the old hand-written
    -- SetTexCoord did not make (27 -> 37 measured 2026-12-22), plus about 2%.
    drillEnter              = { bytes = 33700, api = 38, columns = 0, frames = 0, widgets = 0 },
    drillExit               = { bytes = 716400, api = 1473, columns = 8, frames = 0, widgets = 0 },
    sortClick               = { bytes = 769000, api = 1906, columns = 8, frames = 0, widgets = 0 },
    segmentPick             = { bytes = 763000, api = 1898, columns = 8, frames = 0, widgets = 0 },
    foldToggle              = { bytes = 766600, api = 1910, columns = 8, frames = 0, widgets = 0 },
    lockToggle              = { bytes = 762300, api = 1961, columns = 8, frames = 0, widgets = 0 },
    reskin                  = { bytes = 759400, api = 1892, columns = 8, frames = 0, widgets = 0 },
    tooltipCell             = { bytes = 323900, api = 276, columns = 0, frames = 22, widgets = 0 },
    tooltipName             = { bytes = 54300, api = 47, columns = 0, frames = 0, widgets = 0 },
    tooltipDeaths           = { bytes = 24600, api = 124, columns = 0, recaps = 4, frames = 0, widgets = 0 },
    insightsFirstOpen       = { bytes = 1770000, api = 4269, columns = 9, recaps = 10, frames = 39, widgets = 0 },
    -- The four below, api +412 each at LibKa0s v1.145.0 (MultiMeters#64): a bar section fits its label
    -- and value columns to their texts, and on Retail a text and its width may be secret, so each is
    -- asked issecretvalue before it is compared. All 412 are that call: without it every count is the
    -- old one. Headless strings measure 0, so each is asked for its width twice, which the client does
    -- not do; that is also nearly all of insightsReopen's bytes (254194 -> 276274). Measured 2026-12-29:
    -- 2431, 4935, 5047 and 1122, plus about 2%.
    insightsFirstSections   = { bytes = 2528100, api = 2480, columns = 0, recaps = 0, frames = 137, widgets = 0 },
    insightsRefresh         = { bytes = 400, api = 4, columns = 0, recaps = 0, frames = 0, widgets = 0 },
    insightsRebuild         = { bytes = 1479100, api = 5034, columns = 9, recaps = 0, frames = 0, widgets = 0 },
    insightsPick            = { bytes = 1493900, api = 5148, columns = 9, recaps = 10, frames = 0, widgets = 0 },
    insightsReopen          = { bytes = 281800, api = 1145, columns = 0, recaps = 0, frames = 0, widgets = 0 },
    -- exportFirstOpen and exportReopen move at FU-MM-EXPORT (LibKa0s#163): the modal is
    -- LibKa0s-Export-1.0's window, which builds its title band, status line and whisper row up front
    -- and re-fills its rows' options from `memory` on every open (frames 20 -> 25, bytes 265100 ->
    -- 347889 first, 1800 -> 13716 again, measured 2026-12-22), plus about 2%. One click's frame. exportReopen again at MM-171: every open
    -- asks what the rows are (LibKa0s#171; bytes 14516 measured 2026-12-28).
    exportFirstOpen         = { bytes = 354900, api = 124, columns = 0, applies = 0, frames = 25, widgets = 0 },
    exportReopen            = { bytes = 14900, api = 9, columns = 0, frames = 0, widgets = 0 },
    -- exportCsv and exportCopyFirstOpen move at IR-R-MultiMeters (LibKa0s#159): the CSV is written by
    -- LibKa0s-Export-1.0's Serialize, its job, column closures and per-cell CanAccess guard over the
    -- same 40 rows (bytes 854183 -> 896127, api 2469 -> 2572; 923512 -> 965456 and 2507 -> 2610
    -- measured 2026-12-22), plus about 2%. Still one frame of about 5 ms: the build is most of it.
    exportCsv               = { bytes = 914100, api = 2624, rows = 41, columns = 9, frames = 0, widgets = 0 },
    exportCopyFirstOpen     = { bytes = 984800, api = 2663, columns = 9, frames = 10, widgets = 0 },
    windowsPageFirstOpen    = { bytes = 583600, api = 128, frames = 15, widgets = 23 },
    windowsEntry_frame      = { bytes = 456800, api = 133, frames = 4, widgets = 30 },
    -- SETTINGS (2026-12-31, docs/settings/2026-12-30/): frame2's bytes moved before this pass, at MM-A-48: one
    -- table growing, 16384 bytes to the byte, falls in this case now (232835 -> 249219). frame4 draws
    -- the new Column spacing slider (337972 -> 351548 bytes, 82 -> 85 calls). Both plus about 2%.
    -- frame2 reads 254307 bytes whenever perf.lua is given --out, as the release runner gives it, and
    -- 249219 without, for the same work (2027-01-01). So its ceiling is the --out figure plus about 2%.
    windowsTab_frame2       = { bytes = 259400, api = 65, frames = 2, widgets = 16 },
    -- windowsTab_frame3 moves at FU-MM-EXPORT: bisected to the export copy window the run opens
    -- before it, now built by LibKa0s-Export-1.0's window with the CopyWindow defaults (bytes 257865 ->
    -- 265925, measured 2026-12-22; skipping the copy open puts it back), plus about 2%.
    windowsTab_frame3       = { bytes = 271200, api = 66, frames = 2, widgets = 19 },
    windowsTab_frame4       = { bytes = 358600, api = 87, frames = 2, widgets = 30 },
    -- SETTINGS (2026-12-31, docs/settings/2026-12-30/): Title bar lost its three one-row headings (D-9), so this
    -- entry makes six widgets fewer (272582 -> 227750 bytes, 101 -> 95 calls). AceGUI's pool then holds
    -- fewer spare Headings for the tabs measured after it, which make their own: bars2 410439 -> 494279
    -- and columns2 415060 -> 457220, with the same calls and widgets as before. Plus about 2%.
    windowsEntry_header     = { bytes = 232400, api = 97, frames = 0, widgets = 10 },
    windowsTab_header2      = { bytes = 272400, api = 70, frames = 0, widgets = 21 },
    windowsTab_header3      = { bytes = 502000, api = 98, frames = 0, widgets = 44 },
    windowsEntry_bars       = { bytes = 779400, api = 190, frames = 0, widgets = 59 },
    windowsTab_bars2        = { bytes = 504200, api = 88, frames = 0, widgets = 35 },
    -- SETTINGS (2026-12-31, docs/settings/2026-12-30/): the default sentence in every tooltip (128296 -> 129832), plus about 2%.
    windowsTab_bars3        = { bytes = 132500, api = 45, frames = 0, widgets = 9 },
    -- frames 23 -> 31 at IR-R-MultiMeters (LibKa0s#161): the first visit builds the pooled list, a
    -- frame, handle and box a row plus the list's own (30 measured 2026-12-22); a later visit binds
    -- and builds none (columnsRepaint). widgets falls 11 -> 5: one SimpleGroup holds the list.
    windowsEntry_columns    = { bytes = 660900, api = 241, frames = 31, widgets = 12 },
    windowsTab_columns2     = { bytes = 466400, api = 130, frames = 0, widgets = 35 },
    -- SETTINGS (2026-12-31, docs/settings/2026-12-30/): the new Show tooltips and Maximum deaths, a widget each
    -- (220077 -> 234197 bytes and 110 -> 114 calls; tooltip2 292806 -> 306542 and 74 -> 77), plus about 2%.
    windowsEntry_tooltip    = { bytes = 238900, api = 117, frames = 0, widgets = 15 },
    windowsTab_tooltip2     = { bytes = 312700, api = 79, frames = 0, widgets = 26 },
    windowsTab_tooltip3     = { bytes = 512500, api = 119, frames = 0, widgets = 45 },
    windowsTab_tooltip4     = { bytes = 437800, api = 76, frames = 0, widgets = 20 },
    -- bytes 516000 -> 751300 at IR-R-MultiMeters: an AceGUI-pool artifact, not a cost of this entry.
    -- The Columns entry now releases one SimpleGroup where it released ten and a Heading, so this
    -- entry, measured after it, makes the SimpleGroups it used to take warm from AceGUI's pool
    -- (507166 -> 736542 measured 2026-12-22, unchanged with no list drawn at all), plus about 2%.
    windowsEntry_visibility = { bytes = 751300, api = 147, frames = 0, widgets = 47 },
    windowsEntry_windows    = { bytes = 259400, api = 105, frames = 0, widgets = 21 },
    -- IR-R-MultiMeters (LibKa0s#161): measured 2026-12-22 plus about 2%; `built` 0 and `binds` 7, one a
    -- row of the fixture window's seven stored columns, are exact (the migration guide's step 7).
    columnsRepaint          = { bytes = 116900, api = 186, frames = 0, widgets = 5, built = 0, binds = 7 },
    generalPageFirstOpen    = { bytes = 540400, api = 119, frames = 10, widgets = 26 },
    generalTab2             = { bytes = 208800, api = 76, frames = 2, widgets = 14 },
    generalTab3             = { bytes = 258000, api = 87, frames = 2, widgets = 18 },
    -- RV-MM (LibKa0s v1.148.0): the Window tab's fourth row, Tool window scale (150604 -> 162500 bytes and
    -- 68 -> 71 calls measured 2026-12-28), plus about 2%.
    -- SETTINGS (2026-12-31, docs/settings/2026-12-30/): the new Insights window scale opens a line of its own
    -- (162500 -> 191852 bytes, 71 -> 74 calls, 8 -> 11 widgets), plus about 2%.
    generalTab4             = { bytes = 195700, api = 76, frames = 2, widgets = 12 },
    generalTab5             = { bytes = 629700, api = 196, frames = 2, widgets = 49 },
    generalTab6             = { bytes = 93500, api = 63, frames = 2, widgets = 2 },
    profilesPageFirstOpen   = { bytes = 1000, api = 3, frames = 0, widgets = 0 },
    reportDiagnostics       = { bytes = 1829400, api = 2238, frames = 1, widgets = 0, lines = 224 },
    -- bytes 3100 -> 3200 at LibKa0s v1.138.0: the console's report path (DebugLog 27) costs 136 bytes more
    -- (2977 -> 3113 measured 2026-12-22), plus about 2%.
    reportWindowList        = { bytes = 3200, api = 3, frames = 0, widgets = 0, lines = 4 },
    reportList              = { bytes = 144000, api = 0, frames = 0, widgets = 0, lines = 240 },
    loginInit               = { bytes = 47400, api = 426, columns = 0, frames = 0, widgets = 0 },
    loginWindowSteps        = { bytes = 1038900, api = 800, columns = 0, frames = 84, widgets = 0 },
    -- api 341 -> 349 at IR-R-MultiMeters: the same issecretvalue per CropIcon as drillEnter, the
    -- class fallback's cell guarded on its four coords as well (334 -> 342 measured 2026-12-22).
    -- Both move at MM-171 (LibKa0s#171): the export modal the cases above left open says its rows are
    -- samples or simulated, a strip built once and the modal laid out again (bytes 118012, api 352 and
    -- one frame; 685165 and 315, measured 2026-12-28), plus about 2%.
    testModeStart           = { bytes = 120400, api = 360, columns = 8, frames = 1, widgets = 0 },
    simStart                = { bytes = 698900, api = 322, columns = 8, frames = 38, widgets = 0 },
}

local CURRENT = NS.Constants.SESSION_TYPE.Current
local OVERALL = NS.Constants.SESSION_TYPE.Overall
local MEMBERS = 40
local DEATHS_EACH = 3

-- ── the fixture ─────────────────────────────────────────────────────────────

do
    local roster = {}
    for i = 1, MEMBERS do
        roster[i] = {
            guid = string.format("Player-1-%08X", i),
            name = "Mock" .. i,
            class = ({ "WARRIOR", "PRIEST", "MAGE", "ROGUE", "HUNTER", "PALADIN", "DRUID" })[((i - 1) % 7) + 1],
            role = (i <= 2 and "TANK") or (i <= 8 and "HEALER") or "DAMAGER",
        }
    end
    mocks.setGroup(roster, { raid = true })
    mocks.setInstance("raid")
    mocks.setRestricted(false)
    mocks.setInCombat(false)
    if NS.Roster and NS.Roster.Refresh then NS.Roster.Refresh() end

    local recap = 5000
    for _, st in ipairs({ CURRENT, OVERALL }) do
        for _, stat in ipairs(NS.Constants.STATS) do
            if stat.key == "Deaths" then
                local sources = {}
                for d = 1, DEATHS_EACH do
                    for i = 1, MEMBERS do
                        recap = recap + 1
                        local guid = string.format("Player-1-%08X", i)
                        sources[#sources + 1] = {
                            sourceGUID = guid, guid = guid, name = "Mock" .. i,
                            classFilename = roster[i].class, isLocalPlayer = i == 1,
                            totalAmount = 0, amountPerSecond = 0,
                            deathRecapID = recap, deathTimeSeconds = d * 60 + i,
                            sourceDisplayType = mocks.Enum.DamageMeterSourceDisplayType.Ally,
                        }
                    end
                end
                mocks.setSession(st, stat.enumValue, { combatSources = sources, maxAmount = 0,
                    totalAmount = #sources, durationSeconds = 600 })
            else
                mocks.setSession(st, stat.enumValue, mocks.buildSession{ count = MEMBERS, top = 9800000,
                    step = 0.02, durationSeconds = 600 })
            end
            mocks.setSourceDetail(st, stat.enumValue, "*", mocks.buildSourceDetail{ count = 12,
                avoidable = stat.key == "AvoidableDamageTaken", deadly = true, overkill = true })
        end
        mocks.setSessionDuration(st, 600)
    end
    mocks.setDeathRecap({
        HasRecapEvents    = function() return true end,
        GetRecapEvents    = function(id)
            return { { spellId = 900 + id % 50, spellName = "Blow", sourceName = "Boss", amount = 100000,
                       overkill = 5000, timestamp = id } }
        end,
        GetRecapMaxHealth = function() return 1000000 end,
    })
end

-- ── the counters ────────────────────────────────────────────────────────────

local columnReads, recapReads, reportLines = 0, 0, 0
do
    local getColumn = NS.Provider.GetColumn
    NS.Provider.GetColumn = function(...) columnReads = columnReads + 1; return getColumn(...) end
    local getRecap = NS.Provider.GetRecap
    NS.Provider.GetRecap = function(...) recapReads = recapReads + 1; return getRecap(...) end
end

-- Report lines: what `D:Report` and `D:RunDiagnostics` answer (the lines each wrote, the header
-- included), plus every chat line (`/mm list` prints to chat, and the stub's Report streams there).
do
    local D = NS.DebugLog
    for _, member in ipairs({ "Report", "RunDiagnostics" }) do
        local real = D and D[member]
        if type(real) == "function" then
            D[member] = function(...)
                local n = real(...)
                if type(n) == "number" then reportLines = reportLines + n end
                return n
            end
        end
    end
end
local function lines() return reportLines + #mocks.__chat end

local AceGUI = mocks.LibStub("AceGUI-3.0", true)
local api = PB.countCalls(mocks)
local B = PB.new{ counters = {
    api     = api.count,
    frames  = function() return #mocks.__frames end,
    widgets = function() return AceGUI and AceGUI.__created and #AceGUI.__created or 0 end,
} }
local COLUMNS = { columns = function() return columnReads end }
local RECAPS  = { columns = function() return columnReads end, recaps = function() return recapReads end }
local LINES   = { lines = lines }

local WM = NS.WindowManager
local function refreshAll()
    for _, w in ipairs(WM.All()) do
        w.dirty = true
        w:Refresh()
    end
end

-- ── the meter window ────────────────────────────────────────────────────────

local window = ctx.window
local inst = WM.Get(window.id)

-- W1: a new window's first build (`/mm window new`), the same build the login runs per window.
do
    local made
    B:open("meterWindowFirstBuild", function()
        WM:Create("Perf")
        local list = NS.Database.GetWindows()
        made = list[#list]
        local w = WM.Get(made.id)
        w.dirty = true
        w:Refresh()
    end, { iters = 5, counters = COLUMNS, ceilings = CEIL.meterWindowFirstBuild,
        setup = function() if made then WM:Delete(made.id); made = nil end end })
    if made then WM:Delete(made.id) end
end

B:repaint("meterRepaint40", function() inst.dirty = true; inst:Refresh() end,
    { iters = 20, counters = COLUMNS, ceilings = CEIL.meterRepaint40 })

do
    local DrillDown = NS:GetModule("DrillDown")
    local top = NS.Aggregator.Build(window)[1]
    assert(top, "the 40-player fixture produced no rows")
    B:transition("drillEnter", function()
        DrillDown:Enter(window, top, "DamageDone")
        inst.dirty = true
        inst:Refresh()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.drillEnter,
        setup = function() DrillDown:Exit(window); inst.dirty = true; inst:Refresh() end })
    B:transition("drillExit", function()
        DrillDown:Exit(window)
        inst.dirty = true
        inst:Refresh()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.drillExit,
        setup = function() DrillDown:Enter(window, top, "DamageDone"); inst.dirty = true; inst:Refresh() end })
    DrillDown:Exit(window)
end

do
    local flip = false
    B:repaint("sortClick", function()
        flip = not flip
        inst:SortByColumn(flip and "HealingDone" or "DamageDone")
        refreshAll()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.sortClick })
end

do
    local flip = false
    B:transition("segmentPick", function()
        flip = not flip
        inst:SetSessionType(flip and CURRENT or OVERALL)
        refreshAll()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.segmentPick })
    inst:SetSessionType(OVERALL)
    refreshAll()
end

do
    local write = NS.HeaderControls and NS.HeaderControls.WriteFrame
    local down = false
    B:transition("foldToggle", function()
        down = not down
        if write then write(inst, "minimized", down) end
        refreshAll()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.foldToggle })
    if down and write then write(inst, "minimized", false) end
    refreshAll()
end

do
    local locked = true
    B:transition("lockToggle", function()
        locked = not locked
        WM:SetLocked(locked)
        refreshAll()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.lockToggle })
    if not locked then WM:SetLocked(true) end
    refreshAll()
end

B:repaint("reskin", function()
    WM:Reskin()
    refreshAll()
end, { iters = 10, counters = COLUMNS, ceilings = CEIL.reskin })

do
    local Tooltip = NS:GetModule("Tooltip")
    local rows = NS.Aggregator.Build(window)
    local top = rows[1]
    local anchor = inst.frame
    B:frame("tooltipCell", function()
        Tooltip:CellTooltip(top, "DamageDone", anchor, window)
        Tooltip:Hide()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.tooltipCell })
    B:frame("tooltipName", function()
        Tooltip:NameTooltip(top, anchor, window)
        Tooltip:Hide()
    end, { iters = 20, counters = COLUMNS, ceilings = CEIL.tooltipName })
    B:frame("tooltipDeaths", function()
        Tooltip:CellTooltip(top, "Deaths", anchor, window)
        Tooltip:Hide()
    end, { iters = 20, counters = RECAPS, ceilings = CEIL.tooltipDeaths })
end

-- ── Insights ────────────────────────────────────────────────────────────────

do
    local View = NS.InsightsView
    local queued = #mocks.__timers
    B:open("insightsFirstOpen", function() View.Open(inst) end,
        { counters = RECAPS, ceilings = CEIL.insightsFirstOpen })
    assert(View.IsShown(), "Insights did not open")
    -- The first open's second frame: the section chrome built and the sections drawn
    -- (modules/Insights_View.lua, THE FIRST OPEN IS SPLIT). Only the timers the open booked run,
    -- so nothing queued earlier lands in it (or moves the later scenarios' state).
    local booked = {}
    for i = #mocks.__timers, queued + 1, -1 do table.insert(booked, 1, table.remove(mocks.__timers, i)) end
    assert(#booked >= 1, "the first open booked no section draw")
    B:frame("insightsFirstSections", function() for _, t in ipairs(booked) do t.fn() end end,
        { counters = RECAPS, ceilings = CEIL.insightsFirstSections })
    B:repaint("insightsRefresh", function() View.Refresh() end,
        { iters = 10, counters = RECAPS, ceilings = CEIL.insightsRefresh })
    -- The refresh a meter edge books: the model cache dropped, the segment read again, and every
    -- recap answered out of the recap cache (modules/Insights.lua).
    B:repaint("insightsRebuild", function() NS.Insights.Invalidate(); View.Refresh() end,
        { iters = 10, counters = RECAPS, ceilings = CEIL.insightsRebuild })
    local flip = false
    B:transition("insightsPick", function()
        flip = not flip
        View.Pick(flip and "Current" or "Overall")
    end, { iters = 10, counters = RECAPS, ceilings = CEIL.insightsPick })
    View.Hide()
    B:frame("insightsReopen", function() View.Open(inst) end,
        { iters = 10, counters = RECAPS, ceilings = CEIL.insightsReopen, setup = function() View.Hide() end })
    View.Hide()
end

-- ── Export ──────────────────────────────────────────────────────────────────

do
    local Export = NS.Export
    inst:SortByColumn("HealingDone")
    -- The stored metric differs from the window's sort, so the open seeds it (a CONFIG_CHANGED): no
    -- meter window may re-apply in the open frame (perf audit W12). `applies` counts ApplyConfig.
    NS.db.profile.export.metric = "DamageDone"
    local applies = 0
    local apply = NS.WindowProto.ApplyConfig
    NS.WindowProto.ApplyConfig = function(...) applies = applies + 1 return apply(...) end
    B:open("exportFirstOpen", function() Export.Open(inst) end,
        { counters = { columns = function() return columnReads end, applies = function() return applies end },
          ceilings = CEIL.exportFirstOpen })
    NS.WindowProto.ApplyConfig = apply
    assert(NS.GetSetting("export.metric") == "HealingDone", "the export open did not seed the metric")
    B:frame("exportReopen", function() Export.Open(inst) end,
        { iters = 10, counters = COLUMNS, ceilings = CEIL.exportReopen })
    B:frame("exportCsv", function() local r = Export.Build(window); Export.CSV(r); return #r end,
        { iters = 10, counters = COLUMNS, ceilings = CEIL.exportCsv })
    -- The copy window is the export window's (LibKa0s-Export-1.0), built on its first show.
    local handle = Export.Handle and Export.Handle()
    local copy = handle and handle:GetCopyWindow()
    local showCopy = copy and function(text) copy:Show(text) end
    if showCopy then
        B:open("exportCopyFirstOpen", function() showCopy(Export.CSV(Export.Build(window))) end,
            { counters = COLUMNS, ceilings = CEIL.exportCopyFirstOpen })
    end
    inst:SortByColumn("DamageDone")
    refreshAll()
end

-- ── the settings pages ──────────────────────────────────────────────────────

do
    local H = NS.Helpers
    local function page(key)
        local c = H.__panelFor(key)
        assert(c and c.panel, "no settings page " .. key)
        return c
    end
    local function show(c) c.panel:Hide(); c.panel:Show() end
    -- The strip's tab buttons, read fresh: every render rebuilds `__tabKids`, and its last member is
    -- the tab panel, which has no click.
    local function tabsOf(c)
        local out = {}
        for _, kid in ipairs(c.__tabKids or {}) do
            if kid.GetScript and kid:GetScript("OnClick") then out[#out + 1] = kid end
        end
        return out
    end

    -- The Windows page: the rail, the window band, the General entry's custom dropdown and name box.
    local windows = page("windows")
    B:open("windowsPageFirstOpen", function() show(windows) end, { ceilings = CEIL.windowsPageFirstOpen })
    local SECTIONS = { "frame", "header", "bars", "columns", "tooltip", "visibility", "windows" }
    local prev = "windows"
    for _, key in ipairs(SECTIONS) do
        local from = prev
        B:transition("windowsEntry_" .. key, function() H.SelectSection(key) end, { iters = 5,
            setup = function() H.SelectSection(from) end, ceilings = CEIL["windowsEntry_" .. key] })
        H.SelectSection(key)
        for i = 2, #tabsOf(windows) do
            local name = ("windowsTab_%s%d"):format(key, i)
            B:transition(name, function() tabsOf(windows)[i]:__fire("OnClick") end, { iters = 5,
                setup = function() tabsOf(windows)[1]:__fire("OnClick") end, ceilings = CEIL[name] })
        end
        prev = key
    end
    -- The Columns block editor's repaint (LibKa0s#161, IR-R-MultiMeters): the pooled list makes no
    -- row frame after its first visit and binds every row once, held exact by `built` and `binds`.
    H.SelectSection("columns")
    tabsOf(windows)[1]:__fire("OnClick")
    local pool = windows.mmPool and windows.mmPool.list
    assert(pool, "the Columns entry built no pooled list")
    B:transition("columnsRepaint", function() H.RefreshPanel(windows, true) end, { iters = 5,
        counters = { built = function() return pool:Stats().built end,
                     binds = function() return pool:Stats().binds end },
        ceilings = CEIL.columnsRepaint })
    windows.panel:Hide()

    local general = page("general")
    B:open("generalPageFirstOpen", function() show(general) end, { ceilings = CEIL.generalPageFirstOpen })
    for i = 2, #tabsOf(general) do
        local name = ("generalTab%d"):format(i)
        B:transition(name, function() tabsOf(general)[i]:__fire("OnClick") end, { iters = 5,
            setup = function() tabsOf(general)[1]:__fire("OnClick") end, ceilings = CEIL[name] })
    end
    general.panel:Hide()

    local profiles = page("profiles")
    B:open("profilesPageFirstOpen", function() show(profiles) end, { ceilings = CEIL.profilesPageFirstOpen })
    profiles.panel:Hide()
end

-- ── the report verbs ────────────────────────────────────────────────────────

B:frame("reportDiagnostics", function() NS.Slash:OnSlash("diagnostics") end,
    { iters = 3, counters = LINES, ceilings = CEIL.reportDiagnostics })
-- LibKa0s v1.138.0 (DebugLogDiagnostics 19): on this stepReports console the report fills a step
-- a frame, so the rest of it would land in whichever later scenario fires the frames (the login
-- steps below measured it). Drain it here, outside any measurement.
if NS.DebugLog.__flushReport then NS.DebugLog.__flushReport() end
B:frame("reportWindowList", function() NS.Slash:OnSlash("window list") end,
    { iters = 10, counters = LINES, ceilings = CEIL.reportWindowList })
B:frame("reportList", function() NS.Slash:OnSlash("list") end,
    { iters = 3, counters = LINES, ceilings = CEIL.reportList })

-- ── the test and sim mode starts (S-4) ──────────────────────────────────────

B:transition("testModeStart", function()
    WM:SetTestMode(true)
    refreshAll()
end, { iters = 10, counters = COLUMNS, ceilings = CEIL.testModeStart,
    setup = function() WM:SetTestMode(false); refreshAll() end })
WM:SetTestMode(false)
refreshAll()

-- The simulator refuses in a group or an instance (modules/Sim.lua), so its start is measured solo
-- in the open world: the player's own state the verb asks for.
mocks.setSolo()
mocks.setInstance("none")
if NS.Roster and NS.Roster.Refresh then NS.Roster.Refresh() end
-- The console is emptied first, so this case does not depend on how many lines the cases above wrote.
-- The debug coverage pass of 2026-12-31 took about 35 lines off the diagnostics report, and the dozen
-- lines a start writes then carried the console's line lists past 512 entries inside the measured
-- block: two lists doubling, 16384 bytes that are no cost of a simulation. The ceiling did not move.
if NS.DebugLog and NS.DebugLog.Clear then NS.DebugLog:Clear() end
B:transition("simStart", function()
    local ok, why = NS.Sim:Start{ scenario = "dungeon", seed = 1 }
    assert(ok, "the simulation refused to start: " .. tostring(why))
    refreshAll()
end, { iters = 5, counters = COLUMNS, ceilings = CEIL.simStart,
    setup = function() if NS.Sim:IsActive() then NS.Sim:Stop() end refreshAll() end })
if NS.Sim:IsActive() then NS.Sim:Stop() end
refreshAll()

-- ── the login build (audit rank 3; performance-§13, never stacked on login) ──
--
-- Three more windows in the profile and no instance for them: the shape a login meets. The login
-- frame (Init(true)) builds the first window only; that build is meterWindowFirstBuild above, and
-- the registry's first window is already live here, so the frame below builds none. The rest are
-- one window a step (modules/WindowManager.lua, THE LOGIN BUILD IS STEPPED).
do
    local list = NS.Database.GetWindows()
    local added = {}
    B:frame("loginInit", function() WM:Init(true) end, { counters = COLUMNS, ceilings = CEIL.loginInit,
        setup = function()
            for i = 1, 3 do
                local cfg = NS.DefaultWindow(NS.Database.NextWindowId(), "Login " .. i)
                NS.Database.EnsureWindowShape(cfg)
                list[#list + 1] = cfg
                added[#added + 1] = cfg.id
            end
        end })
    assert(WM.PendingCount() == 3, "the login frame built a window past the first")
    B:stepped("loginWindowSteps", function()
        mocks.__fireTimers()
        return WM.PendingCount() == 0
    end, { counters = COLUMNS, ceilings = CEIL.loginWindowSteps, exact = { steps = 3 } })
    for _, id in ipairs(added) do WM:Delete(id) end
end

api.restore()
return B
