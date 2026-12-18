-- tests/test_window_titles.lua — every window title bar reads the addon's name without the brand
-- word (WT-MM, Ka0sAddonsCommonTasks docs/2026-12-18-WINDOW_TITLES, owner ruling 2026-12-18): the
-- debug console and the perf panel take NS.Constants.BRAND_SHORT, while NS.Constants.BRAND keeps
-- "Ka0s" for the uses listed beside other addons (settings, key bindings, launcher, diagnostics).

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

test("window titles: the short name is the brand without Ka0s", function()
    local inst = T.load{}
    local C = inst.NS.Constants
    assertEqual(C.BRAND_SHORT, "Multi Meters")
    assertEqual(C.BRAND, "Ka0s " .. tostring(C.BRAND_SHORT), "the brand stays the short name with Ka0s")
end)

test("window titles: the debug console reads the bare name", function()
    -- red under: core/DebugLogSetup.lua's `title = NS.Constants.BRAND`
    local inst = T.load{}
    inst.NS.DebugLog:Show()
    local f = inst.NS.DebugLog._frameForTest
    assertTrue(f ~= nil, "the console was built")
    assertEqual(f.titleText, "Multi Meters \226\128\148 Debug")
    inst.NS.DebugLog:Hide()
end)

test("window titles: the perf panel reads the bare name", function()
    -- red under: core/PerfSetup.lua's `title = NS.Constants.BRAND`
    local inst = T.load{}
    assertEqual(inst.NS.Perf.title, "Multi Meters")
end)
