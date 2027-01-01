-- tests/test_disabled.lua -- the conformance suite for slash-commands-§7, `The
-- disabled state is total`.
--
-- WHAT THIS SUITE IS FOR, and why it asserts where it does. Eleven addons in this
-- collection implemented "disabled" as a DRAW GATE: a stored boolean read as one
-- rung of a show ladder, handlers that early-return on it, and every event, message
-- and bucket the addon owns still registered underneath. This addon was one of
-- them. From the outside a draw gate is indistinguishable from an addon that stood
-- down -- the frames go away either way -- which is exactly how the shape survived
-- eleven audits.
--
-- So EVERY ASSERTION BELOW IS ON THE REGISTRATION SET, the timer set, the shown
-- set, the SavedVariables writes and the printed lines, taken from the kit's
-- recording mock. NOT ONE of them is "call a handler and assert it returned
-- early": an early return is what a draw gate does, so a suite written that way
-- certifies the very thing it exists to catch (testing-§12).
--
-- The mock has to REMOVE on unregister for any of this to be falsifiable, which
-- kit revision 22's `__registrations()` does -- a registry that only ever grew
-- would report a perfectly torn-down addon as still watching everything, and a
-- suite written against it would be tuned until it stopped asking the question.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- slash-commands-§2's reserved verbs that this addon REGISTERS: the whole live set
-- while disabled. Spelled out rather than read off the library so a narrowing there
-- is caught here rather than ratified by it. All thirteen: `diagnostics` (LibKa0s-Slash
-- minor 16, debug-logging-§14) joined with the report, and the kit's shared
-- diagnostics contract dispatches both of its forms while disabled on top of this.
local RESERVED = {
    "help", "config", "version", "enable", "disable", "debug", "diagnostics", "perf",
    "get", "set", "list", "reset", "resetall",
}

-- The host verbs that stay live on top of the reserved set: `profile` (LibKa0s-Slash minor 17),
-- because a profile switch can flip `enabled` and a player who turned the addon off in one profile
-- must be able to reach one where it is on; and `probe` (slash-commands-§2, v2.127.0), a diagnostic
-- whose `debug` aliases the library's list already keeps live. The host passes lib.LIVE_VERBS plus
-- these two.
local HOST_LIVE = { "profile", "probe" }

--- One registration, as a string a diff can be read from. Keyed by TARGET as well
--- as by name because "the addon registers UNIT_SPELLCAST_SUCCEEDED" and "the
--- addon registers it on the object that has the handler" are different claims,
--- and a stand-up that rebuilt onto a fresh target would satisfy only the first.
local function regKey(r)
    return ("%s|%s|%s|%s"):format(tostring(r.target), r.kind, tostring(r.event),
        tostring(r.unit))
end

local function regSet(inst)
    local out, n = {}, 0
    for _, r in ipairs(inst.mocks.__registrations()) do
        out[regKey(r)] = r
        n = n + 1
    end
    return out, n
end

local function sortedKeys(set)
    local out = {}
    for key in pairs(set) do out[#out + 1] = key end
    table.sort(out)
    return out
end

--- Every distinct EVENT NAME the addon is registered for, for step 6's fan-out.
local function eventNames(inst)
    local seen, out = {}, {}
    for _, r in ipairs(inst.mocks.__registrations()) do
        if r.event and not seen[r.event] then
            seen[r.event] = true
            out[#out + 1] = r.event
        end
    end
    table.sort(out)
    return out
end

--- Every frame this addon has made that is currently ON SCREEN.
---
--- THE ADDON'S OWN REGISTRY, NOT `mocks.__shownFrames()`, and the divergence is
--- tests/wow_mock.lua's rather than this suite's: this addon replaces the kit's
--- frame stub wholesale with tests/mock_frame.lua, because its entire output is
--- text and bar values written onto per-cell FontStrings and StatusBars and the
--- base's blanket metatable answers every region with the frame itself. Its frames
--- therefore never land in the kit's own frame registry, and the kit's shown
--- survey would answer an empty list for an addon drawing twenty windows -- which
--- would make step 5 unfalsifiable, the exact failure mode the kit's fidelity
--- rules warn about. The survey below is the same claim taken from the registry
--- this addon's frames DO land in.
--- `IsVisible`, NOT `IsShown`, and the distinction is the client's rather than
--- this suite's. `IsShown` is a frame's OWN flag: a row cell parented onto a
--- window body keeps its flag set when the body is hidden, exactly as it does in
--- game, and this addon draws forty of them. What "on screen" means is the whole
--- ancestor chain, which is what `IsVisible` walks -- and it is what makes the
--- assertion honest in the other direction too, because a stand-down that hid the
--- cells and left the body up would still be caught.
---
--- THE SETTINGS PANEL BODY IS EXCLUDED, and that is slash-commands-§7's own *What
--- MUST survive* rather than a convenience: the addon stays listed in Blizzard's
--- Options -> AddOns tree while disabled and its *Enable Ka0s Multi Meters*
--- checkbox is live there, which is one of the two routes the section nominates
--- back from the disabled state. Those canvases are parented into Blizzard's own
--- panel, which decides whether they are on screen; asserting them hidden would be
--- asserting the opposite of the rule.
local function isPanelChrome(frame)
    local f, guard = frame, 0
    while f and guard < 40 do
        local name = f.__name
        if type(name) == "string" and name:match("^MultiMeters.*Panel$") then return true end
        f, guard = f.__parent, guard + 1
    end
    return false
end

---
--- AND THE SKIN LIBRARY'S EllesmereUI RETRY FRAME IS EXCLUDED. Since LibKa0s v1.78.0 the first
--- RegisterOwner (core/SkinSetup.lua) makes LibKa0s-Skin-1.0's event frame for ADDON_LOADED and
--- PLAYER_LOGIN: a bare CreateFrame("Frame") with no size and nothing drawn, shown only in the
--- sense every new frame is. It is the library's, not this addon's, so a stand-down owes it
--- nothing, and it draws no pixel to leave on screen.
---
--- AND, SINCE LibKa0s v1.137.0, LibKa0s-ForeverDB-1.0's load-scheduler frame (ForeverDBLoad.lua,
--- `lib.__loadFrame`): made when the file loads, for PLAYER_ENTERING_WORLD and PLAYER_REGEN_ENABLED, bare and
--- drawing nothing, and shared by every host. This addon reads no ForeverDB data and asks the
--- scheduler for nothing, so a stand-down owes it nothing either.
---
--- AND LibKa0s-Stepper-1.0's two shared event frames (`__idleFrame`, made on the first idle job, and
--- `__combatFrame`), now that this addon queues the font preload and the skin picker's warm on the
--- idle slot (settings/OptionsSetup.lua, performance-§13): bare event frames that draw nothing,
--- shared by every host and every vendored copy.
local function isLibraryFrame(inst, frame)
    local skin = inst.mocks.LibStub("LibKa0s-Skin-1.0", true)
    if skin ~= nil and rawequal(skin.__euiEventFrame, frame) then return true end
    local stepper = inst.mocks.LibStub("LibKa0s-Stepper-1.0", true)
    if stepper ~= nil and (rawequal(stepper.__idleFrame, frame) or rawequal(stepper.__combatFrame, frame)) then
        return true
    end
    local fdb = inst.mocks.LibStub("LibKa0s-ForeverDB-1.0", true)
    return fdb ~= nil and rawequal(fdb.__loadFrame, frame)
end

