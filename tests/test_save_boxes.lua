-- tests/test_save_boxes.lua
--
-- The Windows page's name box is a save box (options-ui-§36, standalone-windows "Typed text is saved on
-- Enter or Save, and the box shows whether it is"; Ka0sAddonsCommonTasks docs/2026-12-31-SAVE_BOXES). It
-- is the one text box this addon makes. Every case drives the real page of a fresh instance through
-- tests/save_box_bench.lua, whose edit boxes behave as the client's.

local T = _G.MULTIMETERS_TEST
local test = T.test
local assertEqual, assertTrue, assertFalse = T.assertEqual, T.assertTrue, T.assertFalse

--- Run `body(P)` on a fresh instance's Windows page, on General, with two windows, Alpha picked and Beta.
local function onPage(body)
    local inst = T.load{}
    local NS = inst.NS
    local B = dofile((T.root or ".") .. "/tests/save_box_bench.lua")(inst.mocks)
    B.run(function()
        local M, H, list = NS.WindowManager, NS.Helpers, NS.Database.GetWindows
        assertTrue(M:Rename(list()[1].id, "Alpha"))
        assertTrue(M:Create("Beta"))
        local P = { NS = NS, B = B, M = M, H = H, one = list()[1].id, two = list()[2].id, mocks = inst.mocks }

        --- The name stored for window `id`.
        function P.stored(id) return NS.Database.FindWindow(id).name end

        --- The name box on screen now.
        function P.box()
            local made = inst.mocks.LibStub("AceGUI-3.0", true).__created
            for i = #made, 1, -1 do
                local w = made[i]
                if w.type == "EditBox" and w.labelText == NS.L["Window name"] and not w.__released then return w end
            end
            error("the page drew no name box", 2)
        end

        function P.state() return H.SaveBoxState(P.box()) end

        --- Point the page at window `id`, as the band's picker does.
        function P.pick(id)
            NS.State.SetActiveWindow(id)
            NS.RefreshOptionsPanel()
        end

        --- Close the settings window and open it again.
        function P.reopen()
            local panel = H.__panelFor("windows").panel
            panel:Hide()
            panel:Show()
        end

        NS.State.SetActiveWindow(P.one)
        P.reopen()
        body(P)
    end)
end

test("Window name: typing, leaving and a page redraw store nothing and keep the text", function()
    -- red under: a box that stores on leaving, or a redraw that reads the registry over unsaved text.
    onPage(function(P)
        local B, w = P.B, P.box()
        assertEqual(w:GetText(), "Alpha")
        assertEqual(P.state(), "saved")
        assertFalse(B.edge(w))
        B.type(w, "Omega")
        assertEqual(P.state(), "unsaved")
        assertTrue(B.edge(w), "no edge on unsaved text")
        assertEqual(B.word(w), "Save")
        B.leave(w)
        P.reopen()
        assertTrue(P.box() == w, "closing the window rebuilt the box")
        assertEqual(P.state(), "unsaved")
        assertEqual(P.stored(P.one), "Alpha")
        P.NS.RefreshOptionsPanel()
        local again = P.box()
        assertTrue(again ~= w, "the redraw kept the widget, so the case proves nothing")
        assertEqual(again:GetText(), "Omega")
        assertEqual(P.state(), "unsaved")
        assertEqual(P.stored(P.one), "Alpha")
    end)
end)

test("Window name: another rail entry and back keeps the unsaved text", function()
    onPage(function(P)
        P.B.type(P.box(), "Omega")
        assertTrue(P.H.SelectSection("frame"))
        assertTrue(P.H.SelectSection("windows"))
        assertEqual(P.box():GetText(), "Omega")
        assertEqual(P.state(), "unsaved")
        assertEqual(P.stored(P.one), "Alpha")
    end)
end)

test("Window name: Enter stores the trimmed name, and so does the Save button", function()
    onPage(function(P)
        local B = P.B
        B.type(P.box(), "  Omega ")
        B.press(P.box(), "Enter")
        local w = P.box()                             -- a rename draws the page again
        assertEqual(P.stored(P.one), "Omega")
        assertEqual(w:GetText(), "Omega")
        assertEqual(P.state(), "justSaved")
        assertEqual(B.word(w), "Saved")
        assertTrue(B.edge(w))
        B.wait()
        assertEqual(P.state(), "saved")
        assertEqual(B.word(w), "Saved")
        assertFalse(B.edge(w))
        B.type(w, "Raid")
        B.click(w)
        assertEqual(P.stored(P.one), "Raid")
        assertEqual(P.state(), "justSaved")
    end)
end)

test("Window name: Escape puts the stored name back and lets go of the keys", function()
    onPage(function(P)
        local w = P.box()
        P.B.type(w, "Omega")
        P.B.press(w, "Escape")
        assertEqual(w:GetText(), "Alpha")
        assertEqual(P.state(), "saved")
        assertFalse(w.editbox:HasFocus())
        assertEqual(P.stored(P.one), "Alpha")
    end)
end)

