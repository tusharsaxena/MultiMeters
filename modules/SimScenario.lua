local _, NS = ...
-- modules/SimScenario.lua — the simulator's eight scenarios, their steps and how each step plays
-- (MultiMeters#60; Ka0sAddonsCommonTasks docs/2026-10-23-SIM_PREVIEW_MODE_STRIPS/inputs/design-mm-sim.md §2.7).
--
-- WHAT IT FILLS. modules/Sim.lua builds NS.Sim with NS.SimHost.SCENARIOS and hands the library
-- `play = Host.Play`, read at call time. This file fills both IN PLACE when it loads, which is the
-- LOAD-BEARING note on its TOC line: it loads after modules/SimDrivers.lua, whose Drivers table it
-- captures at file scope.
--
-- A SCENARIO is `{ label, timeline = function(def, opts) return steps end }`, with no `sizes`: the
-- issue fixes the group sizes (5 and 20). The timeline builds FRESH step tables on every call,
-- because the library stamps ranAt, detail and index onto the steps of the run it plays; the
-- fight tables the steps carry are shared, which is safe because the drivers keep the tick
-- counter on the world (modules/SimDrivers.lua's header).
--
-- A STEP is `{ kind, label, tip, ... }`. The label is localized, and the tip (the step panel's
-- tooltip, modules/Sim.lua's P.stepTip) names the events the step fires and what the world holds
-- once it has run. PLAY[kind](step, session) calls the drivers and answers the step's detail.
--
-- NO DRIVER WORK HERE. Every world edit and every event is a driver's (one rule per driver); this
-- file only says which drivers run, in which order, with which fight.

NS.SimHost = NS.SimHost or {}
local Host = NS.SimHost
local L = NS.L

local D = assert(Host.Drivers, "modules/SimScenario.lua loads after modules/SimDrivers.lua")
local World = assert(Host.World, "modules/SimScenario.lua loads after modules/SimWorld.lua")

-- ── the fights ────────────────────────────────────────────────────────────────────────────────
--
-- modules/SimDrivers.lua's fight shape: { name, enemy, ticks, secondsPerTick, ends, deaths, surges,
-- helpers }.
-- A death names a role (the first living mate of that role, never the player), or `all`, and a
-- `raised` one leaves that mate fighting; a surge
-- names a role and a tick range and multiplies that mate's damage over it.
--
-- WALL TIME (R4-MM1, Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND4). Every fight plays for
-- FIGHT_SECONDS of wall time: the pull and tick 1 at once, then a tick every D.TICK, so TICKS =
-- FIGHT_SECONDS / D.TICK + 1 (21: two meter updates a second). The host's gate holds the next step
-- until the last tick, so a playing fight step lasts max(sim.stepDelay, FIGHT_SECONDS), and the
-- slider tops out at FIGHT_SECONDS (modules/Sim.lua's STEP_DELAY_MAX). secondsPerTick is the
-- SIMULATED time each tick adds, picked so each segment models about what it did before the fights
-- were stretched (trash about 20 s, the dungeon boss about 3 minutes, the raid boss about 5), and the
-- deaths sit at the same point of the fight as they did over the old tick counts.

Host.FIGHT_SECONDS = 10
local TICKS = math.floor(Host.FIGHT_SECONDS / D.TICK + 0.5) + 1

-- Each boss is its own instance's first encounter (wago.tools JournalEncounter at 12.1.7.71586;
-- docs/test-sim/2026-12-30/01_INVENTORY.md), fought in that instance by every scenario below. The
-- creature ids are INVENTED: they key the enemy's EnemyDamageTaken row and nothing resolves them,
-- and the client's partial Creature table holds neither boss to check a real one against.
local CUSTOS = { creatureID = 299001, name = "Arcanotron Custos" }
local AVERZIAN = { creatureID = 299002, name = "Imperator Averzian" }

-- A raid night's deaths (test-sim 2026-12-31, TS-35): one damage dealer dies every twelve minutes and is
-- raised each time. Fifteen, so a Deaths cell's tooltip holds more than the 12 it lists as shipped.
local function nightDeaths()
    local out = {}
    for tick = 4, 18 do out[#out + 1] = { tick = tick, role = "DAMAGER", raised = true } end
    return out
end

local FIGHTS = {
    dungeonTrash = { name = "Trash", ticks = TICKS, secondsPerTick = 1, ends = true },
    dungeonBoss = { name = CUSTOS.name, enemy = CUSTOS, ticks = TICKS, secondsPerTick = 9, ends = true,
        deaths = { { tick = 15, role = "DAMAGER" } } },
    raidBoss = { name = AVERZIAN.name, enemy = AVERZIAN, ticks = TICKS, secondsPerTick = 15, ends = true,
        deaths = { { tick = 11, role = "DAMAGER" }, { tick = 16, role = "HEALER" } } },
    -- Everyone dies once by the last tick: a damage dealer, then a healer, then the rest together.
    wipeBoss = { name = CUSTOS.name .. " (wipe)", enemy = CUSTOS, ticks = TICKS, secondsPerTick = 6,
        ends = true, deaths = { { tick = 13, role = "DAMAGER" }, { tick = 16, role = "HEALER" },
            { tick = TICKS, all = true } } },
    wipeRepull = { name = "Trash", ticks = TICKS, secondsPerTick = 1, ends = true },
    zoneTrash = { name = "Trash", ticks = TICKS, secondsPerTick = 1, ends = true },
    -- THE SURGE (test-sim 2026-12-14, TS-24): a re-rank with nobody dead. Meter rows rank on running
    -- totals, so a climb has to be steep and a fall back needs a slump. The tank (a damage shape of
    -- 0.36 to 0.54 of a damage dealer's base, against 0.8 to 1.2) deals 6x on ticks 5 to 8, which
    -- carries it past every damage dealer by tick 8 on any seed, then 0.1x to the end, which drops it
    -- below at least one again by tick 21 (tests/test_sim_drivers.lua checks twelve seeds).
    ranksSurge = { name = "Trash", ticks = TICKS, secondsPerTick = 1, ends = true, surges = {
        { from = 5, to = 8, role = "TANK", factor = 6 },
        { from = 9, to = TICKS, role = "TANK", factor = 0.1 },
    } },
    -- THE ROWS NO MEMBER OWNS (test-sim 2026-12-30, TS-32): the delve companion and a guardian fight
    -- beside the player, each as a row of its own.
    delveTrash = { name = "Trash", ticks = TICKS, secondsPerTick = 9, ends = true, helpers = true },
    -- THE WIDEST TEXT (test-sim 2026-12-30, TS-33): a raid night's worth of damage in one segment, the
    -- size a long evening's Overall reaches. 21 x 720 s is 4:12:00, over which the slowest damage dealer
    -- (0.8 x 90000 a second) still passes a billion.
    raidNight = { name = AVERZIAN.name .. " (raid night)", enemy = AVERZIAN, ticks = TICKS, secondsPerTick = 720,
        ends = true, deaths = nightDeaths() },
}
Host.FIGHTS = FIGHTS

-- ── the steps ─────────────────────────────────────────────────────────────────────────────────

local FIRES, HOLDS = L["Fires"], L["World"]

local function form(n, raid)
    local label = raid and L["Form a %d-player raid"] or L["Form a %d-player group"]
    return { kind = "form", size = n, raid = raid and true or false, label = label:format(n), tip = {
        { FIRES, "GROUP_ROSTER_UPDATE" },
        { HOLDS, L["%d members, you first"]:format(n) },
    } }
end

local function zone(key)
    local z = World.ZONES[key]
    local inside = z[1]
    local label = inside and L["Enter %s"] or L["Leave to %s (open world)"]
    return { kind = "zone", zone = key, label = label:format(z[3]), tip = {
        { FIRES, "PLAYER_ENTERING_WORLD, ZONE_CHANGED_NEW_AREA" },
        { HOLDS, inside and L["inside %s (%s)"]:format(z[3], z[2]) or L["the open world (%s)"]:format(z[3]) },
    } }
end

local function join()
    return { kind = "join", label = L["A mate joins the group"], tip = {
        { FIRES, "GROUP_ROSTER_UPDATE" },
        { HOLDS, L["one member more; they fight from the next pull"] },
    } }
end

local function leave()
    return { kind = "leave", label = L["A mate leaves the group"], tip = {
        { FIRES, "GROUP_ROSTER_UPDATE" },
        { HOLDS, L["one member fewer; the segments keep what they did"] },
    } }
end

local function deathsOf(fight)
    local n = 0
    for _, death in ipairs(fight.deaths or {}) do
        if death.all then return L["everyone dies"] end
        n = n + 1
    end
    return n == 0 and L["no deaths"] or L["%d deaths"]:format(n)
end

--- The fight step. The label shows the step's wall duration ("Pull Trash (10 s)"); the tip says
--- how the ticks map to the segment's simulated length, and a surge fight says what moves.
local function fight(f)
    local wall = math.floor((f.ticks - 1) * D.TICK + 0.5)
    local tip = {
        { L["Plays"], L["%d meter ticks in %d s, a %d s fight"]:format(f.ticks, wall, f.ticks * f.secondsPerTick) },
        { FIRES, "PLAYER_REGEN_DISABLED, DAMAGE_METER_CURRENT_SESSION_UPDATED" },
        { L["Ends with"], "PLAYER_REGEN_ENABLED, DAMAGE_METER_COMBAT_SESSION_UPDATED" },
        { HOLDS, L["a new segment, %s; %s"]:format(f.name, deathsOf(f)) },
    }
    if f.surges then
        table.insert(tip, 2, { L["Re-ranks"], L["the tank surges past the damage dealers, then falls back"] })
    end
    if f.helpers then
        table.insert(tip, 2, { L["Beside you"], L["a delve companion, and a guardian no one in the group owns"] })
    end
    return { kind = "fight", fight = f, label = L["Pull %s (%d s)"]:format(f.name, wall), tip = tip }
end

local function reset()
    return { kind = "reset", label = L["Reset meter data"], tip = {
        { FIRES, "DAMAGE_METER_RESET" },
        { HOLDS, L["no segments; Blizzard's own meter is not touched"] },
    } }
end

--- Open the Insights window on the newest segment (issue #61): the post-fight view over the fights
--- the scenario just played, out of combat as the real one is. `onCurrent` opens it on Current
--- instead, so a window kept open follows the meter through a reset and a re-pull (the wipe's step,
--- test-sim 2026-12-14, TS-23), where a stored segment's id would go stale at the reset.
local function insights(label, onCurrent)
    return { kind = "insights", label = label or L["Open Insights on the boss"], current = onCurrent or nil,
        tip = {
            { L["Opens"], onCurrent and L["the Insights window on Current; it stays open through what follows"]
                or L["the Insights window on the newest segment"] },
            { HOLDS, L["unchanged; Insights reads the segment and stores nothing"] },
        } }
end

-- ── how a step plays ──────────────────────────────────────────────────────────────────────────

local PLAY = {
    form = function(step)
        D.FormGroup(step.size, step.raid)
        return L["%d members"]:format(step.size)
    end,
    zone = function(step)
        D.Zone(step.zone)
        return World.ZONES[step.zone][3]
    end,
    fight = function(step, session) return D.Fight(step.fight, session) end,
    join = function()
        D.Join()
        return L["%d members"]:format(Host.world and Host.world.group.size or 1)
    end,
    leave = function()
        D.Leave()
        return L["%d members"]:format(Host.world and Host.world.group.size or 1)
    end,
    reset = function()
        D.Reset()
        return L["segments cleared"]
    end,
    insights = function(step, session)
        local V = NS.InsightsView
        local Provider = NS.Provider
        local newest = Provider and Provider.GetAvailableSessions()[1]
        -- TS-20 (test-sim 2026-12-14): the first Insights step of a session records how it found
        -- the window, and modules/Sim.lua's stop puts it back (preview-mode: a stop leaves the addon
        -- exactly as it was). A host field on the session table, never on the world.
        if V and type(session) == "table" and session.mmInsights == nil then
            session.mmInsights = { wasShown = V.IsShown(), sessionType = V.state.sessionType,
                sessionID = V.state.sessionID }
        end
        if V then
            V.Open()
            V.Pick((step.current or not newest) and "Current" or newest.sessionID)
        end
        local model, reason = V and V.state.model, V and V.state.reason
        if not model then return reason or L["no data"] end
        return L["%d players"]:format(#model.players)
    end,
}
Host.PLAY = PLAY

--- The descriptor's play: the step's driver work, answering its detail line.
function Host.Play(step, session)
    local play = type(step) == "table" and PLAY[step.kind]
    if not play then error("SimScenario: no play for step kind " .. tostring(step and step.kind)) end
    return play(step, session)
end

-- ── the scenarios ─────────────────────────────────────────────────────────────────────────────

local DEFS = {
    dungeon = { label = L["Dungeon: pull and boss (5)"], timeline = function()
        return { form(5), zone("magisters"), fight(FIGHTS.dungeonTrash), fight(FIGHTS.dungeonBoss), insights() }
    end },
    raid = { label = L["Raid boss (20)"], timeline = function()
        -- Insights at twenty players: stacked bars of twenty segments, a list taller than the window
        -- (TS-23).
        return { form(20, true), zone("voidspire"), fight(FIGHTS.raidBoss), insights() }
    end },
    wipe = { label = L["Wipe and reset (5)"], timeline = function()
        -- Insights opens on the wipe (every death listed) and stays open: the reset empties it, the
        -- re-pull says "Available after combat" until it ends, then it fills (TS-23, with TS-22).
        return { form(5), zone("magisters"), fight(FIGHTS.wipeBoss), insights(L["Open Insights on the wipe"], true),
            reset(), fight(FIGHTS.wipeRepull) }
    end },
    -- One zone step per visibility context (modules/Visibility.lua's seven), solo and with no
    -- fight, so a window's context rules can be watched in turn (test-sim 2026-12-09, TS-7).
    -- The row animations on purpose (test-sim 2026-12-14, TS-24): a re-rank with nobody dead, a
    -- newcomer fading in among drawn rows, a leaver fading out with the rows below gliding up.
    ranks = { label = L["Rank changes, joins and leaves (5)"], timeline = function()
        return { form(4), zone("magisters"), fight(FIGHTS.ranksSurge), join(), fight(FIGHTS.zoneTrash), leave(),
            fight(FIGHTS.zoneTrash) }
    end },
    contexts = { label = L["Every visibility context (solo)"], timeline = function()
        return { zone("harandar"), zone("magisters"), zone("voidspire"), zone("cage"), zone("slayers"),
            zone("enclave"), zone("daggerspine") }
    end },
    zone = { label = L["Zone change between segments (5)"], timeline = function()
        -- A mate leaves after the first fight (TS-16), so Overall shows a departed member's row.
        return { form(5), zone("magisters"), fight(FIGHTS.zoneTrash), leave(), zone("harandar"),
            zone("windrunner"), fight(FIGHTS.zoneTrash) }
    end },
    delve = { label = L["Delve with a companion (solo)"], timeline = function()
        return { zone("enclave"), fight(FIGHTS.delveTrash), insights(L["Open Insights on the pull"]) }
    end },
    night = { label = L["Raid night: billions over hours (20)"], timeline = function()
        return { form(20, true), zone("voidspire"), fight(FIGHTS.raidNight), insights() }
    end },
}

local SC = Host.SCENARIOS
for _, name in ipairs({ "dungeon", "raid", "wipe", "zone", "ranks", "contexts", "delve", "night" }) do
    SC.names[#SC.names + 1] = name
    SC.defs[name] = DEFS[name]
end
