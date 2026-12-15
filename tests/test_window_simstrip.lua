-- tests/test_window_simstrip.lua — the simulation strip on every window (MM-17, MultiMeters#60).
--
-- While a /mm sim session runs, every window shows the LibKa0s sim-flavored strip
-- (W.TestStrip(parent, { kind = "sim", ... }), LibKa0s Widgets minor 14) in the test strip's slot
-- under the title, and no expanded window's title carries a SIM word (OWNER_SCOPE A). The strip is
-- not part of the header, so a window with its header hidden is still marked. A minimized window
-- hides the strip with its body and says SIM in its title bar instead: the fold's mode marker
-- (LibKa0s v1.134.0 WidgetsHeader 6, FF-3), in the sim strip's own cyan (test-sim 2026-12-14,
-- TS-21; preview-mode, *A minimized window keeps a marker*). Without the Widgets library there is
-- no fold, and the title itself carries the word.
-- The reserve comes from the session state and the library's HEIGHT constant, never off a frame,
-- and like the test strip it takes its room out of the rows, never out of the window.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local S = dofile((T.root or ".") .. "/tests/sim_support.lua")

local SIM_LINE = "SIM: a scripted fight, not your data. /mm sim stop ends it."

--- A fresh enabled instance with the "case" scenario listed and a second window created, so
--- "every window" means more than one.
--- @return table inst, function undo
local function fresh(opts)
    local inst = T.load(opts or { enable = true })
    local undo = S.inject(inst, { { kind = "noop", label = "One", run = function() end } })
    inst.NS.WindowManager:Create("Two")
    return inst, undo
end

local function start(inst)
    local ok, line = inst.NS.Sim:Start{ scenario = "case", seed = 3 }
    assertTrue(ok, "the session did not start: " .. tostring(line))
end

local function windows(inst)
    local all = inst.NS.WindowManager.All()
    assertTrue(#all >= 2, "the fixture expected two windows")
    return all
end

--- A mode word on the window's title bar: in the title text (the library-absent path), or the
--- fold's marker shown.
local function titleHasWord(window)
    local text = window.frame.title:GetText() or ""
    if text:find("SIM", 1, true) ~= nil or text:find("TEST MODE", 1, true) ~= nil then return true end
    return window.fold ~= nil and window.fold:MarkerShown()
end

test("Sim strip: built hidden on every window, sim-flavored, with the localized line", function()
    -- red under: no simStrip built in BuildFrame, or built as the test flavor.
    local inst, undo = fresh()
    for _, w in ipairs(windows(inst)) do
        local strip = w.simStrip
        assertTrue(strip ~= nil, "W.TestStrip{ kind = 'sim' } is built in BuildFrame")
        assertEqual(strip.kind, "sim")
        assertFalse(strip:IsShown(), "born hidden")
        assertEqual(strip.text:GetText(), inst.NS.L[SIM_LINE])
        assertEqual(w.testStrip.kind, "test", "the test strip keeps its own flavor")
    end
    undo()
end)

test("Sim strip: shown on every window while a session runs, the reserve re-anchors the chrome", function()
    -- red under: stripReserve ignoring the session, PlaceTestStrip not placing the sim strip, or
    -- the SIM_CHANGED edge not reaching ApplyTestStrip.
    local inst, undo = fresh()
    local before = {}
    for i, w in ipairs(windows(inst)) do
        local _, headerTop, bodyTop = w:ChromeOffsets()
        before[i] = { headerTop = headerTop, bodyTop = bodyTop, minHeight = w.layout.minHeight }
        assertEqual(w.layout.stripHeight, 0)
    end

    start(inst)
    for i, w in ipairs(windows(inst)) do
        assertTrue(w.simStrip:IsShown(), "window " .. i .. ": the sim strip is the marker")
        assertFalse(w.testStrip:IsShown(), "window " .. i .. ": the test strip stays hidden")
        -- AD-88-MM: the docked strip's BodyOffset, TEST_STRIP.HEIGHT (was 2 + 18 + 2 = 22).
        assertEqual(w.layout.stripHeight, 18, "TEST_STRIP.HEIGHT")
        assertEqual(w.simStrip:BodyOffset(), w.layout.stripHeight, "the reserve is the strip's BodyOffset")
        assertTrue(select(2, w.simStrip:GetPoint(1)) == w.headerBand, "docked under the title band")
        local _, headerTop, bodyTop = w:ChromeOffsets()
        -- Flush under the docked strip: the band's bottom plus its BodyOffset (AD-88-MM review; the
        -- old pin was the strip-less top plus 18, a gap or an overlap of (2 - inset) px).
        local stripBottom = w:HeaderInset() + w:TitleBandHeight() + w.simStrip:BodyOffset()
        assertTrue(headerTop > before[i].headerTop, "the headers moved down")
        assertEqual(headerTop, stripBottom, "the headers sit flush under the strip")
        assertEqual(bodyTop, headerTop + w.layout.headerHeight, "the body moved down with them")
        assertEqual(w.layout.minHeight, before[i].minHeight, "the resize floor never moves")
        assertFalse(titleHasWord(w), "window " .. i .. ": no mode word in the title")
    end

    inst.NS.Sim:Stop()
    for i, w in ipairs(windows(inst)) do
        assertFalse(w.simStrip:IsShown(), "window " .. i .. ": the sim strip goes at stop")
        assertFalse(w.testStrip:IsShown())
        assertEqual(w.layout.stripHeight, 0, "the reserve is 0 after stop")
        assertFalse(titleHasWord(w))
    end
    undo()
end)

