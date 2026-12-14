-- tests/test_sim_sample_you.lua — the sim never draws the player's real name (LibKa0s#138).
--
-- RV-MM of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/. Through LibKa0s v1.131.1 the /mm sim
-- world took the real player as its local player, name included, so every sim capture showed the
-- character's real name in the player's row. From v1.132.0 (Sim minor 9) the drawn label is the
-- library's sample "you", `Sim.SampleYouAs(nil, <real classFile>, <real specID>)`: the owner's ruling
-- of 2026-12-13 keeps the real class and spec and swaps only the name. The GUID, the world's "is this
-- me" key, stays the real one.
--
-- The check is the kit's (revision 75): `T.assertNoRealName` puts a sentinel identity behind the
-- player's name readers while the fixture runs, and every row name the engine builds is noted into
-- it, so a row drawn from UnitName("player") is red. Test mode draws no player of its own (its local
-- row is one of the library's sample people, modules/Aggregator_Preview.lua), so the sim is the only
-- fixture that could.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local S = dofile((T.root or ".") .. "/tests/sim_support.lua")

local STEPS = { { kind = "noop", label = "One", run = function() end } }

--- A fresh enabled instance with the "case" scenario listed.
local function fresh()
    local inst = T.load{ enable = true }
    return inst, S.inject(inst, STEPS)
end

--- The window's rows for one session type, as the engine builds them (tests/test_sim_e2e.lua's shape).
local function rows(ns, which)
    local ST = ns.Constants.SESSION_TYPE
    local result = ns.Aggregator.Build({
        id = 1, name = "You", rows = {},
        columns = { { stat = "DamageDone", width = 80, showBar = true } },
        data = { sessionType = which == "overall" and ST.Overall or ST.Current,
            sortMode = "value", sortColumn = "DamageDone" },
    })
    local out = {}
    for i, row in ipairs(result) do out[i] = row end
    return out
end

--- Run the booked fight ticks out, so the gate opens for the next step (tests/test_sim_e2e.lua).
local function drain(ns, clock)
    local w, guard = ns.SimHost.world, 0
    while w and (w.pending or 0) > 0 and guard < 200 do
        clock.advance(ns.SimHost.Drivers.TICK)
        guard = guard + 1
    end
end

local function sampleYou(inst)
    local Sim = inst.mocks.LibStub("LibKa0s-Sim-1.0", true)
    return Sim.SampleYou()
end

test("Sim sample you: the sim's player wears the sample name, the real GUID and the real class", function()
    -- red under: modules/Sim.lua's realPlayer naming the world's player with UnitName("player").
    local inst, undo = fresh()
    local ns, m = inst.NS, inst.mocks
    assertTrue(ns.Sim:Start{ scenario = "case", seed = 3 })
    local me = ns.SimHost.world.player
    local _, classFile = m.UnitClass("player")
    assertEqual(me.name, sampleYou(inst).name, "the sim's player is not the sample you")
    assertTrue(me.name ~= m.UnitName("player"), "the sim's player still wears the real name")
    assertEqual(me.guid, m.UnitGUID("player"), "the GUID, the is-this-me key, was swapped")
    assertEqual(me.classFilename, classFile, "the class is not the player's real one")
    assertTrue(me.isLocalPlayer, "the sim's player lost its local-player flag")
    ns.Sim:Stop()
    undo()
end)

test("Sim sample you: a sim run draws no real name in any row, the player's included", function()
    -- red under: the same realPlayer, which hands the sentinel name to the world's player row.
    -- No injected scenario: S.inject swaps Host.Play, and a real scenario has to play.
    local inst = T.load{ enable = true }
    local ns = inst.NS
    local clock = S.clock(inst.mocks)
    T.assertNoRealName(inst.mocks, function(guard)
        assertTrue(ns.Sim:Start{ scenario = "dungeon", seed = 7 })
        clock.advance(1)
        local total = #ns.Sim:Steps()
        local sawPlayer = false
        for i = 1, total do
            local step, code = ns.Sim:Step()
            assertTrue(step ~= nil, ("dungeon step %d did not play: %s"):format(i, tostring(code)))
            drain(ns, clock)
            for _, which in ipairs({ "current", "overall" }) do
                for _, row in ipairs(rows(ns, which)) do
                    guard:note("row " .. tostring(row.guid), tostring(row.name))
                    if row.isLocalPlayer then sawPlayer = true end
                end
            end
        end
        local me = ns.SimHost.world and ns.SimHost.world.player
        guard:note("the world's player", tostring(me and me.name))
        guard:note("the sim's UnitName", tostring(ns.Compat.UnitName("player")))
        assertTrue(sawPlayer, "no row was the player's, so the check proved nothing")
        ns.Sim:Stop()
    end)
end)
