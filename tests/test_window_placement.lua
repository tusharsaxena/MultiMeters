-- tests/test_window_placement.lua — modules/Window_Placement.lua: where a
-- window sits, how big it is, whether it moves, and whether it is on screen.
--
-- Peeled out of tests/test_window.lua alongside the module it mirrors. Two
-- separate things live here and they meet at the lock.
--
-- GEOMETRY, and rule R3. A StatusBar handed a secret meter value is marked
-- HasSecretValues and its POSITION data goes secret with it, so drag and resize
-- act on a bare ANCHOR frame that never holds a value; the visible frame is
-- anchored to it and every other coordinate comes from config. The save cases
-- below prove that the hard way — they POISON `GetPoint`, `GetWidth` and
-- `GetHeight` on the value-carrying frame and then drive a save through them, so
-- a read that crept back in is a stack trace rather than something a reviewer
-- has to spot.
--
-- THE SHOW LADDER. Whether a window is drawn at all is a ladder, and the order
-- of its rungs is the whole point: a perf suspend sits above even the master
-- enable, an explicit `/mm show` outranks every CONTEXT rule but not the master
-- switch or a suspend, and a zone change is what makes an explicit show stale.
-- The edge cases underneath it — combat, vehicles, gliding — are about a state
-- that lags its own event, which is why a settle pass exists and why it is
-- scheduled ONCE however many edges land together.
--
-- THE FIXTURE IS DUPLICATED, DELIBERATELY. `scene()` and the group data under it
-- are copied from tests/test_window.lua rather than shared: ~50 lines are
-- cheaper to keep in three places than a fourth file every suite loads and
-- nobody proves anything about.


local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil

local CURRENT = 1

local ALPHA = "Player-1-0000000A"
local BETA  = "Player-1-0000000B"

local GROUP = {
    { guid = ALPHA, name = "Alpha", class = "PALADIN", role = "TANK"    },
    { guid = BETA,  name = "Beta",  class = "PRIEST",  role = "HEALER"  },
}

local function src(guid, total, opts)
    opts = opts or {}
    return {
        sourceGUID      = guid,
        name            = opts.name or guid,
        classFilename   = opts.class or "MAGE",
        totalAmount     = total,
        amountPerSecond = opts.rate or 1,
    }
end

--- A loaded instance, a group, a session, and ONE live window instance whose
--- config has been made unconditionally visible and locked.
---
--- Locked matters: an unlocked window implies preview mode (a player
--- positioning a window at a target dummy needs a full grid), and preview data
--- never touches the provider — which would make every case below vacuous.
local function scene(opts)
    opts = opts or {}
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks

    mocks.setGroup(GROUP)
    NS.Roster.Refresh()
    mocks.setSession(CURRENT, "*", {
        combatSources = opts.sources or { src(ALPHA, 100), src(BETA, 50) },
        maxAmount     = 100,
        totalAmount   = 150,
    })
    mocks.setSessionDuration(CURRENT, 212)
    if opts.restricted then mocks.setRestricted(true) end

    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked  = true
    cfg.visibility    = { dungeon = true, raid = true, arena = true,
                          battleground = true, world = true,
                          hideWhenSolo = false, hideInVehicle = false }
    cfg.data.sortMode = opts.sortMode or "provider"
    -- The shipped default is Overall; these fixtures seed the CURRENT session,
    -- so the window is pointed at it explicitly rather than every case having to
    -- seed two sessions to assert one thing.
    cfg.data.sessionType = CURRENT
    if opts.configure then opts.configure(cfg) end

    local window = NS.Window.New(cfg)
    window:RefreshVisibility()
    return inst, window, cfg
end

test("Closing HIDES the window; it never deletes it", function()
    -- `/mm toggle` and the X are the same action. A window you closed comes back
    -- with every setting and every column exactly as you left it; deleting one is
    -- a Windows-page action behind a confirmation.
    local inst, window = scene()
    local before = #inst.NS.Database.GetWindows()

    window:Hide("closed")
    assertEqual(window.frame:IsShown(), false)
    assertEqual(#inst.NS.Database.GetWindows(), before,
        "the configuration survives being closed")
end)

test("Dragging moves the ANCHOR, never the frame that holds the cells", function()
    local _, window, cfg = scene()
    cfg.frame.locked = false
    window:RefreshUpvalues()

    -- Dragging is the TITLE BAR's job. The body no longer takes the mouse at all,
    -- because taking it stole every hover from the cells underneath — and since a
    -- window ships unlocked, that meant tooltips did not work by default.
    window.dragBar:_run("OnDragStart")
    assertEqual(window.anchor.__moves, 1)
    assertNil(window.frame.__moves, "the value-carrying frame is never moved directly")

    window.dragBar:_run("OnDragStop")
    assertEqual(window.anchor.__stops, 1)
end)

test("A locked window refuses the drag entirely", function()
    local _, window, cfg = scene()
    cfg.frame.locked = true
    window:RefreshUpvalues()

    window.dragBar:_run("OnDragStart")
    assertNil(window.anchor.__moves, "a locked window does not move")
end)

test("SavePosition reads GetPoint off the anchor and off nothing else", function()
    local inst, window, cfg = scene()

    -- Poison the visible frame's getter. Reading position back off a frame whose
    -- cells have held a secret is exactly rule R3's prohibition; it would work
    -- today and become a Lua error the first time a cell received a value.
    window.frame.GetPoint = function()
        error("rule R3: GetPoint was read off the value-carrying frame", 2)
    end

    window.anchor:ClearAllPoints()
    window.anchor:SetPoint("TOPLEFT", inst.mocks.UIParent, "TOPLEFT", 120, -80)
    window:SavePosition()

    assertEqual(cfg.frame.position.point, "TOPLEFT")
    assertEqual(cfg.frame.position.x, 120)
    assertEqual(cfg.frame.position.y, -80)
end)

test("SaveSize uses the size OnSizeChanged was handed, never a getter", function()
    local _, window, cfg = scene()

    window.frame.GetWidth = function() error("rule R3: GetWidth off the frame", 2) end
    window.frame.GetHeight = function() error("rule R3: GetHeight off the frame", 2) end

    -- The handler ARGUMENTS are the new size. Taking them there keeps the resize
    -- path from ever asking a frame a question.
    window.anchor:_run("OnSizeChanged", 640.4, 300.6)
    window:SaveSize()

    assertEqual(cfg.frame.width, 640)
    assertEqual(cfg.frame.height, 301)
end)

