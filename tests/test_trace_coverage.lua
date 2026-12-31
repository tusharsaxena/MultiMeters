-- tests/test_trace_coverage.lua
--
-- What a pasted log has to be able to explain (debug-logging-§8 to §10, §14): the rows of
-- docs/debug-coverage/2026-12-30/ and 2026-12-31/, built on the owner's rulings of 2026-12-31. Each case plays one
-- flow to the end the bundle found silent, unclear or repeated, and reads this addon's own console
-- buffer. Three things are held per row: the line is there with its reason, an unchanged pass does
-- not repeat it, and with logging off nothing is written or built.
--
-- test_library_lines.lua covers the lines LibKa0s writes; this file covers the addon's own.

local T = _G.MULTIMETERS_TEST
local test = T.test
local assertEqual, assertTrue = T.assertEqual, T.assertTrue

local CURRENT, OVERALL = 1, 0
local ALPHA, BETA = "Player-1-0000000A", "Player-1-0000000B"

local GROUP = {
    { guid = ALPHA, name = "Alpha", class = "PALADIN", role = "TANK"   },
    { guid = BETA,  name = "Beta",  class = "HUNTER",  role = "DAMAGER" },
}

local function src(guid, total, extra)
    local s = { sourceGUID = guid, name = guid, classFilename = guid == ALPHA and "PALADIN" or "HUNTER",
                isLocalPlayer = guid == ALPHA, totalAmount = total, amountPerSecond = 1, sourceDisplayType = 1 }
    for k, v in pairs(extra or {}) do s[k] = v end
    return s
end

local function session(list)
    local total = 0
    for _, s in ipairs(list) do total = total + s.totalAmount end
    return { combatSources = list, maxAmount = total, totalAmount = total }
end

--- An enabled instance with logging on over an empty console, and its one window.
local function scene(opts)
    opts = opts or {}
    local inst = T.load{ enable = true, mutate = opts.mutate }
    local NS, mocks = inst.NS, inst.mocks
    mocks.setGroup(GROUP)
    NS.Roster.Refresh()
    for _, st in ipairs({ CURRENT, OVERALL }) do
        mocks.setSession(st, "*", session{ src(ALPHA, 60), src(BETA, 30) })
        mocks.setSessionDuration(st, 100)
    end
    if not opts.quiet then
        NS.DebugLog:SetEnabled(true)
        NS.DebugLog:Clear()
    end
    return inst, NS, mocks, NS.WindowManager.All()[1]
end

--- How many buffered lines carry `needle`, and the last of them.
local function count(NS, needle)
    local n, last = 0, nil
    for _, line in ipairs(NS.DebugLog.buffer) do
        if tostring(line):find(needle, 1, true) then n, last = n + 1, line end
    end
    return n, last
end

local function dump(NS) return "\n" .. table.concat(NS.DebugLog.buffer, "\n") end

local function assertLines(NS, needle, want, why)
    local n = count(NS, needle)
    assertEqual(n, want, (why or needle) .. dump(NS))
end

--- One draw of `window`, as its throttle tick would make it.
local function draw(window)
    window:MarkDirty()
    window.frame:GetScript("OnUpdate")(window.frame, 1)
end

-- ---------------------------------------------------------------------------
-- DC-1: a stored profile migrated at login
-- ---------------------------------------------------------------------------

--- An instance whose stored schema stamp is `version` before the walk runs, logging still off.
local function migrated(version)
    local inst = T.load{ enable = false, initDB = false, options = false }
    local NS = inst.NS
    NS:InitDB()
    NS.db.global.schemaVersion = version
    NS:RunMigrations()
    return NS
end

