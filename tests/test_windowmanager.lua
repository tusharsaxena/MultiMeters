-- tests/test_windowmanager.lua — modules/WindowManager.lua: the registry.
--
-- The behavior worth the most here is the DEEP COPY. Two windows sharing one
-- sub-table is the classic profile-aliasing bug, where editing window 2's bar
-- color silently edits window 1's — and it is invisible in every test that only
-- checks the copied VALUES, because a shared table has the right values too. So
-- every copy case below mutates the SOURCE afterwards and asserts the target did
-- not move.

local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil

--- A loaded, ENABLED instance: WindowManager:Init runs on OnEnable, so the
--- registry has a live instance per stored config.
local function loaded()
    local inst = T.load{ enable = true }
    return inst, inst.NS.WindowManager
end

-- ---------------------------------------------------------------------------
-- Publication and lifecycle
-- ---------------------------------------------------------------------------

test("WindowManager is published under the flat name every caller uses", function()
    local inst = T.load()
    -- NewModule writes into AceAddon's registry and NOWHERE else. Without the
    -- explicit assignment, settings/Slash.lua, settings/Frame.lua,
    -- settings/Windows.lua and settings/Schema.lua all find nil and silently do
    -- nothing — the whole window-management surface going quiet with no error.
    assertTrue(inst.NS.WindowManager ~= nil)
    assertTrue(inst.NS.WindowManager == inst.NS:GetModule("WindowManager"))
end)