local function shownFrames(inst)
    local out = {}
    for _, f in ipairs(inst.mocks.__frames) do
        if f.IsVisible and f:IsVisible() and not isPanelChrome(f) and not isLibraryFrame(inst, f) then
            out[#out + 1] = f
        end
    end
    return out
end

local function chatSince(inst, n)
    local out = {}
    for i = n + 1, #inst.mocks.__chat do out[#out + 1] = inst.mocks.__chat[i] end
    return out
end

local function say(inst, msg)
    local n = #inst.mocks.__chat
    inst.NS.Slash:OnSlash(msg)
    return chatSince(inst, n)
end

--- The suite's one fixture: an enabled, fully-enabled instance with at least one
--- window on screen, plus the three baseline snapshots step 1 demands.
local function scene()
    local inst = T.load{ enable = true }
    local NS = inst.NS
    -- A window the ladder will actually show, so `F_on` is not empty and step 5
    -- has something to prove.
    for _, w in ipairs(NS.WindowManager.All()) do w:Show() end
    inst.mocks.__watchSv("MultiMetersDB")
    inst.mocks.__watchSv("MultiMetersPerfDB")
    return inst, NS
end

local function refusalLine(inst)
    return inst.mocks.LibStub("LibKa0s-Slash-1.0").DISABLED_LINE_FORMAT
        :format(inst.NS.Constants.BRAND, "/mm enable")
end

--- The collection's one line under the `perf` hold alone (slash-commands-§7, *Which refusal, by
--- hold*), spelled here and pinned against the library's constant in "Disabled 7" below.
local PERF_LINE = "Not available during a performance capture."

-- ---------------------------------------------------------------------------
-- 1. Baseline
-- ---------------------------------------------------------------------------

