-- tests/test_insights.lua — modules/Insights.lua and modules/Insights_View.lua (issue #61): the
-- post-fight view of one segment.
--
-- The rule this suite guards first: while the Combat restriction is active Insights READS NOTHING.
-- Not "reads and then refuses": the meter's call counters and a wrapped Aggregator.Build must stay at
-- zero. Then the model's arithmetic on a hand-built segment, the view's notice, its refresh when the
-- restriction lifts, the stand-down, the verb, the segment menu's entry and the test mode placeholder.

local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil

local CURRENT, OVERALL = 1, 0
local DMG, HEAL, INT, DISP, AVD, DEATHS = 0, 2, 5, 6, 8, 9

local ALPHA = "Player-1-0000000A"
local BETA  = "Player-1-0000000B"
local GAMMA = "Player-1-0000000C"

local GROUP = {
    { guid = ALPHA, name = "Alpha", class = "PALADIN", role = "TANK"    },
    { guid = BETA,  name = "Beta",  class = "PRIEST",  role = "HEALER"  },
    { guid = GAMMA, name = "Gamma", class = "ROGUE",   role = "DAMAGER" },
}
local CLASS = { [ALPHA] = "PALADIN", [BETA] = "PRIEST", [GAMMA] = "ROGUE" }

local function src(guid, total, extra)
    local s = { sourceGUID = guid, name = guid, classFilename = CLASS[guid], isLocalPlayer = guid == ALPHA,
                totalAmount = total, amountPerSecond = 1, sourceDisplayType = 1 }
    for k, v in pairs(extra or {}) do s[k] = v end
    return s
end

local function session(list)
    local total, max = 0, 0
    for _, s in ipairs(list) do
        total = total + s.totalAmount
        if s.totalAmount > max then max = s.totalAmount end
    end
    return { combatSources = list, maxAmount = max, totalAmount = total }
end

--- One segment in every stat Insights reads: damage 1000 over 100 s, healing 500, four interrupts,
--- two dispels, 200 avoidable damage and two deaths (Gamma's), on Current and the same on Overall
--- doubled.
local function scene(opts)
    opts = opts or {}
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks
    mocks.setGroup(GROUP)
    NS.Roster.Refresh()
    for _, st in ipairs({ CURRENT, OVERALL }) do
        local k = st == OVERALL and 2 or 1
        mocks.setSession(st, DMG, session{ src(ALPHA, 600 * k), src(GAMMA, 300 * k), src(BETA, 100 * k) })
        mocks.setSession(st, HEAL, session{ src(BETA, 500 * k) })
        mocks.setSession(st, INT, session{ src(GAMMA, 3), src(ALPHA, 1) })
        mocks.setSession(st, DISP, session{ src(BETA, 2) })
        mocks.setSession(st, AVD, session{ src(GAMMA, 150 * k), src(ALPHA, 50 * k) })
        mocks.setSession(st, DEATHS, session{
            src(GAMMA, 0, { deathRecapID = 12, deathTimeSeconds = 80 }),
            src(GAMMA, 0, { deathRecapID = 11, deathTimeSeconds = 40 }),
        })
        mocks.setSessionDuration(st, 100 * k)
    end
    mocks.setSourceDetail(CURRENT, AVD, GAMMA, { combatSpells = {
        { spellID = 501, totalAmount = 100 }, { spellID = 502, totalAmount = 50 } } })
    mocks.setSourceDetail(CURRENT, AVD, ALPHA, { combatSpells = { { spellID = 501, totalAmount = 50 } } })
    mocks.setDeathRecap({
        HasRecapEvents    = function() return true end,
        GetRecapEvents    = function(id)
            return { { spellId = 900 + id, spellName = "Blow " .. id, sourceName = "Boss" } }
        end,
        GetRecapMaxHealth = function() return 1000 end,
    })
    if opts.restricted then mocks.setRestricted(true) end
    return inst, NS, mocks
end

--- The first window, on Current (a new window ships on Overall).
local function currentWindow(NS)
    local cfg = NS.Database.GetWindows()[1]
    cfg.data.sessionType = CURRENT
    return cfg
end

local function playerNamed(model, name)
    for _, p in ipairs(model.players) do if p.name == name then return p end end
end

local function meterCalls(mocks)
    local n = 0
    for _, c in pairs(mocks.__meter.calls) do n = n + c end
    return n
end

-- ---------------------------------------------------------------------------
-- The gate
-- ---------------------------------------------------------------------------

test("Insights: while restricted, Build reads nothing and answers 'Available after combat'", function()
    -- red under: a Build that aggregates first and checks the restriction after.
    local _, NS, mocks = scene{ restricted = true }
    local built = 0
    local real = NS.Aggregator.Build
    NS.Aggregator.Build = function(...) built = built + 1 return real(...) end
    mocks.resetMeterCalls()
    local model, reason = NS.Insights.Build(CURRENT, nil)
    NS.Aggregator.Build = real
    assertNil(model)
    assertEqual(reason, "Available after combat")
    assertEqual(built, 0, "the aggregate was built in combat")
    assertEqual(meterCalls(mocks), 0, "the meter was read in combat")
end)

test("Insights: Plain answers nil for a secret, never a guess", function()
    local _, NS, mocks = scene()
    assertNil(NS.Insights.Plain(mocks.secret(42)))
    assertEqual(NS.Insights.Plain(42), 42)
    assertNil(NS.Insights.Plain("42"))
end)

test("Insights: an identity pass (the restriction landed after the gate) is refused whole", function()
    local _, NS = scene()
    local real = NS.Aggregator.Build
    NS.Aggregator.Build = function() return { identityMode = true } end
    local model = NS.Insights.Build(CURRENT, nil)
    NS.Aggregator.Build = real
    assertNil(model)
end)

-- ---------------------------------------------------------------------------
-- The model
-- ---------------------------------------------------------------------------

test("Insights: the cards are the group totals over the segment's length", function()
    local _, NS = scene()
    local model = assert(NS.Insights.Build(CURRENT, nil))
    local c = model.cards
    assertEqual(c.damage, 1000)
    assertEqual(c.dps, 10)
    assertEqual(c.hps, 5)
    assertEqual(c.length, 100)
    assertEqual(c.interrupts, 4)
    assertEqual(c.dispels, 2)
    assertEqual(c.deaths, 2)
    assertEqual(c.avoidable, 200)
end)

test("Insights: players are ranked by damage, each with their rank", function()
    local _, NS = scene()
    local model = assert(NS.Insights.Build(CURRENT, nil))
    assertEqual(#model.players, 3)
    assertEqual(model.players[1].name, "Alpha")
    assertEqual(model.players[2].name, "Gamma")
    assertEqual(model.players[3].name, "Beta")
    for i, p in ipairs(model.players) do assertEqual(p.damageRank, i) end
end)

test("Insights: Overall's cards ride along on a Current segment, and not on Overall itself", function()
    local _, NS = scene()
    local model = assert(NS.Insights.Build(CURRENT, nil))
    assertTrue(model.overall ~= nil, "no Overall cards")
    assertEqual(model.overall.damage, 2000)
    assertEqual(model.overall.dps, 10)
    local overall = assert(NS.Insights.Build(OVERALL, nil))
    assertNil(overall.overall)
end)

test("Insights: shares sum to one, largest first, and skip a player with none", function()
    local _, NS = scene()
    local model = assert(NS.Insights.Build(CURRENT, nil))
    local shares = NS.Insights.Shares(model, "DamageDone")
    assertEqual(#shares, 3)
    assertEqual(shares[1].player.name, "Alpha")
    local sum = 0
    for _, s in ipairs(shares) do sum = sum + s.share end
    assertTrue(math.abs(sum - 1) < 1e-9, "the shares do not add up")
    assertEqual(#NS.Insights.Shares(model, "HealingDone"), 1)
end)

test("Insights: utility vs output lists who kicked or dispelled, with their damage rank", function()
    local _, NS = scene()
    local model = assert(NS.Insights.Build(CURRENT, nil))
    local u = NS.Insights.Utility(model)
    assertEqual(#u, 3)
    assertEqual(u[1].player.name, "Gamma")
    assertEqual(u[1].utility, 3)
    assertEqual(u[1].damageRank, 2)
end)

test("Insights: avoidable spells per player and for the group, ranked and named", function()
    local _, NS = scene()
    local model = assert(NS.Insights.Build(CURRENT, nil))
    local gamma = playerNamed(model, "Gamma")
    assertEqual(#gamma.avoidSpells, 2)
    assertEqual(gamma.avoidSpells[1].spellID, 501)
    assertEqual(gamma.avoidSpells[1].name, "Mock Spell 501")
    assertEqual(model.avoidSpells[1].spellID, 501)
    assertEqual(model.avoidSpells[1].amount, 150)
    assertEqual(model.avoidSpells[1].players, 2)
end)

test("Insights: every death, oldest first, names its killing blow", function()
    local _, NS = scene()
    local model = assert(NS.Insights.Build(CURRENT, nil))
    assertEqual(#model.deaths, 2)
    assertEqual(model.deaths[1].ordinal, 1)
    assertEqual(model.deaths[1].spell, "Blow 11", "the oldest death is first")
    assertEqual(model.deaths[2].spell, "Blow 12")
    assertEqual(model.deaths[1].caster, "Boss")
end)

test("Insights: nothing is written to the saved variables", function()
    local _, NS = scene()
    NS.Insights.Build(CURRENT, nil)
    NS.InsightsView.Open(NS.Database.GetWindows()[1])
    -- The profile's `insights` holds its scale row alone (D-3), at its default.
    local n = 0
    for key in pairs(NS.db.profile.insights) do n = n + 1; assertEqual(key, "scale") end
    assertEqual(n, 1)
    assertEqual(NS.db.profile.insights.scale, 1)
    assertNil(rawget(NS.db.global, "insights"))
end)

-- ---------------------------------------------------------------------------
-- The window
-- ---------------------------------------------------------------------------

test("Insights view: opens on the window's segment and draws the cards", function()
    local _, NS = scene()
    local f = NS.InsightsView.Open(currentWindow(NS))
    assertTrue(f ~= nil and f:IsShown(), "the window did not open")
    assertTrue(NS.InsightsView.state.model ~= nil)
    assertFalse(f.notice:IsShown(), "a notice over the charts")
    assertEqual(f.cards.dps.value:GetText(), NS.Format.Number(10))
    assertEqual(NS.InsightsView.TargetValue(), "Current")
end)

test("Insights view: an open window draws its bars again after a reskin, a hidden one waits for its open", function()
    -- LibKa0s Charts 6 fits a chart's name and number columns to the text it measured, so a new font
    -- needs a new draw. red under: a chart context made without onReskin.
    local _, NS, mocks = scene()
    local f = NS.InsightsView.Open(currentWindow(NS))
    mocks.__fireTimers()   -- the first open draws its sections one frame later
    local model, bars, real = NS.InsightsView.state.model, 0, f.ctx.renderBarSection
    f.ctx.renderBarSection = function(...) bars = bars + 1; return real(...) end
    f.ctx:Reskin()
    assertEqual(bars, 2, "the two bar sections were not drawn again")
    assertTrue(NS.InsightsView.state.model == model, "a reskin computed the model again")
    NS.InsightsView.Hide()
    bars = 0
    f.ctx:Reskin()
    assertEqual(bars, 0, "a hidden window drew")
end)

test("Insights view: in combat it says 'Available after combat', then fills when the restriction lifts", function()
    local _, NS, mocks = scene{ restricted = true }
    local f = NS.InsightsView.Open(NS.Database.GetWindows()[1])
    assertTrue(f:IsShown())
    assertNil(NS.InsightsView.state.model)
    assertTrue(f.notice:IsShown())
    assertEqual(f.notice:GetText(), "Available after combat")
    mocks.setRestricted(false)
    NS:SendMessage(NS.Constants.MSG.RESTRICTION_CHANGED, { type = 0, state = 0 })
    mocks.__fireTimers()
    assertTrue(NS.InsightsView.state.model ~= nil, "the window did not refresh when combat ended")
    assertFalse(f.notice:IsShown())
end)

test("Insights view: the end-of-pull burst of meter messages rebuilds the model once", function()
    -- The client fires DAMAGE_METER_COMBAT_SESSION_UPDATED once per stat type when a pull ends
    -- (modules/SimDrivers.lua's EndFight mirrors it), right after RESTRICTION_CHANGED: an open
    -- window must answer the burst with one rebuild, not one full Aggregator.Build per message.
    -- red under: the bus handlers calling View.Refresh directly (MM-REV).
    local _, NS, mocks = scene{ restricted = true }
    local f = NS.InsightsView.Open(NS.Database.GetWindows()[1])
    assertTrue(f:IsShown())
    mocks.setRestricted(false)
    local built = 0
    local real = NS.Insights.Build
    NS.Insights.Build = function(...) built = built + 1 return real(...) end
    local MSG = NS.Constants.MSG
    NS:SendMessage(MSG.RESTRICTION_CHANGED, { type = 0, state = 0 })
    for i = 0, 11 do NS:SendMessage(MSG.METER_SESSION, { type = i, sessionID = 7 }) end
    NS:SendMessage(MSG.METER_RESET)
    assertEqual(built, 0, "a message rebuilt the model synchronously")
    mocks.__fireTimers()
    assertEqual(built, 1, "the burst rebuilt the model more than once")
    assertTrue(NS.InsightsView.state.model ~= nil, "the coalesced refresh did not run")
    -- The guard reopens once it has run: a later message refreshes again.
    NS:SendMessage(MSG.METER_SESSION, { type = 0, state = 0 })
    mocks.__fireTimers()
    assertEqual(built, 2, "the refresh guard never reopened")
    -- A hidden window schedules nothing.
    f:Hide()
    NS:SendMessage(MSG.METER_SESSION, { type = 0, sessionID = 7 })
    mocks.__fireTimers()
    assertEqual(built, 2, "a hidden window rebuilt its model")
    NS.Insights.Build = real
end)

test("Insights view: the picker moves Insights to Overall and never the meter window", function()
    local _, NS = scene()
    local cfg = currentWindow(NS)
    NS.InsightsView.Open(cfg)
    NS.InsightsView.Pick("Overall")
    assertEqual(NS.InsightsView.state.sessionType, OVERALL)
    assertEqual(NS.InsightsView.state.model.cards.damage, 2000)
    assertEqual(cfg.data.sessionType, CURRENT, "the meter window's segment moved")
end)

test("Insights view: refused while stood down, and the stand-down hides it", function()
    local _, NS = scene()
    local f = NS.InsightsView.Open(NS.Database.GetWindows()[1])
    assertTrue(f:IsShown())
    NS.StandDown()
    assertFalse(f:IsShown(), "the stand-down left Insights open")
    local real = NS.IsStoodDown
    NS.IsStoodDown = function() return true end
    assertNil(NS.InsightsView.Open(NS.Database.GetWindows()[1]))
    NS.IsStoodDown = real
end)

test("Insights view: test mode explains the placeholder group", function()
    local _, NS = scene()
    NS.State.SetTestMode(true)
    NS.InsightsView.Open(NS.Database.GetWindows()[1])
    local model = NS.InsightsView.state.model
    assertTrue(model ~= nil and #model.players > 0, "no placeholder rows")
    assertTrue(model.preview, "the model does not know it is a preview")
    NS.State.SetTestMode(false)
end)

--- The y offset of a frame's first anchor.
local function topY(frame) return select(5, frame:GetPoint(1)) end

test("Insights view: test mode shows the amber strip under the title bar, and only then", function()
    -- test-sim 2026-12-14, TS-19 (preview-mode, *Where the strip sits*; anti-pattern #97).
    -- red under: an Insights frame with no testStrip, or a bus that ignores TEST_MODE_CHANGED.
    local _, NS, mocks = scene()
    local f = NS.InsightsView.Open(currentWindow(NS))
    assertTrue(f.testStrip ~= nil and f.simStrip ~= nil, "the Insights frame builds no strips")
    assertEqual(f.testStrip.kind, "test")
    assertEqual(f.simStrip.kind, "sim")
    assertFalse(f.testStrip:IsShown(), "a strip on live data")
    local pickerY, scrollY = topY(f.picker), topY(f.scroll)

    NS.State.SetTestMode(true)
    assertTrue(f.testStrip:IsShown(), "test mode with Insights open shows no strip")
    assertFalse(f.simStrip:IsShown())
    assertTrue(select(2, f.testStrip:GetPoint(1)) == f.titleBar, "the strip is not docked under the title bar")
    assertEqual(topY(f.picker), pickerY - f.testStrip:BodyOffset(), "the picker did not move under the strip")
    assertEqual(topY(f.scroll), scrollY - f.testStrip:BodyOffset(), "the body did not move under the strip")
    assertEqual(f.title:GetText(), "Multi Meters \194\183 Insights", "a title word beside the strip")
    mocks.__fireTimers()
    assertTrue(NS.InsightsView.state.model.preview, "the open window did not redraw on the placeholder group")

    NS.State.SetTestMode(false)
    assertFalse(f.testStrip:IsShown(), "the strip stayed after test mode ended")
    assertEqual(topY(f.picker), pickerY, "the picker did not move back")
    mocks.__fireTimers()
    assertFalse(NS.InsightsView.state.model.preview and true or false, "the window kept the placeholder model")
end)

test("Insights view: a session shows the cyan strip", function()
    -- test-sim 2026-12-14, TS-19: a window drawing simulated data says so (Sim document H8).
    -- red under: an Insights frame with no simStrip, or a bus that ignores SIM_CHANGED.
    local S = dofile((T.root or ".") .. "/tests/sim_support.lua")
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local undo = S.inject(inst, { { kind = "noop", label = "One", run = function() end } })
    local f = NS.InsightsView.Open(NS.Database.GetWindows()[1])
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 }, "the session did not start")
    assertTrue(f.simStrip:IsShown(), "a session with Insights open shows no strip")
    assertFalse(f.testStrip:IsShown(), "the test strip beside the sim strip")
    NS.InsightsView.Hide()
    f = NS.InsightsView.Open()
    assertTrue(f.simStrip:IsShown(), "opened mid-session, the window shows no strip")
    NS.Sim:Stop()
    assertFalse(f.simStrip:IsShown(), "the sim strip stayed after the stop")
    assertFalse(f.testStrip:IsShown())
    undo()
end)

test("Insights view: every section's rows are plain and drawable", function()
    local _, NS = scene()
    local V = NS.InsightsView
    V.Open(currentWindow(NS))
    local model = V.state.model
    assertEqual(#V.UtilityRows(model), 3)
    assertEqual(#V.AvoidableRows(model), 2)
    assertEqual(#V.SpellRows(model), 2)
    local deaths = V.DeathRows(model)
    assertEqual(#deaths, 2)
    assertEqual(deaths[1].name, "Gamma, death 1")
    assertEqual(deaths[1].right, "Boss \194\183 Blow 11")
    local frame = V.Frame()
    assertEqual(#V.ShareRows(model, frame.ctx), 3, "damage, healing and interrupts")
end)

-- ---------------------------------------------------------------------------
-- The model cache (PL-R-MultiMeters, perf audit W10: a refresh re-read every stat and every recap)
-- ---------------------------------------------------------------------------

--- Count Aggregator.Build and Provider.GetRecap calls until `undo()`.
local function countReads(NS)
    local n = { builds = 0, recaps = 0 }
    local build, recap = NS.Aggregator.Build, NS.Provider.GetRecap
    NS.Aggregator.Build = function(...) n.builds = n.builds + 1 return build(...) end
    NS.Provider.GetRecap = function(...) n.recaps = n.recaps + 1 return recap(...) end
    n.undo = function() NS.Aggregator.Build, NS.Provider.GetRecap = build, recap end
    return n
end

test("Insights cache: a refresh of an unchanged segment reads nothing and keeps the model", function()
    -- red under: View.Refresh calling Insights.Build afresh (every stat, Overall again, every recap).
    local _, NS = scene()
    local V = NS.InsightsView
    V.Open(currentWindow(NS))
    local first = V.state.model
    local n = countReads(NS)
    V.Refresh()
    V.Hide()
    V.Open()
    n.undo()
    assertEqual(n.builds, 0, "an unchanged segment was read again")
    assertEqual(n.recaps, 0, "a recap was read again")
    assertTrue(V.state.model == first, "the model was rebuilt")
end)

test("Insights cache: Overall is read once, whichever target asked first", function()
    -- red under: a Current model re-reading Overall for its cards, and an Overall pick reading it again.
    local _, NS = scene()
    local V = NS.InsightsView
    local n = countReads(NS)
    V.Open(currentWindow(NS))
    assertEqual(n.builds, 2, "Current and Overall, once each")
    V.Pick("Overall")
    V.Pick("Current")
    n.undo()
    assertEqual(n.builds, 2, "a pick re-read a segment already read")
    assertEqual(V.state.model.overall.damage, 2000)
end)

test("Insights cache: a meter event drops the model, and a known recap is never read twice", function()
    -- red under: no invalidation (a stale model after the event) or no recap cache (two reads again).
    local _, NS, mocks = scene()
    local V = NS.InsightsView
    V.Open(currentWindow(NS))
    local first = V.state.model
    mocks.setSession(CURRENT, DMG, session{ src(ALPHA, 900), src(GAMMA, 300), src(BETA, 100) })
    local n = countReads(NS)
    NS.DeliverEvent("DAMAGE_METER_COMBAT_SESSION_UPDATED", DMG, 7)
    mocks.__fireTimers()
    n.undo()
    assertTrue(V.state.model ~= first, "the event left the old model drawn")
    assertEqual(V.state.model.cards.damage, 1300, "the rebuilt model is not the new segment")
    assertTrue(n.builds > 0, "the event did not re-read the segment")
    assertEqual(n.recaps, 0, "a recap already read was read again")
    -- A hidden window's cache is dropped too: the next open reads the segment afresh.
    V.Hide()
    NS.DeliverEvent("DAMAGE_METER_RESET")
    n = countReads(NS)
    V.Open()
    n.undo()
    assertTrue(n.builds > 0, "a reset while hidden left the cached model in place")
end)

test("Insights cache: toggling Merge pets while idle is never answered by the old model", function()
    -- red under: a cache key without data.mergePets (no meter event fires out of combat, so the
    -- model built before the toggle would be served until the next pull).
    local _, NS = scene()
    local V = NS.InsightsView
    V.Open(currentWindow(NS))
    local first = V.state.model
    V.Hide()
    NS.db.profile.data.mergePets = not NS.DataSetting("mergePets")
    local n = countReads(NS)
    V.Open()
    n.undo()
    assertTrue(n.builds > 0, "the segment was not re-read after the Merge pets toggle")
    assertTrue(V.state.model ~= first, "the model built before the toggle was served")
end)

test("Insights cache: the restriction still wins over a cached model", function()
    local _, NS, mocks = scene()
    local V = NS.InsightsView
    V.Open(currentWindow(NS))
    mocks.setRestricted(true)
    local model, reason = NS.Insights.Model(CURRENT, nil)
    assertNil(model, "a cached model answered under the restriction")
    assertEqual(reason, "Available after combat")
end)

--- Fifteen deaths on Current, Gamma's, recap ids 101..115 (the deaths panel draws ten).
local function manyDeaths(mocks)
    local list = {}
    for i = 1, 15 do
        list[#list + 1] = src(GAMMA, 0, { deathRecapID = 100 + i, deathTimeSeconds = i })
    end
    mocks.setSession(CURRENT, DEATHS, session(list))
end

test("Insights panels: only the recaps the deaths panel shows are read", function()
    -- red under: readDeaths calling GetRecap for every death of the segment (perf audit W10, item 2).
    local _, NS, mocks = scene()
    manyDeaths(mocks)
    local n = countReads(NS)
    local model = assert(NS.Insights.Build(CURRENT, nil))
    n.undo()
    local shown = NS.Insights.DEATH_BLOWS
    assertEqual(shown, 10, "the deaths panel's first page is Charts' LIST_MAX")
    assertEqual(#model.deaths, 15, "every death is still listed in the model")
    assertEqual(n.recaps, shown, "a recap past the panel's first page was read")
    assertTrue(model.deaths[shown].spell ~= nil, "a shown death lost its killing blow")
    assertNil(model.deaths[shown + 1].spell, "a death past the panel was resolved")
end)

test("Insights panels: the list rows stop at the panel's first page", function()
    -- red under: DeathRows building a row (strings, a tip table) for every death.
    local _, NS, mocks = scene()
    manyDeaths(mocks)
    local V = NS.InsightsView
    V.Open(currentWindow(NS))
    assertEqual(#V.DeathRows(V.state.model), NS.Insights.DEATH_BLOWS)
end)

test("Insights panels: a refresh that answers the same model redraws nothing", function()
    -- red under: draw() releasing and rebuilding every section on every refresh.
    local _, NS = scene()
    local V = NS.InsightsView
    local f = V.Open(currentWindow(NS))
    local released = 0
    local real = f.ctx.ReleaseAll
    f.ctx.ReleaseAll = function(...) released = released + 1 return real(...) end
    V.Refresh()
    assertEqual(released, 0, "an unchanged model was redrawn")
    V.Pick("Overall")
    assertEqual(released, 1, "a new model was not drawn")
    V.Hide()
    V.Open()
    assertEqual(released, 2, "a reopen did not redraw (the skin may have moved while hidden)")
    f.ctx.ReleaseAll = real
end)

test("Insights first open: the cards in the open frame, the sections a frame later behind the loading state", function()
    -- red under: an open that builds every chart card, header and panel and draws every section in
    -- its own frame (perf audit W9, item 3).
    local _, NS, mocks = scene()
    local V = NS.InsightsView
    local f = V.Open(currentWindow(NS))
    assertEqual(f.cards.dps.value:GetText(), NS.Format.Number(10), "the cards wait for the sections")
    assertTrue(f.loading ~= nil and f.loading:IsShown(), "no loading state while the sections wait")
    assertTrue(f.headers == nil, "the section chrome was built in the open frame")
    mocks.__fireTimers()
    assertTrue(f.headers ~= nil and f.headers.shares:IsShown(), "the sections never drew")
    assertTrue(f.panels.deaths:IsShown(), "the deaths panel never drew")
    assertFalse(f.loading:IsShown(), "the loading state outlived the sections")
    -- Every later open draws whole, in its own frame.
    V.Hide()
    V.Open()
    assertFalse(f.loading:IsShown(), "a second open waited")
    assertTrue(f.headers.shares:IsShown())
end)

test("Insights first open: a notice needs no loading state and builds no section chrome", function()
    local _, NS, mocks = scene{ restricted = true }
    local f = NS.InsightsView.Open(currentWindow(NS))
    assertTrue(f.notice:IsShown())
    assertFalse(f.loading ~= nil and f.loading:IsShown(), "a loading state over a notice")
    mocks.__fireTimers()
    assertTrue(f.headers == nil, "a notice built the section chrome")
end)

-- ---------------------------------------------------------------------------
-- The entry points
-- ---------------------------------------------------------------------------

test("Insights: /mm insights opens it on the named window, and names a missing one", function()
    local inst, NS = scene()
    NS.Slash:OnSlash("insights")
    assertTrue(NS.InsightsView.IsShown(), "/mm insights did not open it")
    local n = #inst.mocks.__chat
    NS.Slash:OnSlash("insights Nowhere")
    local lines = {}
    for i = n + 1, #inst.mocks.__chat do lines[#lines + 1] = tostring(inst.mocks.__chat[i]) end
    local said = table.concat(lines, "\n")
    assertTrue(said:find("No window named 'Nowhere'.", 1, true) ~= nil, "no line for a missing window")
end)

test("Insights: the segment menu ends with an Insights entry that opens it", function()
    local inst, NS = scene()
    local cfg = NS.Database.GetWindows()[1]
    local window = NS.Window.New(cfg)
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local real, rows = W.ContextMenu, nil
    W.ContextMenu = function(_, r) rows = r end
    window:OpenSegmentMenu()
    W.ContextMenu = real
    local last = rows[#rows]
    assertEqual(last.label, "Insights")
    assertTrue(not last.radio, "the action row carries a tick")
    last.onClick(last.value, last)
    assertTrue(NS.InsightsView.IsShown())
end)

test("Insights: the dungeon scenario ends on an Insights step", function()
    local _, NS = scene()
    local SC = NS.SimHost.SCENARIOS
    local steps = SC.defs.dungeon.timeline(SC.defs.dungeon, {})
    assertEqual(steps[#steps].kind, "insights")
    assertTrue(NS.SimHost.PLAY.insights ~= nil)
end)

-- ---------------------------------------------------------------------------
-- The simulator's Insights steps (test-sim 2026-12-14)
-- ---------------------------------------------------------------------------

--- A fresh enabled instance listing a "case" scenario of real steps, played by the host's own Play.
local function simCase(steps)
    local S = dofile((T.root or ".") .. "/tests/sim_support.lua")
    local inst = T.load{ enable = true }
    local Host = inst.NS.SimHost
    local realPlay = Host.Play
    local undo = S.inject(inst, steps)
    Host.Play = realPlay
    return inst.NS, S.clock(inst.mocks), undo, inst.mocks
end

--- Step the session through every step, draining each fight's booked ticks.
local function playAll(NS, clock)
    for _ = 1, #NS.Sim:Steps() do
        assertTrue(NS.Sim:Step() ~= nil, "a step did not play")
        local guard = 0
        while (NS.SimHost.world.pending or 0) > 0 and guard < 100 do
            clock.advance(NS.SimHost.Drivers.TICK)
            guard = guard + 1
        end
    end
end

test("Sim: a session's Insights step leaves Insights as it found it", function()
    -- test-sim 2026-12-14, TS-20 (preview-mode: a stop leaves the addon exactly as it was).
    -- red under: a stop that leaves the window the step opened shown, on the simulated segment.
    local function steps(NS)
        return { { kind = "fight", fight = NS.SimHost.FIGHTS.dungeonTrash, label = "Pull" },
                 { kind = "insights", label = "Open Insights" } }
    end
    local NS, clock, undo = simCase()
    NS.SimHost.SCENARIOS.defs.case.timeline = function() return steps(NS) end
    local V = NS.InsightsView
    assertFalse(V.IsShown())
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 }, "the session did not start")
    playAll(NS, clock)
    assertTrue(V.IsShown(), "the Insights step did not open the window")
    assertTrue(type(V.TargetValue()) == "number", "the step did not pick the simulated segment")
    NS.Sim:Stop()
    assertFalse(V.IsShown(), "the stop left open the window the session opened")
    assertEqual(V.TargetValue(), "Current", "the stop left the target on a simulated segment")
    undo()

    -- Open on Overall before the session: still open, on Overall, after it.
    NS, clock, undo = simCase()
    NS.SimHost.SCENARIOS.defs.case.timeline = function() return steps(NS) end
    V = NS.InsightsView
    V.Open(NS.Database.GetWindows()[1])
    V.Pick("Overall")
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 }, "the session did not start")
    playAll(NS, clock)
    assertTrue(type(V.TargetValue()) == "number")
    NS.Sim:Stop()
    assertTrue(V.IsShown(), "the stop closed a window the player had open")
    assertEqual(V.TargetValue(), "Overall", "the stop did not put the player's target back")
    undo()
end)

test("Insights: a simulated pull says 'Available after combat' and reads nothing, then fills at its end", function()
    -- test-sim 2026-12-14, TS-22: the gate also refuses while the player is in combat, read through
    -- NS.Compat (which the sim seam answers from the world's combat flag), so a simulated pull shows
    -- what a live one does. red under: a gate that asks only the restriction, which no session sets.
    local NS, _, undo, mocks = simCase()
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 }, "the session did not start")
    local D, F = NS.SimHost.Drivers, NS.SimHost.FIGHTS
    local V = NS.InsightsView
    D.FormGroup(5)
    D.Pull(F.dungeonTrash)
    D.Tick(F.dungeonTrash)
    local built = 0
    local real = NS.Aggregator.Build
    NS.Aggregator.Build = function(...) built = built + 1 return real(...) end
    local model, reason = NS.Insights.Build(CURRENT, nil)
    assertNil(model, "Insights built a model mid-pull")
    assertEqual(reason, "Available after combat")
    assertEqual(built, 0, "the aggregate was built mid-pull")
    local f = V.Open()
    assertEqual(f.notice:GetText(), "Available after combat")
    D.EndFight(F.dungeonTrash)
    mocks.__fireTimers()
    NS.Aggregator.Build = real
    assertTrue(V.state.model ~= nil, "the window did not fill itself when the pull ended")
    assertFalse(f.notice:IsShown(), "the notice outlived the pull")
    assertTrue(#V.state.model.players >= 5, "the refilled model is not the simulated group")
    NS.Sim:Stop()
    undo()
end)

--- Play one step, drain its fight, and let Insights' coalesced refresh land.
local function stepOnce(NS, clock)
    assertTrue(NS.Sim:Step() ~= nil, "a step did not play")
    local guard = 0
    while (NS.SimHost.world.pending or 0) > 0 and guard < 100 do
        clock.advance(NS.SimHost.Drivers.TICK)
        guard = guard + 1
    end
    clock.advance(1)
end

test("Insights: the raid and wipe scenarios open Insights, and the wipe's window empties at the reset", function()
    -- test-sim 2026-12-14, TS-23: Insights at twenty players, on a wipe, on an empty segment and
    -- across a pull. red under: no Insights step in `raid` or `wipe`.
    local NS, clock, undo = simCase()
    local V = NS.InsightsView
    assertTrue(NS.Sim:Start{ scenario = "raid", seed = 7 }, "raid did not start")
    local steps = NS.Sim:Steps()
    assertEqual(steps[#steps].kind, "insights", "raid does not end on an Insights step")
    for _ = 1, #steps do stepOnce(NS, clock) end
    assertTrue(V.IsShown(), "raid's last step did not open Insights")
    assertTrue(#V.state.model.players >= 20, "the raid's Insights model is not the twenty")
    NS.Sim:Stop()
    undo()

    NS, clock, undo = simCase()
    V = NS.InsightsView
    assertTrue(NS.Sim:Start{ scenario = "wipe", seed = 7 }, "wipe did not start")
    steps = NS.Sim:Steps()
    assertEqual(steps[4].kind, "insights", "the wipe's fourth step is not Insights")
    assertEqual(steps[4].label, "Open Insights on the wipe")
    assertEqual(steps[5].kind, "reset", "the Insights step is not before the reset")
    for _ = 1, 4 do stepOnce(NS, clock) end
    assertTrue(V.IsShown() and V.state.model ~= nil, "Insights did not open on the wipe")
    assertEqual(#V.state.model.deaths, 5, "the wipe's deaths are not all listed")
    stepOnce(NS, clock)
    assertEqual(V.NoticeText(), "No data for this segment.", "the reset did not empty the open window")
    assertTrue(NS.Sim:Step() ~= nil, "the re-pull did not play")
    clock.advance(0.3)
    assertEqual(V.NoticeText(), "Available after combat", "the re-pull drew figures mid-fight")
    local guard = 0
    while (NS.SimHost.world.pending or 0) > 0 and guard < 100 do
        clock.advance(NS.SimHost.Drivers.TICK)
        guard = guard + 1
    end
    clock.advance(1)
    assertTrue(V.state.model ~= nil and #V.state.model.players > 0, "the window did not fill after the re-pull")
    NS.Sim:Stop()
    undo()
end)

-- ---------------------------------------------------------------------------
-- The [TIMING] lines (performance-§13, measured in game)
-- ---------------------------------------------------------------------------

test("Insights [TIMING]: the open, the first sections and a pick each write one line with logging on", function()
    -- red under: no open timer around the Insights open, its deferred sections or a pick.
    local _, NS, mocks = scene()
    NS.State.debug = true
    NS.InsightsView.Open(currentWindow(NS))
    assertTrue(NS.DebugLog:FindLine("Insights (first):") ~= nil, "no [TIMING] line for the open")
    mocks.__fireTimers()
    assertTrue(NS.DebugLog:FindLine("Insights sections (first):") ~= nil, "no line for the first sections")
    NS.InsightsView.Pick("Overall")
    assertTrue(NS.DebugLog:FindLine("Insights pick (first):") ~= nil, "no line for a pick")
    local names = {}
    for _, section in ipairs(NS.Diagnostics.Sections()) do names[section[1]] = true end
    assertTrue(names.timing, "the diagnostics report lists no timing section")
end)

-- ---------------------------------------------------------------------------
-- The cache across the modes (test-sim 2026-12-26)
-- ---------------------------------------------------------------------------

test("Insights cache: test mode, a session and live each answer their own model with the window open", function()
    -- test-sim 2026-12-26, TS-31: TEST_MODE_CHANGED and SIM_CHANGED book a refresh without
    -- Insights.Invalidate (modules/Insights_View.lua), so only the mode in the cache key keeps one
    -- mode's model from being served in another while the window stays open.
    -- red under: a targetKey without modeTag() (the cached live model answers test mode, and the
    -- placeholder model outlives it). Gamma is a live party member; the
    -- placeholder and the simulated groups name the local player, never Gamma.
    local function gamma(model) return playerNamed(model, "Gamma") or playerNamed(model, GAMMA) end
    local _, NS, mocks = scene()
    local V = NS.InsightsView
    V.Open(currentWindow(NS))
    assertTrue(gamma(V.state.model) ~= nil, "the live group is drawn")
    NS.State.SetTestMode(true)
    mocks.__fireTimers()
    assertTrue(V.state.model ~= nil and V.state.model.preview, "test mode was answered by the cached live model")
    assertNil(gamma(V.state.model), "a live player under test mode")
    NS.State.SetTestMode(false)
    mocks.__fireTimers()
    assertFalse(V.state.model.preview and true or false, "the placeholder model outlived test mode")
    assertTrue(gamma(V.state.model) ~= nil, "the live players are not back")

    -- A session: the same window, live before it and after it. A session's start and stop also drop the
    -- cache through the meter's own reset, so this half pins what the player sees rather than the key
    -- alone (seen green with the "s" tag removed, red with the whole mode tag removed).
    local SNS, clock, undo, smocks = simCase()
    -- Solo (a session refuses a group), so the live rows are named by their GUIDs.
    smocks.setSession(CURRENT, DMG, session{ src(ALPHA, 600), src(GAMMA, 300), src(BETA, 100) })
    smocks.setSessionDuration(CURRENT, 100)
    local SV = SNS.InsightsView
    SV.Open(currentWindow(SNS))
    assertTrue(gamma(SV.state.model) ~= nil, "the live group is drawn before the session")
    SNS.SimHost.SCENARIOS.defs.case.timeline = function()
        return { { kind = "fight", fight = SNS.SimHost.FIGHTS.dungeonTrash, label = "Pull" } }
    end
    assertTrue(SNS.Sim:Start{ scenario = "case", seed = 3 }, "the session did not start")
    smocks.__fireTimers()
    assertNil(SV.state.model and gamma(SV.state.model), "the session was answered by the live model")
    playAll(SNS, clock)
    clock.advance(1)
    assertTrue(SV.state.model ~= nil and #SV.state.model.players > 0, "the session's pull did not fill the window")
    assertNil(gamma(SV.state.model), "a live player in the session's model")
    SNS.Sim:Stop()
    smocks.__fireTimers()
    assertTrue(gamma(SV.state.model) ~= nil, "the live players are not back after the stop")
    undo()
end)

-- ---------------------------------------------------------------------------
-- Its own scale (docs/settings/2026-12-30/, D-3)
-- ---------------------------------------------------------------------------

test("Insights: its scale ships at 1, reaches the open window at once and is held to 0.5 .. 2", function()
    -- red under: the row with no `onChange`, View.Open without the apply, or the row's range dropped.
    local _, NS = scene()
    local V = NS.InsightsView
    local f = V.Open(currentWindow(NS))
    assertEqual(f:GetScale() or 1, 1, "the shipped window is its own size")

    NS.Slash:OnSlash("set insights.scale 1.5")
    assertEqual(f:GetScale(), 1.5, "an open window did not follow")
    NS.Slash:OnSlash("set insights.scale 9")
    assertEqual(NS.GetSetting("insights.scale"), 2, "held at the most")
    assertEqual(f:GetScale(), 2)
    NS.Slash:OnSlash("set insights.scale 0.1")
    assertEqual(NS.GetSetting("insights.scale"), 0.5, "held at the least")

    V.Hide()
    NS.db.profile.insights.scale = 1.2   -- a profile switch writes no row
    V.Open(currentWindow(NS))
    assertEqual(f:GetScale(), 1.2, "the next open did not read the stored scale")
end)

test("Insights: Master scale and Tool window scale leave it alone", function()
    -- red under: Insights reading either of the other two scales.
    local _, NS = scene()
    local f = NS.InsightsView.Open(currentWindow(NS))
    NS.SetByPath("master.scale", 1.5)
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(f:GetScale() or 1, 1)
end)

test("Insights: a dragged window keeps its place when its scale changes", function()
    -- A frame's offsets are in its own scale, so the same numbers at another scale are another place.
    -- red under: SetScale alone.
    local _, NS = scene()
    local f = NS.InsightsView.Open(currentWindow(NS))
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", 300, -150)
    NS.SetByPath("insights.scale", 1.5)
    local _, _, _, x, y = f:GetPoint(1)
    assertEqual(x, 200)
    assertEqual(y, -100)
end)