test("Trace: a schema migration at login is in the log once logging is turned on, as one line", function()
    -- red under: the [Migrate] line written through NS.Debug, which is gated off at login, or a new
    -- install read as an account updated from v1.
    local NS = migrated(27)
    local now = NS.db.global.schemaVersion
    NS.DebugLog:SetEnabled(true)
    assertLines(NS, ("[Migrate] v27 -> v%d (%d steps)"):format(now, now - 27), 1)
    assertLines(NS, "[Migrate] v27", 1, "one line for the walk, not one per step")

    local fresh = migrated(nil)
    fresh.DebugLog:SetEnabled(true)
    assertLines(fresh, ("[Migrate] v0 -> v%d (%d steps)"):format(now, now - 1), 1, "an unstamped store reads v0")
end)

test("Trace: a login with nothing to migrate writes no [Migrate] line", function()
    -- red under: a line written whether or not a step ran.
    local inst = T.load{ enable = false, initDB = false, options = false }
    local NS = inst.NS
    local queued = {}
    NS.DebugAtEnable = function(tag) queued[#queued + 1] = tag end
    NS:InitDB()
    queued = {}
    NS:RunMigrations()
    assertEqual(#queued, 0, "a walk with no step queued a line: " .. table.concat(queued, " "))
end)

test("Trace: the window seeded into an empty profile at login is in the log once logging is on", function()
    -- red under: the [Init] seed line written through NS.Debug.
    local inst = T.load{ enable = true }
    inst.NS.DebugLog:SetEnabled(true)
    assertLines(inst.NS, "[Init] seeded default window id=", 1)
end)

-- ---------------------------------------------------------------------------
-- DC-2: a window draws only the notice that the meter is unavailable
-- ---------------------------------------------------------------------------

test("Trace: a window that draws only the meter notice says so once, with the client's reason", function()
    -- red under: Refresh returning after ShowNotice with no line.
    local _, NS, _, window = scene{ mutate = function(m) m.setMeterAvailable(false, "DISABLED_BY_CVAR") end }
    for _ = 1, 100 do draw(window) end
    assertLines(NS, "[Render] window " .. window.id .. " drew nothing: meter unavailable (DISABLED_BY_CVAR)", 1)
end)

test("Trace: the meter notice speaks again when the meter goes away a second time", function()
    -- red under: a change gate that never hears about the draw in between.
    local _, NS, mocks, window = scene()
    for _ = 1, 2 do
        mocks.setMeterAvailable(false, "DISABLED_BY_CVAR")
        NS.Provider.InvalidateAvailability()
        draw(window)
        mocks.setMeterAvailable(true)
        NS.Provider.InvalidateAvailability()
        draw(window)
    end
    assertLines(NS, "drew nothing: meter unavailable", 2)
    assertLines(NS, "[Render] window " .. window.id .. " drew 2/2 rows", 2, "each recovery's first draw")
end)

-- ---------------------------------------------------------------------------
-- DC-3: a meter window opens
-- ---------------------------------------------------------------------------

test("Trace: a window shown by a toggle or by a rule says so, and only when it was hidden", function()
    -- red under: Show and RefreshVisibility putting the frame up with no line, or `shown (shown)`,
    -- the ladder's own word for "no rule hid it", in place of the rule that answered.
    local _, NS, _, window = scene()
    local id = window.id
    window:RefreshVisibility()
    assertLines(NS, "shown (", 0, "a window already on screen has not opened")

    NS.WindowManager:Toggle()
    NS.WindowManager:Toggle()
    assertLines(NS, ("[Window] %d shown (toggled)"):format(id), 1)
    window:Show()
    assertLines(NS, "shown (", 1, "a second show opens nothing")

    window:ClearForcedShow()
    window:Hide("world")
    window:RefreshVisibility()
    assertLines(NS, ("[Window] %d shown (world)"):format(id), 1, "the rule that brought it back")
    assertLines(NS, "shown (", 2)
end)

-- ---------------------------------------------------------------------------
-- DC-4: Insights opens or redraws
-- ---------------------------------------------------------------------------

test("Trace: Insights says which segment it drew, and is quiet while nothing changes", function()
    -- red under: draw() with no line, or one line per refresh.
    local _, NS, _, window = scene()
    window.config.data.sessionType = OVERALL
    NS.InsightsView.Open(window)
    for _ = 1, 100 do NS.InsightsView.Refresh() end
    local n, line = count(NS, "[Insights] segment=")
    assertEqual(n, 1, dump(NS))
    assertTrue(line:find("segment=Overall players=2 deaths=", 1, true) ~= nil, line)
end)

test("Trace: Insights opened in combat names the notice it showed instead", function()
    -- red under: the notice drawn with no line.
    local _, NS, mocks, window = scene()
    window.config.data.sessionType = CURRENT
    mocks.setRestricted(true)
    NS.InsightsView.Open(window)
    NS.InsightsView.Refresh(true)
    assertLines(NS, "[Insights] segment=Current notice: Available after combat", 1)
    mocks.setRestricted(false)
    NS.InsightsView.Refresh(true)
    assertLines(NS, "[Insights] segment=Current players=2", 1, "the charts after the notice are a change")
end)

-- ---------------------------------------------------------------------------
-- DC-5: a breakdown opens and is empty
-- ---------------------------------------------------------------------------

--- The last breakdown line after drilling into ALPHA's damage and building its rows.
local function breakdownLine(prepare)
    local _, NS, mocks, window = scene()
    window.config.data.sessionType = CURRENT
    prepare(mocks)
    NS.DrillDown:Enter(window.config, { guid = ALPHA, name = "Alpha", classFilename = "PALADIN" }, "DamageDone")
    NS.DrillDown:BuildRows(window.config)
    local _, line = count(NS, "[DrillDown] rows window=")
    return line, NS, window
end

local function endsWith(line, tail) return line ~= nil and line:sub(-#tail) == tail end

test("Trace: an empty breakdown names why it is empty: no source, sealed, or no spells", function()
    -- red under: `n=0` alone on the line.
    local none = breakdownLine(function() end)
    assertTrue(endsWith(none, "n=0 (no source)"), tostring(none))

    local empty = breakdownLine(function(m)
        m.setSourceDetail(CURRENT, "*", "*", { combatSpells = {}, maxAmount = 0, totalAmount = 0 })
    end)
    assertTrue(endsWith(empty, "n=0 (no spells)"), tostring(empty))

    local sealed = breakdownLine(function(m)
        m.setSourceDetail(CURRENT, "*", "*", { maxAmount = 5, totalAmount = 5,
            combatSpells = m.secretTable({ { spellID = 101, totalAmount = 5 } }) })
        m.setSecretsAccessible(false)
    end)
    assertTrue(endsWith(sealed, "n=0 (sealed)"), tostring(sealed))
end)

test("Trace: a breakdown with spells gives no reason, and entering names its kind and segment", function()
    -- red under: a reason left on a filled breakdown, or the enter line naming only the stat.
    local line, NS, window = breakdownLine(function(m)
        m.setSourceDetail(CURRENT, "*", "*", { maxAmount = 5, totalAmount = 5,
            combatSpells = { { spellID = 101, totalAmount = 5, amountPerSecond = 1 } } })
    end)
    assertTrue(endsWith(line, "n=1"), tostring(line))
    assertLines(NS, ("[DrillDown] enter window=%d stat=DamageDone kind=spells segment=Current"):format(window.id), 1)
end)

-- ---------------------------------------------------------------------------
-- Logging off: nothing written, nothing built (debug-logging-§4)
-- ---------------------------------------------------------------------------

test("Trace: with logging off none of these paths reaches the sink, a gate or the segment word", function()
    -- red under: any of the calls above made outside its `State.debug` check.
    local _, NS, mocks, window = scene{ quiet = true }
    local reached = {}
    local function spy(owner, name)
        owner[name] = function() reached[#reached + 1] = name end
    end
    spy(NS, "Debug")
    spy(NS, "DebugSteady")
    spy(NS, "DebugChanged")
    spy(NS, "DebugOnce")
    spy(NS.Database, "SegmentWord")
    local before = #NS.DebugLog.buffer

    NS.WindowManager:Toggle()
    NS.WindowManager:Toggle()
    draw(window)
    NS.InsightsView.Open(window)
    NS.InsightsView.Refresh(true)
    NS.DrillDown:Enter(window.config, { guid = ALPHA, name = "Alpha", classFilename = "PALADIN" }, "DamageDone")
    NS.DrillDown:BuildRows(window.config)
    mocks.setMeterAvailable(false, "DISABLED_BY_CVAR")
    NS.Provider.InvalidateAvailability()
    draw(window)

    assertEqual(#reached, 0, "reached with logging off: " .. table.concat(reached, " "))
    assertEqual(#NS.DebugLog.buffer, before)
end)

-- ---------------------------------------------------------------------------
-- DC-6: a refused export and a simulation prepare no text while logging is off
-- ---------------------------------------------------------------------------

local SimSupport = dofile((T.root or ".") .. "/tests/sim_support.lua")

--- An enabled instance whose simulator has the one-step scenario "case".
local function simScene()
    local inst = T.load{ enable = true }
    SimSupport.inject(inst, { { kind = "noop", label = "One", run = function() end } })
    return inst, inst.NS
end

--- Count calls of the environment's `tostring` made from an addon file's debug line.
local function watchTostring(inst, file)
    local env = inst.mocks._G
    local real, seen = env.tostring, {}
    env.tostring = function(...)
        local at = debug.getinfo(2, "Sl")
        if at and at.source:find(file, 1, true) then seen[#seen + 1] = at.currentline end
        return real(...)
    end
    return seen, function() env.tostring = real end
end

test("Trace: a refused export formats nothing with logging off, and reads the same with it on", function()
    -- red under: refuse() calling NS.SafeToString on its sentence before the gate.
    local _, NS, mocks, window = scene{ quiet = true }
    mocks.setRestricted(true)
    local calls, real = 0, NS.SafeToString
    NS.SafeToString = function(v) calls = calls + 1 return real(v) end
    NS.Export.Open(window)
    assertEqual(calls, 0, "the sentence was formatted with logging off")
    NS.SafeToString = real

    local _, why = NS.Export.Available()
    NS.DebugLog:SetEnabled(true)
    NS.Export.Open(window)
    assertLines(NS, "[Export] open refused: " .. why, 1)
end)

test("Trace: a simulation formats nothing with logging off", function()
    -- red under: tostring() around the arguments of modules/Sim.lua's own lines.
    local inst, NS = simScene()
    local seen, restore = watchTostring(inst, "modules/Sim.lua")
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 })
    local atStart = #seen
    NS.Sim:Stop()
    restore()
    assertEqual(atStart, 0, "tostring in the start, at line " .. table.concat(seen, ", "))
    -- Host.lastStop keeps the reason as text for the report: the one call the stop may make.
    assertTrue(#seen <= 1, "tostring in the stop, at lines " .. table.concat(seen, ", "))
end)

-- ---------------------------------------------------------------------------
-- DC-16: a simulation's stop is said once
-- ---------------------------------------------------------------------------

test("Trace: a stopped simulation gives its reason and events once, and this addon's own counts beside it", function()
    -- red under: `simulation stopped (stop): N events, N sends` beside the library's own stop line.
    local _, NS = simScene()
    NS.DebugLog:SetEnabled(true)
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 })
    assertLines(NS, "[Sim] world built for case (seed 3)", 1)
    NS.Sim:Stop()
    assertLines(NS, "stopped (", 1, "the library's line, and no second one")
    assertLines(NS, "[Sim] sends: 0, segments: 0", 1)
end)

-- ---------------------------------------------------------------------------
-- DC-7: a command this addon refuses itself
-- ---------------------------------------------------------------------------

test("Trace: a command the addon refuses names the command and the reason, once", function()
    -- red under: a refusal printed to chat with no line in the log.
    local _, NS, mocks = scene()
    local function typed(msg, needle)
        NS.DebugLog:Clear()
        NS.Slash:OnSlash(msg)
        assertLines(NS, needle, 1, msg)
        assertLines(NS, "refused", 1, msg .. ": one refusal, one line")
    end
    typed("window delete 1",  "[Cmd] refused window delete: The last window cannot be deleted.")
    typed("window explode",   "[Cmd] refused window explode: Usage:")
    typed("toggle nope",      "[Cmd] refused toggle nope: ")
    typed("insights nope",    "[Cmd] refused insights nope: No window named 'nope'.")
    typed("export nope",      "[Cmd] refused export nope: No window named 'nope'.")
    mocks.setRestricted(true)
    local _, why = NS.Export.Available()
    typed("export",           "[Cmd] refused export: " .. why)
end)

test("Trace: a command that succeeds writes no refusal", function()
    local _, NS = scene()
    NS.Slash:OnSlash("window new Two")
    NS.Slash:OnSlash("toggle Two")
    NS.Slash:OnSlash("insights")
    assertLines(NS, "refused", 0)
end)

test("Trace: test mode refused by a running simulation names its guard", function()
    -- red under: SetTestMode's simulation branch with no [Test] line.
    local _, NS = simScene()
    NS.DebugLog:SetEnabled(true)
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 })
    assertEqual(NS.WindowManager:SetTestMode(true), false)
    assertLines(NS, "[Test] start refused: a simulation is running", 1)
    NS.Sim:Stop()
end)

-- ---------------------------------------------------------------------------
-- DC-8: a refused batch write
-- ---------------------------------------------------------------------------

test("Trace: a refused batch write names the path that stopped it, as a single write does", function()
    -- red under: NS.SetByPaths answering false with no [Set] line.
    local _, NS, _, window = scene()
    local ok, err = NS.SetByPaths({ { "window.frame.locked", true }, { "window.data.nope", 1 } }, window.id)
    assertEqual(ok, false)
    assertLines(NS, "[Set] window.data.nope refused: " .. err, 1)
    assertLines(NS, "[Set]", 1, "nothing was stored, so nothing else is said")
end)

-- ---------------------------------------------------------------------------
-- DC-9: the client resets the meter
-- ---------------------------------------------------------------------------

test("Trace: a meter reset is named, and so are the breakdowns it closes", function()
    -- red under: OnMeterReset with no [Event] line, or DrillDown:ExitAll closing views in silence.
    local _, NS, _, window = scene()
    NS:OnGameEvent("DAMAGE_METER_RESET")
    assertLines(NS, "[Event] DAMAGE_METER_RESET lockdown=false restricted=false", 1)
    assertLines(NS, "[DrillDown] exit all", 0, "no breakdown was open")

    NS.DrillDown:Enter(window.config, { guid = ALPHA, name = "Alpha", classFilename = "PALADIN" }, "DamageDone")
    NS:OnGameEvent("DAMAGE_METER_RESET")
    assertLines(NS, "[DrillDown] exit all (1 view)", 1)
end)

test("Trace: the busy meter events still leave no [Event] line", function()
    -- red under: a trace on every DAMAGE_METER_* event.
    local _, NS = scene()
    for _ = 1, 20 do
        NS:OnGameEvent("DAMAGE_METER_CURRENT_SESSION_UPDATED")
        NS:OnGameEvent("DAMAGE_METER_COMBAT_SESSION_UPDATED", 0, 7)
    end
    assertLines(NS, "[Event]", 0)
end)

-- ---------------------------------------------------------------------------
-- DC-12: the first-run skin picker held by combat
-- ---------------------------------------------------------------------------

test("Trace: a skin picker held by combat leaves one hold line and one release line", function()
    -- red under: the hold and the resume with no line.
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks
    NS.Helpers.SkinPicker = function() return { spy = true } end
    NS.DebugLog:SetEnabled(true)
    mocks.__restricted = true
    NS.MaybeShowSkinPicker()
    NS.MaybeShowSkinPicker()
    assertLines(NS, "[Skin] picker held: in combat", 1, "two held starts are one hold")
    assertLines(NS, "[Skin] held picker released", 0)
    mocks.__restricted = false
    NS.ResumeSkinPicker()
    NS.ResumeSkinPicker()
    assertLines(NS, "[Skin] held picker released", 1)
end)

-- ---------------------------------------------------------------------------
-- DC-13: a dropdown choice on the Windows page raises
-- ---------------------------------------------------------------------------

test("Trace: an error in a Windows page dropdown is logged once per distinct error", function()
    -- red under: the pcall around onSelect dropping its error.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    NS.DebugLog:SetEnabled(true)
    local parent = NS.AceGUI:Create("SimpleGroup")
    local words = "boom one"
    local dd = NS.Helpers.ActionDropdown(parent, 0.5, {
        label = "Copy from", list = { a = "A" }, onSelect = function() error(words, 0) end })
    dd:__fire("OnValueChanged", "a")
    dd:__fire("OnValueChanged", "a")
    assertLines(NS, "[Cfg] Copy from failed: boom one", 1, "the same error twice is one line")
    words = "boom two"
    dd:__fire("OnValueChanged", "a")
    assertLines(NS, "[Cfg] Copy from failed: boom two", 1)
end)

-- ---------------------------------------------------------------------------
-- DC-10, DC-11, DC-15: what the pass summary says, and how often
-- ---------------------------------------------------------------------------

--- Write the rest of a stepped report now (stepReports).
local function drain(NS)
    local D = NS.DebugLog
    if D.__flushReport then D.__flushReport() end
end

test("Trace: the pass summary names the segment it read, and a changed segment is a new line", function()
    -- red under: no `segment=` on the line, or a key that hides going back to an earlier segment.
    local _, NS, _, window = scene()
    window.config.data.sessionType = OVERALL
    draw(window)
    assertLines(NS, ("[Aggregator] window=%d segment=Overall cols="):format(window.id), 1)
    window.config.data.sessionType = CURRENT
    draw(window)
    assertLines(NS, "segment=Current cols=", 1)
    window.config.data.sessionType = OVERALL
    draw(window)
    assertLines(NS, "segment=Overall cols=", 2, "back to Overall is a change")
end)

test("Trace: the pass summary names the column its reason came from", function()
    -- red under: `reason=no session` with no column beside it.
    local _, NS, mocks, window = scene()
    window.config.data.sessionType = CURRENT
    mocks.setSession(CURRENT, "*", nil)
    draw(window)
    local _, line = count(NS, "[Aggregator] window=")
    assertTrue(line ~= nil and line:find("reason=[%w ]+ %(%u%a+%)$") ~= nil, tostring(line))
end)

test("Trace: a death left out as a feign is counted on the pass summary, and only then", function()
    -- red under: judgeDeath dropping a source with no tally.
    local _, NS, mocks, window = scene()
    window.config.data.sessionType = CURRENT
    draw(window)
    assertLines(NS, "feigned=", 0, "no feign, no field")
    mocks.setSession(CURRENT, 9, session{ src(BETA, 0, { deathRecapID = 12, deathTimeSeconds = 80 }) })
    NS:OnGameEvent("UNIT_SPELLCAST_SUCCEEDED", "party1", "x", 5384)
    draw(window)
    assertLines(NS, "feigned=1", 1)
end)

test("Trace: Insights' two segments are each summarized once, however often it re-reads them", function()
    -- red under: one change gate for both, so each summary reads as a change of the other.
    local _, NS, _, window = scene()
    window.config.data.sessionType = CURRENT
    NS.InsightsView.Open(window)
    for _ = 1, 100 do
        NS:OnGameEvent("DAMAGE_METER_COMBAT_SESSION_UPDATED", 0, 7)
        NS.InsightsView.Refresh()
    end
    assertLines(NS, "[Aggregator] window=insights segment=Current", 1)
    assertLines(NS, "[Aggregator] window=insights segment=Overall", 1)
end)

test("Trace: a source each Insights segment drops is said once a segment, not on every update", function()
    -- red under: logDrop keyed on the word "insights", so the two segments' drops take turns.
    local _, NS, mocks, window = scene()
    for st, stranger in pairs({ [CURRENT] = "Creature-0-1", [OVERALL] = "Creature-0-2" }) do
        mocks.setSession(st, "*", session{ src(ALPHA, 60), src(stranger, 30, { sourceDisplayType = 2, classFilename = "" }) })
    end
    window.config.data.sessionType = CURRENT
    window:Hide("closed")
    NS.InsightsView.Open(window)
    for _ = 1, 50 do
        NS:OnGameEvent("DAMAGE_METER_COMBAT_SESSION_UPDATED", 0, 7)
        NS.InsightsView.Refresh()
    end
    assertLines(NS, "[Aggregator] dropped guid=", 2, "one a segment")
end)

test("Trace: the diagnostics report names the segment a window reads in words", function()
    -- red under: `type=0` in the sessions section.
    local _, NS, _, window = scene()
    window.config.data.sessionType = OVERALL
    NS.DebugLog:RunDiagnostics()
    drain(NS)
    assertLines(NS, ("window #%d type=Overall pinned=none -> reads Overall"):format(window.id), 1)
end)

-- ---------------------------------------------------------------------------
-- Refused in a menu, by the key or on a settings page (docs/debug-coverage/2026-12-31/)
-- ---------------------------------------------------------------------------

--- An instance whose chat lines are kept in the list answered second.
local function heard()
    local _, NS, mocks, window = scene()
    local said = {}
    NS.Print = function(line) said[#said + 1] = tostring(line) end
    return NS, said, mocks, window
end

test("Trace: a menu pick, the window key or Insights refused while stood down says why, once", function()
    -- red under: LauncherSetup's refused() and View.Open printing to chat with no line in the log.
    for _, hold in ipairs({ "disabled", "perf" }) do
        local NS, said, mocks, window = heard()
        if hold == "perf" then NS.lifecycle:Hold("perf") else NS.SetByPath("enabled", false) end
        local why = NS.StandDownRefusal()
        assertTrue(type(why) == "string" and why ~= "", hold .. ": no sentence to log")
        why = why:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")   -- the console keeps no color code
        local function refused(tag, act)
            NS.DebugLog:Clear()
            local before = #said
            act()
            assertEqual(#said, before + 1, hold .. ": chat still says it once")
            assertLines(NS, ("[%s] refused: %s"):format(tag, why), 1, hold)
            assertLines(NS, "refused", 1, hold .. ": one refusal, one line")
        end
        refused("Launcher", function() mocks._G.MultiMetersToggleWindows:GetScript("OnClick")() end)
        refused("Launcher", NS.ToggleSim)
        refused("Insights", function() NS.InsightsView.Open(window) end)

        NS.DebugLog:SetEnabled(false)
        local lines = #NS.DebugLog.buffer
        mocks._G.MultiMetersToggleWindows:GetScript("OnClick")()
        NS.InsightsView.Open(window)
        assertEqual(#NS.DebugLog.buffer, lines, hold .. ": written with logging off")
    end
end)

test("Trace: the window key and Insights write no refusal while the addon is up", function()
    local NS, _, mocks, window = heard()
    mocks._G.MultiMetersToggleWindows:GetScript("OnClick")()
    NS.InsightsView.Open(window)
    assertLines(NS, "refused", 0)
end)

--- The first live button named `label`.
local function pageButton(mocks, label)
    for _, w in ipairs(mocks.LibStub("AceGUI-3.0", true).__created) do
        if w.type == "Button" and not w.__released and (w.text == label or w.labelText == label) then return w end
    end
    error("the page drew no button " .. label, 2)
end

test("Trace: a Windows page action refused by the addon leaves one line with the sentence chat shows", function()
    -- red under: settings/Windows.lua printing a refusal to chat only.
    local NS, said, mocks = heard()
    local L = NS.L
    local panel = NS.Helpers.__panelFor("windows").panel
    panel:Hide()
    panel:Show()
    local delete = pageButton(mocks, L["Delete window\226\128\166"])
    NS.DebugLog:Clear()
    delete:__fire("OnClick")
    assertEqual(said[#said], L["The last window cannot be deleted."])
    assertLines(NS, "[Cfg] refused: " .. L["The last window cannot be deleted."], 1)
    assertLines(NS, "refused", 1, "one refusal, one line")

    NS.DebugLog:SetEnabled(false)
    local lines = #NS.DebugLog.buffer
    delete:__fire("OnClick")
    assertEqual(#NS.DebugLog.buffer, lines, "written with logging off")
end)

test("Trace: Copy with no source window picked says so in chat and in the log, and copies nothing", function()
    -- red under: doCopy returning before any word when the Source window picker is empty.
    local NS, said, mocks, window = heard()
    local L = NS.L
    assertTrue(NS.WindowManager:Create("Two"))
    NS.State.SetActiveWindow(window.id)
    local panel = NS.Helpers.__panelFor("windows").panel
    panel:Hide()
    panel:Show()
    local copy = pageButton(mocks, L["Copy"])
    NS.DebugLog:Clear()
    local before = #said
    copy:__fire("OnClick")
    assertEqual(#said, before + 1, "chat says it once")
    assertEqual(said[#said], "Pick a source window first.")
    assertLines(NS, "[Cfg] refused: Pick a source window first.", 1)
    assertLines(NS, "refused", 1, "one refusal, one line")
    assertLines(NS, "[Set]", 0, "nothing was copied")

    NS.DebugLog:SetEnabled(false)
    local lines = #NS.DebugLog.buffer
    before = #said
    copy:__fire("OnClick")
    assertEqual(#NS.DebugLog.buffer, lines, "written with logging off")
    assertEqual(#said, before + 1, "chat says it with logging off too")
end)

test("Trace: a rename the settings writer refuses is logged by the writer alone", function()
    -- red under: a [Cfg] line beside the writer's own `[Set] window.name refused`.
    local NS, said, mocks = heard()
    local panel = NS.Helpers.__panelFor("windows").panel
    panel:Hide()
    panel:Show()
    local box
    for _, w in ipairs(mocks.LibStub("AceGUI-3.0", true).__created) do
        if w.type == "EditBox" and w.labelText == NS.L["Window name"] and not w.__released then box = w end
    end
    assertTrue(box ~= nil, "the page drew no Window name box")
    NS.FindSchemaRow("window.name").validate = function() return false end
    NS.DebugLog:Clear()
    box:__fire("OnEnterPressed", "Other")
    assertTrue(#said > 0, "chat says why")
    assertLines(NS, "[Set] window.name refused: ", 1)
    assertLines(NS, "refused", 1, "one refusal, one line")
end)

test("Trace: a column change the addon refuses leaves one line, and none beside the writer's", function()
    -- red under: settings/Columns.lua printing a refusal to chat only, or logging the writer's twice.
    local NS, said, mocks, window = heard()
    local L, spec = NS.L, nil
    NS.ReorderableBlocks = function(_, s) spec = s end
    local panel = NS.Helpers.__panelFor("windows").panel
    panel:Hide()
    panel:Show()
    NS.Helpers.SelectSection("columns")
    assertTrue(spec ~= nil, "the Columns entry drew no block list")

    local function refused(needle, sentence)
        NS.DebugLog:Clear()
        assertEqual(spec.onToggle(1), false)
        if sentence then assertEqual(said[#said], sentence) end
        assertLines(NS, needle, 1)
        assertLines(NS, "refused", 1, "one refusal, one line")
    end
    mocks.setRestricted(true)
    refused("[Cfg] refused: " .. L["Columns cannot be changed during combat."], L["Columns cannot be changed during combat."])
    mocks.setRestricted(false)

    NS.FindSchemaRow("window.columns").validate = function() return false end
    refused("[Set] window.columns refused: ")

    for i, c in ipairs(window.config.columns) do c.enabled = i == 1 end
    refused("[Cfg] refused: " .. L["A window must keep at least one column."], L["A window must keep at least one column."])
end)
