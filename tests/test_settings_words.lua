-- tests/test_settings_words.lua
--
-- What a settings row says to the player who hovers it (options-ui-§21, §32, §33), read the way the
-- panel reads it: the row's words, then "Default: <value>." worked out by the library, then the fixed
-- tails. The first cases hold for every drawn row; the ones after them pin the words the owner ruled in
-- on 2026-12-31, one case per tab (docs/settings/2026-12-30/).

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- The tooltip body the panel shows for `row` (libs/LibKa0s/OptionsWidgets.lua's tooltipBody).
local function tipOf(inst, row)
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    return lib.__withDefault(row, row.tooltip or row.desc)
end

--- Every row the flow engine draws on a page of its own.
local function drawnRows(NS)
    local out = {}
    for _, row in ipairs(NS.Schema) do
        if not row.hidden and not row.skipRender then out[#out + 1] = row end
    end
    return out
end

--- The rows that say no default, and why, is settings/Schema_General.lua's `saysDefault`.
local function mayOmitDefault(L, row)
    return row.type == "color" or row.group == L["Quick style"] or row.path == "window.name"
end

test("Words: every drawn setting says its own default once, straight after what it does", function()
    -- options-ui-§32, anti-pattern #146. The library works the value out from the row's `default`, so
    -- what this holds is that every row is stamped for it and none is left out by accident.
    -- red under: dropping the `defaultAfter` stamp in settings/Schema_General.lua's last pass.
    local inst = T.load()
    local NS, L = inst.NS, inst.NS.L
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    local said = 0
    for _, row in ipairs(drawnRows(NS)) do
        if not mayOmitDefault(L, row) then
            local tip, want = tipOf(inst, row), lib.__defaultSentence(row)
            assertTrue(want ~= nil, row.path .. " has a default no sentence can carry")
            local at = tip:find("Default: ", 1, true)
            assertTrue(at ~= nil, row.path .. " does not say its default")
            assertEqual(tip:sub(at, at + #want - 1), want, row.path .. "'s default sentence")
            assertTrue(tip:find("Default: ", at + 1, true) == nil, row.path .. " says its default twice")
            said = said + 1
        end
    end
    assertTrue(said >= 150, "only " .. said .. " rows were checked")
end)

test("Words: only a fixed sentence follows a default", function()
    -- options-ui-§32's order: the words, the default, then the tails and nothing else.
    -- red under: appending a tail to `desc` before the stamp is taken.
    local inst = T.load()
    local TAILS = { "Needs ", "Multiplied by ", "Per-statistic colors are set on ", "Not read while " }
    for _, row in ipairs(drawnRows(inst.NS)) do
        local tip = tipOf(inst, row) or ""
        local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
        local want = lib.__defaultSentence(row)
        local at = want and tip:find(want, 1, true)
        local rest = at and tip:sub(at + #want + 1) or ""
        if rest ~= "" then
            local known = false
            for _, tail in ipairs(TAILS) do known = known or rest:sub(1, #tail) == tail end
            assertTrue(known, row.path .. " goes on after its default with: " .. rest)
        end
    end
end)

test("Words: a Quick style broadcast and the window's name say no default", function()
    -- A broadcast holds the last value sent, and every window is created with a name of its own, so a
    -- default there would be untrue. red under: stamping every row alike.
    local inst = T.load()
    local L = inst.NS.L
    for _, row in ipairs(drawnRows(inst.NS)) do
        if row.type ~= "color" and mayOmitDefault(L, row) then
            assertTrue((tipOf(inst, row) or ""):find("Default: ", 1, true) == nil, row.path)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- The rows a setting governs (options-ui-§21: grayed, and said so)
-- ---------------------------------------------------------------------------

--- Whether `row` is gray now, read the way the panel reads `disabledIf`: a path or a predicate.
local function gray(NS, row)
    if type(row.disabledIf) == "string" then return NS.GetSetting(row.disabledIf) == true end
    return type(row.disabledIf) == "function" and row.disabledIf(row) == true
end

--- Each path is live while `parent` holds `on` and gray while it holds `off`, and ends on `tail`.
local function assertGoverned(inst, paths, parent, on, off, tail)
    local NS = inst.NS
    for _, path in ipairs(paths) do
        local row = NS.FindSchemaRow(path)
        assertTrue(NS.SetByPath(parent, on) ~= false, parent)
        assertEqual(gray(NS, row), false, path .. " is gray while " .. parent .. " is " .. tostring(on))
        assertTrue(NS.SetByPath(parent, off) ~= false, parent)
        assertEqual(gray(NS, row), true, path .. " is live while " .. parent .. " is " .. tostring(off))
        if tail then
            local tip = tipOf(inst, row)
            assertEqual(tip:sub(-#tail), tail, path .. "'s last sentence")
        end
    end
end

test("Governed: Tooltip > General's rows need Show tooltips", function()
    -- D-1. red under: a row without its `disabledIf`, or without the sentence.
    assertGoverned(T.load(), { "window.tooltip.anchor", "window.tooltip.scale", "window.tooltip.offsetX",
        "window.tooltip.offsetY", "window.tooltip.hideInCombat" }, "window.tooltip.show", true, false,
        " Needs Show tooltips.")
end)
