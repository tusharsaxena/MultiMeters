-- tests/test_fade.lua — the window fade (LibKa0s#98, LibKa0s v1.134.0's WidgetsFade).
--
-- Every window and HUD display this addon builds fades in on show and out on hide, through the
-- library's one fader, at the durations the General page's Window tab sets (`general.fade`,
-- `general.fadeIn`, `general.fadeOut`; Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER,
-- calls C1-C5, C8). The routed families: each meter window, the Insights window and the Export modal.
-- A toggle reads the LOGICAL state (false from the start of a fade-out), so a second press during a
-- fade-out reverses it (C5). The meter window states its opacity (Window opacity times Master
-- opacity) as the resting alpha, so a fade ends where the setting says.
--
-- The kit runs every fade instantly (LIBKA0S_FADE_MODE, kit revision 76), so every other suite
-- asserts end states unchanged. These cases switch the fader to "live" and drive it with
-- W.FadeStep, then put the mode back with an explicit W.FadeMode(nil). The last three (TS-28,
-- docs/test-sim/2026-12-16/) pin the fade on test mode's edges and on a simulated context edge.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function near(a, b) return type(a) == "number" and math.abs(a - b) < 1e-6 end

local function widgets(inst) return inst.mocks.LibStub("LibKa0s-Widgets-1.0", true) end

--- Run `fn(W)` with the fader live, and always put the mode back.
local function live(inst, fn)
    local W = widgets(inst)
    W.FadeMode("live")
    local ok, err = pcall(fn, W)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end

--- A loaded instance and ONE meter window, shown and settled, at Window opacity 0.8 under a Master
--- opacity of 0.5: its resting alpha is 0.4.
local function windowScene()
    local inst = T.load()
    local NS = inst.NS
    NS.db.profile.master.alpha = 0.5
    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked = true
    cfg.frame.alpha  = 0.8
    cfg.visibility   = { dungeon = true, raid = true, arena = true, battleground = true, world = true,
                         hideWhenSolo = false, hideInVehicle = false }
    local window = NS.Window.New(cfg)
    window:ApplyConfig()
    window:Show()
    return inst, window, cfg
end

-- ---------------------------------------------------------------------------
-- The Window tab
-- ---------------------------------------------------------------------------

test("Fade: General > Window holds the library's three fade rows, on, 0.2 s and 0.2 s", function()
    -- red under: no FadeRows on the General page, or rows under another tab or path.
    local inst = T.load()
    local NS, L = inst.NS, inst.NS.L
    local want = { ["general.fade"] = true, ["general.fadeIn"] = 0.2, ["general.fadeOut"] = 0.2 }
    local seen = 0
    for _, row in ipairs(NS.Schema) do
        if want[row.path] ~= nil then
            seen = seen + 1
            assertEqual(row.page, "general", row.path)
            assertEqual(row.group, L["Window"], row.path)
            assertEqual(row.default, want[row.path], row.path)
            if row.type == "number" then
                assertEqual(row.min, 0, row.path)
                assertEqual(row.max, 1, row.path)
                assertEqual(row.step, 0.05, row.path)
            end
        end
    end
    assertEqual(seen, 3, "the three fade rows")
    assertEqual(NS.db.profile.general.fade, true)
    assertEqual(NS.db.profile.general.fadeIn, 0.2)
    assertEqual(NS.db.profile.general.fadeOut, 0.2)
end)

-- RV-MM (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row.
test("Window tab: Tool window scale is the fourth row, 0.5 to 2, default 1, no unit", function()
    -- red under: FadeRows without `toolScale`, a profile default without the key, or the loop
    -- in settings/Schema_General.lua stamping the fades' "%.2fs" on a factor.
    local inst = T.load()
    local NS, L = inst.NS, inst.NS.L
    local rows = {}
    for _, row in ipairs(NS.Schema) do
        if row.page == "general" and row.group == L["Window"] then rows[#rows + 1] = row end
    end
    assertEqual(#rows, 5, "the library's four, then Insights window scale")
    assertEqual(rows[5].path, "insights.scale")
    local row = rows[4]
    assertEqual(row.path, "general.toolScale")
    assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1)
    assertEqual(row.min, 0.5)
    assertEqual(row.max, 2)
    assertEqual(row.step, 0.05)
    assertEqual(row.fmt, "%.2f", "a factor, no unit")
    assertEqual(rows[3].fmt, "%.2fs", "the fades keep their seconds")
    assertTrue(row.disabledIf == nil, "the fade switch does not dim it")
    assertTrue(row.composed == true)
    assertEqual(NS.db.profile.general.toolScale, 1, "stored in the profile")
    assertFalse(NS.SetByPath("general.toolScale", 3) == true, "out of range is refused")
    assertTrue(NS.SetByPath("general.toolScale", 1.5))
    assertEqual(widgets(inst).ToolScale(NS.FADE_OWNER), 1.5, "the fade source answers it")
end)

test("Window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange in place of the library's (the console keeps its size until reopened).
    local NS = T.load().NS
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    assertTrue(NS.SetByPath("general.toolScale", 1.5))
    assertEqual(#got, 1, "resized while open")
    assertTrue(near(got[1], 1.5), "the new scale")
    assertTrue(NS.SetByPath("general.toolScale", 1))
    assertEqual(#got, 2, "and back")
    assertTrue(near(got[2], 1), "the default")
end)

-- R2-MM (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/Schema_General.lua
-- names. This addon opens six of the library's seven, and its Master controls hold a Master scale row.
test("Window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` or a TOOL_SCALE_TIP of this addon's own, a window this addon cannot
    -- open named, one it opens left out, or masterScale left out.
    local byPath = {}
    for _, row in ipairs(T.load().NS.Schema) do byPath[row.path] = row end
    local tip = byPath["general.toolScale"].desc
    for word, here in pairs({ ["debug console"] = true, copy = true, export = true, simulator = true,
        performance = true, ["skin picker"] = true, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(byPath["master.scale"].label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, export, simulator, performance and skin picker " ..
        "windows. Separate from Master scale.")
end)

-- LibKa0s#168: the library adds "Default: <value>." to a composed row's tooltip at the hover, right
-- after the words the row's stamp (`defaultAfter`) holds.
test("Window tab: a composed row's tooltip says its default once, a re-dressed one too", function()
    -- red under: dress() in settings/Schema_Compose.lua writing a `desc` and leaving the library's own
    -- words in the stamp, so the sentence finds no place.
    local inst = T.load()
    local H, tip = inst.NS.Helpers, inst.mocks.GameTooltip
    local ctx = H.CreatePanel("MMDefaultLinePanel", "Default line", {})
    local byPath = {}
    for _, row in ipairs(inst.NS.Schema) do byPath[row.path] = row end
    local group = inst.mocks.LibStub("AceGUI-3.0")
    local function hover(path)
        local w, said = H.RenderField(ctx, byPath[path], group:Create("SimpleGroup"), 0.5), nil
        local saved = rawget(tip, "AddLine")
        rawset(tip, "AddLine", function(_, text) said = said or text end)
        w:__fire("OnEnter")
        rawset(tip, "AddLine", saved)
        return tostring(said)
    end
    for path, want in pairs({
        ["general.fadeIn"] = "Default: 0.2 seconds.",
        ["general.toolScale"] = "Default: 1.",
        ["window.bars.alpha"] = "Default: 100%.",
        ["window.bars.border"] = "Default: ",
        ["window.bars.borderThickness"] = "Default: ",
        ["window.columnHeader.size"] = "Default: 11.",
        ["window.columnHeader.outline"] = "Default: ",
    }) do
        local said = hover(path)
        local _, n = said:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. said)
        assertTrue(said:find(want, 1, true) ~= nil, path .. ": " .. said)
    end
end)

test("Fade: the library reads this profile's three keys, live, through NS.RegisterFade", function()
    -- red under: no W.RegisterFade call in OnInitialize (the fader keeps the library defaults, so a
    -- write here would not reach it), or one registered under another owner than the folder name.
    local inst = T.load()
    local NS = inst.NS
    local W = widgets(inst)
    assertTrue(NS.SetByPath("general.fadeIn", 0.5))
    assertTrue(NS.SetByPath("general.fadeOut", 0.35))
    local on, fin, fout = W.FadeConfig(NS.FADE_OWNER)
    assertEqual(on, true)
    assertTrue(near(fin, 0.5), "fade-in " .. tostring(fin))
    assertTrue(near(fout, 0.35), "fade-out " .. tostring(fout))
    assertTrue(NS.SetByPath("general.fade", false))
    assertEqual((W.FadeConfig(NS.FADE_OWNER)), false, "the switch reaches the fader")
end)

-- ---------------------------------------------------------------------------
-- The meter window
-- ---------------------------------------------------------------------------

test("Fade: a meter window fades in on show, to its opacity setting", function()
    -- red under: a plain frame:Show() in WindowProto:Show (no fade), or an ApplyConfig SetAlpha
    -- the fader is not told about (the fade would end at 1, not at Window x Master opacity).
    local inst, window = windowScene()
    local frame = window.frame
    assertTrue(near(frame:GetAlpha(), 0.4), "settled at 0.8 x 0.5")
    window:Hide("closed")
    assertFalse(frame:IsShown())
    live(inst, function(W)
        assertTrue(window:Show())
        assertTrue(frame:IsShown(), "the frame is shown at once")
        assertEqual(W.FadeIsFading(frame), "in")
        assertTrue(near(frame:GetAlpha(), 0), "from transparent")
        assertTrue(window:IsShown(), "logically shown while fading in")
        W.FadeStep(0.1)
        assertTrue(frame:GetAlpha() > 0 and frame:GetAlpha() < 0.4, "half way")
        W.FadeStep(1)
        assertEqual(W.FadeIsFading(frame), nil)
        assertTrue(near(frame:GetAlpha(), 0.4), "ends at the resting alpha, got " .. tostring(frame:GetAlpha()))
    end)
end)

test("Fade: a meter window fades out on hide; logically hidden at once, its rows released at the real hide", function()
    -- red under: a plain frame:Hide() in WindowProto:Hide, an IsShown that reads the frame, or rows
    -- released before the fade-out ends (an empty window fading out).
    local inst, window = windowScene()
    local frame = window.frame
    window.pool.active[1] = window.pool.active[1] or { Release = function() end, Hide = function() end }
    live(inst, function(W)
        window:Hide("closed")
        assertFalse(window:IsShown(), "logically hidden from the start of the fade-out")
        assertTrue(frame:IsShown(), "still on screen while it fades")
        assertEqual(W.FadeIsFading(frame), "out")
        assertTrue(#window.pool.active > 0, "the rows stay while it fades")
        W.FadeStep(1)
        assertFalse(frame:IsShown(), "the real Hide at the end")
        assertEqual(#window.pool.active, 0, "the rows released at the real hide")
        assertTrue(near(frame:GetAlpha(), 0.4), "the resting alpha put back on the hidden frame")
    end)
end)

test("Fade: a meter window shown again during its fade-out reverses it, never hiding", function()
    -- red under: a Show that tests frame:IsShown() (it would answer true and leave the fade-out
    -- running to its Hide), or a Show that restarts from 0.
    local inst, window = windowScene()
    local frame = window.frame
    live(inst, function(W)
        window:Hide("toggled")
        W.FadeStep(0.1)
        local mid = frame:GetAlpha()
        assertTrue(mid > 0 and mid < 0.4, "half way out")
        window:Show()
        assertEqual(W.FadeIsFading(frame), "in", "reversed")
        assertTrue(near(frame:GetAlpha(), mid), "from the alpha it had")
        W.FadeStep(1)
        assertTrue(frame:IsShown(), "never hidden")
        assertTrue(near(frame:GetAlpha(), 0.4))
    end)
end)

test("Fade: /mm toggle during a fade-out reverses it (the toggle reads the logical state)", function()
    -- red under: WindowManager reading frame:IsShown(), which stays true until the real Hide, so a
    -- second toggle would re-hide a window already fading out.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local WM = NS.WindowManager
    local win = WM.All()[1]
    assertTrue(win ~= nil, "a managed window")
    win:Show()
    local frame = win.frame
    live(inst, function(W)
        assertTrue(WM:Toggle())
        assertEqual(W.FadeIsFading(frame), "out")
        assertFalse(WM:AnyShown(), "a window fading out is not shown")
        assertTrue(WM:Toggle())
        assertEqual(W.FadeIsFading(frame), "in", "the second press reversed the fade-out")
        W.FadeStep(1)
        assertTrue(frame:IsShown())
        assertTrue(win:IsShown())
    end)
end)

test("Fade: 0 s is instant, and the fade switched off shows and hides at once", function()
    -- red under: the window ignoring the owner's config (the library defaults would still fade).
    local inst, window = windowScene()
    local NS, frame = inst.NS, window.frame
    live(inst, function(W)
        assertTrue(NS.SetByPath("general.fadeOut", 0))
        window:Hide("closed")
        assertFalse(frame:IsShown(), "0 s out hides at once")
        assertEqual(W.FadeIsFading(frame), nil)
        assertTrue(NS.SetByPath("general.fade", false))
        window:Show()
        assertTrue(frame:IsShown())
        assertEqual(W.FadeIsFading(frame), nil, "off: no fade-in")
        assertTrue(near(frame:GetAlpha(), 0.4), "at the resting alpha at once")
    end)
end)

test("Fade: an opacity change while shown moves the resting alpha", function()
    -- red under: a bare SetAlpha the fader is not told about (the next fade would end at the old
    -- opacity).
    local inst, window, cfg = windowScene()
    local frame = window.frame
    cfg.frame.alpha = 0.6
    window:ApplyConfig()
    assertTrue(near(frame:GetAlpha(), 0.3), "0.6 x 0.5 at once")
    live(inst, function(W)
        window:Hide("closed")
        W.FadeStep(1)
        window:Show()
        W.FadeStep(1)
        assertTrue(near(frame:GetAlpha(), 0.3), "the next fade ends at the new opacity")
    end)
end)

-- ---------------------------------------------------------------------------
-- The Insights window
-- ---------------------------------------------------------------------------

test("Fade: the Insights window fades in on open and out on hide, its IsShown logical", function()
    -- red under: a plain f:Show() in View.Open or frame:Hide() in View.Hide, or a View.IsShown
    -- that reads the frame.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local View = NS.InsightsView
    live(inst, function(W)
        local f = View.Open(NS.Database.GetWindows()[1])
        assertTrue(f ~= nil, "Insights opened")
        assertEqual(W.FadeIsFading(f), "in")
        assertTrue(View.IsShown())
        W.FadeStep(1)
        assertTrue(near(f:GetAlpha(), 1))
        View.Hide()
        assertFalse(View.IsShown(), "logically hidden while it fades out")
        assertTrue(f:IsShown())
        assertEqual(W.FadeIsFading(f), "out")
        View.Open()
        assertEqual(W.FadeIsFading(f), "in", "an open during the fade-out reverses it")
        W.FadeStep(1)
        assertTrue(f:IsShown())
        View.Hide()
        W.FadeStep(1)
        assertFalse(f:IsShown(), "hidden at the end of the fade-out")
    end)
end)

-- ---------------------------------------------------------------------------
-- The Export modal
-- ---------------------------------------------------------------------------

test("Fade: the Export modal fades in on open and out from its close mark", function()
    -- red under: a plain frame:Show() in Export.Open, or a close mark that hides at once.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    live(inst, function(W)
        local modal = NS.Export.Open({})
        assertTrue(modal ~= nil, "the modal opened")
        assertEqual(W.FadeIsFading(modal), "in")
        W.FadeStep(1)
        assertTrue(near(modal:GetAlpha(), 1))
        modal.closeButton:_run("OnClick")
        assertTrue(modal:IsShown(), "still on screen while it fades")
        assertEqual(W.FadeIsFading(modal), "out")
        assertFalse(NS.FadeShown(modal))
        NS.Export.Open({})
        assertEqual(W.FadeIsFading(modal), "in", "reopened during the fade-out: reversed")
        W.FadeStep(1)
        modal.closeButton:_run("OnClick")
        W.FadeStep(1)
        assertFalse(modal:IsShown())
    end)
end)

-- ---------------------------------------------------------------------------
-- Test mode's and a session's edges (TS-28, docs/test-sim/2026-12-16/)
-- ---------------------------------------------------------------------------
--
-- preview-mode's fade bullet covers a display a test or sim mode, or a visibility rule, starts or
-- ends. Test mode shows a rule-hidden window through RefreshVisibility, and the contexts scenario's
-- zone steps move a window through its own context rules; these cases pin that both edges fade,
-- with the fader live, rather than showing or hiding the frame outright.

--- The managed window's resting alpha: Window opacity times Master opacity.
local function restOf(NS)
    local cfg = NS.Database.GetWindows()[1]
    return (cfg.frame.alpha or 1) * (NS.db.profile.master.alpha or 1)
end

test("Fade: test mode fades a Never-hidden window in, and combat ending it fades the window out", function()
    -- TS-28. red under: a TEST_MODE_CHANGED handler or an applyTestMode that calls frame:Show() or
    -- frame:Hide() directly (no fade started; the frame jumps to its resting alpha or vanishes).
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local WM = NS.WindowManager
    assertTrue(NS.SetByPath("master.visibility", "never"))
    local win = WM.All()[1]
    win:RefreshVisibility()
    assertFalse(win:IsShown(), "General visibility Never hides the window")
    local frame = win.frame
    local rest = restOf(NS)
    live(inst, function(W)
        assertTrue(WM:SetTestMode(true))
        assertTrue(win:IsShown(), "test mode shows a window Never hides")
        assertEqual(W.FadeIsFading(frame), "in", "test mode's show is a fade-in")
        assertTrue(frame:GetAlpha() < rest, "from below the resting alpha")
        W.FadeStep(1)
        assertEqual(W.FadeIsFading(frame), nil)
        assertTrue(near(frame:GetAlpha(), rest), "settled at the resting alpha, got " .. tostring(frame:GetAlpha()))

        inst.mocks.__fireEvent("PLAYER_REGEN_DISABLED")       -- combat ends test mode
        assertFalse(NS.State.testMode, "combat ended test mode")
        assertFalse(win:IsShown(), "logically hidden from the start of the fade-out")
        assertTrue(frame:IsShown(), "still on screen while it fades")
        assertEqual(W.FadeIsFading(frame), "out", "combat's end of test mode is a fade-out")
        W.FadeStep(1)
        assertFalse(frame:IsShown(), "hidden at the end of the fade-out")
    end)
    inst.mocks.__fireEvent("PLAYER_REGEN_ENABLED")
end)

test("Fade: leaving test mode by hand under Never keeps the window up, reversing the fade-out at once", function()
    -- TS-28. The manual turn-off's Show (leaving test mode is not closing the window) reverses the
    -- fade-out the TEST_MODE_CHANGED re-check starts, so the window never leaves the screen.
    -- red under: an applyTestMode Show that calls frame:Show() past the fader (the fade-out would
    -- run on to its Hide), or a turn-off with no Show.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local WM = NS.WindowManager
    assertTrue(NS.SetByPath("master.visibility", "never"))
    local win = WM.All()[1]
    win:RefreshVisibility()
    local frame = win.frame
    live(inst, function(W)
        assertTrue(WM:SetTestMode(true))
        W.FadeStep(1)
        assertTrue(WM:SetTestMode(false))
        assertTrue(win:IsShown(), "logically shown after the turn-off")
        assertTrue(W.FadeIsFading(frame) ~= "out", "no fade-out left running")
        W.FadeStep(1)
        assertTrue(frame:IsShown(), "never hidden")
        assertTrue(near(frame:GetAlpha(), restOf(NS)), "at the resting alpha")
    end)
end)

test("Fade: the contexts scenario fades a window out on its arena step and back in on the next", function()
    -- TS-28, SIM-19 and WIN-67's simulated half. red under: a session resync or a zone re-check that
    -- calls frame:Show() or frame:Hide() directly (no fade on a simulated context edge).
    local inst = T.load{ enable = true }
    local NS = inst.NS
    assertTrue(NS.SetByPath("window.visibility.arena", false, 1))
    local win = NS.WindowManager.All()[1]
    win:RefreshVisibility()
    assertTrue(win:IsShown(), "the fixture needs the window shown")
    local frame = win.frame
    local rest = restOf(NS)
    live(inst, function(W)
        assertTrue(NS.Sim:Start{ scenario = "contexts", seed = 7 }, "the contexts start was refused")
        for i = 1, 3 do                                    -- world, dungeon, raid: shown throughout
            assertTrue(NS.Sim:Step() ~= nil, "step " .. i .. " did not play")
            W.FadeStep(1)
            assertTrue(win:IsShown(), "shown on step " .. i)
        end
        assertTrue(NS.Sim:Step() ~= nil, "the arena step did not play")
        assertFalse(win:IsShown(), "logically hidden on the arena step")
        assertEqual(W.FadeIsFading(frame), "out", "the arena step fades the window out")
        assertTrue(frame:IsShown(), "still on screen while it fades")
        W.FadeStep(1)
        assertFalse(frame:IsShown(), "hidden at the end of the fade-out")
        assertTrue(NS.Sim:Step() ~= nil, "the battleground step did not play")
        assertTrue(win:IsShown(), "shown again on the next step")
        assertEqual(W.FadeIsFading(frame), "in", "the next step fades it back in")
        W.FadeStep(1)
        assertTrue(near(frame:GetAlpha(), rest), "settled at the resting alpha")
        NS.Sim:Stop()
    end)
    if NS.Sim:IsActive() then NS.Sim:Stop() end
end)
