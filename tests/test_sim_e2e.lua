-- tests/test_sim_e2e.lua — the eight /mm sim scenarios end to end (modules/SimScenario.lua).
--
-- MM-16 (MultiMeters#60). Every scenario runs twice on a fresh, enabled instance, through the host's
-- REAL refusal and prepare:
--
--   * STEPPED: the member NS.Sim:Start{ scenario, seed } (it arms nothing: LibKa0s v1.76.0's
--     auto-run contract), then NS.Sim:Step() per step, the kit clock advanced only to drain a fight's
--     booked ticks, so the gate opens for the next step.
--   * AUTO-RUN: the typed NS.Sim:RunVerb("start <name>"), which arms the run, then the clock moved
--     1 s at a time until the run has FINISHED and the last fight has drained.
--
-- Both runs take the same observation after every step: the engine's own output, read through
-- NS.Aggregator.Build(windowCfg), Provider.GetAvailableSessions, Visibility.GetContext and
-- Roster.GetGroup. The auto-run observes step i just before step i+1 plays (the gate has opened,
-- so step i's fight has ended) by wrapping NS.SimHost.Play, and the last step after the drain.
-- The same assertions then run over both runs' observations.
--
-- Cross-cutting, in every run: no call reaches the mock's C_DamageMeter while the session runs; a
-- RAID export mid-run (the library's ChatSend through Export.ChatSender) prints `[sim] RAID` lines
-- and sends nothing; the SavedVariables snapshot is byte-identical after the stop; Build answers from the mock's live
-- meter again after it; and NS.SimSeam:Unwrapped() is empty.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local S = dofile((T.root or ".") .. "/tests/sim_support.lua")

local LIVE_DAMAGE = 4242

-- ── the window the engine is read through ─────────────────────────────────────────────────────

local function windowCfg(ns, which, sessionID)
    local ST = ns.Constants.SESSION_TYPE
    local columns = {}
    for _, key in ipairs({ "DamageDone", "DamageTaken", "Deaths" }) do
        columns[#columns + 1] = { stat = key, width = 80, showBar = true }
    end
    return {
        id = 1, name = "E2E", columns = columns, rows = {},
        data = { sessionType = which == "overall" and ST.Overall or ST.Current, sessionID = sessionID,
            sortMode = "value", sortColumn = "DamageDone" },
    }
end

local function cell(row, key)
    local c = row.values and row.values[key]
    return c and c.total or 0
end

--- One Build, flattened to plain data.
local function grid(ns, which, sessionID)
    local result = ns.Aggregator.Build(windowCfg(ns, which, sessionID))
    local out = { reason = result.reason, ddTotal = result.columnTotals and result.columnTotals.DamageDone,
        rows = {} }
    for i, row in ipairs(result) do
        out.rows[i] = { guid = row.guid, name = row.name, isPet = row.isPet and true or false, dd = cell(row, "DamageDone"),
            dt = cell(row, "DamageTaken"), deaths = cell(row, "Deaths"), recapID = row.deathRecapID,
            isPlayer = row.isLocalPlayer and true or false, owner = row.ownerGuid,
            class = row.classFilename, unowned = row.isUnowned and true or false }
    end
    return out
end

--- What the engine shows after a step.
local function observe(inst, pos)
    local ns = inst.NS
    -- The session's roster store as the step left it, read before GetGroup can refill it.
    local live = ns.Sim:Session()
    local store = live and live.mmRoster
    local storeCount = store and store.count or 0
    local group = ns.Roster.GetGroup()
    local roster = {}
    for i, m in ipairs(group) do roster[i] = m.guid end
    local sessions = {}
    for i, s in ipairs(ns.Provider.GetAvailableSessions()) do sessions[i] = { id = s.sessionID, name = s.name } end
    local o = {
        pos = pos, roster = roster, firstIsPlayer = group[1] and group[1].isPlayer and true or false,
        context = ns.Visibility.GetContext(), sessions = sessions,
        current = grid(ns, "current"), overall = grid(ns, "overall"), bySegment = {},
        shown = ns.WindowManager.All()[1]:IsShown(),
    }
    for _, s in ipairs(sessions) do o.bySegment[s.id] = grid(ns, "current", s.id) end
    local session = ns.Sim:Session()
    o.mmRosterCount = session and session.mmRoster and session.mmRoster.count or 0
    o.mmRosterStore, o.mmRosterStoreCount = store, storeCount
    o.world = ns.SimHost.world
    return o
end

-- ── the cross-cutting harness ─────────────────────────────────────────────────────────────────

local function meterCalls(m)
    local n = 0
    for _, c in pairs(m.__meter.calls) do n = n + c end
    return n
end

local function chatSince(inst, from)
    local out = {}
    for i = from + 1, #inst.mocks.__chat do out[#out + 1] = tostring(inst.mocks.__chat[i]) end
    return table.concat(out, "\n")
end

--- A fresh enabled instance with a live meter holding one row, and the chat sends counted.
local function fresh()
    local inst = T.load{ enable = true }
    local m = inst.mocks
    local ST = inst.NS.Constants.SESSION_TYPE
    m.setSession(ST.Current, "*", { combatSources = { { sourceGUID = m.UnitGUID("player"), name = "Live",
        classFilename = "MAGE", isLocalPlayer = true, totalAmount = LIVE_DAMAGE, amountPerSecond = 1 } },
        maxAmount = LIVE_DAMAGE, totalAmount = LIVE_DAMAGE, durationSeconds = 10 })
    inst.sends = 0
    local function count() inst.sends = inst.sends + 1 end
    m.SendChatMessage = count
    m.C_ChatInfo = { SendChatMessage = count }
    return inst
end

--- Everything a run needs set before the snapshot, per scenario.
local SETUP = {
    zone = function(inst)
        -- The window hides in the open world (the instance-type rule): Visibility's `world` context.
        inst.NS.SetByPath("window.visibility.world", false, 1)
    end,
    contexts = function(inst)
        -- The window hides in arenas and delves, and is allowed solo (SIM-19's setup).
        inst.NS.SetByPath("window.visibility.arena", false, 1)
        inst.NS.SetByPath("window.visibility.delve", false, 1)
    end,
}
local UNSETUP = {
    zone = function(ns) ns.SetByPath("window.visibility.world", true, 1) end,
    contexts = function(ns)
        ns.SetByPath("window.visibility.arena", true, 1)
        ns.SetByPath("window.visibility.delve", true, 1)
    end,
}

--- The live baseline both runs share: the real roster remembered, the snapshot taken.
local function begin(inst, name)
    if SETUP[name] then SETUP[name](inst) end
    inst.NS.Roster.GetGroup()
    inst.before = S.snapshot(inst.NS)
    inst.globalRoster = S.snapshot({ db = { profile = {}, global = { roster = inst.NS.db.global.roster } } })
    inst.mocks.resetMeterCalls()
    inst.chatFrom = #inst.mocks.__chat
end

local EXPORT_AT = 2
local MID   -- per scenario, filled below

--- The mid-run export, sent while step EXPORT_AT's world is shown.
local function export(inst)
    -- Through the library's send with this addon's sender seam, the one the export window hands it
    -- (FU-MM-EXPORT): the simulator's swapped Compat.ChatSender is what answers it.
    local Lib = inst.mocks.LibStub("LibKa0s-Export-1.0")
    Lib.ChatSend({ "Multi Meters: Damage Done", "1. Someone 1.2M" },
        { channel = "RAID", sender = inst.NS.Export.ChatSender, print = inst.NS.Print })
end

--- After the stop: every cross-cutting claim.
local function finishRun(inst, name, mode)
    local ns, m = inst.NS, inst.mocks
    local tag = name .. "/" .. mode .. ": "
    assertEqual(meterCalls(m), 0, tag .. "the session reached the mock's C_DamageMeter")
    local chat = chatSince(inst, inst.chatFrom)
    local _, simLines = chat:gsub("%[sim%] RAID", "")
    assertEqual(simLines, 2, tag .. "the export's lines were not printed as [sim] RAID: " .. chat)
    assertEqual(inst.sends, 0, tag .. "the export reached the client's chat send")
    ns.Sim:Stop()
    assertEqual(S.snapshot(ns), inst.before, tag .. "the session changed SavedVariables")
    if UNSETUP[name] then UNSETUP[name](ns) end
    local after = grid(ns, "current")
    assertEqual(#after.rows, 1, tag .. "the live meter is not what Build reads after the stop")
    assertEqual(after.rows[1].dd, LIVE_DAMAGE, tag .. "the live meter's number did not come back")
    assertTrue(meterCalls(m) > 0, tag .. "the stop did not go back to the live meter")
    assertEqual(next(ns.SimSeam:Unwrapped()), nil, tag .. "a Compat key escaped the seam")
end

-- ── the two runs ──────────────────────────────────────────────────────────────────────────────

local SEED = 7

--- Drain the booked fight ticks so the gate opens.
local function drain(inst, clock)
    local w = inst.NS.SimHost.world
    local guard = 0
    while w and (w.pending or 0) > 0 and guard < 200 do
        clock.advance(inst.NS.SimHost.Drivers.TICK)
        guard = guard + 1
    end
end

--- STEPPED: the member start (nothing plays), then Step per step.
local function stepped(name)
    local inst = fresh()
    local ns = inst.NS
    inst.mid = MID[name]
    begin(inst, name)
    local clock = S.clock(inst.mocks)
    local ok, line = ns.Sim:Start{ scenario = name, seed = SEED }
    assertTrue(ok, "the stepped start was refused: " .. tostring(line))
    clock.advance(1)
    assertEqual(ns.Sim:Status().pos, 0, "the member start played a step (LK-01: it arms nothing)")
    local obs, total = {}, #ns.Sim:Steps()
    for i = 1, total do
        local step, code = ns.Sim:Step()
        assertTrue(step ~= nil, ("%s step %d did not play: %s"):format(name, i, tostring(code)))
        drain(inst, clock)
        obs[i] = observe(inst, i)
        if i == EXPORT_AT then export(inst) end
        if inst.mid and inst.mid[i] then inst.mid[i](inst, obs[i]) end
    end
    clock.advance(2)
    return inst, obs
end

--- AUTO-RUN: the typed start arms the run; the clock moves 1 s at a time to the end.
local function autoRun(name)
    local inst = fresh()
    local ns = inst.NS
    inst.mid = MID[name]
    begin(inst, name)
    local clock = S.clock(inst.mocks)
    local Host = ns.SimHost
    local real = Host.Play
    local obs, errors = {}, {}
    Host.Play = function(step, session)
        local pos = ns.Sim:Status().pos
        -- pos is already this step's index: the one before it has ended (the gate is open).
        if pos > 1 then
            local okObs, err = pcall(function()
                obs[pos - 1] = observe(inst, pos - 1)
                if pos - 1 == EXPORT_AT then export(inst) end
                if inst.mid and inst.mid[pos - 1] then inst.mid[pos - 1](inst, obs[pos - 1]) end
            end)
            if not okObs then errors[#errors + 1] = tostring(err) end
        end
        return real(step, session)
    end
    local ok = ns.Sim:RunVerb("start " .. name)
    assertTrue(ok, "the typed start was refused")
    local total, guard = #ns.Sim:Steps(), 0
    while (ns.Sim:Status().pos < total or (Host.world and Host.world.pending or 0) > 0) and guard < 300 do
        clock.advance(1)
        guard = guard + 1
    end
    Host.Play = real
    assertEqual(#errors, 0, table.concat(errors, "\n"))
    assertEqual(ns.Sim:Status().pos, total, name .. ": the auto-run did not finish")
    assertFalse(ns.Sim:Status().playing, name .. ": the auto-run is still playing")
    obs[total] = observe(inst, total)
    if inst.mid and inst.mid[total] then inst.mid[total](inst, obs[total]) end
    clock.advance(2)
    return inst, obs
end

-- ── the shared assertions ─────────────────────────────────────────────────────────────────────

local function sum(rows, key)
    local n = 0
    for _, r in ipairs(rows) do n = n + r[key] end
    return n
end

--- The member rows: with Merge pets off (the shipped default) a pet has its own row, owned by
--- its member, so a grid is the members plus their pets.
local function members(g)
    local out = {}
    for _, r in ipairs(g.rows) do if not r.isPet then out[#out + 1] = r end end
    return out
end

--- Every pet row is owned by a member row of the same grid.
local function assertPetsOwned(g, tag)
    local byGuid = {}
    for _, r in ipairs(g.rows) do byGuid[r.guid] = r end
    for _, r in ipairs(g.rows) do
        if r.isPet then
            assertTrue(r.owner ~= nil and byGuid[r.owner] ~= nil and not byGuid[r.owner].isPet,
                tag .. ": a pet row has no member owner")
        end
    end
end

local function assertDescending(rows, tag)
    for i = 2, #rows do
        assertTrue(rows[i - 1].dd >= rows[i].dd, tag .. ": rows are not sorted descending by DamageDone")
    end
end

local function assertGroup(o, n, tag)
    assertEqual(#o.roster, n, tag .. ": roster size")
    assertTrue(o.firstIsPlayer, tag .. ": the player is not first")
    assertEqual(o.roster[1], o.world.player.guid, tag .. ": the first member is not the player")
end

local function memberOf(o, role)
    for _, m in ipairs(o.world.members) do
        if m.role == role then return m end
    end
end

local function rowOf(g, guid)
    for _, r in ipairs(g.rows) do if r.guid == guid then return r end end
end

local CHECK = {}

CHECK.dungeon = function(obs, tag)
    assertGroup(obs[1], 5, tag)
    assertEqual(obs[2].context, "dungeon", tag .. ": context after the zone step")
    local trash = obs[3]
    assertEqual(#trash.sessions, 1, tag .. ": segments after the trash")
    assertEqual(trash.sessions[1].name, "Trash")
    assertEqual(#members(trash.current), 5, tag .. ": Current member rows after the trash")
    assertPetsOwned(trash.current, tag)
    assertDescending(trash.current.rows, tag)
    assertEqual(trash.current.ddTotal, sum(trash.current.rows, "dd"), tag .. ": columnTotals.DamageDone")
    local boss = obs[4]
    assertEqual(#boss.sessions, 2, tag .. ": segments after the boss")
    assertEqual(boss.sessions[1].name, "Arcanotron Custos", tag .. ": newest first")
    assertEqual(boss.sessions[2].name, "Trash")
    local a, b = boss.bySegment[boss.sessions[1].id], boss.bySegment[boss.sessions[2].id]
    assertEqual(boss.overall.ddTotal, a.ddTotal + b.ddTotal, tag .. ": Overall is the two segments' sum")
    local dead = boss.world.segments[1].deaths
    assertEqual(#dead, 1, tag .. ": one boss death")
    local row = rowOf(a, dead[1].guid)
    assertEqual(boss.world.known[dead[1].guid].role, "DAMAGER", tag .. ": the boss death is a damage dealer")
    assertEqual(row.deaths, 1, tag .. ": the dead member's Deaths cell")
    assertTrue(dead[1].recapID ~= nil, tag .. ": the world's death carries no recap id")
    assertEqual(row.recapID, dead[1].recapID, tag .. ": the dead member's row lost its deathRecapID")
    assertEqual(boss.recapRowID, row.recapID, tag .. ": GetRecap was not called with the row's id")
    local recap = boss.recap
    assertTrue(type(recap) == "table" and recap.events and #recap.events > 0,
        tag .. ": Provider.GetRecap answers no events for the death")
    local tank = memberOf(boss, "TANK")
    local topDt, top = -1, nil
    for _, r in ipairs(a.rows) do if r.dt > topDt then topDt, top = r.dt, r.guid end end
    assertEqual(top, tank.guid, tag .. ": the tank does not top DamageTaken")
end

CHECK.raid = function(obs, tag)
    assertGroup(obs[1], 20, tag)
    assertEqual(obs[2].context, "raid", tag .. ": context after the zone step")
    local o = obs[3]
    assertEqual(#members(o.current), 20, tag .. ": a 20-member grid")
    assertTrue(#o.current.rows < 40, tag .. ": the grid hit MAX_ROWS")
    assertPetsOwned(o.current, tag)
    local seen, players = {}, 0
    for _, r in ipairs(o.current.rows) do
        assertFalse(seen[r.guid], tag .. ": a duplicate row " .. tostring(r.guid))
        seen[r.guid] = true
        if r.isPlayer then players = players + 1 end
    end
    assertEqual(players, 1, tag .. ": the player has exactly one row")
    assertEqual(#o.world.segments[1].deaths, 2, tag .. ": two deaths")
    -- Merge pets on (set for the case in `mid`, then restored): the owner's cell includes the pet's.
    -- Merge pets off: the hunter pet's damage is not in its owner's cell; it is its own pet row.
    local hunter   -- the raid's first pet owner (a Hunter or a Warlock of the library's crowd)
    for _, mate in ipairs(o.world.pool) do if mate.pet and not hunter then hunter = mate end end
    local alone = rowOf(o.current, hunter.guid)
    local petRow = rowOf(o.current, hunter.pet.guid)
    local petDamage = math.floor(o.world.segments[1].totals.DamageDone[hunter.pet.guid] or 0)
    assertTrue(petDamage > 0, tag .. ": the hunter pet dealt nothing")
    assertEqual(alone.dd, math.floor(o.world.segments[1].totals.DamageDone[hunter.guid]),
        tag .. ": the owner's cell carries the pet's damage with Merge pets off")
    assertTrue(petRow ~= nil and petRow.isPet and petRow.owner == hunter.guid, tag .. ": no owned pet row")
    -- Merge pets on: no pet row, and the owner's cell includes the pet's.
    for _, r in ipairs(o.merged.rows) do assertFalse(r.isPet, tag .. ": a pet row with Merge pets on") end
    assertEqual(#o.merged.rows, 20, tag .. ": the merged grid is the 20 members")
    assertEqual(rowOf(o.merged, hunter.guid).dd, alone.dd + petDamage, tag .. ": the owner's merged cell")
end

CHECK.wipe = function(obs, tag)
    assertGroup(obs[1], 5, tag)
    local wipe = obs[3]
    assertEqual(wipe.sessions[1].name, "Arcanotron Custos (wipe)")
    assertEqual(#members(wipe.current), 5)
    for _, r in ipairs(members(wipe.current)) do
        assertEqual(r.deaths, 1, tag .. ": a member's Deaths after the wipe")
    end
    -- Step 4 opens Insights on the wipe (test-sim 2026-12-14, TS-23); the reset is step 5.
    local reset = obs[5]
    assertEqual(#reset.sessions, 0, tag .. ": GetAvailableSessions after the reset")
    assertEqual(reset.current.reason, "no session", tag .. ": the Current window's reason after the reset")
    assertEqual(#reset.current.rows, 0)
    assertTrue(wipe.mmRosterStore ~= nil and wipe.mmRosterStoreCount == 5, tag .. ": no session roster before the reset")
    assertTrue(reset.mmRosterStore ~= wipe.mmRosterStore, tag .. ": the reset kept the session's roster store")
    assertEqual(reset.mmRosterStoreCount, 0, tag .. ": the session roster was not emptied by the reset")
    assertEqual(reset.mmRosterCount, 5, tag .. ": the session roster was not rebuilt after the reset")
    assertEqual(reset.globalRoster, reset.globalBefore, tag .. ": the reset touched db.global.roster")
    local repull = obs[6]
    assertEqual(#repull.sessions, 1, tag .. ": segments after the re-pull")
    assertEqual(repull.sessions[1].name, "Trash")
end

CHECK.zone = function(obs, tag)
    assertGroup(obs[1], 5, tag)
    assertEqual(obs[2].context, "dungeon")
    assertTrue(obs[2].shown, tag .. ": the window is hidden in Magisters' Terrace")
    assertEqual(#obs[3].sessions, 1)
    -- A mate leaves after the first fight (TS-16): the group is four, and Overall still names the
    -- departed mate's row from that fight after the second.
    -- red under: no leave step in `zone`.
    assertEqual(#obs[4].roster, 4, tag .. ": a mate left the group")
    local gone
    for _, guid in ipairs(obs[3].roster) do
        local still = false
        for _, g in ipairs(obs[4].roster) do if g == guid then still = true end end
        if not still then gone = guid end
    end
    assertTrue(gone ~= nil, tag .. ": nobody left")
    assertEqual(obs[5].context, "world", tag .. ": context at Harandar")
    assertFalse(obs[5].shown, tag .. ": the window set to hide in the world still shows at Harandar")
    assertEqual(obs[6].context, "dungeon", tag .. ": context in Windrunner Spire")
    assertTrue(obs[6].shown, tag .. ": the window did not come back in Windrunner Spire")
    local last = obs[7]
    assertEqual(#last.sessions, 2, tag .. ": two segments")
    assertTrue(last.sessions[1].id ~= last.sessions[2].id, tag .. ": the segments share an id")
    local kept = rowOf(last.overall, gone)
    assertTrue(kept ~= nil and kept.dd > 0, tag .. ": Overall dropped the departed mate's row")
    assertEqual(kept.name, last.world.known[gone].name, tag .. ": the departed mate's Overall row lost its name")
    assertTrue(rowOf(last.bySegment[last.sessions[1].id], gone) == nil, tag .. ": the departed mate fought the second pull")
end

-- The ranks scenario (test-sim 2026-12-14, TS-24): the row animations on purpose. Four, a surge fight
-- (asserted per tick in tests/test_sim_drivers.lua), a mate joins and the next pull has one row the
-- last lacked, a mate leaves and the next has one fewer.
-- red under: no `ranks` scenario.
local function memberGuids(g)
    local out = {}
    for _, r in ipairs(members(g)) do out[r.guid] = true end
    return out
end

local function countKeys(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

CHECK.ranks = function(obs, tag)
    assertGroup(obs[1], 4, tag)
    assertEqual(obs[2].context, "dungeon", tag .. ": context after the zone step")
    local surge = memberGuids(obs[3].current)
    assertEqual(countKeys(surge), 4, tag .. ": the surge pull's member rows")
    assertEqual(#obs[3].world.segments[1].deaths, 0, tag .. ": a death in the surge pull")
    assertGroup(obs[4], 5, tag .. " after the join")
    local joined = memberGuids(obs[5].current)
    assertEqual(countKeys(joined), 5, tag .. ": the pull after the join has five member rows")
    local new = 0
    for guid in pairs(joined) do if not surge[guid] then new = new + 1 end end
    assertEqual(new, 1, tag .. ": exactly one row the last pull lacked")
    assertGroup(obs[6], 4, tag .. " after the leave")
    local left = memberGuids(obs[7].current)
    assertEqual(countKeys(left), 4, tag .. ": the pull after the leave has four member rows")
    local gone = 0
    for guid in pairs(joined) do if not left[guid] then gone = gone + 1 end end
    assertEqual(gone, 1, tag .. ": exactly one row the last pull had is gone")
    assertEqual(#obs[7].sessions, 3, tag .. ": three segments")
end

-- The contexts scenario (test-sim 2026-12-09, TS-7): one zone step per visibility context, solo
-- and with no fight, so each window's context rules can be watched in turn.
-- red under: no `contexts` scenario (the list had four).
local CONTEXT_ORDER = { "world", "dungeon", "raid", "arena", "battleground", "delve", "scenario" }

CHECK.contexts = function(obs, tag)
    assertEqual(#obs, #CONTEXT_ORDER, tag .. ": one step per context")
    for i, want in ipairs(CONTEXT_ORDER) do
        assertEqual(obs[i].context, want, tag .. ": step " .. i .. "'s context")
        assertEqual(#obs[i].roster, 1, tag .. ": the player stays solo")
        assertEqual(#obs[i].sessions, 0, tag .. ": a context step makes no segment")
    end
    assertTrue(obs[4].shown == false, tag .. ": the window set to hide in arenas still shows in the arena")
    assertTrue(obs[6].shown == false, tag .. ": the window set to hide in delves still shows in the delve")
    for _, i in ipairs({ 1, 2, 3, 5, 7 }) do
        assertTrue(obs[i].shown, tag .. ": the window is hidden in " .. CONTEXT_ORDER[i])
    end
end

-- The delve scenario (test-sim 2026-12-30, TS-32): the two rows no group member owns. A companion
-- the client files under `None` with a class (issue #56), and a guardian it files as an Ally.
-- red under: no `delve` scenario; or a companion with another creature id, which the grid drops.
CHECK.delve = function(obs, tag)
    assertEqual(obs[1].context, "delve", tag .. ": context after the zone step")
    local o = obs[2]
    assertEqual(#o.roster, 1, tag .. ": the player stays solo")
    assertEqual(#o.sessions, 1, tag .. ": one segment")
    local named, unowned = {}, 0
    for _, r in ipairs(o.current.rows) do
        named[r.name] = r
        if r.unowned then unowned = unowned + 1 end
    end
    assertEqual(unowned, 2, tag .. ": the unowned rows")
    local companion, guardian = named["Valeera Sanguinar"], named["Sample Guardian"]
    assertTrue(companion ~= nil, tag .. ": the companion was dropped off the grid")
    assertEqual(companion.class, "ROGUE", tag .. ": the companion's class")
    assertTrue(companion.dd > 0 and companion.dt > 0, tag .. ": the companion's numbers")
    assertTrue(guardian ~= nil, tag .. ": the guardian was dropped off the grid")
    assertTrue(guardian.unowned and guardian.owner == nil and guardian.dd > 0, tag .. ": the guardian's own row")
    assertEqual(o.current.ddTotal, sum(o.current.rows, "dd"), tag .. ": the total counts a row the grid lacks")
end

-- The night scenario (test-sim 2026-12-30, TS-33): the widest text a window draws, totals in the
-- billions over a length in hours. Since 2026-12-31 (TS-35) one mate also dies 15 times over the evening,
-- more than a Deaths cell's tooltip lists as shipped.
-- red under: no `night` scenario; a shorter secondsPerTick; or no raised deaths.
CHECK.night = function(obs, tag)
    assertGroup(obs[1], 20, tag)
    assertEqual(obs[2].context, "raid", tag .. ": context after the zone step")
    local o = obs[3]
    assertTrue(o.current.rows[1].dd >= 1e9, tag .. ": no row in the billions: " .. tostring(o.current.rows[1].dd))
    assertTrue(o.length >= 3600, tag .. ": the segment is under an hour")
    assertEqual(o.lengthText, "4:12:00", tag .. ": the drawn length")
    local deaths = o.world.segments[1].deaths
    assertEqual(#deaths, 15, tag .. ": the evening's deaths")
    local row = rowOf(o.current, deaths[1].guid)
    assertEqual(row.deaths, 15, tag .. ": one mate's Deaths cell")
    assertFalse(row.isPlayer, tag .. ": the player died for a mate")
    assertTrue(row.dd >= 1e9, tag .. ": the mate stopped dealing damage after a raise")
    assertEqual(o.tipLines[0] - o.tipLines[12], 3, tag .. ": Maximum deaths 0 lists the three past the shipped 12")
    assertEqual(o.tipLines[12] - o.tipLines[3], 9, tag .. ": Maximum deaths 3 lists nine fewer")
end

--- Per scenario, work done right after a step's observation (both runs).
MID = {
    dungeon = {
        [4] = function(inst, o)
            -- The recap id comes from the engine's row (what SM-MM-29's tooltip reads), not the world.
            local dead = o.world.segments[1].deaths[1]
            local row = dead and o.sessions[1] and rowOf(o.bySegment[o.sessions[1].id], dead.guid)
            o.recapRowID = row and row.recapID
            o.recap = o.recapRowID and inst.NS.Provider.GetRecap(o.recapRowID)
        end,
    },
    raid = {
        [3] = function(inst, o)
            local ns = inst.NS
            local data = ns.db.profile.data
            local raw = rawget(data, "mergePets")
            ns.SetByPath("data.mergePets", true)
            o.merged = grid(ns, "current")
            ns.SetByPath("data.mergePets", false)
            rawset(data, "mergePets", raw)
        end,
    },
    night = {
        [3] = function(inst, o)
            local ns = inst.NS
            o.length = ns.Provider.GetSessionDuration(ns.Constants.SESSION_TYPE.Current)
            o.lengthText = ns.Format.Duration(o.length)
            -- The Deaths cell's tooltip off the engine's own row, at three caps (TS-35).
            local cfg = windowCfg(ns, "current")
            local row
            for _, r in ipairs(ns.Aggregator.Build(cfg)) do
                if r.guid == o.world.segments[1].deaths[1].guid then row = r end
            end
            local tip, anchor = inst.mocks.GameTooltip, inst.mocks.__stubFrame("Frame")
            o.tipLines = {}
            for _, cap in ipairs({ 0, 3, 12 }) do
                cfg.tooltip = { maxDeaths = cap }
                tip:ClearLines()
                ns.Tooltip:CellTooltip(row, "Deaths", anchor, cfg)
                o.tipLines[cap] = #tip.__lines
            end
            ns.Tooltip:Hide()
        end,
    },
    wipe = {
        [5] = function(inst, o)
            o.globalBefore = inst.globalRoster
            o.globalRoster = S.snapshot({ db = { profile = {}, global = { roster = inst.NS.db.global.roster } } })
        end,
    },
}

local NAMES = { "dungeon", "raid", "wipe", "zone", "ranks", "contexts", "delve", "night" }

test("Sim e2e: SimScenario lists the eight scenarios, each with labeled, tipped steps", function()
    local inst = T.load{ enable = true }
    local SC = inst.NS.SimHost.SCENARIOS
    for i, name in ipairs(NAMES) do
        assertEqual(SC.names[i], name)
        local def = SC.defs[name]
        assertTrue(type(def.label) == "string" and def.label ~= "", name .. " has no label")
        assertEqual(def.sizes, nil, name .. " declares sizes")
        for _, step in ipairs(def.timeline(def, { scenario = name, seed = 1 })) do
            assertTrue(type(step.label) == "string" and step.label ~= "", name .. ": a step has no label")
            assertTrue(type(step.tip) == "table" and #step.tip > 0, name .. ": a step has no tip")
            assertTrue(inst.NS.SimHost.PLAY[step.kind] ~= nil, name .. ": no play for " .. tostring(step.kind))
        end
    end
    local def = SC.defs.dungeon
    assertTrue(def.timeline(def, {}) [1] ~= def.timeline(def, {})[1], "the timeline reuses its step tables")
end)

for _, name in ipairs(NAMES) do
    for _, mode in ipairs({ "step", "run" }) do
        test(("Sim e2e: %s by %s"):format(name, mode), function()
            local runner = mode == "step" and stepped or autoRun
            local inst, obs = runner(name)
            CHECK[name](obs, name .. "/" .. mode)
            finishRun(inst, name, mode)
        end)
    end
end

test("Sim e2e: the panel's rows are the step labels, and a step waits while the gate is closed", function()
    local inst = fresh()
    local ns = inst.NS
    local clock = S.clock(inst.mocks)
    assertTrue(ns.Sim:Start{ scenario = "dungeon", seed = SEED }, "the start was refused")
    clock.advance(1)
    local steps = ns.Sim:Steps()
    local rows = ns.Sim:PanelRows()
    assertEqual(#rows, #steps + 2, "Start, one row per step, Stop")
    for i, step in ipairs(steps) do assertEqual(rows[i + 1].label, step.label, "panel row " .. i) end
    ns.Sim:Step()
    ns.Sim:Step()
    ns.Sim:Step()   -- the trash pull: its ticks are booked, the gate is closed
    assertTrue(ns.SimHost.world.pending > 0, "the trash booked no ticks")
    local from = #inst.mocks.__chat
    local ok, code = ns.Sim:RunVerb("step")
    assertFalse(ok, "a step played while the fight ran")
    assertEqual(code, "settling")
    assertEqual(ns.Sim:Status().pos, 3, "the click-ahead advanced past a closed gate")
    assertTrue(chatSince(inst, from):find("The fight is still running.", 1, true) ~= nil, "no gate line")
    drain(inst, clock)
    assertTrue(ns.Sim:RunVerb("step"), "the step did not play once the gate opened")
    assertEqual(ns.Sim:Status().pos, 4)
    ns.Sim:Stop()
end)

-- ── currency: the content the scenarios name ─────────────────────────────────────────────────
--
-- preview-mode, *Kept current at every release*, Currency: data naming game content matches the
-- season the TOC's ## Interface names. The names below were checked against wago.tools' Retail DB2
-- at 12.1.7.71586 (docs/test-sim/2026-12-30/01_INVENTORY.md); a boss is fought in its own instance.

local CURRENT_ZONES = {
    magisters  = { true,  "party", "Magisters' Terrace" },
    windrunner = { true,  "party", "Windrunner Spire" },
    voidspire  = { true,  "raid",  "The Voidspire" },
    harandar   = { false, "none",  "Harandar" },
    enclave    = { true,  "scenario", "The Shadow Enclave" },
}
local BOSS_HOME = { ["Arcanotron Custos"] = "magisters", ["Imperator Averzian"] = "voidspire" }

test("Sim e2e: every zone and fight names current content, and a boss is fought in its own instance", function()
    -- red under: the War Within zones and bosses (The Rookery, Speaker Shadowcrown and the rest).
    local inst = T.load{ enable = true }
    local Host = inst.NS.SimHost
    for key, want in pairs(CURRENT_ZONES) do
        local z = Host.World.ZONES[key]
        assertTrue(z ~= nil, "no zone " .. key)
        assertEqual(z[1], want[1], key .. ": inside")
        assertEqual(z[2], want[2], key .. ": instance type")
        assertEqual(z[3], want[3], key .. ": name")
    end
    local SC = Host.SCENARIOS
    local bosses = 0
    for _, name in ipairs(SC.names) do
        local zone
        for _, step in ipairs(SC.defs[name].timeline(SC.defs[name], {})) do
            if step.kind == "zone" then zone = step.zone end
            if step.kind == "fight" and step.fight.enemy then
                local boss = step.fight.enemy.name
                assertTrue(BOSS_HOME[boss] ~= nil, name .. ": " .. tostring(boss) .. " is not current content")
                assertEqual(zone, BOSS_HOME[boss], name .. ": " .. boss .. " is fought outside its own instance")
                bosses = bosses + 1
            end
        end
    end
    assertTrue(bosses >= 3, "the dungeon, raid and wipe bosses")
end)

-- ── R4-MM1: every fight step lasts about 10 s of wall time ────────────────────────────────────
--
-- Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND4 (lead's call 7): every fight step in every
-- scenario plays for Host.FIGHT_SECONDS of wall time at the default step delay, with a meter tick
-- every D.TICK. A playing step's wall time is max(sim.stepDelay, the fight's booked ticks), and the
-- slider tops out at Host.FIGHT_SECONDS, so the fight is what sets it. The labels show it.

local FIGHT_DEATHS = {
    dungeonBoss = { 15 },
    raidBoss = { 11, 16 },
    wipeBoss = { 13, 16, 21 },
    raidNight = { 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 },   -- TS-35
}

test("Sim e2e: every fight books 10 s of dense ticks, deaths rescaled to the same point (R4-MM1)", function()
    local inst = T.load{ enable = true }
    local Host = inst.NS.SimHost
    local D = Host.Drivers
    assertEqual(Host.FIGHT_SECONDS, 10)
    assertEqual(D.TICK, 0.5, "a meter tick every half second")
    assertTrue(Host.STEP_DELAY_MAX <= Host.FIGHT_SECONDS, "a step delay could outlast the fight")
    local n = 0
    for key, f in pairs(Host.FIGHTS) do
        n = n + 1
        assertEqual(f.ticks, 21, key .. ": ticks")
        assertEqual((f.ticks - 1) * D.TICK, Host.FIGHT_SECONDS, key .. ": the fight's wall time")
        local want = FIGHT_DEATHS[key] or {}
        local deaths = f.deaths or {}
        assertEqual(#deaths, #want, key .. ": death count")
        for i, death in ipairs(deaths) do
            assertEqual(death.tick, want[i], key .. ": death " .. i .. "'s tick")
            assertTrue(death.tick <= f.ticks, key .. ": a death after the last tick")
        end
    end
    assertEqual(n, 9, "the nine fights (delveTrash and raidNight since TS-32 and TS-33)")
    assertTrue(Host.FIGHTS.wipeBoss.deaths[3].all, "the wipe's last death is everyone")
end)

test("Sim e2e: a fight step's label shows its wall duration, e.g. Pull Trash (10 s) (R4-MM1)", function()
    local inst = T.load{ enable = true }
    local SC = inst.NS.SimHost.SCENARIOS
    local dungeon = SC.defs.dungeon.timeline(SC.defs.dungeon, {})
    assertEqual(dungeon[3].label, "Pull Trash (10 s)")
    assertEqual(dungeon[4].label, "Pull Arcanotron Custos (10 s)")
    local fights = 0
    for _, name in ipairs(NAMES) do
        for _, step in ipairs(SC.defs[name].timeline(SC.defs[name], {})) do
            if step.kind == "fight" then
                fights = fights + 1
                assertEqual(step.label, ("Pull %s (10 s)"):format(step.fight.name), name .. ": fight label")
            end
        end
    end
    assertEqual(fights, 12, "every scenario's fight steps (delve's and night's one each since TS-32 and TS-33)")
end)

-- One scenario's recorded fights, each held to the 10 s / 21-tick pace: the gate still shut at
-- 9.5 s, the meter drained inside the beat after 10 s, and the next step played in that beat.
local function checkFightPacing(name, fights, plays)
    for i, f in ipairs(fights) do
        local tag = ("%s fight %d: "):format(name, i)
        assertEqual(f.ticks, 21, tag .. "meter ticks")
        assertTrue(f.heldAt95, tag .. "the gate was open 9.5 s into the fight")
        assertTrue(f.drained and f.drained >= 10 and f.drained < 10.25, tag .. "drained after " .. tostring(f.drained))
        local nextPlay = plays[f.pos + 1]
        if nextPlay then
            local wall = nextPlay.at - f.at
            assertTrue(wall >= 10 and wall <= 10.25, tag .. "the next step followed after " .. wall .. " s")
        end
    end
end

test("Sim e2e: in every scenario's auto-run each fight step lasts 10 s with 21 ticks (R4-MM1)", function()
    for _, name in ipairs(NAMES) do
        local inst = fresh()
        local ns, m = inst.NS, inst.mocks
        local Host = ns.SimHost
        local clock = S.clock(m)
        local real = Host.Play
        local plays, fights = {}, {}
        local open
        local function drained()
            local w = Host.world
            if open and w and (w.pending or 0) == 0 then
                open.drained, open.ticks = m.__now - open.at, w.tick
                open = nil
            end
        end
        Host.Play = function(step, session)
            drained()   -- the gate opened in the same beat as the last tick: read it before the pull
            plays[#plays + 1] = { kind = step.kind, at = m.__now }
            local detail = real(step, session)
            if step.kind == "fight" then
                open = { at = m.__now, pos = #plays }
                fights[#fights + 1] = open
            end
            return detail
        end
        assertTrue(ns.Sim:RunVerb("start " .. name), name .. ": the typed start was refused")
        local total, guard = #ns.Sim:Steps(), 0
        while (ns.Sim:Status().pos < total or (Host.world and Host.world.pending or 0) > 0) and guard < 400 do
            clock.advance(0.25)
            guard = guard + 1
            local w = Host.world
            if open and w and m.__now - open.at == 9.5 then
                open.heldAt95 = not Host.Gate(ns.Sim:Session())
            end
            drained()
        end
        Host.Play = real
        assertEqual(ns.Sim:Status().pos, total, name .. ": the auto-run did not finish")
        assertTrue(#fights > 0 or name == "contexts", name .. ": no fight played")
        checkFightPacing(name, fights, plays)
        ns.Sim:Stop()
    end
end)