test("Sim strip: minimized hides it and the title bar says SIM", function()
    -- test-sim 2026-12-14, TS-21 (preview-mode, *A minimized window keeps a marker*): a collapsed
    -- window in a session still says it is simulated. Never the TEST MODE word, never beside the strip.
    -- red under: a marker mode that does not answer "sim" while a session runs (the fold would say
    -- TEST MODE or nothing), or a session that never refreshes the marker.
    local inst, undo = fresh()
    local a = windows(inst)[1]
    start(inst)

    a.config.frame.minimized = true
    a:ApplyMinimized()
    assertFalse(a.simStrip:IsShown(), "the strip goes with the body")
    assertTrue(a.fold:MarkerShown(), "a minimized window in a session shows no SIM word")
    local marker = a.fold:Marker()
    assertEqual(marker:GetText(), inst.NS.L["SIM"], "the word is SIM, never TEST MODE")
    local r, g, b = marker:GetTextColor()
    local sr, sg, sb = inst.NS.Skin.Color("strip.sim")
    assertTrue(math.abs(r - sr) < 1e-6 and math.abs(g - sg) < 1e-6 and math.abs(b - sb) < 1e-6,
        "the SIM word is not in the sim strip's color")
    assertTrue((a.frame.title:GetText() or ""):find("SIM", 1, true) == nil, "the word is the fold's, not the title's")

    a.config.frame.minimized = false
    a:ApplyMinimized()
    assertTrue(a.simStrip:IsShown(), "the strip returns on expand")
    assertFalse(titleHasWord(a), "a word beside the strip")

    a.config.frame.minimized = true
    a:ApplyMinimized()
    inst.NS.Sim:Stop()
    assertFalse(titleHasWord(a), "the SIM word outlived the session")
    a.config.frame.minimized = false
    a:ApplyMinimized()
    undo()
end)

test("Sim strip: with no Widgets library no strip, no reserve, the SIM word, and nothing raises", function()
    -- red under: an unguarded W.TestStrip read for the sim strip. With no strip built the title
    -- carries the SIM word, as it carries TEST MODE there (test-sim 2026-12-14, TS-21).
    local libs = {}
    for _, path in ipairs(T.libFiles) do
        if not path:find("/Widgets[^/]*%.lua$") then libs[#libs + 1] = path end
    end
    local inst, undo = fresh{ enable = true, libFiles = libs }
    start(inst)
    for _, w in ipairs(windows(inst)) do
        assertNil(w.simStrip)
        assertEqual(w.layout.stripHeight, 0)
        assertTrue((w.frame.title:GetText() or ""):find(inst.NS.L["SIM"], 1, true) ~= nil,
            "no strip and no SIM word: the window is unmarked")
    end
    inst.NS.Sim:Stop()
    for _, w in ipairs(windows(inst)) do assertFalse(titleHasWord(w), "the SIM word outlived the session") end
    undo()
end)