test("Init builds one live instance per stored config, and is idempotent", function()
    local inst, M = loaded()
    assertEqual(#M.All(), 1)

    local first = M.All()[1]
    M:Init()
    assertTrue(M.All()[1] == first, "a rebuild would be a flicker the player sees")

    -- A profile swap hands over a DIFFERENT table with the same id; the instance
    -- is re-pointed rather than torn down.
    local cfg = inst.NS.Database.GetWindows()[1]
    local replacement = {}
    for k, v in pairs(cfg) do replacement[k] = v end
    inst.NS.Database.GetWindows()[1] = replacement
    M:Init()
    assertTrue(M.All()[1] == first)
    assertTrue(first.config == replacement)
end)

test("All() answers in the registry's order, which is the user's", function()
    local inst, M = loaded()
    M:Create("Raid")
    M:Create("Dungeon")

    local windows = inst.NS.Database.GetWindows()
    local instances = M.All()
    assertEqual(#instances, #windows)
    for i, cfg in ipairs(windows) do
        assertEqual(instances[i].id, cfg.id)
    end
end)

-- ---------------------------------------------------------------------------
-- Resolve
-- ---------------------------------------------------------------------------

test("Resolve takes an id or a name, and folds case on the way in only", function()
    local inst, M = loaded()
    local cfg = inst.NS.Database.GetWindows()[1]
    cfg.name = "Raid Frame"

    assertTrue(M.Resolve(cfg.id) == cfg, "a number is an id")
    assertTrue(M.Resolve("raid frame") == cfg, "a string is a name, matched case-insensitively")
    assertEqual(cfg.name, "Raid Frame", "and stored exactly as the player typed it")
    assertNil(M.Resolve("nothing called this"))
    assertNil(M.Resolve(nil))
end)

test("A window literally named \"2\" wins over the window whose id is 2", function()
    local inst, M = loaded()
    M:Create("second")
    local windows = inst.NS.Database.GetWindows()
    -- The FIRST window is named "2"; the SECOND one has id 2. The two answers
    -- differ, which is the only way to tell the order of the two lookups apart.
    windows[1].name = "2"
    assertEqual(windows[2].id, 2)

    -- A number typed into chat arrives as a string, so the name is tried FIRST
    -- and the id second.
    assertTrue(M.Resolve("2") == windows[1], "a window named \"2\" wins its own name")
    assertTrue(M.Resolve(2) == windows[2], "a real number is still an id")
end)

-- ---------------------------------------------------------------------------
-- Create, rename, duplicate, delete
-- ---------------------------------------------------------------------------

test("Create appends a window with the shipped defaults and a live instance", function()
    local inst, M = loaded()
    assertEqual(M:Create("Raid"), true)

    local windows = inst.NS.Database.GetWindows()
    assertEqual(#windows, 2)
    assertEqual(windows[2].name, "Raid")
    -- The whole catalog, not the default SUBSET: the Columns page has no add
    -- button, so every statistic has to be there already for the player to tick.
    assertEqual(#windows[2].columns, #inst.NS.Constants.STATS)
    assertTrue(M.Get("Raid") ~= nil, "and an instance stands behind it")
    assertEqual(M.Get("Raid").id, windows[2].id)
end)

test("Ids are monotonic and never reused", function()
    local inst, M = loaded()
    M:Create("A")
    local idA = M.Resolve("A").id
    M:Delete("A")
    M:Create("B")
    -- A reused id would let a new window inherit the settings panel's
    -- active-window pointer and every window-relative schema path aimed at it.
    assertFalse(M.Resolve("B").id == idA)
    assertTrue(inst.NS.db.profile.nextWindowId > idA)
end)

test("A duplicate name is disambiguated rather than refused", function()
    local _, M = loaded()
    M:Create("Raid")
    M:Create("Raid")
    M:Create("Raid")
    assertTrue(M.Resolve("Raid") ~= nil)
    assertTrue(M.Resolve("Raid 2") ~= nil)
    assertTrue(M.Resolve("Raid 3") ~= nil)
end)

test("A window created with no name is numbered off how many windows exist", function()
    -- The seeded window is "Multi Meters #1", so the next one is #2 — the
    -- number the picker shows, not the id.
    -- red under: naming off NextWindowId, or off the template's bare name.
    local inst, M = loaded()
    assertEqual(inst.NS.Database.GetWindows()[1].name, "Multi Meters #1")

    assertEqual(M:Create(), true)
    assertEqual(M:Create(""), true, "a bare `/mm window new` arrives as an empty tail")
    local windows = inst.NS.Database.GetWindows()
    assertEqual(windows[2].name, "Multi Meters #2")
    assertEqual(windows[3].name, "Multi Meters #3")
end)

test("The default number counts windows rather than climbing with deleted ids", function()
    -- Ids are minted monotonically and never reused. Counting instead is what
    -- keeps a player who makes and deletes a few windows off "Multi Meters #7"
    -- for their second window.
    local inst, M = loaded()
    M:Create()
    M:Delete("Multi Meters #2")
    M:Create()
    local windows = inst.NS.Database.GetWindows()
    assertEqual(#windows, 2)
    assertEqual(windows[2].name, "Multi Meters #2")
    assertTrue(windows[2].id > 2, "and the id did move on, which is the point")
end)

test("The default name steps past a name the player has already taken", function()
    local inst, M = loaded()
    inst.NS.Database.GetWindows()[1].name = "Multi Meters #2"
    M:Create()
    assertEqual(inst.NS.Database.GetWindows()[2].name, "Multi Meters #3")
end)

test("Rename stores the new name and refuses an empty one", function()
    local inst, M = loaded()
    local cfg = inst.NS.Database.GetWindows()[1]

    assertEqual(M:Rename(cfg.id, "  Mythic+  "), true)
    assertEqual(cfg.name, "Mythic+", "trimmed, but otherwise exactly as typed")

    assertEqual(M:Rename(cfg.id, "   "), false)
    assertEqual(cfg.name, "Mythic+")
    assertEqual(M:Rename("no such window", "x"), false)
end)

test("Duplicate deep-copies the source and offsets the copy", function()
    local inst, M = loaded()
    local src = inst.NS.Database.GetWindows()[1]
    src.bars.colorMode  = "stat"
    src.frame.position  = { point = "CENTER", relativePoint = "CENTER", x = 10, y = 20 }
    src.columns = { { stat = "DamageDone", width = 90, showBar = true } }

    assertEqual(M:Duplicate(src.id), true)
    local copy = inst.NS.Database.GetWindows()[2]

    assertFalse(copy.id == src.id)
    assertFalse(copy.name == src.name)
    assertEqual(copy.bars.colorMode, "stat")
    -- A duplicate that lands exactly on top of its original looks like nothing
    -- happened.
    assertEqual(copy.frame.position.x, 34)
    assertEqual(copy.frame.position.y, -4)

    -- The aliasing check: mutate the source and watch the copy stay put.
    src.bars.colorMode = "role"
    src.columns[1].width = 999
    assertEqual(copy.bars.colorMode, "stat")
    assertEqual(copy.columns[1].width, 90)
end)

test("Delete removes the config, destroys the instance and repoints the picker", function()
    local inst, M = loaded()
    M:Create("Second")
    local first = inst.NS.Database.GetWindows()[1]
    inst.NS.State.SetActiveWindow(first.id)

    assertEqual(M:Delete(first.id), true)
    assertEqual(#inst.NS.Database.GetWindows(), 1)
    assertNil(M.Get(first.id))
    -- Leaving the picker pointed at a deleted id would make every row on every
    -- settings page read nil.
    assertFalse(inst.NS.State.activeWindowId == first.id)
end)

test("THE LAST WINDOW IS NOT DELETABLE", function()
    local inst, M = loaded()
    -- An addon whose entire user interface is its windows has nothing left to
    -- be, and no way back short of the settings panel the player just lost their
    -- handle on.
    local ok, err = M:Delete(inst.NS.Database.GetWindows()[1].id)
    assertEqual(ok, false)
    assertEqual(type(err), "string")
    assertEqual(#inst.NS.Database.GetWindows(), 1)
end)

test("An empty registry is re-seeded with a default", function()
    local inst = T.load{ enable = true }
    local windows = inst.NS.Database.GetWindows()
    for i = #windows, 1, -1 do windows[i] = nil end

    -- The safety net behind the refusal above: whenever the registry is found
    -- empty for any other reason, at least one window comes back.
    inst.NS.Database.SeedWindows()
    assertEqual(#inst.NS.Database.GetWindows(), 1)
    inst.NS.WindowManager:Init()
    assertEqual(#inst.NS.WindowManager.All(), 1)
end)

test("Delete answers false for a window that is not there", function()
    local _, M = loaded()
    assertEqual(M:Delete("no such window"), false)
end)

-- ---------------------------------------------------------------------------
-- WINDOWS_CHANGED — the sole sender
-- ---------------------------------------------------------------------------

test("Every registry mutation announces WINDOWS_CHANGED, and nothing else does", function()
    local inst, M = loaded()
    local heard = {}
    local bus = inst.NS.NewBusTarget()
    bus:RegisterMessage(inst.NS.Constants.MSG.WINDOWS_CHANGED,
        function(_, payload) heard[#heard + 1] = payload end)

    M:Create("Raid")
    assertEqual(heard[#heard].action, "created")

    M:Rename("Raid", "Raid2")
    assertEqual(heard[#heard].action, "renamed")

    M:Duplicate("Raid2")
    assertEqual(heard[#heard].action, "created")

    M:CopyFrom("Raid2", inst.NS.Database.GetWindows()[1].id)
    assertEqual(heard[#heard].action, "copied")

    M:Delete("Raid2")
    assertEqual(heard[#heard].action, "deleted")

    M:ResetPositions()
    assertEqual(heard[#heard].action, "reset")

    -- The registry changed SHAPE six times; a plain settings edit inside a
    -- window that already exists is CONFIG_CHANGED and must not appear here.
    assertEqual(#heard, 6)
end)

-- ---------------------------------------------------------------------------
-- CopyFrom
-- ---------------------------------------------------------------------------

--- Two windows, the source carrying a distinctive value in every copyable group.
local function twoWindows()
    local inst, M = loaded()
    M:Create("Target")
    local windows = inst.NS.Database.GetWindows()
    local source, target = windows[1], windows[2]

    source.name              = "Source"
    source.bars.colorMode    = "stat"
    source.rows.height       = 33
    source.text.numberFormat = "full"
    source.visibility.world  = true
    -- The column array in the shape the seam stores ({ stat, enabled }). The
    -- copy goes through the seam's whole-array carve-out, which normalizes, so
    -- the retired { stat, width, showBar } entry this fixture used to carry has
    -- no enabled column and would be refused rather than copied verbatim.
    source.columns           = { { stat = "Deaths", enabled = true } }
    source.frame.position    = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 5, y = -5 }
    target.frame.position    = { point = "CENTER", relativePoint = "CENTER", x = 99, y = 99 }

    return inst, M, source, target
end

test("CopyFrom with no filter copies every group, deeply", function()
    local inst, M, source, target = twoWindows()

    assertEqual(M:CopyFrom(source.id, target.id), true)
    assertEqual(target.bars.colorMode, "stat")
    assertEqual(target.rows.height, 33)
    assertEqual(target.text.numberFormat, "full")
    assertEqual(target.visibility.world, true)
    assertEqual(target.columns[1].stat, "Deaths")
    assertEqual(target.columns[1].enabled, true)

    -- Identity is never copied, or the registry would end up with two windows
    -- claiming to be the same one.
    assertFalse(target.id == source.id)
    assertEqual(target.name, "Target")

    -- Where a window sits is not a setting: a copied `frame` group would drop
    -- the target exactly on top of the source.
    assertEqual(target.frame.position.x, 99)
    assertEqual(target.frame.position.y, 99)

    -- And the aliasing check, on every group that was copied.
    source.bars.colorMode  = "role"
    source.rows.height     = 1
    source.columns[1].enabled = false
    assertEqual(target.bars.colorMode, "stat")
    assertEqual(target.rows.height, 33)
    assertEqual(target.columns[1].enabled, true)
    assertFalse(target.bars == source.bars, "two windows must never share a sub-table")
    assertFalse(target.columns == source.columns)

    assertTrue(inst.NS.WindowManager.Get(target.id).config == target)
end)

test("CopyFrom with ONE group key copies only that group", function()
    local _, M, source, target = twoWindows()
    target.bars.colorMode = "class"
    target.rows.height    = 16

    -- The settings panel's dropdown hands over one bare key, because that is
    -- what its control holds.
    assertEqual(M:CopyFrom(source.id, target.id, "bars"), true)
    assertEqual(target.bars.colorMode, "stat")
    assertEqual(target.rows.height, 16, "everything else is left alone")

    source.bars.colorMode = "role"
    assertEqual(target.bars.colorMode, "stat", "and it is still a deep copy")
end)

test("CopyFrom accepts an array of keys and a set of them", function()
    local _, M, source, target = twoWindows()
    target.bars.colorMode = "class"
    target.rows.height    = 16
    target.text.numberFormat = "abbreviated"

    assertEqual(M:CopyFrom(source.id, target.id, { "bars", "rows" }), true)
    assertEqual(target.bars.colorMode, "stat")
    assertEqual(target.rows.height, 33)
    assertEqual(target.text.numberFormat, "abbreviated")

    assertEqual(M:CopyFrom(source.id, target.id, { text = true, icons = false }), true)
    assertEqual(target.text.numberFormat, "full")
end)

test("CopyFrom drops a group key this build does not know", function()
    local _, M, source, target = twoWindows()
    target.bars.colorMode = "class"

    -- Copying it blindly would put a group into the target that
    -- EnsureWindowShape has no template for and nothing ever reads.
    assertEqual(M:CopyFrom(source.id, target.id, { "somethingelse" }), true)
    assertEqual(target.bars.colorMode, "class", "nothing was copied")
    assertNil(target.somethingelse)
end)

test("CopyFrom refuses a missing source or target, and no-ops onto itself", function()
    local _, M, source = twoWindows()
    assertEqual(M:CopyFrom("nope", source.id), false)
    assertEqual(M:CopyFrom(source.id, "nope"), false)
    assertEqual(M:CopyFrom(source.id, source.id), true, "a self-copy is a no-op, not an error")
end)

test("CopyFrom re-normalizes the target's shape afterwards", function()
    local _, M, source, target = twoWindows()
    source.tooltip = nil            -- a source written by an older build
    assertEqual(M:CopyFrom(source.id, target.id), true)
    -- EnsureWindowShape fills what the copy could not supply, so the target is
    -- never left half-shaped.
    assertEqual(type(target.tooltip), "table")
    assertTrue(target.tooltip.maxSpells ~= nil)
end)

-- ---------------------------------------------------------------------------
-- Bulk operations
-- ---------------------------------------------------------------------------

test("ResetPosition and ResetPositions put windows back in the middle", function()
    local inst, M = loaded()
    M:Create("Second")
    local windows = inst.NS.Database.GetWindows()
    for _, cfg in ipairs(windows) do
        cfg.frame.position = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 40, y = -40 }
    end

    assertEqual(M:ResetPosition(windows[1].id), true)
    assertEqual(windows[1].frame.position.x, 0)
    assertEqual(windows[2].frame.position.x, 40, "one window, not all of them")

    assertEqual(M:ResetPositions(), 2)
    assertEqual(windows[2].frame.position.point, "CENTER")
    assertEqual(windows[2].frame.position.y, 0)
end)

test("ResetPosition defaults to the window the picker is pointed at", function()
    local inst, M = loaded()
    local cfg = inst.NS.Database.GetWindows()[1]
    cfg.frame.position = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 40, y = -40 }
    inst.NS.State.SetActiveWindow(cfg.id)

    assertEqual(M:ResetPosition(), true)
    assertEqual(cfg.frame.position.x, 0)
end)

test("SetLocked flips every window and touches NOTHING else", function()
    -- Locking governs dragging and resizing. It used to also switch test mode on,
    -- which made three controls each do two things: `/mm lock off` silently
    -- turned placeholder data on, and unchecking Test mode did nothing while any
    -- window was unlocked.
    -- red under: restoring the SetTestMode(not locked) call in SetLocked.
    local inst, M = loaded()
    M:Create("Second")

    M:SetLocked(false)
    for _, cfg in ipairs(inst.NS.Database.GetWindows()) do
        assertEqual(cfg.frame.locked, false)
    end
    assertEqual(inst.NS.State.testMode, false, "unlocking must not turn test data on")
    assertEqual(M:IsLocked(), false)

    inst.NS.State.SetTestMode(true)
    M:SetLocked(true)
    assertEqual(inst.NS.State.testMode, true, "and locking must not turn it off")
    assertEqual(M:IsLocked(), true)
end)

test("IsLocked is false the moment any one window is unlocked", function()
    local inst, M = loaded()
    M:Create("Second")
    M:SetLocked(true)
    inst.NS.Database.GetWindows()[2].frame.locked = false
    assertEqual(M:IsLocked(), false)
end)

-- ---------------------------------------------------------------------------
-- General > Lock frame: a view over every window's own lock
-- ---------------------------------------------------------------------------

--- Every window's lock as the player meets it: the stored flag, the flag the
--- window cached, and whether its title bar will start a drag. The last is what
--- ApplyLock re-registers, so it is how a case proves the window was re-applied
--- rather than merely re-stored.
local function assertEveryWindowLocked(inst, M, want, why)
    for _, cfg in ipairs(inst.NS.Database.GetWindows()) do
        assertEqual(cfg.frame.locked, want, why .. ": window " .. cfg.id .. "'s own lock")
    end
    for _, w in ipairs(M.All()) do
        assertEqual(w.locked, want, why .. ": window " .. w.id .. " did not follow")
        local buttons = w.dragBar.__dragButtons or {}
        assertEqual(buttons[1] == nil, want,
            why .. ": window " .. w.id .. "'s drag registration was not re-applied")
    end
end

test("Lock frame unlocks every window after `/mm lock`, and ticking it locks them all again", function()
    -- THE BUG (owner-reported, 2026-09-16). The box was an addon-wide lock ORed
    -- over every window's own, and `/mm lock` sets the windows' own. So after
    -- `/mm lock`, unticking the box left every window locked by its own flag, and
    -- ticking it showed no change. The box now reads and writes the windows' own
    -- locks, exactly as `/mm lock` and `/mm unlock` do.
    -- red under: master.locked stored in the profile and ORed in modules/Window.lua.
    local inst, M = loaded()
    local NS = inst.NS
    M:Create("Second")

    NS.Slash:OnSlash("lock on")
    assertEveryWindowLocked(inst, M, true, "/mm lock")
    assertEqual(NS.GetSetting("master.locked"), true, "the box reads unticked with every window locked")

    assertTrue(NS.SetByPath("master.locked", false))
    assertEveryWindowLocked(inst, M, false, "unticking Lock frame")
    assertEqual(NS.GetSetting("master.locked"), false)

    assertTrue(NS.SetByPath("master.locked", true))
    assertEveryWindowLocked(inst, M, true, "ticking Lock frame")
    assertEqual(NS.GetSetting("master.locked"), true)
end)

test("Lock frame reads ticked only while EVERY window is locked", function()
    -- A window's own padlock still locks it on its own, and the box answers for all
    -- of them: one window unlocked from its header and the box reads unticked.
    -- red under: get() reading the active window, or any one window.
    local inst, M = loaded()
    local NS = inst.NS
    M:Create("Second")
    M:SetLocked(true)
    assertEqual(NS.GetSetting("master.locked"), true, "every window is locked, so the box reads ticked")

    local first, second = M.All()[1], M.All()[2]
    assertTrue(second.controls ~= nil and second.controls.lock ~= nil,
        "the second window has no header padlock")

    second.controls.lock:_run("OnClick")
    assertEqual(second.config.frame.locked, false, "the header padlock did not unlock its window")
    assertEqual(first.config.frame.locked, true, "the header padlock reached another window")
    assertFalse(second.locked, "the unlocked window still refuses the drag")
    assertEqual(NS.GetSetting("master.locked"), false, "the box reads ticked with one window unlocked")

    second.controls.lock:_run("OnClick")
    assertEqual(NS.GetSetting("master.locked"), true, "every window is locked again")
end)

test("Lock frame is never written to the profile", function()
    -- Its value is derived; the persistence is the per-window rows its set writes.
    -- A stored copy is exactly what went stale and ORed itself over the windows.
    -- red under: dropping `sessionOnly` from the row's dress, so the seam stores it.
    local inst = loaded()
    local NS = inst.NS
    assertNil(NS.defaults.profile.master.locked, "the defaults still ship a master lock")

    assertTrue(NS.SetByPath("master.locked", true))
    assertTrue(NS.SetByPath("master.locked", false))
    assertTrue(NS.SetByPath("master.locked", true))
    assertNil(rawget(NS.db.profile.master, "locked"), "the box wrote master.locked into the profile")
end)

test("SetTestMode routes through core/State.lua and marks every window dirty", function()
    local _, M = loaded()
    for _, w in ipairs(M.All()) do w.dirty = false end

    M:SetTestMode(true)
    assertEqual(M:IsTest(), true)
    for _, w in ipairs(M.All()) do
        assertEqual(w.dirty, true, "out of combat the next meter event may never come")
    end
    M:SetTestMode(false)
end)

test("Toggle with no name flips every window; with a name, one", function()
    local _, M = loaded()
    M:Create("Second")
    for _, w in ipairs(M.All()) do w:Show() end

    M:Toggle()
    for _, w in ipairs(M.All()) do assertEqual(w:IsShown(), false) end

    M:Toggle()
    for _, w in ipairs(M.All()) do assertEqual(w:IsShown(), true) end

    assertEqual(M:Toggle("Second"), true)
    assertEqual(M.Get("Second"):IsShown(), false)
    assertEqual(M.All()[1]:IsShown(), true, "the other window is untouched")

    local ok, err = M:Toggle("no such window")
    assertEqual(ok, false)
    assertEqual(type(err), "string")
end)

test("MarkAllDirty costs one flag each and nothing else", function()
    local inst, M = loaded()
    for _, w in ipairs(M.All()) do w.dirty = false end
    inst.mocks.resetMeterCalls()

    M:MarkAllDirty()
    for _, w in ipairs(M.All()) do assertEqual(w.dirty, true) end
    for name, count in pairs(inst.mocks.__meter.calls) do
        assertEqual(count, 0, "MarkAllDirty called " .. name .. "; the throttle decides the rest")
    end
end)

test("BuildListLines names every window and says whether it is on screen", function()
    local _, M = loaded()
    M:Create("Raid")
    local lines = M:BuildListLines()
    assertEqual(#lines, 2)
    assertTrue(lines[2]:find("Raid", 1, true) ~= nil)
    assertTrue(lines[2]:find("Columns", 1, true) ~= nil)
end)

-- ---------------------------------------------------------------------------
-- Perf suspend
-- ---------------------------------------------------------------------------

test("Suspend stops the coalescing timers without hiding anything", function()
    local _, M = loaded()
    M:Suspend()
    for _, w in ipairs(M.All()) do
        assertNil(w.frame:GetScript("OnUpdate"))
    end

    -- Hiding from here would fight modules/Visibility.lua, whose ladder already
    -- reads NS.Perf.suspended as step 0. What this takes away is the WORK.
    M:Resume()
    for _, w in ipairs(M.All()) do
        assertTrue(w.frame:GetScript("OnUpdate") ~= nil)
    end
end)

test("Resume restores from CURRENT state: a window made while suspended comes back", function()
    local _, M = loaded()
    M:Suspend()
    M:Create("Late")
    M:Resume()
    assertTrue(M.Get("Late") ~= nil)
    assertTrue(M.Get("Late").frame:GetScript("OnUpdate") ~= nil)
end)

-- ---------------------------------------------------------------------------
-- Row writes go through the seam (issue #49)
-- ---------------------------------------------------------------------------
--
-- The registry owns membership and bookkeeping and nothing else
-- (architecture-§5). A window's NAME, its lock and every row a copy touches are
-- rows, so the writer reaches them through NS.SetByPath with the window's id --
-- and never by moving the picker to it.

--- Every CONFIG_CHANGED payload, and every `Set` debug line, from here on.
local function listen(inst)
    local NS = inst.NS
    local seen, lines = {}, {}
    local bus = NS.NewBusTarget()
    bus:RegisterMessage(NS.Constants.MSG.CONFIG_CHANGED, function(_, payload)
        seen[#seen + 1] = payload
    end)
    local original, flows = NS.Debug, {}
    NS.Debug = function(tag, fmt, ...)
        if tag == "Set" then
            lines[#lines + 1] = { fmt, ... }
        else
            flows[#flows + 1] = { tag, fmt:format(...) }
        end
    end
    return seen, lines, function() NS.Debug = original end, flows
end

test("Rename writes window.name through the seam, for the window it names", function()
    -- red under: `cfg.name = uniqueName(newName)` written straight into the config.
    local inst, M = loaded()
    M:Create("Second")
    local windows = inst.NS.Database.GetWindows()
    local first, second = windows[1], windows[2]
    inst.NS.State.SetActiveWindow(first.id)

    local seen, lines, restore = listen(inst)
    assertEqual(M:Rename(second.id, "Raid"), true)
    restore()

    assertEqual(second.name, "Raid")
    assertEqual(inst.NS.State.activeWindowId, first.id, "renaming must not move the picker")
    assertEqual(#seen, 1)
    assertEqual(seen[1].windowId, second.id)
    assertEqual(seen[1].section, "windows")
    assertEqual(#lines, 1)
    assertEqual(lines[1][2], "window.name")
end)

test("Rename keeps the uniqueness check the row does not have", function()
    local inst, M = loaded()
    M:Create("Second")
    local windows = inst.NS.Database.GetWindows()
    assertEqual(M:Rename(windows[2].id, windows[1].name), true)
    assertEqual(windows[2].name, windows[1].name .. " 2", "a taken name is disambiguated, not refused")
end)

test("Rename to a different case of its own name keeps that name", function()
    -- red under: uniqueName counting the window being renamed as a collision
    -- (Resolve folds case, so Raid -> raid stored "raid 2").
    local inst, M = loaded()
    M:Create("Second")
    local windows = inst.NS.Database.GetWindows()
    assertEqual(M:Rename(windows[2].id, "Raid"), true)
    assertEqual(M:Rename(windows[2].id, "raid"), true)
    assertEqual(windows[2].name, "raid", "a case-only rename of itself is not a collision")

    -- Another window's name in a different case is still taken.
    assertEqual(M:Rename(windows[1].id, "RAID"), true)
    assertEqual(windows[1].name, "RAID 2", "another window's name is a collision in any case")
end)

test("CopyFrom announces CONFIG_CHANGED ONCE, for the target, however much it copies", function()
    -- Seventy-odd rows through the seam one at a time would be seventy
    -- re-applies of the target and seventy lines in the log for one click.
    -- red under: deep-assigning the groups straight onto the target.
    local inst, M, source, target = twoWindows()
    inst.NS.State.SetActiveWindow(source.id)

    local seen, lines, restore = listen(inst)
    assertEqual(M:CopyFrom(source.id, target.id), true)
    restore()

    assertEqual(#seen, 1)
    assertEqual(seen[1].windowId, target.id)
    assertEqual(#lines, 1, "a bulk copy is ONE [Set] line, never one per row")
    -- Formatted with every argument the line carries: how the runtime splits the summary into
    -- act and scope is its business (LibKa0s-Schema-1.0's `%s %s: %d rows%s`), the text is ours.
    local text = lines[1][1]:format(unpack(lines[1], 2))
    assertTrue(text:find("^copy from '.-' to '.-': %d+ rows$") ~= nil,
        "and that line is the copy's summary, not a row: " .. text)
    assertEqual(inst.NS.State.activeWindowId, source.id, "the picker stays where it was")
end)

test("CopyFrom logs ONE [Set] line naming the source, the target and the rows it changed", function()
    -- debug-logging-§10 (standard v2.44.0, the owner's final ruling): a bulk
    -- copy is `[Set] copy from '<src>' to '<dst>': N rows`, the tag is [Set],
    -- and N is the rows whose stored value moved -- so the same copy made twice
    -- says `0 rows` the second time.
    -- red under: the line tagged [Bulk], or N counted as the rows in scope.
    local inst, M, source, target = twoWindows()
    target.name = "Target"

    local _, lines, restore, flows = listen(inst)
    assertEqual(M:CopyFrom(source.id, target.id, "bars"), true)
    assertEqual(M:CopyFrom(source.id, target.id, "bars"), true)
    restore()

    for _, f in ipairs(flows) do
        assertTrue(f[1] ~= "Bulk", "the [Bulk] tag is retired: " .. tostring(f[2]))
    end
    assertEqual(#lines, 2, "one [Set] line per copy")
    local first  = lines[1][1]:format(unpack(lines[1], 2))
    local second = lines[2][1]:format(unpack(lines[2], 2))
    local n = tonumber(first:match("^copy from 'Source' to 'Target': (%d+) rows$"))
    assertTrue(n ~= nil and n > 0, "the line names source, target and count: " .. first)
    assertEqual(second, "copy from 'Source' to 'Target': 0 rows",
        "a copy onto a target that already matches changed nothing")
end)

test("CopyFrom goes through each row's validate, and stores nothing on a refusal", function()
    -- red under: deep-assigning the groups straight onto the target.
    local _, M, source, target = twoWindows()
    target.bars.colorMode = "class"
    source.frame.scale = 99            -- outside the row's 0.5..2 validator

    local ok, err = M:CopyFrom(source.id, target.id)
    assertEqual(ok, false)
    assertTrue(tostring(err):find("window.frame.scale", 1, true) ~= nil, "the refusal names the row")
    assertEqual(target.bars.colorMode, "class", "nothing was copied")
    assertTrue(target.frame.scale ~= 99)
end)

test("CopyFrom sends the sort through the seam, carries the pin, and never the position", function()
    -- The sort and the session type are preferences with rows since issue #50,
    -- so they travel in the seam's batch and a value the row refuses stops the
    -- copy. The pinned segment is a hidden row too, so it travels in the same
    -- batch. The position is not copied at all.
    -- red under: the view copied leaf by leaf, around the seam.
    local _, M, source, target = twoWindows()
    source.data.sortColumn = "NotAStat"
    local ok, err = M:CopyFrom(source.id, target.id, "data")
    assertEqual(ok, false, "a sort the row refuses stops the copy")
    assertTrue(tostring(err):find("window.data.sortColumn", 1, true) ~= nil)

    source.data.sortColumn = "HealingDone"
    source.data.sessionID  = 7
    assertEqual(M:CopyFrom(source.id, target.id, "data"), true)
    assertEqual(target.data.sortColumn, "HealingDone")
    assertEqual(target.data.sessionID, 7)

    assertEqual(M:CopyFrom(source.id, target.id, "frame"), true)
    assertEqual(target.frame.position.x, 99)
    assertFalse(target.frame.position == source.frame.position)
end)

test("SetLocked writes each window through the seam, tagged with its own id", function()
    -- red under: `cfg.frame.locked = locked` written straight into each config.
    local inst, M = loaded()
    M:Create("Second")
    local windows = inst.NS.Database.GetWindows()
    inst.NS.State.SetActiveWindow(windows[1].id)

    local seen, lines, restore = listen(inst)
    M:SetLocked(true)
    restore()

    assertEqual(#seen, 2, "one write per window")
    assertEqual(seen[1].windowId, windows[1].id)
    assertEqual(seen[2].windowId, windows[2].id)
    assertEqual(#lines, 2)
    assertEqual(inst.NS.State.activeWindowId, windows[1].id)
    assertEqual(M:IsLocked(), true)
end)

-- ---------------------------------------------------------------------------
-- Error text: the command names the window it could not find (MultiMeters-R-10)
-- ---------------------------------------------------------------------------

test("Toggle of an unknown window names the window, not a setting", function()
    -- red under: Toggle answering L["Setting not found: %s"] for a window name.
    local _, M = loaded()
    local ok, err = M:Toggle("nope")
    assertEqual(ok, false)
    assertEqual(err, "No window named 'nope'.")
end)

test("Delete, Duplicate and CopyFrom of an unknown window name it too", function()
    -- red under: each answering L["No window is selected."] for a key the
    -- caller DID pass. That sentence stays only for a nil key (nothing picked).
    local _, M = loaded()
    local ok, err = M:Delete("nope")
    assertEqual(ok, false)
    assertEqual(err, "No window named 'nope'.")
    ok, err = M:Duplicate("nope")
    assertEqual(ok, false)
    assertEqual(err, "No window named 'nope'.")
    ok, err = M:CopyFrom("nope", 1)
    assertEqual(ok, false)
    assertEqual(err, "No window named 'nope'.")
    ok, err = M:CopyFrom(1, "gone")
    assertEqual(ok, false)
    assertEqual(err, "No window named 'gone'.")
    ok, err = M:Rename("nope", "x")
    assertEqual(ok, false)
    assertEqual(err, "No window named 'nope'.")
    ok, err = M:Delete(nil)
    assertEqual(ok, false)
    assertEqual(err, "No window is selected.")
    -- A blank key is nothing picked too, not a window named "" or "   ".
    ok, err = M:Delete("")
    assertEqual(ok, false)
    assertEqual(err, "No window is selected.")
    ok, err = M:Delete("   ")
    assertEqual(ok, false)
    assertEqual(err, "No window is selected.")
end)

test("Rename to an empty name answers a sentence, not the row's label", function()
    -- red under: Rename answering L["Window name"] for a blank name.
    local _, M = loaded()
    local ok, err = M:Rename(1, "   ")
    assertEqual(ok, false)
    assertEqual(err, "A window name cannot be empty.")
end)

test("A test-mode start refused in combat names its guard in the log", function()
    -- debug-logging-§8, Diagnosis: a refusal names its guard. The [Test] line a
    -- start writes never comes, so without this the log shows nothing at all.
    -- red under: SetTestMode's combat branch with no [Test] trace.
    local inst = T.load()
    inst.NS.State.debug = true
    inst.mocks.setInCombat(true)
    assertFalse(inst.NS.WindowManager:SetTestMode(true))
    assertTrue(inst.NS.DebugLog:FindLine("[Test] start refused: in combat") ~= nil,
        "got: " .. tostring(inst.NS.DebugLog:LastLine()))
end)


-- ---------------------------------------------------------------------------
-- The login build (PL-R-MultiMeters, perf audit rank 3; performance-§13, never stacked on login)
-- ---------------------------------------------------------------------------

--- A loaded, NOT enabled instance whose profile holds `n` windows and no live instance yet, and a
--- count of the Window.New calls from here on.
local function loginScene(n)
    local inst = T.load()
    local NS = inst.NS
    local list = NS.Database.GetWindows()
    for i = #list + 1, n do
        local cfg = NS.DefaultWindow(NS.Database.NextWindowId(), "W" .. i)
        NS.Database.EnsureWindowShape(cfg)
        list[#list + 1] = cfg
    end
    local built = { n = 0 }
    local real = NS.Window.New
    NS.Window.New = function(...) built.n = built.n + 1 return real(...) end
    built.undo = function() NS.Window.New = real end
    return inst, NS, NS.WindowManager, built
end

test("Login build: OnEnable builds the first window, the rest one a frame after", function()
    -- red under: OnEnable building every configured window in the login frame.
    local inst, _, M, built = loginScene(3)
    M:OnEnable()
    assertEqual(built.n, 1, "the login frame built more than the first window")
    inst.mocks.__fireTimers()
    assertEqual(built.n, 2, "the second window was not built a frame later")
    inst.mocks.__fireTimers()
    assertEqual(built.n, 3, "the third window was not built a frame later")
    inst.mocks.__fireTimers()
    assertEqual(built.n, 3, "a window was built twice")
    assertEqual(#M.All(), 3)
    built.undo()
end)

test("Login build: a window asked for before its frame is built at once, and once", function()
    local inst, NS, M, built = loginScene(3)
    M:OnEnable()
    local third = NS.Database.GetWindows()[3]
    assertTrue(M.Get(third.id) ~= nil, "a pending window answered nil")
    assertEqual(built.n, 2)
    assertEqual(#M.All(), 3, "All() left a pending window out")
    assertEqual(built.n, 3)
    inst.mocks.__fireTimers()
    inst.mocks.__fireTimers()
    assertEqual(built.n, 3, "the stepper built a window All() had built")
    built.undo()
end)

test("Login build: a delete or a stand-down before the step leaves nothing to build", function()
    local inst, NS, M, built = loginScene(3)
    M:OnEnable()
    local list = NS.Database.GetWindows()
    assertTrue(M:Delete(list[3].id))
    M:Suspend()
    for _ = 1, 3 do inst.mocks.__fireTimers() end
    assertEqual(built.n, 1, "a stood-down or deleted window was built")
    M:Resume()
    assertEqual(built.n, 2, "the stand-up did not build the window left pending")
    built.undo()
end)

test("Login build: a profile swap's Init builds every window at once", function()
    local _, _, M, built = loginScene(3)
    M:Init()
    assertEqual(built.n, 3, "a synchronous Init stepped")
    built.undo()
end)

test("Login build [TIMING]: each window build writes one line with logging on", function()
    -- red under: no open timer around a window's build (the login steps, /mm window new).
    local inst, NS, M, built = loginScene(2)
    NS.State.debug = true
    M:OnEnable()
    inst.mocks.__fireTimers()
    assertEqual(built.n, 2)
    assertTrue(NS.DebugLog:FindLine("Window build (first):") ~= nil, "no [TIMING] line for a window build")
    built.undo()
end)