test("The window refuses to be dragged smaller than the grid needs", function()
    -- Enforced by the CLIENT through SetResizeBounds rather than by clamping in
    -- Lua on every tick, so there is no frame in which the window is drawn at an
    -- illegal size.
    -- red under: never calling SetResizeBounds.
    local inst, window, cfg = scene()
    local Const = inst.NS.Constants
    window:ApplyConfig()

    local minW, minH = window.anchor:GetResizeBounds()
    assertEqual(minW, window.layout.minWidth)
    assertEqual(minH, window.layout.minHeight)

    -- The height floor is the title bar, the column-header strip and ONE row: a
    -- window with room for no rows shows nothing, which is not a size anybody
    -- means to drag to.
    local pad = cfg.frame.padding or 6
    assertEqual(minH, pad * 2 + window.layout.titleHeight
        + window.layout.headerHeight + (cfg.rows.height or 16))
    assertTrue(minW >= Const.NAME_COLUMN_WIDTH + #window.layout.columns * Const.COLUMN_MIN_WIDTH)
end)

test("The shipped floor counts the 30px title bar, and a lower stored height draws at it", function()
    -- 2 * 6 padding + 26 bar + 16 labels + one 16px row = 70 (62 before the bar
    -- grew). The Height slider goes to 60, so a stored height under the floor is
    -- drawn AT the floor -- never with its one reserved row past the bottom edge
    -- -- and the stored value is left alone.
    -- red under: SetSize(width, frameCfg.height) with no floor.
    local _, window, cfg = scene()
    window:ApplyConfig()
    assertEqual(window.layout.minHeight, 70)

    cfg.frame.height = 60
    window:ApplyConfig()
    assertEqual(window.anchor:GetHeight(), 70, "drawn under the layout's own floor")
    assertEqual(cfg.frame.height, 60, "the stored height was rewritten")

    cfg.frame.height = 220
    window:ApplyConfig()
    assertEqual(window.anchor:GetHeight(), 220, "a height above the floor is drawn as stored")
end)

-- ---------------------------------------------------------------------------
-- The show ladder
-- ---------------------------------------------------------------------------

test("ShouldShow STEP 0 is THE LATCH, above even test mode", function()
    local inst = T.load()
    local NS = inst.NS
    local cfg = NS.Database.GetWindows()[1]
    cfg.visibility.world = true
    cfg.visibility.hideWhenSolo = false

    assertEqual(select(2, NS.ShouldShow(cfg)), "shown")

    -- Nothing may re-show a window behind suspend's back — not preview, not the
    -- master enable, not a context change (performance-§6).
    NS.State.SetTestMode(true)
    NS.Perf.Suspend()
    local show, reason = NS.ShouldShow(cfg)
    NS.Perf.Resume()
    NS.State.SetTestMode(false)

    assertEqual(show, false)
    assertEqual(reason, "suspended")
end)

test("ShouldShow's ladder reads master enable, then test mode, then context", function()
    local inst = T.load()
    local NS = inst.NS
    local cfg = NS.Database.GetWindows()[1]

    -- Through the write seam: the ladder reads the LATCH now, and only the seam's
    -- onChange takes the `disabled` hold (slash-commands-§7).
    assertTrue(NS.SetByPath("enabled", false))
    assertEqual(select(2, NS.ShouldShow(cfg)), "disabled")
    assertTrue(NS.SetByPath("enabled", true))

    -- The open world ships ON now, so the fixture has to switch it off itself to
    -- get a context that refuses — which is the step this case is measuring.
    cfg.visibility.world = false
    -- ...refused by context...
    assertEqual(NS.ShouldShow(cfg), false)
    -- ...until test mode, which shows regardless: the whole point is to lay a
    -- layout out wherever the player happens to be standing.
    --
    -- ONE-WAY. Test mode can force a window ON and never forces one off, which is
    -- what stops `/mm test` from reading as a close button with a confusing name.
    NS.State.SetTestMode(true)
    local show, reason = NS.ShouldShow(cfg)
    NS.State.SetTestMode(false)
    assertEqual(show, true)
    assertEqual(reason, "test")

    assertEqual(select(2, NS.ShouldShow(nil)), "no window")
end)

test("RefreshVisibility shows, hides, and marks dirty exactly once on the way in", function()
    local inst, window, cfg = scene()
    assertEqual(window:IsShown(), true)

    cfg.visibility.world = false
    inst.mocks.setInstance(nil)
    local show, reason = window:RefreshVisibility()
    assertEqual(show, false)
    assertEqual(reason, "world")
    assertEqual(window:IsShown(), false)
    assertEqual(#window.pool.active, 0, "hiding releases the rows")

    cfg.visibility.world = true
    window.dirty = false
    assertEqual(window:RefreshVisibility(), true)
    assertEqual(window.dirty, true)
    assertEqual(window.elapsed, window.throttle, "it draws on the next tick, not in 0.25s")
end)

test("An explicit Show draws on the next tick too, not a throttle later", function()
    -- The `/mm toggle` half of the same fact. Show puts the frame on screen
    -- itself rather than going through RefreshVisibility, so it did not inherit
    -- that file's clock nudge: the chrome appeared instantly and the rows landed
    -- up to a full `data.throttle` later, which reads as the window assembling
    -- itself in two stages.
    -- red under: WindowProto:Show leaving `elapsed` where the hide left it.
    local _, window = scene()
    window:Hide("toggled")
    window.dirty, window.elapsed = false, 0

    window:Show()
    assertTrue(window.dirty, "the request marks it dirty")
    assertEqual(window.elapsed, window.throttle,
        "and hands the clock a full tick, so the first draw is the next frame")
end)

test("Leaving test mode does not close the window", function()
    -- Test mode forces a window visible. Without a matching Show on the way out,
    -- turning it off just stopped forcing and the ordinary visibility rules hid a
    -- window the player was looking at — so `/mm test` read as a close button
    -- with a confusing name.
    -- red under: dropping the Show loop from settings/Slash.lua's doTest.
    local inst = T.load()
    local cfg = inst.NS.Database.GetWindows()[1]
    cfg.visibility = { dungeon = false, raid = false, arena = false,
                       battleground = false, world = false,
                       hideWhenSolo = false, hideInVehicle = false }
    inst.NS.WindowManager:Init()

    inst.NS.Slash:OnSlash("test on")
    assertTrue(inst.NS.WindowManager.All()[1]:IsShown(), "test mode forces it visible")

    inst.NS.Slash:OnSlash("test off")
    assertTrue(inst.NS.WindowManager.All()[1]:IsShown(),
        "and leaving test mode is not the same keystroke as closing it")
end)

test("A player-state edge re-runs the show ladder on the window itself", function()
    -- THE BUG THE FIRST CUT OF THE PLAYER-STATE RULES SHIPPED WITH. The rules
    -- lived in modules/Visibility.lua and were correct; the window never asked
    -- them again. modules/Visibility.lua is a PREDICATE and publishes nothing by
    -- design, and WindowProto:RefreshVisibility only runs off a bus message — so
    -- a rule with no message the WINDOW listens to takes effect on the next zone
    -- change, group change or settings write, and never on its own edge. Ticking
    -- "hide when skyriding" appeared to work only because the tick itself fires
    -- CONFIG_CHANGED; mounting up afterwards did nothing.
    -- red under: dropping PLAYER_STATE_CHANGED from WindowProto:RegisterBus.
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks
    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked = true
    cfg.visibility = { world = true, hideWhenSkyriding = true }

    local window = NS.Window.New(cfg)
    assertTrue(window:IsShown(), "the window starts visible in the open world")

    -- Nothing else moves: no zone change, no group change, no settings write.
    -- The player simply got on a skyriding mount.
    mocks.setCanGlide(true)
    NS:SendMessage(NS.Constants.MSG.PLAYER_STATE_CHANGED)
    assertFalse(window:IsShown(), "the window did not hear its own rule's edge")

    mocks.setCanGlide(false)
    NS:SendMessage(NS.Constants.MSG.PLAYER_STATE_CHANGED)
    assertTrue(window:IsShown(), "and it must come back on the other edge")
end)

test("A combat edge re-runs the show ladder on the window itself", function()
    -- Same defect, other message. A hidden window's OnUpdate does not fire, so
    -- without this subscription a window hidden in combat could never come back
    -- when the pull ended.
    -- red under: dropping COMBAT_CHANGED from WindowProto:RegisterBus.
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks
    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked = true
    cfg.visibility = { world = true, hideInCombat = true }

    local window = NS.Window.New(cfg)
    assertTrue(window:IsShown())

    mocks.setInCombat(true)
    NS:SendMessage(NS.Constants.MSG.COMBAT_CHANGED)
    assertFalse(window:IsShown())

    mocks.setInCombat(false)
    NS:SendMessage(NS.Constants.MSG.COMBAT_CHANGED)
    assertTrue(window:IsShown(), "a hidden window's OnUpdate never fires, so only the message can lift it")
end)

test("The show ladder is re-run ONLY from a message, never from the refresh tick", function()
    -- The property the two cases above rest on, stated once so it cannot rot
    -- unnoticed: onUpdate refreshes DATA. It does not re-ask NS.ShouldShow, so
    -- there is no per-tick fallback for a rule whose edge nothing announces —
    -- every visibility input needs a message the window subscribes to.
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks
    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked = true
    cfg.visibility = { world = true, hideWhenMounted = true }

    local window = NS.Window.New(cfg)
    assertTrue(window:IsShown())

    mocks.setMounted(true)
    for _ = 1, 20 do
        window:MarkDirty()
        window.frame:_run("OnUpdate", 0.5)
    end
    assertTrue(window:IsShown(),
        "if this ever goes red the tick has started re-running the ladder — " ..
        "rewrite docs/module-map.md (onUpdate in modules/Window_Render.lua) and the comments in " ..
        "modules/Visibility.lua that say it does not")

    NS:SendMessage(NS.Constants.MSG.PLAYER_STATE_CHANGED)
    assertFalse(window:IsShown())
end)

test("Entering a vehicle hides the window on its own edge", function()
    -- hideInVehicle shipped in the first release and had NEVER fired on its own:
    -- no vehicle event reached core/MultiMeters.lua's fan-out, and the module
    -- header's claim that the answer would be right "at worst one refresh
    -- interval later" was wrong, because the tick does not re-ask the ladder.
    -- The rule only ever took effect if a zone change happened to follow.
    -- red under: dropping UNIT_ENTERED_VEHICLE from core/MultiMeters.lua.
    local inst = T.load{ enable = true }
    local NS, mocks = inst.NS, inst.mocks
    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked = true
    cfg.visibility = { world = true, hideInVehicle = true }

    -- The registration is asserted as well as the behavior: calling the handler
    -- by hand proves the fan-out works and proves nothing about whether the game
    -- can ever reach it, which is exactly the gap this rule fell into.
    assertEqual(NS.__events["UNIT_ENTERED_VEHICLE"], "OnGameEvent")
    assertEqual(NS.__events["UNIT_EXITED_VEHICLE"], "OnGameEvent")
    assertEqual(NS.HANDLER_BY_EVENT["UNIT_ENTERED_VEHICLE"], "OnPlayerStateChanged")
    assertEqual(NS.HANDLER_BY_EVENT["UNIT_EXITED_VEHICLE"], "OnPlayerStateChanged")

    local window = NS.Window.New(cfg)
    assertTrue(window:IsShown())

    mocks.setInVehicle(true)
    NS:OnPlayerStateChanged("UNIT_ENTERED_VEHICLE", "player")
    assertFalse(window:IsShown())

    mocks.setInVehicle(false)
    NS:OnPlayerStateChanged("UNIT_EXITED_VEHICLE", "player")
    assertTrue(window:IsShown())
end)

test("A vehicle event about somebody else is not republished", function()
    -- UNIT_ENTERED_VEHICLE fires for every unit, so in a raid it is one of the
    -- busier events the addon could listen to. The unit filter is the only
    -- decision in this handler and it is a FILTER, not a rule: nothing about
    -- another player's vehicle can change where this player's window belongs.
    -- red under: dropping the unit check from NS:OnPlayerStateChanged.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local seen = 0
    local bus = NS.NewBusTarget()
    bus:RegisterMessage(NS.Constants.MSG.PLAYER_STATE_CHANGED, function() seen = seen + 1 end)

    NS:OnPlayerStateChanged("UNIT_ENTERED_VEHICLE", "raid7")
    assertEqual(seen, 0, "a raider's vehicle woke every window in the raid")

    NS:OnPlayerStateChanged("UNIT_ENTERED_VEHICLE", "player")
    assertEqual(seen, 1)

    -- An event with no unit argument at all still passes: nil is not somebody
    -- else, it is "this event is not about a unit".
    NS:OnPlayerStateChanged("PLAYER_MOUNT_DISPLAY_CHANGED")
    assertEqual(seen, 2)
end)

test("A state that lags its own event is caught by the settle pass", function()
    -- THE SKYRIDING DISMOUNT. A ground mount works on the edge alone, because
    -- IsMounted() has already flipped by the time PLAYER_MOUNT_DISPLAY_CHANGED
    -- arrives. GetGlidingInfo's canGlide has not: at the dismount edge the client
    -- still reports the player as glide-capable, the ladder correctly re-hides,
    -- and then NOTHING asks again — a hidden window has no OnUpdate running, so
    -- it stayed hidden until the next zone change or settings write.
    -- red under: dropping the deferred pass from NS:OnPlayerStateChanged.
    local inst = T.load{ enable = true }
    local NS, mocks = inst.NS, inst.mocks
    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked = true
    cfg.visibility = { world = true, hideWhenSkyriding = true }

    local window = NS.Window.New(cfg)
    mocks.setCanGlide(true)
    NS:OnPlayerStateChanged("PLAYER_MOUNT_DISPLAY_CHANGED")
    assertFalse(window:IsShown(), "mounting up hides it")

    -- The dismount edge, read while the client still says canGlide. This is the
    -- read that used to be the last word.
    NS:OnPlayerStateChanged("PLAYER_MOUNT_DISPLAY_CHANGED")
    assertFalse(window:IsShown())

    -- The client settles a moment later, and the deferred pass asks again.
    mocks.setCanGlide(false)
    mocks.__fireTimers()
    assertTrue(window:IsShown(), "the window never came back after the state settled")
end)

test("The settle pass is scheduled once, however many edges land together", function()
    -- Mounting fires several of these at once — the mount display, the glide
    -- capability, sometimes a shapeshift. One deferred pass answers all of them,
    -- and scheduling one per event would put a burst of timers on the frame that
    -- fires them for no additional answer.
    -- red under: dropping the pending guard in NS:OnPlayerStateChanged.
    local inst = T.load{ enable = true }
    local NS, mocks = inst.NS, inst.mocks

    local before = #mocks.__timers
    NS:OnPlayerStateChanged("PLAYER_MOUNT_DISPLAY_CHANGED")
    NS:OnPlayerStateChanged("PLAYER_CAN_GLIDE_CHANGED")
    NS:OnPlayerStateChanged("UPDATE_SHAPESHIFT_FORM")
    assertEqual(#mocks.__timers - before, 1, "one settle pass, not one per event")

    -- And the guard reopens once it has run, or the second mount of the session
    -- would have no settle pass at all.
    mocks.__fireTimers()
    NS:OnPlayerStateChanged("PLAYER_MOUNT_DISPLAY_CHANGED")
    assertEqual(#mocks.__timers, 1, "the guard never reopened")
end)

test("A glide event's boolean payload is not mistaken for a unit token", function()
    -- THE BUG THAT MADE SKYRIDING LOOK SPECIAL. Both glide events carry a
    -- BOOLEAN as arg1 — oUF_Fader spells it out: "unit is true/false with the
    -- event being PLAYER_IS_GLIDING_CHANGED", and ElvUI reads
    -- PLAYER_CAN_GLIDE_CHANGED's arg as canGlide. A filter that tested arg1
    -- against "player" for EVERY event in the block therefore dropped every
    -- skyriding edge, while ground mounts kept working because
    -- PLAYER_MOUNT_DISPLAY_CHANGED carries no argument at all.
    -- red under: filtering on arg1 without keying on the event name.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local seen = 0
    local bus = NS.NewBusTarget()
    bus:RegisterMessage(NS.Constants.MSG.PLAYER_STATE_CHANGED, function() seen = seen + 1 end)

    NS:OnPlayerStateChanged("PLAYER_CAN_GLIDE_CHANGED", true)
    NS:OnPlayerStateChanged("PLAYER_CAN_GLIDE_CHANGED", false)
    NS:OnPlayerStateChanged("PLAYER_IS_GLIDING_CHANGED", true)
    NS:OnPlayerStateChanged("PLAYER_IS_GLIDING_CHANGED", false)
    assertEqual(seen, 4, "a skyriding edge was swallowed by the unit filter")
end)

test("A filtered-out unit event schedules nothing", function()
    -- The unit filter runs FIRST. A raid full of vehicle events must not each
    -- put a timer on the frame to answer a question about somebody else.
    -- red under: moving the ScheduleTimer above the unit check.
    local inst = T.load{ enable = true }
    local NS, mocks = inst.NS, inst.mocks

    local before = #mocks.__timers
    NS:OnPlayerStateChanged("UNIT_ENTERED_VEHICLE", "raid7")
    assertEqual(#mocks.__timers - before, 0)
end)

test("Changing a setting does not close a window the player asked for", function()
    -- The ladder is consulted on every CONFIG_CHANGED, and a window that is on
    -- screen because the player asked for it is not on screen because the ladder
    -- said so. So the first unrelated settings edit re-ran the ladder, got "no"
    -- from a context rule, and hid it — which reads as "the settings panel closes
    -- my meter", and is a wrong explanation as well as a baffling one.
    -- red under: RefreshVisibility ignoring forcedShow.
    local inst = T.load{ enable = true }
    local cfg = inst.NS.Database.GetWindows()[1]
    cfg.visibility = { dungeon = false, raid = false, arena = false,
                       battleground = false, world = false,
                       hideWhenSolo = false, hideInVehicle = false }

    local window = inst.NS.WindowManager.All()[1]
    window:Show()
    assertTrue(window:IsShown(), "an explicit request shows it")

    inst.NS:SendMessage(inst.NS.Constants.MSG.CONFIG_CHANGED, { windowId = window.id })
    assertTrue(window:IsShown(), "and an unrelated settings edit must not take it away")
end)

test("The master switch closes a window the player asked for", function()
    -- forcedShow used to override the WHOLE ladder, which made "Enable Multi
    -- Meters" do nothing: any window that had ever been shown carried the flag, so
    -- unticking the master switch re-ran the ladder, got "disabled", and was
    -- overruled by a flag that means "I asked for this window in this zone" -- a
    -- far narrower statement than the one the master switch makes.
    -- red under: `if not show and self.forcedShow then` with no UNFORCEABLE check.
    local inst = T.load{ enable = true }
    local NS = inst.NS

    local window = NS.WindowManager.All()[1]
    window:Show()
    assertTrue(window:IsShown(), "an explicit request shows it")

    assertTrue(NS.SetByPath("enabled", false))
    assertFalse(window:IsShown(), "the master switch is not a context rule")
end)

test("A perf suspend closes a window the player asked for", function()
    -- Step 0 of the ladder exists to say a suspended capture is INERT: nothing --
    -- a combat transition, a zone-in, a settings change -- may re-show a window
    -- behind suspend's back. forcedShow was doing exactly that.
    -- red under: forcedShow overriding a "suspended" answer.
    local inst = T.load{ enable = true }
    local NS = inst.NS

    local window = NS.WindowManager.All()[1]
    window:Show()
    assertTrue(window:IsShown())

    NS.Perf.Suspend()
    window:RefreshVisibility()
    assertFalse(window:IsShown(), "a suspended capture must be inert")
end)

test("A CONTEXT rule still cannot close a window the player asked for", function()
    -- The other half of the same fix, and the reason forcedShow exists at all: it
    -- must still outrank the context rules, or narrowing the override would have
    -- brought back the bug it was written for.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local cfg = NS.Database.GetWindows()[1]
    cfg.visibility = { dungeon = false, raid = false, arena = false,
                       battleground = false, world = false,
                       hideWhenSolo = false, hideInVehicle = false }

    local window = NS.WindowManager.All()[1]
    window:Show()
    window:RefreshVisibility()
    assertTrue(window:IsShown(), "every context says no, and the request still wins")
end)

test("A zone change is what makes an explicit show stale", function()
    -- Deliberately not permanent: the visibility rules exist to follow you between
    -- a dungeon and a city, and a flag that outlived that would quietly disable
    -- the whole page.
    local inst = T.load{ enable = true }
    local cfg = inst.NS.Database.GetWindows()[1]
    cfg.visibility = { dungeon = false, raid = false, arena = false,
                       battleground = false, world = false,
                       hideWhenSolo = false, hideInVehicle = false }

    local window = inst.NS.WindowManager.All()[1]
    window:Show()
    inst.NS:SendMessage(inst.NS.Constants.MSG.ZONE_CHANGED)
    assertFalse(window:IsShown(), "the context rules get their say again")
end)

test("Closing cancels the request, so it does not reappear", function()
    -- The same bug pointed the other way.
    local inst = T.load{ enable = true }
    local window = inst.NS.WindowManager.All()[1]
    -- A context that refuses, so what is being measured is forcedShow being
    -- cleared rather than the ladder happening to say yes. With the shipped
    -- defaults every context says yes, and a closed window DOES come back on the
    -- next settings write — see the note on Hide in modules/Window.lua.
    window.config.visibility.world = false
    inst.mocks.setInstance(nil)
    window:Show()
    window:Hide("closed")

    inst.NS:SendMessage(inst.NS.Constants.MSG.CONFIG_CHANGED, { windowId = window.id })
    assertFalse(window:IsShown(), "a closed window stays closed")
end)

test("The resize grip is built unconditionally and follows the LOCK", function()
    -- There used to be a `resizeGrip` setting read inside BuildFrame, which runs
    -- ONCE per window -- so unticking it did nothing at all until a reload. The
    -- lock already answers this question, and now it is the only thing that does.
    -- red under: restoring the `if frameCfg.resizeGrip ~= false then` gate.
    local _, window, cfg = scene()
    assertTrue(window.grip ~= nil, "the grip was not built")

    cfg.frame.locked = false
    window:ApplyConfig()
    assertEqual(window.grip:IsShown(), true, "an unlocked window offers its grip")

    cfg.frame.locked = true
    window:ApplyConfig()
    assertEqual(window.grip:IsShown(), false, "locking is how you put the grip away")
end)

test("`resizeGrip` is gone from the code, not just from the panel", function()
    -- The BEHAVIORAL guard above cannot catch this one coming back. A resurrected
    -- `if frameCfg.resizeGrip ~= false then` reads a key no profile has any more,
    -- so it is always true and every case still passes -- right up until someone
    -- re-adds the schema row and the old bug with it. So the guard is static.
    -- red under: any read of frameCfg.resizeGrip anywhere in these files.
    local offenders = {}
    for _, path in ipairs{ "/modules/Window.lua", "/modules/Window_Frame.lua", "/settings/Schema.lua",
                           "/defaults/Profile.lua" } do
        local fh = assert(io.open(T.root .. path, "r"))
        local n = 0
        for line in fh:lines() do
            n = n + 1
            local code = line:gsub("%s*%-%-.*$", "")
            if code:find("resizeGrip", 1, true) then
                offenders[#offenders + 1] = path .. ":" .. n
            end
        end
        fh:close()
    end
    assertEqual(#offenders, 0, table.concat(offenders, ", "))
end)

test("Unlocking does not resurrect the grip on a collapsed window", function()
    -- ApplyLock and ApplyMinimized are two authors of one property, so whichever
    -- runs last wins unless they ask the same question. `/mm lock off` was the
    -- path that put the grip back.
    -- red under: ApplyLock doing grip:SetShown(not locked).
    local _, window, cfg = scene()
    cfg.frame.minimized = true
    cfg.frame.locked = false
    window:ApplyConfig()
    window:ApplyLock()
    if window.grip then
        assertEqual(window.grip:IsShown(), false, "unlocking put the grip back")
    end
end)

-- ---------------------------------------------------------------------------
-- The grip's mechanics (MultiMeters#58). Pinned against the hand-rolled grip
-- before it moved onto Core.MakeResizable, so the move is measured rather than
-- assumed: the grip SIZES the anchor (rule R3) but is DRAWN on the frame (its
-- strata, alpha and visibility), and the profile is written once per release.
-- ---------------------------------------------------------------------------

--- An unlocked, expanded window, so its grip is offered.
local function unlockedScene()
    local inst, window, cfg = scene()
    cfg.frame.locked = false
    cfg.frame.minimized = false
    window:ApplyConfig()
    return inst, window, cfg
end

test("The grip sizes the ANCHOR from BOTTOMRIGHT, never the visible frame", function()
    -- Rule R3: the frame that holds the cells is never asked about or moved by
    -- its own geometry; the bare anchor is.
    -- red under: frame:StartSizing, or a grip wired to the frame it is drawn on.
    local _, window = unlockedScene()
    local stops = window.anchor.__stops or 0

    window.grip:_run("OnMouseDown", "LeftButton")
    assertEqual(window.anchor.__sizings, 1)
    assertEqual(window.anchor.__lastSizingPoint, "BOTTOMRIGHT")
    assertNil(window.frame.__sizings, "the value-carrying frame was sized directly")

    window.grip:_run("OnMouseUp", "LeftButton")
    assertEqual(window.anchor.__stops, stops + 1, "mouse-up did not stop the anchor's sizing")
end)

test("The grip is DRAWN on the visible frame, so it shares its strata, alpha and visibility",
function()
    -- The anchor is empty on purpose and carries none of the player's strata or
    -- opacity, and a rule-driven show re-shows only the frame.
    -- red under: a grip built on the anchor (MakeResizable without gripParent).
    local _, window = unlockedScene()
    assertTrue(window.grip:GetParent() == window.frame, "the grip is not the frame's child")
    assertFalse(window.grip:GetParent() == window.anchor, "the grip hangs off the anchor")
end)

test("SaveSize runs once per grip release, never on OnSizeChanged or a config apply", function()
    -- issue #49's one-write-per-drag contract, driven from the grip itself.
    -- red under: SaveSize wired to every size change (the library's onResize).
    local inst, window, cfg = unlockedScene()
    local NS = inst.NS
    local seam, writes = NS.SetByPaths, 0
    NS.SetByPaths = function(...) writes = writes + 1; return seam(...) end

    window.anchor:_run("OnSizeChanged", 640, 300)
    window:ApplyConfig()
    assertEqual(writes, 0, "a size tick or a config apply wrote the profile")

    window.grip:_run("OnMouseDown", "LeftButton")
    window.anchor:_run("OnSizeChanged", 640, 300)
    window.grip:_run("OnMouseUp", "LeftButton")
    assertEqual(writes, 1, "one write per release")
    assertEqual(cfg.frame.width, 640)
    assertEqual(cfg.frame.height, 300)

    window.grip:_run("OnMouseUp", "LeftButton")
    NS.SetByPaths = seam
    assertEqual(writes, 1, "a stray mouse-up wrote again")
end)

test("A rule-driven hide then show keeps the grip on an unlocked window", function()
    -- Hide puts the anchor away too, but RefreshVisibility's show branch shows
    -- only the frame. A grip that depended on the anchor would stay gone.
    -- red under: a grip parented to the anchor.
    local _, window = unlockedScene()
    window:Hide("rule")
    assertFalse(window.grip:IsVisible(), "a hidden window still shows its grip")
    window:RefreshVisibility()
    assertTrue(window.frame:IsShown(), "the fixture's rules did not show the window again")
    assertTrue(window.grip:IsVisible(), "the grip did not come back with the window")
end)

test("Lock and minimize both put the grip away, and unlock-and-expand brings it back", function()
    -- The lock (ApplyLock's grip:Sync, through `isLocked`) and the fold (W.Fold) stay
    -- the grip's two visibility authors, both asked by the library since R8B-GRIP.
    -- red under: ApplyLock dropping its Sync, or the fold its grip.
    local _, window, cfg = unlockedScene()
    assertTrue(window.grip:IsShown())

    cfg.frame.locked = true
    window:ApplyConfig()
    assertFalse(window.grip:IsShown(), "locking left the grip up")

    cfg.frame.locked = false
    cfg.frame.minimized = true
    window:ApplyConfig()
    assertFalse(window.grip:IsShown(), "minimizing left the grip up")

    cfg.frame.minimized = false
    window:ApplyConfig()
    assertTrue(window.grip:IsShown(), "unlock and expand did not bring the grip back")
end)

test("The grip is the library's: left button only, pressed art, leveled above the frame",
function()
    -- Core.MakeResizable (Core minor 10) builds it and keeps it on the SIZED
    -- frame as `resizeGrip`; this addon holds it as `window.grip`. Two behavior
    -- changes from the hand-rolled grip are pinned here: only the left button
    -- sizes, and the grip has a pressed state.
    -- red under: a host-built grip, which answered every button.
    local _, window = unlockedScene()
    assertTrue(window.grip == window.anchor.resizeGrip, "the grip is not the library's")
    assertEqual(window.grip.__pushedTexture, [[Interface\ChatFrame\UI-ChatIM-SizeGrabber-Down]])
    assertEqual(window.grip:GetFrameLevel(), (window.frame:GetFrameLevel() or 0) + 10)

    window.grip:_run("OnMouseDown", "RightButton")
    assertNil(window.anchor.__sizings, "a right-click started sizing")
end)

test("A locked window's grip refuses to size even if something shows it", function()
    -- The library's `isLocked` gate (Core 22, R8B-GRIP) is asked at every mouse-down,
    -- so a later change that shows the grip cannot make a locked window resizable. The
    -- refused mouse-down leaves the mouse-up inert, so nothing is stopped or saved.
    -- red under: no isLocked passed to NS.MakeResizable.
    local inst, window, cfg = unlockedScene()
    local NS = inst.NS
    cfg.frame.locked = true
    window:ApplyConfig()
    window.grip:Show()

    local seam, writes = NS.SetByPaths, 0
    NS.SetByPaths = function(...) writes = writes + 1; return seam(...) end
    local stops = window.anchor.__stops or 0
    window.grip:_run("OnMouseDown", "LeftButton")
    window.anchor:_run("OnSizeChanged", 640, 300)
    window.grip:_run("OnMouseUp", "LeftButton")
    NS.SetByPaths = seam

    assertNil(window.anchor.__sizings, "a locked window started sizing")
    assertEqual(window.anchor.__stops or 0, stops, "a refused mouse-down still stopped")
    assertEqual(writes, 0, "a refused mouse-down still saved")
end)

test("A resize alone leaves the anchor's user-placed flag as it was", function()
    -- The library reads IsUserPlaced before StartSizing and restores it after the
    -- stop, so a window that was only resized stays out of layout-local.txt.
    -- red under: a grip that calls StartSizing without restoring the flag.
    local _, window = unlockedScene()
    window.anchor:SetUserPlaced(false)
    window.grip:_run("OnMouseDown", "LeftButton")
    assertTrue(window.anchor:IsUserPlaced(), "the fixture's StartSizing did not mark the frame")
    window.grip:_run("OnMouseUp", "LeftButton")
    assertFalse(window.anchor:IsUserPlaced(), "a resize alone left the anchor user-placed")
end)

test("The grip's library bounds are overwritten by the layout's in the same apply", function()
    -- MakeResizable bounds the anchor at build (max = the screen); ApplyResizeBounds
    -- runs after BuildFrame in every ApplyConfig and is the owner from then on:
    -- the layout's minimum, no maximum.
    -- red under: ApplyResizeBounds dropped, or run before BuildFrame.
    local _, window = unlockedScene()
    local minW, minH, maxW, maxH = window.anchor:GetResizeBounds()
    assertEqual(minW, window.layout.minWidth)
    assertEqual(minH, window.layout.minHeight)
    assertNil(maxW); assertNil(maxH)
end)

test("Degraded: no grip, and lock, minimize and apply raise nothing", function()
    -- With libs/LibKa0s absent the seam's MakeResizable answers nil (a stub must
    -- not re-implement the library). Both visibility authors guard on the grip.
    -- red under: a host fallback grip in the library-absent arm.
    local inst = T.load{ libFiles = {} }
    local cfg = inst.NS.Database.GetWindows()[1]
    cfg.frame.locked = false
    local window = inst.NS.Window.New(cfg)
    assertNil(window.grip, "a degraded install built a grip")

    cfg.frame.locked = true
    window:ApplyConfig()
    cfg.frame.locked = false
    cfg.frame.minimized = true
    window:ApplyConfig()
    window:ApplyLock()
    window:ApplyMinimized()
    assertNil(window.grip)
end)

test("A window is locked exactly by its own Lock window; master.locked no longer pins it", function()
    -- General > Lock frame is a VIEW over every window's own lock now, not a
    -- second lock ORed over them. The OR was the bug: after `/mm lock` set every
    -- window's own flag, unticking Lock frame unlocked nothing and ticking it
    -- showed no change. A stale `master.locked` a pre-v14 profile could still
    -- hold must not pin anything.
    -- red under: `self.locked = (masterSetting("locked") or own)`.
    local inst, window, cfg = scene()

    cfg.frame.locked = false
    inst.NS.db.profile.master.locked = true
    window:RefreshUpvalues()
    assertFalse(window.locked, "a stored master.locked still pins the window")

    cfg.frame.locked = true
    window:RefreshUpvalues()
    assertTrue(window.locked, "the window's own lock stopped being read")

    cfg.frame.locked = false
    inst.NS.db.profile.master.locked = nil
    window:RefreshUpvalues()
    assertFalse(window.locked)
end)

test("SaveSize writes through the seam ONCE, at resize-stop, for its own window (issue #49)", function()
    -- `window.frame.width` and `window.frame.height` are rows, so a drag that
    -- ends on them is a schema-row write: validated, logged and announced, and
    -- addressed to THIS window by id rather than to whichever one the picker is
    -- pointed at. The drag's own ticks write nothing -- OnSizeChanged only
    -- remembers the size -- so the traffic is one announcement per drag.
    -- red under: `frameCfg.width = ...` written straight into the config.
    local inst, window, cfg = scene()
    local NS = inst.NS
    assertTrue(NS.WindowManager:Create("Other"))
    local other = NS.Database.GetWindows()[2]
    NS.State.SetActiveWindow(other.id)
    local otherWidth = other.frame.width

    local seen = {}
    local bus = NS.NewBusTarget()
    bus:RegisterMessage(NS.Constants.MSG.CONFIG_CHANGED, function(_, payload)
        seen[#seen + 1] = payload
    end)

    window.anchor:_run("OnSizeChanged", 600, 280)
    window.anchor:_run("OnSizeChanged", 620.2, 290.4)
    window.anchor:_run("OnSizeChanged", 640.4, 300.6)
    assertEqual(#seen, 0, "a drag in progress writes nothing")

    window:SaveSize()
    assertEqual(#seen, 1, "one announcement for the whole resize")
    assertEqual(seen[1].windowId, cfg.id)
    assertEqual(cfg.frame.width, 640)
    assertEqual(cfg.frame.height, 301)
    assertEqual(other.frame.width, otherWidth, "the active window is not the one that was dragged")
    assertEqual(NS.State.activeWindowId, other.id)

    window:SaveSize()
    assertEqual(#seen, 1, "nothing pending, nothing written")
end)

test("SaveSize applies the config ONCE per resize-stop, and still applies when the seam refuses", function()
    -- The seam's CONFIG_CHANGED already re-applies this window, so an explicit
    -- ApplyConfig after a successful write is a second full re-apply of the
    -- same config. Only a write that did not happen needs the explicit one.
    -- red under: SaveSize calling ApplyConfig unconditionally after the write.
    local inst, window = scene()
    local NS = inst.NS
    local applies = 0
    local real = window.ApplyConfig
    window.ApplyConfig = function(self, ...) applies = applies + 1; return real(self, ...) end

    window.anchor:_run("OnSizeChanged", 640, 300)
    window:SaveSize()
    assertEqual(applies, 1, "one re-apply per resize-stop, from the seam's announcement")

    local seam = NS.SetByPaths
    NS.SetByPaths = function() return false, "refused" end
    applies = 0
    window.anchor:_run("OnSizeChanged", 660, 310)
    window:SaveSize()
    NS.SetByPaths = seam
    assertEqual(applies, 1, "a refused write still re-applies, explicitly")
end)

test("A resize logs one [Set] line per dimension, not a row count", function()
    -- A resize is not a bulk copy or reset, so each row it writes is its own
    -- `[Set] <path> = <value>` line (debug-logging-§10, ruled 2026-09-12).
    -- red under: `[Set] resize: 2 rows`.
    local inst, window = scene()
    local NS = inst.NS
    local original, lines = NS.Debug, {}
    NS.Debug = function(tag, fmt, a, b)
        if tag == "Set" then lines[#lines + 1] = fmt:format(a, b) end
    end

    window.anchor:_run("OnSizeChanged", 640.4, 300.6)
    window:SaveSize()
    NS.Debug = original

    assertEqual(#lines, 2)
    assertEqual(lines[1], "window.frame.width = 640")
    assertEqual(lines[2], "window.frame.height = 301")
end)

-- ---------------------------------------------------------------------------
-- R8B-GRIP: the lock hides the grip THROUGH THE LIBRARY (LibKa0s v1.135.0, Core 22).
-- The owner's ruling of 2026-12-16: a locked window hides its resize grip and its
-- corner does not resize. The meter window did that by hand (ApplyLock's SetShown,
-- the fold's `gripShown`, a lock-only `canResize`); it now hands the library the
-- lock (`isLocked`, reading `self.locked`, the same state the title-bar drag reads)
-- and re-syncs from ApplyLock, the one place every lock route lands.
-- ---------------------------------------------------------------------------

--- Every line of `path` that is code, with comments stripped.
local function codeLines(path)
    local out, n = {}, 0
    local fh = assert(io.open(T.root .. path, "r"))
    for line in fh:lines() do
        n = n + 1
        out[#out + 1] = { n = n, code = line:gsub("%s*%-%-.*$", "") }
    end
    fh:close()
    return out
end

test("R8B-GRIP: the grip answers the window's lock through the library (isLocked)", function()
    -- red under: no `isLocked` passed to NS.MakeResizable (grip:IsLocked() answers false).
    local _, window, cfg = unlockedScene()
    assertTrue(type(window.grip.IsLocked) == "function", "the vendored Core is older than 22")
    assertFalse(window.grip:IsLocked(), "an unlocked window's grip reads locked")
    cfg.frame.locked = true
    window:ApplyConfig()
    assertTrue(window.grip:IsLocked(), "a locked window's grip does not read the lock")
    assertFalse(window.grip:IsShown(), "locked: the grip is still up")
end)

test("R8B-GRIP: Core.SyncResizeGrips(addon) hides a locked window's grip and shows it on unlock", function()
    -- The lock state alone is flipped, with no ApplyLock, so only the library can act on it.
    -- red under: no `isLocked` passed (SyncResizeGrips skips a grip built without one).
    local inst, window, cfg = unlockedScene()
    local Core = inst.mocks.LibStub("LibKa0s-Core-1.0", true)
    cfg.frame.locked = true
    window.locked = true
    Core.SyncResizeGrips(inst.NS.name)
    assertFalse(window.grip:IsShown(), "a lock synced through the library left the grip up")
    cfg.frame.locked = false
    window.locked = false
    Core.SyncResizeGrips(inst.NS.name)
    assertTrue(window.grip:IsShown(), "an unlock synced through the library did not bring the grip back")
end)

test("R8B-GRIP: a locked window refuses the press with no host canResize", function()
    -- The library refuses the mouse-down while `isLocked` answers true, before any canResize.
    -- red under: `isLocked` dropped along with the lock-only canResize.
    local _, window, cfg = unlockedScene()
    cfg.frame.locked = true
    window:ApplyConfig()
    assertFalse(window.grip:IsShown(), "locked: the grip is up")
    window.grip:Show()
    window.grip:_run("OnMouseDown", "LeftButton")
    assertNil(window.anchor.__sizings, "a locked window started sizing")
    cfg.frame.locked = false
    window:ApplyConfig()
    assertTrue(window.grip:IsShown(), "unlocked: the grip did not come back")
    window.grip:_run("OnMouseDown", "LeftButton")
    assertEqual(window.anchor.__sizings, 1, "an unlocked window refused the press")
    window.grip:_run("OnMouseUp", "LeftButton")
end)

test("R8B-GRIP: fold then expand while locked keeps the grip hidden (the fold reads the library's lock)", function()
    -- The fold is driven directly (fold:Set), with no ApplyLock after it.
    -- red under: the fold given neither `gripShown` nor a lock-aware grip.
    local _, window, cfg = unlockedScene()
    cfg.frame.locked = true
    window:ApplyConfig()
    window.fold:Set(true)
    assertFalse(window.grip:IsShown(), "folded: the grip is up")
    window.fold:Set(false)
    assertFalse(window.grip:IsShown(), "expanding a locked window showed its grip")
    cfg.frame.locked = false
    window:ApplyConfig()
    assertTrue(window.grip:IsShown(), "unlocked and expanded: the grip did not come back")
end)

test("R8B-GRIP: locked while hidden, the grip stays hidden when the window shows", function()
    -- The lock is written while the window is hidden and nothing re-applies it; the library's
    -- OnShow hook on the sized anchor re-reads the lock as the window comes back.
    -- red under: the pre-R8B grip (no `isLocked`), which comes back shown.
    local _, window, cfg = unlockedScene()
    window:Hide("rule")
    cfg.frame.locked = true
    window.locked = true
    window:RefreshVisibility()
    assertTrue(window.frame:IsShown(), "the fixture's rules did not show the window again")
    assertFalse(window.grip:IsShown(), "a lock taken while hidden showed the grip on show")
end)

test("R8B-GRIP: /mm lock while hidden, then show: the grip stays hidden", function()
    -- Every lock route lands in ApplyLock, and ApplyLock syncs the grip.
    -- red under: ApplyLock with no grip sync.
    local inst, window = unlockedScene()
    window:Hide("rule")
    inst.NS.WindowManager:SetLocked(true)
    window:RefreshVisibility()
    assertFalse(window.grip:IsShown(), "locked while hidden, the grip came back on show")
    inst.NS.WindowManager:SetLocked(false)
    assertTrue(window.grip:IsShown(), "unlocked, the grip did not come back")
end)

test("R8B-GRIP: the host no longer hand-rolls the grip's lock (no gripShown, no SetShown in ApplyLock, no canResize)", function()
    -- The library owns the lock's half of the grip's visibility from Core 22 / WidgetsHeader 7.
    -- red under: the pre-R8B code (the fold's `gripShown`, ApplyLock's `grip:SetShown`, the
    -- lock-only `canResize` in BuildFrame).
    local offenders = {}
    for _, l in ipairs(codeLines("/modules/Window_Placement.lua")) do
        if l.code:find("gripShown", 1, true) then offenders[#offenders + 1] = "Window_Placement.lua:" .. l.n end
    end
    local inLock = false
    for _, l in ipairs(codeLines("/modules/Window_Placement.lua")) do
        if l.code:find("^function WindowProto:ApplyLock") then inLock = true
        elseif inLock and l.code:find("^end") then inLock = false
        elseif inLock and l.code:find("grip:SetShown", 1, true) then
            offenders[#offenders + 1] = "ApplyLock:" .. l.n
        end
    end
    for _, l in ipairs(codeLines("/modules/Window_Frame.lua")) do
        if l.code:find("canResize", 1, true) then offenders[#offenders + 1] = "Window_Frame.lua:" .. l.n end
    end
    assertEqual(#offenders, 0, table.concat(offenders, ", "))
end)