test("Window name: unsaved text stays with its window, and saving after a switch renames that window", function()
    -- red under: no draftKey, or one that does not name the window.
    onPage(function(P)
        P.B.type(P.box(), "Omega")
        P.pick(P.two)
        assertEqual(P.box():GetText(), "Beta")
        assertEqual(P.state(), "saved")
        P.pick(P.one)
        assertEqual(P.box():GetText(), "Omega")
        assertEqual(P.state(), "unsaved")
        P.B.press(P.box(), "Enter")
        assertEqual(P.stored(P.one), "Omega")
        assertEqual(P.stored(P.two), "Beta")
    end)
end)

test("Window name: a rename from elsewhere shows at once, or waits under unsaved text", function()
    -- red under: no refresher on the box, or one that calls SetText.
    onPage(function(P)
        assertTrue(P.NS.SetByPath("window.name", "Gamma"))   -- `/mm set window.name`: refreshed in place
        assertEqual(P.box():GetText(), "Gamma")
        assertEqual(P.state(), "saved")
        P.B.type(P.box(), "typed")
        assertTrue(P.NS.SetByPath("window.name", "Delta"))
        assertEqual(P.box():GetText(), "typed")
        assertEqual(P.state(), "unsaved")
        P.B.press(P.box(), "Escape")
        assertEqual(P.box():GetText(), "Delta")
    end)
end)

test("Window name: an empty name is refused, said in chat, and stays in the box unsaved", function()
    -- red under: a refusal nobody hears of, or one the box takes for a save.
    onPage(function(P)
        local w, from = P.box(), #P.mocks.__chat
        P.B.type(w, "")
        P.B.press(w, "Enter")
        assertEqual(w:GetText(), "")
        assertEqual(P.state(), "unsaved")
        assertEqual(P.stored(P.one), "Alpha")
        assertEqual(#P.mocks.__chat, from + 1)
        assertTrue(P.mocks.__chat[from + 1]:find(P.NS.L["A window name cannot be empty."], 1, true) ~= nil,
            P.mocks.__chat[from + 1])
    end)
end)

test("Window name: a name another window has is stored numbered, and the box shows the stored one", function()
    onPage(function(P)
        P.B.type(P.box(), "Beta")
        P.B.press(P.box(), "Enter")
        assertEqual(P.stored(P.one), "Beta 2")
        assertEqual(P.box():GetText(), "Beta 2")
        assertEqual(P.state(), "justSaved")
    end)
end)

test("Window name: a save under the combat lock is refused, and the text stays unsaved", function()
    onPage(function(P)
        local w = P.box()
        P.B.type(w, "Omega")
        P.mocks.__restricted = true
        P.B.click(w)
        assertEqual(P.stored(P.one), "Alpha")
        assertEqual(w:GetText(), "Omega")
        assertEqual(P.state(), "unsaved")
    end)
end)

test("Window name: a profile switch drops the unsaved text, there and back", function()
    -- red under: no DropSaveDrafts. Each profile has a window 1, so the draft's key is the same in both.
    onPage(function(P)
        local db = P.NS.db
        local before = db:GetCurrentProfile()
        local function switch(key)
            -- The kit's AceDB raises on the method-name callback form; see tests/test_database.lua.
            if not pcall(db.SetProfile, db, key) then
                P.NS.Database:OnProfileChanged("OnProfileChanged", db, key)
            end
            P.NS.RefreshOptionsPanel()
        end
        P.B.type(P.box(), "Omega")
        switch("Raid")
        assertEqual(P.NS.State.activeWindowId, P.one, "the other profile opened on another window")
        assertEqual(P.box():GetText(), P.stored(P.one))
        assertEqual(P.state(), "saved")
        switch(before)
        assertEqual(P.box():GetText(), "Alpha")
        assertEqual(P.state(), "saved")
    end)
end)

test("Save boxes: every EditBox the settings files make is handed to the library's save box", function()
    -- red under: a new hand-made box whose OnEnterPressed the addon sets itself (anti-pattern #151).
    local toc = assert(io.open((T.root or ".") .. "/MultiMeters.toc", "r"))
    local files = toc:read("*a")
    toc:close()
    local made, saved = 0, 0
    for name in files:gmatch("settings\\([%w_]+%.lua)") do
        local f = assert(io.open((T.root or ".") .. "/settings/" .. name, "r"))
        local body = f:read("*a")
        f:close()
        made = made + select(2, body:gsub('Create%("EditBox"%)', ""))
        saved = saved + select(2, body:gsub("H%.SaveBox%(", ""))
        assertEqual(body:find('SetCallback("OnEnterPressed"', 1, true), nil, name .. " sets OnEnterPressed itself")
    end
    assertEqual(made, 1, "the settings files make another EditBox: hand it to H.SaveBox and count it here")
    assertEqual(saved, made)
end)
