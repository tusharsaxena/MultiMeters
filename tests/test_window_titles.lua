-- tests/test_window_titles.lua — every window title bar reads the addon's name without the brand
-- word (WT-MM, Ka0sAddonsCommonTasks docs/2026-12-18-WINDOW_TITLES, owner ruling 2026-12-18): the
-- debug console and the perf panel take NS.Constants.BRAND_SHORT, and the Insights and Export
-- windows put their view's name after it (standalone-windows, *Title text*; MM-A-52), while NS.Constants.BRAND keeps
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

test("window titles: Insights reads the addon's name and the view", function()
    -- red under: a caption of `L["Insights"]` alone, which names no addon.
    local NS = T.load{ enable = true }.NS
    local f = NS.InsightsView.Open(NS.Database.GetWindows()[1])
    assertEqual(f.title:GetText(), "Multi Meters \194\183 Insights")
end)

test("window titles: Export and its copy window read the addon's name and the view", function()
    -- red under: a bare `L["Export"]` in the view's title, which the library's window shows over the
    -- descriptor's own, or in the descriptor's copyTitle.
    local NS = T.load{ enable = true }.NS
    local modal = NS.Export.Open(NS.Database.GetWindows()[1])
    assertEqual(modal.title:GetText(), "Multi Meters \194\183 Export")
    modal.button:GetScript("OnClick")(modal.button)
    local copy = NS.Export.Handle():GetCopyWindow():GetFrame()
    assertEqual(copy.title:GetText(), "Multi Meters \194\183 Export \226\128\148 Ctrl+C, then Esc")
end)