test("Disabled 1: enabled, the addon registers, arms and draws something at all", function()
    -- The trivially-passing case this step exists to exclude: an addon that
    -- registers nothing when it is ON satisfies every later assertion by doing
    -- nothing at all, and the suite would be green over a dead addon.
    local inst = select(1, scene())
    local _, count = regSet(inst)
    assertTrue(count > 0, "the baseline registration set is empty; nothing below can fail")
    assertTrue(#shownFrames(inst) > 0, "nothing is on screen to be hidden")
end)

-- ---------------------------------------------------------------------------
-- 3. The registration set is empty
-- ---------------------------------------------------------------------------

test("Disabled 3: every registration the addon made is actually UNREGISTERED", function()
    -- THE ASSERTION THE WHOLE SUITE EXISTS FOR, and the one that reddens a draw
    -- gate. Not "the handler returned early" -- an early return means the addon
    -- did not stop watching, it stopped reacting, and the client still walks the
    -- registration list, still builds the argument frame and still enters Lua.
    --
    -- red under: dropping the `NS:UnregisterAllEvents()` from
    --            core/LifecycleSetup.lua's standDown -- or the module loop, or the
    --            bus loop, each of which reddens it on its own.
    local inst, NS = scene()
    local before, beforeN = regSet(inst)
    assertTrue(beforeN > 0)

    -- THROUGH THE SINGLE WRITE SEAM, never by calling the teardown directly: the
    -- test has to exercise the route the checkbox and the verb take, or it proves
    -- only that a function it called did what it says.
    assertTrue(NS.SetByPath("enabled", false))

    local after, afterN = regSet(inst)
    assertEqual(afterN, 0,
        "still registered: " .. table.concat(sortedKeys(after), ", "))

    -- And by NAME as well as by count, so a survivor is named rather than counted.
    for _, key in ipairs(sortedKeys(before)) do
        assertTrue(after[key] == nil, "survivor: " .. key)
    end
end)

test("Disabled 3b: standDown runs its seven steps in the documented order", function()
    -- core/LifecycleSetup.lua's `standDown` is split into one local helper per
    -- numbered step (issue #51, keeping the function under the collection's CCN
    -- limit). This pins the ORDER those steps fire in -- events, then modules,
    -- then the bus, then windows, then the provider, then the export cancel,
    -- then visibility -- so a future split of the same function cannot reorder
    -- them silently. Each subsystem entry point is wrapped rather than replaced,
    -- so the real teardown still runs and every other assertion in this suite
    -- stays honest.
    -- red under: any reordering of the calls inside `standDown`.
    local _, NS = scene()
    local order = {}

    local function wrap(owner, key)
        local original = owner[key]
        owner[key] = function(...)
            order[#order + 1] = key
            return original(...)
        end
    end

    wrap(NS, "UnregisterAllEvents")
    wrap(NS, "CancelAllTimers")
    wrap(NS, "ResetStatePending")
    wrap(NS, "IterateModules")
    wrap(NS, "BusStandDown")
    wrap(NS.WindowManager, "Suspend")
    wrap(NS.Provider, "Suspend")
    wrap(NS.Export, "CancelSend")
    wrap(NS.Visibility, "Refresh")

    assertTrue(NS.SetByPath("enabled", false))

    assertEqual(table.concat(order, ","),
        "UnregisterAllEvents,CancelAllTimers,ResetStatePending,IterateModules,"
        .. "BusStandDown,Suspend,Suspend,CancelSend,Refresh")
end)

-- ---------------------------------------------------------------------------
-- 4. Nothing is still going to wake up
-- ---------------------------------------------------------------------------

test("Disabled 4: no timer, ticker or OnUpdate is left armed", function()
    -- A coalescing repaint timer that re-arms ten times a second in combat and
    -- then finds nothing to paint is the single most expensive shape this rule
    -- exists to kill, and this addon's window throttle is exactly one.
    -- red under: dropping `wm:Suspend()` from standDown, which is what clears the
    --            per-window OnUpdate.
    local inst, NS = scene()

    -- ARM ONE FIRST, or this step is vacuous. Nothing in this addon is on a clock
    -- until something happens: a player-state edge books the settle pass
    -- core/MultiMeters.lua schedules, and that is the AceTimer the stand-down has
    -- to cancel. A suite that asserted "no timer is armed" over an addon that had
    -- never armed one would be green over any teardown at all, including none.
    inst.mocks.__fireEvent("PLAYER_MOUNT_DISPLAY_CHANGED", "player")
    assertEqual(#inst.mocks.__timers(), 1, "the fixture needs one armed timer")

    assertTrue(NS.SetByPath("enabled", false))

    local live = inst.mocks.__timers()
    assertEqual(#live, 0, "#armed = " .. #live)

    -- And nothing arms one for the rest of the run: the settle pass, the throttle
    -- and the export stagger are all downstream of registrations that are gone.
    inst.mocks.__fireTimers()
    assertEqual(#inst.mocks.__timers(), 0, "something re-armed itself while disabled")
end)

test("Disabled 4b: the skin notice's combat retry is canceled by the stand-down", function()
    -- The one-time notice asks again every few seconds while the player is in
    -- combat. slash-commands-§7 names exactly that retry as the measured case of a
    -- timer "armed to wake up and find a flag": left armed, it wakes after the
    -- switch and, when another addon has claimed the notice, writes
    -- db.global.skinNotice from a disabled addon.
    -- red under: arming the retry on a handle-less C_Timer.After, or a stand-down
    --            that does not cancel it.
    local inst, NS = scene()
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    NS.db.global.skinNotice = nil
    lib.__noticeClaimed = nil
    inst.mocks.__restricted = true
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    assertTrue(#inst.mocks.__timers() > 0, "the fixture needs the retry armed")
    inst.mocks.__restricted = false
    lib.__noticeClaimed = lib.SKIN_NOTICE_VERSION

    assertTrue(NS.SetByPath("enabled", false))
    inst.mocks.__resetSvWrites()
    assertEqual(#inst.mocks.__timers(), 0, "the retry is still armed after the stand-down")
    inst.mocks.__fireTimers()

    local writes = inst.mocks.__svWrites()
    local paths = {}
    for i, w in ipairs(writes) do paths[i] = w.path end
    assertEqual(#writes, 0, "wrote: " .. table.concat(paths, ", "))
    lib.__noticeClaimed = nil
end)

test("Disabled 4b2: the combat retry arms once, and out of combat it asks again and claims", function()
    -- The other half of 4b, on an addon that stays enabled: one retry however often combat is
    -- asked about, and the retry itself is the ask that claims the notice once combat ends.
    -- red under: arming a second retry on a second combat ask, or a retry that does not ask.
    local inst, NS = scene()
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    NS.db.global.skinNotice = nil
    lib.__noticeClaimed = nil
    local before = #inst.mocks.__timers()
    inst.mocks.__restricted = true
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    assertEqual(#inst.mocks.__timers(), before + 1, "a second combat ask armed a second retry")
    inst.mocks.__restricted = false
    inst.mocks.__fireTimers()
    assertEqual(NS.db.global.skinNotice, lib.SKIN_NOTICE_VERSION, "the retry did not claim the notice")
    lib.__noticeClaimed = nil
end)

test("Disabled 4b3: a stood-down ask arms nothing and records a notice another addon claimed", function()
    -- red under: a stood-down ask that shows or arms, or one that no longer records the claim.
    local inst, NS = scene()
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    assertTrue(NS.SetByPath("enabled", false))
    NS.db.global.skinNotice = nil
    lib.__noticeClaimed = lib.SKIN_NOTICE_VERSION
    local frame, why = NS.MaybeShowSkinNotice()
    assertEqual(frame, nil)
    assertEqual(why, "standdown")
    assertEqual(#inst.mocks.__timers(), 0, "a stood-down ask armed a timer")
    assertEqual(NS.db.global.skinNotice, lib.SKIN_NOTICE_VERSION, "the claimed notice was not recorded")
    lib.__noticeClaimed = nil
end)

test("Disabled 4b4: a retry that fires while stood down, never canceled, writes nothing", function()
    -- The library handle's own guard (O.SkinNoticeArm, LIB-PCS-25), apart from the stand-down's
    -- cancel: the retry is armed in combat, the addon then reads stood down without
    -- NS.CancelSkinNoticeRetry running, and the retry fires anyway.
    -- red under: the hand-rolled NOTICE_RETRY timer, whose retry re-entered NS.MaybeShowSkinNotice
    --            and, stood down, still recorded the claimed notice through O.SkinNotice.
    local inst, NS = scene()
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    NS.db.global.skinNotice = nil
    lib.__noticeClaimed = nil
    inst.mocks.__restricted = true
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    inst.mocks.__restricted = false

    local function visible()
        local n = 0
        for _, f in ipairs(inst.mocks.__frames) do
            if f.IsVisible and f:IsVisible() then n = n + 1 end
        end
        return n
    end
    local realStoodDown = NS.IsStoodDown
    NS.IsStoodDown = function() return true end
    lib.__noticeClaimed = lib.SKIN_NOTICE_VERSION
    NS.db.global.skinNotice = nil
    local before = visible()
    local fired = inst.mocks.__fireTimers()
    NS.IsStoodDown = realStoodDown
    assertTrue(fired >= 1, "the fixture needs the retry armed")
    assertEqual(NS.db.global.skinNotice, nil, "a stood-down retry recorded the notice")
    assertEqual(visible(), before, "a stood-down retry put something on screen")
    lib.__noticeClaimed = nil
end)

test("Disabled 4c: a staggered chat dump's queued lines are canceled, not left to wake", function()
    -- red under: queuing the tail on a handle-less C_Timer.After and canceling it
    --            only by moving a generation: every callback still wakes.
    local inst, NS = scene()
    local sent = 0
    inst.mocks.C_ChatInfo = { SendChatMessage = function() sent = sent + 1 end }
    -- Through the export window's Print to Chat (LibKa0s-Export-1.0, FU-MM-EXPORT): a header
    -- and three ranked lines, off a stubbed build so the case is about the cancel.
    local rows = {}
    for i = 1, 3 do rows[i] = { name = "Mock" .. i, values = {} } end
    rows.rows = rows
    NS.Export.Build = function() return rows end
    assertTrue(NS.Export.Open(NS.WindowManager.All()[1]) ~= nil, "the modal opened")
    assertTrue(NS.Export.Handle():Print("RAID") ~= nil, "the dump was sent")
    assertEqual(sent, 1, "line 1 goes now, the rest are queued")
    assertTrue(#inst.mocks.__timers() >= 3, "the fixture needs the tail queued")

    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(#inst.mocks.__timers(), 0, "a queued export line is still armed")
    assertEqual(inst.mocks.__fireTimers(), 0, "a canceled line still woke")
    assertEqual(sent, 1, "a line went out after the stand-down")
end)

test("Disabled 4d: the held skin picker's next-frame start is canceled by the stand-down", function()
    -- The combat edge starts a picker combat held one frame later (core/SkinSetup.lua).
    -- red under: booking that frame on a handle-less C_Timer.After.
    local inst, NS = scene()
    NS:OnCombatChanged("PLAYER_REGEN_ENABLED")
    assertTrue(#inst.mocks.__timers() > 0, "the fixture needs the start booked")

    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(#inst.mocks.__timers(), 0, "the picker's start is still armed")
    assertEqual(inst.mocks.__fireTimers(), 0, "the canceled start still woke")
end)

test("Disabled 4e: Insights' next-frame section draw is canceled, and the next open books its own", function()
    -- The first open draws its sections one frame later (modules/Insights_View.lua, DeferSections).
    -- red under: booking that frame on a handle-less C_Timer.After; or canceling it with
    --            `sectionsBooked` left set, so the next open waits for a draw that never comes.
    local inst, NS = scene()
    NS.WindowManager:SetTestMode(true)
    inst.mocks.__fireTimers()
    local f = NS.InsightsView.Open(NS.WindowManager.All()[1])
    assertTrue(f ~= nil and f.sectionsBooked == true, "the fixture needs the section draw booked")

    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(#inst.mocks.__timers(), 0, "the section draw is still armed")
    assertEqual(inst.mocks.__fireTimers(), 0, "the canceled draw still woke")
    assertTrue(f.sectionsPending, "a canceled draw must stay owed")

    assertTrue(NS.SetByPath("enabled", true))
    assertEqual(NS.InsightsView.Open(NS.WindowManager.All()[1]), f)
    assertTrue(f.sectionsBooked, "the next open booked no section draw")
    inst.mocks.__fireTimers()
    assertFalse(f.sectionsPending, "the sections were never drawn")
end)

-- ---------------------------------------------------------------------------
-- 5. Nothing is on screen
-- ---------------------------------------------------------------------------

test("Disabled 5: every frame that was shown is hidden", function()
    -- red under: making NS.ShouldShow's step 0 ignore the latch.
    local inst, NS = scene()
    local shownBefore = shownFrames(inst)
    assertTrue(#shownBefore > 0)

    assertTrue(NS.SetByPath("enabled", false))

    for _, frame in ipairs(shownBefore) do
        assertFalse(frame:IsVisible() == true, "a frame on screen at baseline is still on screen")
    end
end)

--- The windows that answer to neither the show ladder nor the window manager (MM-A-50), each opened
--- the way a player does and read through its own frame. `open` answers the frame's shown reader.
local COMPANIONS = {
    { name = "the export window", open = function(_, NS)
        local f = NS.Export.Open(NS.WindowManager.All()[1])
        return function() return f:IsVisible() == true end
    end },
    { name = "the export's copy window", open = function(_, NS)
        NS.Export.Open(NS.WindowManager.All()[1])
        local copy = NS.Export.Handle():GetCopyWindow()
        copy:Show("sample")
        return function() return copy:GetFrame():IsVisible() == true end
    end },
    { name = "an idle simulator window", open = function(_, NS)
        NS.Sim:ShowPanel()
        return function() return NS.Sim:IsPanelShown() == true end
    end },
}

--- Open `row`'s window, take the addon down by `down`, bring it back by `up`: it closes with the
--- addon and stays closed, because the stand-up reopens nothing the player had open.
local function closesWithTheAddon(row, down, up)
    local inst, NS = scene()
    local shown = row.open(inst, NS)
    assertTrue(shown(), "the fixture needs " .. row.name .. " open")
    down(NS)
    assertTrue(NS.IsStoodDown(), "the addon did not stand down")
    assertFalse(shown(), row.name .. " is still on screen")
    assertEqual(#inst.mocks.__timers(), 0, "closing " .. row.name .. " armed a timer")
    up(NS)
    inst.mocks.__fireTimers()
    assertFalse(NS.IsStoodDown(), "the addon did not stand up")
    assertFalse(shown(), row.name .. " reopened by itself")
end

for _, row in ipairs(COMPANIONS) do
    test("Disabled 5b: " .. row.name .. " closes with the addon and stays closed", function()
        -- red under: dropping `export.Hide()` from standDownExport, either half of Export.Hide,
        --            or `NS.Sim:HidePanel()` from standDown (Sim:Stop leaves an idle window up).
        closesWithTheAddon(row,
            function(NS) assertTrue(NS.SetByPath("enabled", false)) end,
            function(NS) assertTrue(NS.SetByPath("enabled", true)) end)
    end)

    test("Disabled 5c: " .. row.name .. " closes for a performance capture too", function()
        -- red under: hanging the same calls on the stored switch instead of the latch.
        closesWithTheAddon(row,
            function(NS) NS.Perf.Suspend() end,
            function(NS) NS.Perf.Resume() end)
    end)
end

test("Disabled 5d: standing down builds no export window that was never opened", function()
    -- red under: Export.Hide going through Export.Handle(), or through the copy window's GetFrame.
    local inst, NS = scene()
    local before = #inst.mocks.__frames
    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(#inst.mocks.__frames, before, "the stand-down made a frame")
end)

-- ---------------------------------------------------------------------------
-- 6. Fire everything anyway
-- ---------------------------------------------------------------------------

--- Every receiver each bus message has, as the callable the bus would call.
local function busReceivers(inst)
    local out = {}
    for message, list in pairs(inst.mocks.__msgRegistry) do
        local fns = {}
        for _, fn in pairs(list) do fns[#fns + 1] = fn end
        out[message] = fns
    end
    return out
end

--- Call each callable in `fns` (an array, or a bus registry's map) with the
--- event; answers how many it called.
local function callEach(fns, event)
    local n = 0
    for _, fn in pairs(fns or {}) do
        fn(event, "player")
        n = n + 1
    end
    return n
end

--- Fire one event at the live set, and then at whatever a survivor would be: the
--- live bus receivers for a message, every target unconditionally for a game
--- event. Answers how many handlers it reached.
local function fireAnyway(inst, event, isMessage, targets)
    local n = inst.mocks.__fire(event, "player")
    if isMessage then
        return n + callEach(inst.mocks.__msgRegistry[event], event)
    end
    for target in pairs(targets) do
        n = n + inst.mocks.__fireUnconditional(target, event, "player")
    end
    return n
end

test("Disabled 6: every event fired anyway writes nothing, prints nothing, shows nothing",
function()
    -- The client will not fire these, because nothing is registered -- but a
    -- SURVIVOR would hear them, so they are fired both ways. `__fire` goes to the
    -- live set only and is the honest half; `__fireUnconditional` reaches the
    -- handler whether or not its registration is still there, and is what proves
    -- a survivor WOULD have been caught rather than that the harness went quiet.
    --
    -- EACH FIRE IS SHOWN TO HAVE REACHED A HANDLER (slash-commands-§7 step 6), per
    -- event: a fire that reached nothing proves nothing, and the count is what
    -- tells the two apart. A bus message is fired through the bus itself -- the
    -- live receiver set, which is what a SURVIVOR would still be in -- and the
    -- kit cannot reach a receiver once its registration is gone. So the callable
    -- each receiver registered for each message is taken from the bus registry
    -- BEFORE the switch and called by hand afterwards, to prove the fire had a
    -- handler to reach. That call comes AFTER the three zeros are measured: it
    -- bypasses the stood-down bus by construction, and a receiver whose job is
    -- a write (Roster's METER_RESET forget) writes when called directly, which
    -- says nothing about whether the stood-down addon can be made to do it.
    --
    -- PLAYER_REGEN_DISABLED is asserted among the fired events because the
    -- collection's live example of this failure is an addon that writes
    -- `locked = true` and prints a line to chat on entering combat WHILE DISABLED
    -- -- and the player's evidence that the addon is off is the absence of
    -- exactly that line.
    --
    -- red under: a handler reached unconditionally that writes a SavedVariables key
    --            or prints on any fired event -- `frame.locked = true` plus a chat
    --            line on PLAYER_REGEN_DISABLED -- or a bus receiver that survives
    --            the stand-down and writes a key when its message arrives; and
    --            under any event or message whose fire reaches no handler at all.
    local inst, NS = scene()
    local events = eventNames(inst)
    assertTrue(#events > 10, "only " .. #events .. " events at baseline")
    local fired = {}
    for _, event in ipairs(events) do fired[event] = true end
    assertTrue(fired.PLAYER_REGEN_DISABLED, "PLAYER_REGEN_DISABLED is not among the fired events")

    local targets, isMessage = {}, {}
    for _, r in ipairs(inst.mocks.__registrations()) do
        targets[r.target] = true
        if r.kind == "message" then isMessage[r.event] = true end
    end
    local receivers = busReceivers(inst)

    assertTrue(NS.SetByPath("enabled", false))

    inst.mocks.__resetSvWrites()
    local chatN = #inst.mocks.__chat

    local reach = {}
    for _, event in ipairs(events) do
        reach[event] = fireAnyway(inst, event, isMessage[event], targets)
    end
    inst.mocks.__fireTimers()

    local writes = inst.mocks.__svWrites()
    local paths = {}
    for i, w in ipairs(writes) do paths[i] = w.path end
    assertEqual(#writes, 0, "wrote: " .. table.concat(paths, ", "))

    local printed = chatSince(inst, chatN)
    assertEqual(#printed, 0, "said: " .. table.concat(printed, " / "))
    assertEqual(#shownFrames(inst), 0, "an event re-showed a frame")

    -- The reach proof for the bus half, by hand, now that the zeros are taken.
    local unreached = {}
    for _, event in ipairs(events) do
        local n = reach[event] + callEach(receivers[event], event)
        if n < 1 then unreached[#unreached + 1] = event end
    end
    assertEqual(#unreached, 0, "reached no handler: " .. table.concat(unreached, ", "))
end)

-- ---------------------------------------------------------------------------
-- 7. The slash surface -- NOT the stand-down
-- ---------------------------------------------------------------------------
--
-- A green step 7 says nothing about whether the addon is inert; steps 3 to 6 are
-- what say that. This step pins the OTHER half: the command surface is not the
-- addon, and it is deliberately unchanged.

test("Disabled 7: every reserved verb and the bare command answer normally", function()
    -- THIS STEP INVERTED AT STANDARD v2.57.0. The previous ruling narrowed the
    -- disabled surface to `enable` and `help` and refused the rest; it was
    -- reversed on contact with use, when `/mm` on a disabled addon answered with a
    -- refusal instead of opening the settings panel -- which is the one surface a
    -- player uses to switch it back on by hand.
    -- red under: passing a narrowed `liveVerbs` in settings/Slash.lua.
    local inst, NS = scene()
    assertTrue(NS.SetByPath("enabled", false))

    local refusal = refusalLine(inst)
    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end

    local ARGS = {
        get = "enabled", set = "master.alpha 0.5", reset = "master.scale",
        perf = "help",
    }
    for _, verb in ipairs(RESERVED) do
        local lines = say(inst, verb .. (ARGS[verb] and (" " .. ARGS[verb]) or ""))
        for _, line in ipairs(lines) do
            -- `help` is the one verb that carries the line as a NOTICE under its
            -- header rather than as its answer: the index prints in full, because
            -- the player has to be able to SEE `enable` in the list.
            if verb ~= "help" then
                assertTrue(line:find(refusal, 1, true) == nil,
                    "`/mm " .. verb .. "` was refused: " .. line)
            end
        end
    end

    -- THE CASE THAT SETTLED THE REVERSAL: the bare command opens the panel.
    local bare = say(inst, "")
    for _, line in ipairs(bare) do
        assertTrue(line:find(refusal, 1, true) == nil, "the bare `/mm` was refused")
    end
    assertTrue(opened >= 1, "the bare `/mm` must open the settings panel while disabled")

    -- The schema CLI really READ AND WROTE rather than merely answering: repairing
    -- a setting is the whole reason it stays live.
    assertEqual(NS.GetSetting("master.alpha"), 0.5)
    assertEqual(NS.GetSetting("master.scale"), NS.FindSchemaRow("master.scale").default)
end)

test("Disabled 7: the host's `profile` verb answers while disabled, bare and with a name",
function()
    -- The one host verb on the live list. Bare, it lists; with a name, it switches, and the
    -- switch is what can bring a disabled addon back without touching a checkbox.
    -- red under: a `liveVerbs` without `profile`, or none at all.
    local inst, NS = scene()
    NS.db.sv.profiles.Raid = {}
    assertTrue(NS.SetByPath("enabled", false))

    local refusal = refusalLine(inst)
    for _, verb in ipairs(HOST_LIVE) do
        for _, command in ipairs({ verb, verb .. " Raid" }) do
            local lines = say(inst, command)
            assertTrue(#lines >= 1, "`/mm " .. command .. "` said nothing")
            for _, line in ipairs(lines) do
                assertTrue(line:find(refusal, 1, true) == nil,
                    "`/mm " .. command .. "` was refused: " .. line)
            end
        end
    end
    assertEqual(NS.db:GetCurrentProfile(), "Raid", "`/mm profile Raid` did not switch while disabled")
end)

test("Disabled 7: both diagnostics forms reach RunDiagnostics, each once, with no refusal",
    function()
    -- debug-logging-§14 and the audit's diagnostics check: the report is what a
    -- player runs BECAUSE something is wrong, and "disabled" is one of the states
    -- they report from. The walk above proves only that `/mm diagnostics` is not
    -- refused; this pins that BOTH forms, `/mm diagnostics` and
    -- `/mm debug diagnostics`, land in the one helper while the addon is down. The
    -- kit's contract case checks what the report writes; this checks the route.
    -- red under: a `liveVerbs` that drops `diagnostics`, a host gate in front of the
    -- dispatcher, or a `debug` handler that no longer tests `diagnostics` first.
    local inst, NS = scene()
    assertTrue(NS.SetByPath("enabled", false))

    local refusal = refusalLine(inst)
    local calls = 0
    NS.DebugLog.RunDiagnostics = function() calls = calls + 1 return 0 end

    for _, form in ipairs({ "diagnostics", "debug diagnostics" }) do
        local before = calls
        local lines = say(inst, form)
        assertEqual(calls - before, 1, "`/mm " .. form .. "` must run the report once while disabled")
        for _, line in ipairs(lines) do
            assertTrue(line:find(refusal, 1, true) == nil,
                "`/mm " .. form .. "` was refused: " .. line)
        end
    end
end)

test("Disabled 7: every FEATURE verb refuses on exactly one line and reaches no seam", function()
    -- This addon TAKES slash-commands-§2's SHOULD, and the suite pins that choice
    -- so it cannot drift silently: an addon that declined it would assert its
    -- feature verbs act normally instead, and either is conformant.
    --
    -- `lock` is on this list under slash-commands-§8's own ruling -- unlocking a
    -- frame that is not drawn is not a coherent request -- and that says nothing
    -- about what `lock` MEANS in this addon, which is its ratified deviation.
    -- red under: naming a feature verb in a `liveVerbs` array.
    local inst, NS = scene()
    assertTrue(NS.SetByPath("enabled", false))

    local refusal = refusalLine(inst)
    local live = {}
    for _, verb in ipairs(RESERVED) do live[verb] = true end
    for _, verb in ipairs(HOST_LIVE) do live[verb] = true end

    inst.mocks.__resetSvWrites()
    local gated = 0
    for _, entry in ipairs(NS.COMMANDS) do
        local verb = entry[1]
        if not live[verb] then
            gated = gated + 1
            local lines = say(inst, verb)
            assertEqual(#lines, 1, "`/mm " .. verb .. "` said " .. #lines .. " lines")
            assertTrue(lines[1]:find(refusal, 1, true) ~= nil,
                "`/mm " .. verb .. "` did not print the collection's refusal line: " .. lines[1])
        end
    end
    assertTrue(gated >= 6, "only " .. gated .. " feature verbs; the gate proves nothing")

    local writes = inst.mocks.__svWrites()
    assertEqual(#writes, 0, "a refused verb still reached the write seam")
    assertEqual(#shownFrames(inst), 0, "a refused verb still showed something")
end)

test("Disabled 7: under the perf hold alone every FEATURE verb answers the one capture line", function()
    -- slash-commands-§7, *Which refusal, by hold*: `enabled` is on, so `/mm enable` would be false
    -- advice. The live verbs keep answering, and with both holds taken the disabled line wins.
    -- red under: no `isPerfHeld` on settings/Slash.lua's descriptor.
    T.assertLibraryConstant(PERF_LINE, "LibKa0s-Slash-1.0", "PERF_HELD_LINE")
    local inst, NS = scene()
    local live = {}
    for _, verb in ipairs(RESERVED) do live[verb] = true end
    for _, verb in ipairs(HOST_LIVE) do live[verb] = true end
    -- Through the write seam first, as the section asks: the disabled hold taken, then released.
    assertTrue(NS.SetByPath("enabled", false))
    assertTrue(NS.SetByPath("enabled", true))

    local disabled = refusalLine(inst)
    local function assertEachRefuses(want, never)
        inst.mocks.__resetSvWrites()
        local gated = 0
        for _, entry in ipairs(NS.COMMANDS) do
            local verb = entry[1]
            if not live[verb] then
                gated = gated + 1
                local lines = say(inst, verb)
                assertEqual(#lines, 1, "`/mm " .. verb .. "` said " .. #lines .. " lines")
                assertTrue(lines[1]:find(want, 1, true) ~= nil, "`/mm " .. verb .. "` said: " .. lines[1])
                assertTrue(lines[1]:find(never, 1, true) == nil, "`/mm " .. verb .. "` said: " .. lines[1])
            end
        end
        assertTrue(gated >= 6, "only " .. gated .. " feature verbs; the gate proves nothing")
        assertEqual(#inst.mocks.__svWrites(), 0, "a refused verb still reached the write seam")
        assertEqual(#shownFrames(inst), 0, "a refused verb still showed something")
    end

    NS.Perf.Suspend()
    assertEachRefuses(PERF_LINE, disabled)
    for _, command in ipairs({ "version", "get enabled", "perf help", "profile", "probe" }) do
        local lines = say(inst, command)
        assertTrue(#lines >= 1, "`/mm " .. command .. "` said nothing during a capture")
        assertTrue(lines[1]:find(PERF_LINE, 1, true) == nil, "`/mm " .. command .. "` was refused")
    end

    assertTrue(NS.SetByPath("enabled", false))
    assertEachRefuses(disabled, PERF_LINE)
    NS.Perf.Resume()
end)

test("Disabled 7: every refusal site past the dispatcher takes its line from the one helper", function()
    -- The window manager's toggle, Insights' open and the simulator's start are each reached without
    -- the dispatcher too (a menu entry, a key press, a header control), and each used its own words.
    -- red under: any of the three spelling its own line, or the simulator asking for the disabled
    -- line whenever the addon is stood down.
    local inst, NS = scene()
    local function assertSites(want, label)
        local ok, err = NS.WindowManager:Toggle()
        assertFalse(ok, label .. ": Toggle did not refuse")
        assertEqual(err, want, label .. ": Toggle")
        assertEqual(NS.SimHost.Refusal({}), want, label .. ": the simulator's start")
        local n = #inst.mocks.__chat
        assertEqual(NS.InsightsView.Open(), nil, label .. ": Insights opened")
        local lines = chatSince(inst, n)
        assertEqual(#lines, 1, label .. ": Insights said " .. #lines .. " lines")
        assertTrue(lines[1]:find(want, 1, true) ~= nil, label .. ": Insights said " .. lines[1])
    end

    assertEqual(NS.StandDownRefusal(), nil, "an addon that is up refuses nothing")
    NS.Perf.Suspend()
    assertSites(PERF_LINE, "perf")
    assertTrue(NS.SetByPath("enabled", false))
    assertSites(refusalLine(inst), "both holds")
    NS.Perf.Resume()
    assertSites(refusalLine(inst), "disabled")
    assertTrue(NS.SetByPath("enabled", true))
end)

-- ---------------------------------------------------------------------------
-- 8. The launcher
-- ---------------------------------------------------------------------------

test("Disabled 8: left-click opens the panel and writes nothing, in either state",
function()
    -- The audit found a minimap button with NO disabled gate at all, so clicking
    -- it wrote the stored tree of an addon the player had switched off: this
    -- addon's old rung-(a) left click drove `WindowManager:Toggle`, which writes
    -- each window's stored `shown`. Launcher minor 4 (launcher-§2, v2.67.0)
    -- removes that path: the left button only opens the settings panel, which is
    -- setup and where the addon is re-enabled, so it needs no gate.
    -- red under: an `openSettings` that reached WindowManager:Toggle again.
    local inst, NS = scene()
    assertTrue(NS.SetByPath("enabled", false))

    local obj = NS.Launcher.Object and NS.Launcher:Object()
    assertTrue(obj ~= nil and type(obj.OnClick) == "function", "no LDB object to click")

    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    inst.mocks.__resetSvWrites()
    local chatN = #inst.mocks.__chat
    obj.OnClick(obj, "LeftButton")

    assertEqual(opened, 1, "a disabled left click must open the settings panel")
    assertEqual(#chatSince(inst, chatN), 0, "the left click printed a line")
    assertEqual(#inst.mocks.__svWrites(), 0, "a disabled left click wrote SavedVariables")
    assertEqual(#shownFrames(inst), 0, "a disabled left click showed a window")
end)

test("Disabled 8b: right-click opens the menu with only Enabled live, and writes nothing",
function()
    -- Step 8's other half: the right button opens the options menu, which the
    -- library draws and grays from the descriptor's `isEnabled`. While disabled
    -- only Enabled is clickable; Locked, Test mode, Sim mode and Show window are grayed, and
    -- opening the menu (or clicking a grayed entry) writes no SavedVariables,
    -- shows no frame and prints no line. The menu fake is the addon-local
    -- tests/mock_menu.lua, installed the way tests/test_launchersetup.lua does.
    -- red under: a menu builder that ignored isEnabled (every entry live, so a
    -- grayed Show window would toggle the windows and write their stored `shown`).
    local inst, NS = scene()
    assertTrue(NS.SetByPath("enabled", false))

    local obj = NS.Launcher.Object and NS.Launcher:Object()
    assertTrue(obj ~= nil and type(obj.OnClick) == "function", "no LDB object to click")

    local menu = assert(loadfile(T.root .. "/tests/mock_menu.lua"))()(inst.mocks)
    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    inst.mocks.__resetSvWrites()
    local chatN = #inst.mocks.__chat
    obj.OnClick({}, "RightButton")

    assertEqual(menu.opens, 1, "a disabled right click must open the options menu")
    assertEqual(opened, 0, "a right click that found its menu does not also open the panel")
    local m = menu.last
    assertTrue(m:Find("Enabled").enabled, "Enabled must stay clickable while disabled")
    for _, prefix in ipairs({ "Locked", "Test mode", "Sim mode", "Show window" }) do
        local entry = m:Find(prefix)
        assertTrue(entry ~= nil, "no menu entry " .. prefix)
        assertFalse(entry.enabled, prefix .. " is not grayed while disabled")
        assertEqual(m:Click(prefix), nil, "a grayed " .. prefix .. " answered a click")
    end

    assertEqual(#chatSince(inst, chatN), 0, "the right click printed a line")
    assertEqual(#inst.mocks.__svWrites(), 0, "a disabled right click wrote SavedVariables")
    assertEqual(#shownFrames(inst), 0, "a disabled right click showed a window")
end)

test("Disabled 8c: the key press refuses exactly as /mm toggle does", function()
    -- Step 8 as launcher-§6 extends it: the Show window entry's key binding is a
    -- feature surface, and a key cannot be grayed the way the menu entry is. The
    -- launcher's handler calls the verb's own handler directly, which bypasses the
    -- dispatcher's disabled gate, so the press carries that refusal itself: one line,
    -- the very line `/mm toggle` prints, no write and no window. Under the perf hold
    -- alone the addon is not disabled, so the press prints the capture line instead,
    -- never the disabled one.
    -- red under: a guard that printed the disabled line whenever the addon is stood
    -- down (it would name `/mm enable` mid-capture).
    local inst, NS = scene()
    local button = inst.mocks.__frameByName["MultiMetersToggleWindows"]
    assertTrue(button ~= nil, "no Show window binding button")
    local function press()
        local chatN = #inst.mocks.__chat
        button:GetScript("OnClick")(button, "LeftButton", true)
        return chatSince(inst, chatN)
    end

    -- Disabled.
    assertTrue(NS.SetByPath("enabled", false))
    local want = say(inst, "toggle")
    assertEqual(#want, 1, "/mm toggle printed " .. #want .. " lines while disabled")
    inst.mocks.__resetSvWrites()
    local got = press()
    assertEqual(#got, 1, "a disabled press printed " .. #got .. " lines")
    assertEqual(got[1], want[1], "a disabled press did not refuse as /mm toggle does")
    assertTrue(got[1]:find(refusalLine(inst), 1, true) ~= nil, "not the disabled line: " .. got[1])
    assertEqual(#inst.mocks.__svWrites(), 0, "a disabled press wrote SavedVariables")
    assertEqual(#shownFrames(inst), 0, "a disabled press showed a window")

    -- The perf hold alone.
    assertTrue(NS.SetByPath("enabled", true))
    NS.Perf.Suspend()
    local shown = NS.WindowManager:AnyShown()
    local perfWant = say(inst, "toggle")
    assertEqual(#perfWant, 1, "/mm toggle printed " .. #perfWant .. " lines under the perf hold")
    inst.mocks.__resetSvWrites()
    local perfGot = press()
    local after = NS.WindowManager:AnyShown()
    local writes = #inst.mocks.__svWrites()
    NS.Perf.Resume()

    assertEqual(#perfGot, 1, "a press under the perf hold printed " .. #perfGot .. " lines")
    assertEqual(perfGot[1], perfWant[1], "a perf-hold press did not answer as /mm toggle does")
    assertTrue(perfGot[1]:find(PERF_LINE, 1, true) ~= nil, "not the capture line: " .. perfGot[1])
    assertEqual(after, shown, "a perf-hold press changed the windows")
    assertEqual(writes, 0, "a perf-hold press wrote SavedVariables")
end)

-- ---------------------------------------------------------------------------
-- 9. Restoration, from CURRENT state
-- ---------------------------------------------------------------------------

test("Disabled 9: re-enabling restores the registration set it had, and nothing more", function()
    -- red under: a standUp that skipped a module's OnEnable or the bus replay (one missing), or one
    --            that registered an event the first enable did not (one extra).
    local inst, NS = scene()
    local before = regSet(inst)

    assertTrue(NS.SetByPath("enabled", false))
    assertTrue(NS.SetByPath("enabled", true))

    local after = regSet(inst)
    for _, key in ipairs(sortedKeys(before)) do
        assertTrue(after[key] ~= nil, "not restored: " .. key)
    end
    for _, key in ipairs(sortedKeys(after)) do
        assertTrue(before[key] ~= nil, "registered only after re-enabling: " .. key)
    end
end)

test("Disabled 9: the rebuild reflects a setting changed WHILE disabled", function()
    -- performance-§6's restore-from-current-state rule, and the case that tells a
    -- replay from a rebuild: a window created while the addon was off must come
    -- back with the others, not be forgotten because it was not in the snapshot.
    -- red under: `WindowManager:Resume` skipping its `Init()`.
    local _, NS = scene()
    local beforeCount = #NS.WindowManager.All()

    assertTrue(NS.SetByPath("enabled", false))
    local ok = NS.WindowManager.Create and NS.WindowManager:Create("Late")
    assertTrue(ok ~= nil and ok ~= false, "the fixture needs a window created while disabled")
    assertTrue(NS.SetByPath("enabled", true))

    assertEqual(#NS.WindowManager.All(), beforeCount + 1,
        "a window created while disabled was not rebuilt")
end)

-- ---------------------------------------------------------------------------
-- 10. The latch
-- ---------------------------------------------------------------------------

test("Disabled 10: releasing one hold does not resurrect an addon the other holds down",
function()
    -- THE TRAP, and it is reachable in game: `/mm disable` is a live verb, so a
    -- player can switch the addon off DURING a suspended capture -- and `/mm
    -- enable` is live too, so they can switch it back on there as well. A resume
    -- that called a bare stand-up would bring the addon back mid-capture and
    -- silently ruin the run.
    -- red under: a `StandUp()` called directly from Perf's Resume, or from the
    --            enable verb, instead of going through release-and-re-evaluate.
    local inst, NS = scene()

    -- perf first, then disabled.
    NS.Perf.Suspend()
    assertTrue(NS.SetByPath("enabled", false))
    NS.Perf.Resume()
    assertEqual(select(2, regSet(inst)), 0,
        "releasing `perf` stood the addon up while `disabled` was still held")

    assertTrue(NS.SetByPath("enabled", true))
    assertTrue(select(2, regSet(inst)) > 0, "the last release must stand the addon up")

    -- And in the other order.
    assertTrue(NS.SetByPath("enabled", false))
    NS.Perf.Suspend()
    assertTrue(NS.SetByPath("enabled", true))
    assertEqual(select(2, regSet(inst)), 0,
        "releasing `disabled` stood the addon up while `perf` was still held")
    NS.Perf.Resume()
    assertTrue(select(2, regSet(inst)) > 0)
end)

test("Disabled 10: the perf hold is session-only and the disabled hold is stored", function()
    -- The two holds have different lifetimes and neither inherits the other's
    -- rule. `perf` re-taken across a reload would leave a player's addon dead with
    -- no visible cause; `disabled` NOT surviving one is the whole point of the
    -- setting.
    local inst, NS = scene()
    NS.Perf.Suspend()
    assertTrue(NS.SetByPath("enabled", false))

    local holds = NS.lifecycle:Holds()
    assertEqual(table.concat(holds, ","), "disabled,perf")

    local writes = inst.mocks.__svWrites()
    local stored = {}
    for _, w in ipairs(writes) do
        if tostring(w.path):find("perf", 1, true) then stored[#stored + 1] = w.path end
    end
    assertEqual(#stored, 0, "the perf hold reached SavedVariables: "
        .. table.concat(stored, ", "))
    assertEqual(NS.GetSetting("enabled"), false, "the disabled hold IS the stored setting")
end)

-- ---------------------------------------------------------------------------
-- 11. The bus record
-- ---------------------------------------------------------------------------
--
-- Every bus receiver that is not an AceAddon module owns a private target from
-- `NS.NewBusTarget()`, and the record behind that factory is what lets step 3 take
-- those registrations down and step 9 put them back. Written BEFORE the record moved
-- onto LibKa0s-Bus-1.0 (LibKa0s v1.55.0, docs/revendor/2026-09-23-v1.55.0/) and green against
-- the hand-written one it replaced: what a receiver can observe is whether a message
-- reaches it, so that is what these assert -- not the record's internals.

--- A probe receiver on the addon's own factory, counting deliveries of `message`.
local function probe(NS, message)
    local seen = { n = 0 }
    seen.target = NS.NewBusTarget()
    seen.target:RegisterMessage(message, function() seen.n = seen.n + 1 end)
    return seen
end

test("Disabled 11: a bus receiver goes down with the addon and comes back with it", function()
    -- red under: a stand-down that skips the bus record (the receiver still hears
    -- the message while disabled), or a stand-up that forgets to replay it.
    local _, NS = scene()
    local MSG = NS.Constants.MSG
    local seen = probe(NS, MSG.ZONE_CHANGED)

    NS:SendMessage(MSG.ZONE_CHANGED)
    assertEqual(seen.n, 1, "the probe never heard the message while enabled")

    assertTrue(NS.SetByPath("enabled", false))
    NS:SendMessage(MSG.ZONE_CHANGED)
    assertEqual(seen.n, 1, "a disabled addon's bus receiver still heard the message")

    assertTrue(NS.SetByPath("enabled", true))
    NS:SendMessage(MSG.ZONE_CHANGED)
    assertEqual(seen.n, 2, "the receiver was not put back when the addon came back")
end)

test("Disabled 11: a receiver its owner retired stays retired across the round trip", function()
    -- `WindowProto:UnregisterBus` on a destroyed window is the real caller: a stand-up
    -- that resurrected what its owner dropped would wake a window nobody can see.
    -- red under: a record that the Unregister* wrappers do not clear.
    local _, NS = scene()
    local MSG = NS.Constants.MSG
    local all = probe(NS, MSG.ZONE_CHANGED)
    local one = probe(NS, MSG.ZONE_CHANGED)
    all.target:UnregisterAllMessages()
    one.target:UnregisterMessage(MSG.ZONE_CHANGED)

    assertTrue(NS.SetByPath("enabled", false))
    assertTrue(NS.SetByPath("enabled", true))
    NS:SendMessage(MSG.ZONE_CHANGED)
    assertEqual(all.n, 0, "UnregisterAllMessages was undone by the stand-up")
    assertEqual(one.n, 0, "UnregisterMessage was undone by the stand-up")
end)

test("Disabled 11: a receiver that subscribes while disabled hears the bus once enabled", function()
    -- The settings panel and a window created while the addon is off both do this.
    -- red under: a stand-up that replays only what was recorded before the stand-down.
    local _, NS = scene()
    local MSG = NS.Constants.MSG
    assertTrue(NS.SetByPath("enabled", false))
    local late = probe(NS, MSG.ZONE_CHANGED)
    assertTrue(NS.SetByPath("enabled", true))
    NS:SendMessage(MSG.ZONE_CHANGED)
    assertEqual(late.n, 1, "a subscription made while disabled never went live")
end)

test("Disabled 11: a subscription made while disabled is recorded, not made", function()
    -- LibKa0s-Bus-1.0's while-down rule: a registration on a tracked target while the
    -- bus is down goes into the record and goes live at StandUp. So a stood-down addon
    -- registers NOTHING, structurally, rather than by each receiver remembering to ask
    -- the latch first. The hand-written record this replaced made it live at once.
    -- red under: a bus that makes the raw registration while down.
    local inst, NS = scene()
    local MSG = NS.Constants.MSG
    assertTrue(NS.SetByPath("enabled", false))
    local late = probe(NS, MSG.ZONE_CHANGED)
    NS:SendMessage(MSG.ZONE_CHANGED)
    assertEqual(late.n, 0, "a receiver subscribed while disabled heard the bus while disabled")
    assertEqual(select(2, regSet(inst)), 0, "the late subscription reached the registry")
    assertTrue(NS.SetByPath("enabled", true))
    NS:SendMessage(MSG.ZONE_CHANGED)
    assertEqual(late.n, 1)
end)

test("Disabled 11: standUp brings the bus up FIRST, before any module re-enables", function()
    -- The order is what makes the rule above safe: a module's OnEnable, or a window
    -- WindowManager:Resume builds, registers on a bus that is already up, so it is live
    -- at once and anything published later in the stand-up reaches it.
    -- red under: `NS.BusStandUp()` anywhere below `NS:OnEnable()` in standUp.
    local _, NS = scene()
    local order = {}
    for _, key in ipairs({ "BusStandUp", "OnEnable" }) do
        local original = NS[key]
        NS[key] = function(...)
            order[#order + 1] = key
            return original(...)
        end
    end
    assertTrue(NS.SetByPath("enabled", false))
    assertTrue(NS.SetByPath("enabled", true))
    assertEqual(table.concat(order, ","), "BusStandUp,OnEnable")
end)

-- ---------------------------------------------------------------------------
-- 12. Every show path holds the latch
-- ---------------------------------------------------------------------------
--
-- NS.ShouldShow reads the latch as step 0, but three paths put a window on screen
-- WITHOUT asking the ladder: WindowProto:Show (the test-mode exit and `/mm
-- toggle`), and Window.New arming the refresh clock. Each is asserted on the
-- window frames that path touches, never on a global shown count: kit 26's
-- CreateFrame starts a frame shown.

--- Is any window frame on screen? The window's own frame, from the manager's
--- registry, so a survivor is one the path under test actually touched.
local function anyWindowShown(NS)
    for _, w in ipairs(NS.WindowManager.All()) do
        if w.frame and w.frame:IsShown() then return true end
    end
    return false
end

test("Disabled 10: unticking Test mode while disabled re-shows nothing", function()
    -- The manual test-mode exit keeps windows on screen through WindowProto:Show,
    -- which skips the ladder. Standing down is not a reason to keep anything up.
    -- red under: reverting BOTH WindowProto:Show's latch guard and the SetTestMode
    --            keepShown check back to the perf-only `NS.Perf.suspended`. The two
    --            cover for each other on this path, so either alone stays green here;
    --            the Show() guard on its own is pinned by the test below.
    local _, NS = scene()
    assertTrue(NS.SetByPath("enabled", false))
    assertFalse(anyWindowShown(NS), "the fixture needs the stand-down to hide")

    NS.WindowManager:SetTestMode(true)
    NS.WindowManager:SetTestMode(false)
    for _, w in ipairs(NS.WindowManager.All()) do
        assertFalse(w.frame:IsShown(), "a window re-showed while disabled: " .. tostring(w.id))
    end
end)

test("Disabled 10: an explicit WindowProto:Show while stood down refuses and shows nothing",
function()
    -- The Show() guard pinned directly. Disabled 10 reaches it only through
    -- SetTestMode, whose own keepShown check covers for it, and `/mm toggle` refuses
    -- before it ever calls Show, so neither of those notices the guard going.
    -- red under: deleting WindowProto:Show's IsStoodDown guard.
    local _, NS = scene()
    local M = NS.WindowManager
    assertTrue(#M.All() >= 1, "the fixture needs a window")

    local function assertRefused(label)
        for _, w in ipairs(M.All()) do
            w.forcedShow = nil   -- the fixture's own shows may have set it; measure only Show()'s
            assertFalse(w:Show(), label .. ": Show() did not refuse on window " .. tostring(w.id))
            assertFalse(w.frame and w.frame:IsShown() or false,
                label .. ": Show() put window " .. tostring(w.id) .. " on screen")
            assertTrue(w.forcedShow == nil,
                label .. ": Show() recorded a forced show on window " .. tostring(w.id))
        end
    end

    assertTrue(NS.SetByPath("enabled", false))
    assertRefused("disabled")
    assertTrue(NS.SetByPath("enabled", true))

    NS.Perf.Suspend()
    assertRefused("perf suspend")
    NS.Perf.Resume()
end)

test("Disabled 11: /mm toggle under a perf suspend shows nothing and says why", function()
    -- The slash gate refuses it with the capture line; M:Toggle's own refusal, for the
    -- callers past the gate, is pinned in "Disabled 7" above.
    -- red under: no `isPerfHeld` on settings/Slash.lua's descriptor.
    local inst, NS = scene()
    NS.Perf.Suspend()
    assertFalse(anyWindowShown(NS), "the fixture needs suspend to hide")

    local lines = say(inst, "toggle")
    assertFalse(anyWindowShown(NS), "/mm toggle showed a window during a perf suspend")
    assertTrue(#lines >= 1, "/mm toggle printed nothing")
    assertTrue(lines[#lines]:find(PERF_LINE, 1, true) ~= nil,
        "the last line is not the capture line: " .. tostring(lines[#lines]))
    NS.Perf.Resume()
end)

test("Disabled 12: a window created while disabled carries no OnUpdate, and enable arms it",
function()
    -- slash-commands-§7: every OnUpdate is cleared, and none is armed for the rest
    -- of the run. Create is reachable from the settings panel while disabled.
    -- red under: Window.New arming the OnUpdate unconditionally.
    local _, NS = scene()
    local M = NS.WindowManager
    assertTrue(NS.SetByPath("enabled", false))
    local before = #M.All()
    assertTrue(M:Create("Stood Down"))
    local all = M.All()
    assertEqual(#all, before + 1)
    assertTrue(all[#all].frame:GetScript("OnUpdate") == nil,
        "a window created while disabled was armed with an OnUpdate")

    assertTrue(NS.SetByPath("enabled", true))
    for _, w in ipairs(M.All()) do
        assertTrue(w.frame:GetScript("OnUpdate") ~= nil,
            "enable left a window without its OnUpdate: " .. tostring(w.id))
    end
end)

-- ---------------------------------------------------------------------------
-- 13. Test mode across a stand-down and a fight (preview-mode, MM-A-53)
-- ---------------------------------------------------------------------------
--
-- Test mode ends when combat starts, on an event a stood-down addon no longer hears. So the
-- stand-up asks whether a fight is under way before it brings the windows back.

--- Each hold's way down and way back up.
local TEST_MODE_HOLDS = {
    disabled = {
        down = function(NS) assertTrue(NS.SetByPath("enabled", false)) end,
        up   = function(NS) assertTrue(NS.SetByPath("enabled", true)) end,
    },
    perf = {
        down = function(NS) NS.Perf.Suspend() end,
        up   = function(NS) NS.Perf.Resume() end,
    },
}

--- Test mode on, down by `hold`, then up again, in a fight or out of one. The chat lines are the
--- ones the stand-up printed.
local function testModeAcross(hold, inCombat)
    local inst, NS = scene()
    NS.Database.GetWindows()[1].visibility.hideInCombat = true
    -- The scene's own Show outranks the rules; only what the stand-up does is measured here.
    for _, w in ipairs(NS.WindowManager.All()) do w.forcedShow = nil end
    assertTrue(NS.WindowManager:SetTestMode(true))
    TEST_MODE_HOLDS[hold].down(NS)
    assertFalse(anyWindowShown(NS), "the fixture needs the stand-down to hide")
    if inCombat then
        inst.mocks.setInCombat(true)
        inst.mocks.__fire("PLAYER_REGEN_DISABLED")
    end
    assertTrue(NS.WindowManager:IsTest(), "the stand-down itself does not end test mode")
    local n = #inst.mocks.__chat
    TEST_MODE_HOLDS[hold].up(NS)
    local ended = 0
    for _, line in ipairs(chatSince(inst, n)) do
        if tostring(line):find(NS.L["Test mode off \226\128\148 combat started"], 1, true) then ended = ended + 1 end
    end
    return NS, ended
end

for _, hold in ipairs({ "disabled", "perf" }) do
    test("Disabled 13: standing up from the " .. hold .. " hold in a fight ends test mode, said once", function()
        -- red under: core/LifecycleSetup.lua's standUp without EndTestModeIfFighting.
        local NS, ended = testModeAcross(hold, true)
        assertFalse(NS.WindowManager:IsTest(), "test mode came back in a fight")
        assertEqual(ended, 1, "the line saying so")
        for _, w in ipairs(NS.WindowManager.All()) do
            assertFalse(w.testStrip:IsShown(), "the test strip is up in a fight")
        end
        assertFalse(NS.WindowManager.All()[1].frame:IsShown(),
            "the ending overruled a window's hide-in-combat rule")
    end)
end

test("Disabled 13: standing up out of combat leaves test mode on and says nothing", function()
    -- red under: the stand-up, or the stand-down, ending test mode whatever the player is doing.
    for hold in pairs(TEST_MODE_HOLDS) do
        local NS, ended = testModeAcross(hold, false)
        assertTrue(NS.WindowManager:IsTest(), hold .. ": test mode went with the stand-down")
        assertEqual(ended, 0, hold .. ": a line about combat with no combat")
        assertTrue(anyWindowShown(NS), hold .. ": no window came back")
    end
end)

--- How many buffered console lines contain `needle` (a plain find).
local function countLines(NS, needle)
    local n = 0
    for _, line in ipairs(NS.DebugLog.buffer) do
        if tostring(line):find(needle, 1, true) then n = n + 1 end
    end
    return n
end

test("Disabled: the stand-down and the stand-up are one [Lifecycle] line each, naming the holds", function()
    -- debug-logging-§8, Diagnosis: the addon's own enable and stand-down edges.
    -- `disabled` is the player's switch and a perf capture's hold is not, so
    -- the down line names which one took the addon down. The lines are the
    -- LIBRARY'S (Lifecycle minor 3), through the `debug` core/LifecycleSetup.lua
    -- passes, and the host writes none of its own (debug-logging-§4).
    -- red under: no `debug` on the Lifecycle descriptor; the host's old [Init]
    -- pair put back in standDown / standUp.
    local _, NS = scene()
    NS.State.debug = true
    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(countLines(NS, "[Lifecycle] stood down: added disabled (holds: disabled)"), 1,
        "the stand-down was not traced with its hold: " .. tostring(NS.DebugLog:LastLine()))
    assertTrue(NS.SetByPath("enabled", true))
    assertEqual(countLines(NS, "[Lifecycle] stood up: released disabled (holds: none)"), 1,
        "the stand-up was not traced")
    assertEqual(countLines(NS, "stood down"), 1, "the stand-down edge was written twice")
    assertEqual(countLines(NS, "stood up"), 1, "the stand-up edge was written twice")
end)
