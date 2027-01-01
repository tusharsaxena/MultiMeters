local _, NS = ...
-- modules/SimWorld.lua — the simulator's invented world and every answer it gives (MultiMeters#60).
--
-- WHAT IT IS. `/mm sim` plays a scripted fight through the real meter: every read the engine makes
-- through NS.Compat is answered, while a session runs, by the providers at the foot of this file,
-- out of one world table. The world holds the group (the real player plus invented mates), the
-- zone, the combat flag, the segments the client would hold and the death recaps. Its functions are
-- pure functions of that table; modules/SimDrivers.lua edits it and fires the events, and
-- modules/Sim.lua builds it in prepare and publishes it as NS.SimHost.world.
--
-- THE VALUES ARE PLAIN INVENTED NUMBERS (CLAUDE.md, "The one rule specific to this addon"). The
-- world never reads a client meter value: every number below comes from this file's own seeded
-- generator and its own arithmetic, so nothing here inspects a value the client handed over, and
-- core/Secrets.lua stays the only inspector of client values. The world never simulates the Combat
-- restriction either: a session cannot coexist with real combat, so no answer here is a secret.
--
-- THE SHIM SCAN. tests/test_provider.lua proves modules/Provider.lua is the only caller of the
-- meter shims by scanning every loaded file for their `Compat.`-prefixed names. This file registers
-- its providers BY KEY STRING on NS.SimSeam and must never spell a meter shim with that prefix.
--
-- FILE SCOPE. The providers register on NS.SimSeam (core/SimSetup.lua) when this file loads: one
-- registration per key, once, which is the LOAD-BEARING note on its TOC line. Each provider reads
-- the active world from NS.SimHost.world at call time and answers fallback(...) when there is none.
--
-- THE LOCAL PLAYER IS THE REAL PLAYER. World.New takes `player = { guid, name, classFilename, role }`,
-- read by the caller inside NS.SimSeam:Live, `role` from the player's live specialization role, and
-- `name` the library's sample "you" (LibKa0s#138), never the real character's name: the GUID, class
-- and role are the player's own, only the drawn label is the sample's (modules/Sim.lua). In a
-- group the player's member answers that role through UnitGroupRolesAssigned; solo it answers "NONE",
-- as the client does, and modules/Roster.lua then takes the role from the pure
-- GetSpecializationRole, which is the same live spec role. Either way the read Roster uses agrees.

local World = {}
NS.SimHost = NS.SimHost or {}
NS.SimHost.World = World

local floor = math.floor
local sort = table.sort

local SIM_ID_BASE = 1000000
local GUID_FMT = "Player-9998-SIM%04d"
local PET_GUID_FMT = "Pet-0-9998-SIM%04d"
-- Recap timestamps are the WALL CLOCK at the death (World.Die reads time()), so Death timestamps
-- on *ago* reads a simulated death seconds ago (test-sim 2026-12-09, TS-6). The clock is not drawn
-- from the seeded generator, so a replay of one seed still gives the same people and numbers.
-- A fixed epoch read every death a hundred thousand minutes ago. A raid night's deaths say how long
-- before now they happened (World.Die's `ago`, test-sim 2026-12-31, TS-35), so they spread over it.
local function wallClock() return (_G.time and _G.time()) or 0 end

World.SIM_ID_BASE = SIM_ID_BASE

-- { inInstance, instanceType, name, isDelve }
--
-- CURRENT CONTENT (preview-mode, *Kept current at every release*, Currency). The names are the
-- season the TOC's ## Interface names, checked against wago.tools' Retail DB2 at 12.1.7.71586:
-- JournalInstance 1300, 1299 and 1307 and UiMap 2413 (docs/test-sim/2026-12-30/01_INVENTORY.md).
-- Re-check them when ## Interface moves to a new season.
local ZONES = {
    magisters  = { true,  "party", "Magisters' Terrace" },
    windrunner = { true,  "party", "Windrunner Spire" },
    voidspire  = { true,  "raid",  "The Voidspire" },
    harandar   = { false, "none",  "Harandar" },
    -- The other four visibility contexts, for the `contexts` scenario (TS-7): Map 2759 (an arena,
    -- found in the 12.1.7 Map table, as the other three were), 2799 (a Midnight battleground), 2952 (a Midnight
    -- delve, MapDifficulty 208) and 3074 (a Midnight scenario, MapDifficulty 12). A delve reports
    -- the "scenario" instance type, as the client's does; its fourth field is what IsInDelve answers.
    cage        = { true, "arena",    "Cage of Carnage" },
    slayers     = { true, "pvp",      "Slayer's Rise" },
    enclave     = { true, "scenario", "The Shadow Enclave", true },
    daggerspine = { true, "scenario", "Daggerspine Point" },
}
World.ZONES = ZONES

-- THE MATES ARE THE LIBRARY'S CROWD (FB2-MM-01, LibKa0s#104; LibKa0s-Sim-1.0 minor 5). Every
-- invented mate, its name, class, role and pet, is `SampleCrowd("retail", POOL_SIZE, seed)`, seeded
-- with the world's own seed, so one seed is one group on every load and the people are the
-- collection's, never a list of this addon's own. A forty-player raid is the player and 39 of the
-- crowd; its roles run tank, healer, damage, damage, damage in turn, so a five-player group is a
-- dungeon's shape. The crowd draws on no world rng, so the seeded numbers below are the crowd's
-- order's own.
local POOL_SIZE = 39
World.POOL_SIZE = POOL_SIZE

-- Per class: a real spec icon file id, three real spell ids (so the pure GetSpellInfo names them)
-- and whether it brings a pet.
local CLASSES = {
    WARRIOR     = { name = "Warrior",      specIconID = 132342, spells = { 23922, 6572, 6343 } },
    PALADIN     = { name = "Paladin",      specIconID = 236264, spells = { 31935, 53600, 275779 } },
    PRIEST      = { name = "Priest",       specIconID = 135940, spells = { 2061, 2060, 596 } },
    DRUID       = { name = "Druid",        specIconID = 136041, spells = { 774, 8936, 48438 } },
    SHAMAN      = { name = "Shaman",       specIconID = 136052, spells = { 61295, 77472, 1064 } },
    MAGE        = { name = "Mage",         specIconID = 135846, spells = { 116, 30455, 44614 } },
    ROGUE       = { name = "Rogue",        specIconID = 132320, spells = { 196819, 185438, 53 } },
    HUNTER      = { name = "Hunter",       specIconID = 461112, spells = { 34026, 193455, 217200 },
                    hasPet = true },
    WARLOCK     = { name = "Warlock",      specIconID = 136145, spells = { 172, 980, 686 },
                    hasPet = true },
    DEATHKNIGHT = { name = "Death Knight", specIconID = 135773, spells = { 49020, 49143, 49184 } },
    MONK        = { name = "Monk",         specIconID = 608951, spells = { 100780, 100784, 107428 } },
    DEMONHUNTER = { name = "Demon Hunter", specIconID = 1247264, spells = { 162794, 188499, 198013 } },
    EVOKER      = { name = "Evoker",       specIconID = 4511811, spells = { 357208, 356995, 361469 } },
}
World.CLASSES = CLASSES

-- Pets and enemies cast real spells too. A mate's pet is named by the crowd; the real player's pet
-- (a Hunter's or a Warlock's) wears its kind, as the client's pet frame would before a rename.
local PET_SPELLS = { 17253, 16827, 3110 }
local PET_KINDS = { HUNTER = "Wolf", WARLOCK = "Imp" }
local ENEMY_SPELLS = {
    { id = 6603, name = "Auto Attack" }, { id = 133, name = "Fireball" },
    { id = 589, name = "Shadow Word: Pain" }, { id = 8921, name = "Moonfire" },
}

-- THE HELPERS NO GROUP MEMBER OWNS (test-sim 2026-12-30, TS-32): the two kinds of row
-- modules/Aggregator.lua's unownedAllyRow admits, drawn by the `delve` scenario.
--   * The delve companion. The client files her under `None` with a class and her creature id
--     (issue #56), so the grid keeps her only while Constants.COMPANION_CREATURE_IDS holds that id.
--     The id and the name are the game's own, read from that table; nothing resolves them.
--   * A guardian the unit API never tied to an owner: an Ally with a creature GUID and no class. The
--     name is invented and says so. It only hits, so it has a Damage Done source and no other.
-- Their rates are fixed, never drawn from w.rng, so a fight with them leaves the seeded numbers of
-- everyone else where they were.
local COMPANION_ID = 248567
local HELPER_GUID_FMT = "Creature-0-9998-2952-1-%d-SIM%07d"
local GUARDIAN = { creatureID = 299201, name = "Sample Guardian" }

-- How much of each stat a role produces: the proportions of modules/Aggregator_Preview.lua's
-- ROLE_SHAPE, copied (that file's locals are its own).
local ROLE_SHAPE = {
    TANK    = { DamageDone = 0.45, HealingDone = 0.10, Absorbs = 0.30,
                DamageTaken = 1.00, AvoidableDamageTaken = 0.85,
                Interrupts = 1.00, Dispels = 0.30, Deaths = 0.35 },
    HEALER  = { DamageDone = 0.15, HealingDone = 1.00, Absorbs = 1.00,
                DamageTaken = 0.30, AvoidableDamageTaken = 0.55,
                Interrupts = 0.35, Dispels = 1.00, Deaths = 0.60 },
    DAMAGER = { DamageDone = 1.00, HealingDone = 0.12, Absorbs = 0.10,
                DamageTaken = 0.45, AvoidableDamageTaken = 1.00,
                Interrupts = 0.70, Dispels = 0.45, Deaths = 1.00 },
}

-- Per second at a shape of 1.0. Deaths is not a rate: World.Die makes those rows.
local BASE_RATE = {
    DamageDone = 90000, HealingDone = 60000, Absorbs = 12000, DamageTaken = 30000,
    AvoidableDamageTaken = 4000, Interrupts = 0.05, Dispels = 0.04,
}
local RATE_STATS = { "DamageDone", "HealingDone", "Absorbs", "DamageTaken", "AvoidableDamageTaken",
    "Interrupts", "Dispels" }
local INCOMING = { DamageTaken = true, AvoidableDamageTaken = true }
local SPELL_SHARE = { 0.5, 0.3, 0.2 }
local PET_SHARE = 0.25

-- ── the generator ─────────────────────────────────────────────────────────────────────────────

--- A seeded Park-Miller generator: exact in Lua 5.1's doubles, so one seed is one world anywhere.
--- @return function  rng() -> a number in [0, 1)
local function newRng(seed)
    local state = (floor(tonumber(seed) or 1) % 2147483646) + 1
    return function()
        state = (state * 16807) % 2147483647
        return (state - 1) / 2147483646
    end
end

-- ── members ───────────────────────────────────────────────────────────────────────────────────

local function rates(rng, role)
    local shape, out = ROLE_SHAPE[role] or ROLE_SHAPE.DAMAGER, {}
    for _, stat in ipairs(RATE_STATS) do
        out[stat] = BASE_RATE[stat] * shape[stat] * (0.8 + 0.4 * rng())
    end
    return out
end

local function newMember(w, guid, name, classFilename, role)
    local spec = CLASSES[classFilename] or CLASSES.WARRIOR
    local m = {
        guid = guid, name = name, classFilename = classFilename, role = role,
        specIconID = spec.specIconID, spells = spec.spells, rates = rates(w.rng, role),
    }
    w.known[guid] = m
    return m
end

local function attachPet(w, m, n, name)
    local guid = PET_GUID_FMT:format(n)
    m.pet = { guid = guid, name = name or PET_KINDS[m.classFilename] or "Pet", isPet = true, owner = m,
        spells = PET_SPELLS }
    w.known[guid] = m.pet
end

--- The companion and the guardian, built once per world.
local function buildHelpers(w)
    local companionRates = {}
    for _, stat in ipairs(RATE_STATS) do
        companionRates[stat] = BASE_RATE[stat] * ROLE_SHAPE.DAMAGER[stat] * 0.5
    end
    local companion = {
        guid = HELPER_GUID_FMT:format(COMPANION_ID, 1), name = NS.Constants.COMPANION_CREATURE_IDS[COMPANION_ID],
        creatureID = COMPANION_ID, classFilename = "ROGUE", spells = CLASSES.ROGUE.spells,
        displayType = "None", rates = companionRates,
    }
    local guardian = {
        guid = HELPER_GUID_FMT:format(GUARDIAN.creatureID, 2), name = GUARDIAN.name,
        creatureID = GUARDIAN.creatureID, isPet = true, spells = PET_SPELLS,
        rates = { DamageDone = BASE_RATE.DamageDone * 0.2 },
    }
    w.known[companion.guid], w.known[guardian.guid] = companion, guardian
    return { companion, guardian }
end

--- Put the companion and the guardian beside the group from the next tick on, or take them away.
--- They are meter sources only: no unit token names them and they are in no roster, as the client has
--- it, and nobody's death entry picks them.
function World.SetHelpers(w, on)
    if on and not w.helperPool then w.helperPool = buildHelpers(w) end
    w.helpers = on and w.helperPool or {}
end

--- The library's crowd for `seed`, or an empty one without it (the simulator needs the library).
local function crowd(seed)
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    if not (Sim and type(Sim.SampleCrowd) == "function") then return {} end
    local ok, rows = pcall(Sim.SampleCrowd, "retail", POOL_SIZE, tonumber(seed))
    return (ok and type(rows) == "table") and rows or {}
end

--- A five-player group (the player and mates 1 to 4) always shows a pet row, which the Merge pets
--- option is judged by: when the crowd puts no Hunter or Warlock there, its first damage dealer with
--- a pet trades places with the group's first damage dealer. Roles stay where they were.
local function petInGroup(rows)
    for k = 1, 4 do if rows[k] and rows[k].pet then return rows end end
    local slot
    for k = 1, 4 do
        if rows[k] and rows[k].role == "DAMAGER" then slot = k; break end
    end
    if not slot then return rows end
    for k = 5, #rows do
        if rows[k].pet and rows[k].role == "DAMAGER" then
            rows[slot], rows[k] = rows[k], rows[slot]
            return rows
        end
    end
    return rows
end

--- The invented mates, in the crowd's seeded order, so a regroup of one seed keeps the same faces.
local function buildPool(w, seed)
    local pool = {}
    for k, row in ipairs(petInGroup(crowd(seed))) do
        local class = CLASSES[row.classFile] and row.classFile or "WARRIOR"
        local m = newMember(w, GUID_FMT:format(k), row.name, class, row.role)
        if CLASSES[class].hasPet then attachPet(w, m, k, row.pet) end
        pool[k] = m
    end
    return pool
end

local VALID_ROLE = { TANK = true, HEALER = true, DAMAGER = true }

--- A new world. `player` is the real player, read by the caller inside NS.SimSeam:Live.
--- @param seed number
--- @param player table|nil  { guid, name, classFilename, role }
--- @return table  the world
function World.New(seed, player)
    player = player or {}
    local w = {
        rng = newRng(seed), group = { inGroup = false, inRaid = false, size = 0 }, zone = ZONES.harandar,
        combat = false, segments = {}, current = nil, recaps = {}, nextId = 1, pending = 0, known = {},
        helpers = {},
    }
    local class = CLASSES[player.classFilename] and player.classFilename or "WARRIOR"
    local role = VALID_ROLE[player.role] and player.role or "DAMAGER"
    local me = newMember(w, player.guid or GUID_FMT:format(0), player.name or "Player", class, role)
    me.isLocalPlayer = true
    me.classFilename = player.classFilename or class
    if CLASSES[class].hasPet then attachPet(w, me, 0) end
    w.player = me
    w.pool = buildPool(w, seed)
    World.SetGroup(w, 1)
    return w
end

-- ── the group and the unit tokens ─────────────────────────────────────────────────────────────

local function bindUnit(units, token, m)
    units[token] = m
    if m.pet then units[token .. "pet"] = m.pet end
end

--- Members 1..n, the player first. `raid` gives raid1..n with the player at a seeded index.
function World.SetGroup(w, n, raid)
    n = math.max(1, math.min(floor(tonumber(n) or 1), #w.pool + 1))
    local members, units = { w.player }, {}
    for k = 1, n - 1 do members[k + 1] = w.pool[k] end
    bindUnit(units, "player", w.player)
    if n > 1 and raid then
        local at = floor(w.rng() * n) + 1
        local others = 1
        for i = 1, n do
            if i == at then bindUnit(units, "raid" .. i, w.player)
            else others = others + 1; bindUnit(units, "raid" .. i, members[others]) end
        end
    else
        for i = 2, n do bindUnit(units, "party" .. (i - 1), members[i]) end
    end
    w.members, w.units = members, units
    w.group = { inGroup = n > 1, inRaid = (n > 1 and raid) and true or false, size = n > 1 and n or 0 }
end

--- The member (or pet) a unit token names, or nil.
function World.Unit(w, token)
    return w.units[token]
end

function World.SetZone(w, key)
    w.zone = assert(ZONES[key], "SimWorld: unknown zone " .. tostring(key))
end

-- ── segments ──────────────────────────────────────────────────────────────────────────────────

local function nextId(w)
    local id = SIM_ID_BASE + w.nextId
    w.nextId = w.nextId + 1
    return id
end

--- Open a segment and make it the current one. `enemy` is { creatureID, name }.
function World.OpenSegment(w, name, enemy)
    local id = nextId(w)
    enemy = enemy or {}
    local seg = {
        sessionID = id, name = name or "Trash", duration = 0, totals = {}, deaths = {}, dead = {},
        enemy = { creatureID = enemy.creatureID or (200000 + id - SIM_ID_BASE), name = enemy.name or name or "Trash",
            total = 0 },
    }
    for _, stat in ipairs(RATE_STATS) do seg.totals[stat] = {} end
    table.insert(w.segments, 1, seg)
    w.current = seg
    return seg
end

--- Close the current segment; it stays what Current reads, as the client's does.
function World.CloseSegment(w)
    if w.current then w.current.closed = true end
end

local function add(bucket, guid, amount)
    bucket[guid] = (bucket[guid] or 0) + amount
end

local function tickMember(seg, m, seconds)
    local surge = m.surge or 1
    for _, stat in ipairs(RATE_STATS) do
        local rate = m.rates[stat]   -- a guardian has no rate for a stat it never makes
        if rate then add(seg.totals[stat], m.guid, rate * seconds * (stat == "DamageDone" and surge or 1)) end
    end
    local dealt = m.rates.DamageDone * seconds * surge
    if m.pet then
        local petDealt = dealt * PET_SHARE
        add(seg.totals.DamageDone, m.pet.guid, petDealt)
        dealt = dealt + petDealt
    end
    return dealt
end

--- Multiply one member's damage rate by `factor` from the next tick on (test-sim 2026-12-14, TS-24:
--- the ranks scenario's surge, a re-rank with nobody dead). A nil or 1 factor clears it; a nil `guid`
--- clears every member's. Damage only (a pet's quarter follows its owner's); the seeded rates stay as
--- drawn, so a replay of one seed surges the same way.
function World.Surge(w, guid, factor)
    if guid == nil then
        for _, m in pairs(w.known) do m.surge = nil end
        return
    end
    local m = w.known[guid]
    if m then m.surge = (factor and factor ~= 1) and factor or nil end
end

--- Grow every living member's and every helper's numbers by rate x seconds; the enemy takes their damage.
function World.Tick(w, seconds)
    local seg = w.current
    if not seg or seg.closed then return end
    seconds = tonumber(seconds) or 0
    seg.duration = seg.duration + seconds
    local dealt = 0
    for _, m in ipairs(w.members) do
        if not seg.dead[m.guid] then dealt = dealt + tickMember(seg, m, seconds) end
    end
    for _, m in ipairs(w.helpers) do dealt = dealt + tickMember(seg, m, seconds) end
    seg.enemy.total = seg.enemy.total + dealt
end

--- The recap behind one death, in Aggregator.TestRecap's shape: events newest first, the newest
--- at `now`.
local function buildRecap(seg, now)
    local maxHealth, hp, events = 650000, 650000, {}
    for i, spell in ipairs(ENEMY_SPELLS) do
        local amount = floor(maxHealth * (0.34 - (i - 1) * 0.03))
        events[i] = {
            spellId = spell.id, spellName = spell.name, sourceName = seg.enemy.name, amount = amount,
            currentHP = hp, event = "SPELL_DAMAGE",
            timestamp = now - (#ENEMY_SPELLS - i) * 1.5,
        }
        hp = hp - amount
        if hp < 0 then events[i].overkill, hp = -hp, 0 end
    end
    local newestFirst = {}
    for i = #events, 1, -1 do newestFirst[#newestFirst + 1] = events[i] end
    return { events = newestFirst, maxHealth = maxHealth }
end

--- One death in the current segment: a Deaths row and its recap. Answers the recap id.
--- @param ago number|nil  seconds before now the recap is stamped (0 when absent)
function World.Die(w, guid, ago)
    local seg = w.current
    if not seg or not w.known[guid] then return nil end
    local recapID = nextId(w)
    table.insert(seg.deaths, 1, { guid = guid, time = seg.duration, recapID = recapID })
    seg.dead[guid] = true
    w.recaps[recapID] = buildRecap(seg, wallClock() - (ago or 0))
    return recapID
end

--- Raise a dead member: they fight on from the next tick, and the death stays counted
--- (test-sim 2026-12-31, TS-35).
function World.Raise(w, guid)
    if w.current then w.current.dead[guid] = nil end
end

--- The meter reset: every segment and recap goes.
function World.ResetSegments(w)
    w.segments, w.current, w.recaps = {}, nil, {}
end

-- ── sessions (fresh tables on every call) ─────────────────────────────────────────────────────

local STAT_KEY
local function statKeyOf(statEnum)
    if not STAT_KEY then
        STAT_KEY = {}
        for key, value in pairs(NS.Constants.STAT_TYPE) do STAT_KEY[value] = key end
    end
    return STAT_KEY[statEnum]
end

local function displayType(name)
    local SDT = NS.Constants.SOURCE_DISPLAY_TYPE
    return SDT[name]
end

--- The segments a session reads: "current", "overall" or a simulated session id.
local function segmentsFor(w, which)
    if which == "current" then return w.current and { w.current } or nil end
    if which == "overall" then return (#w.segments > 0) and w.segments or nil end
    for _, seg in ipairs(w.segments) do
        if seg.sessionID == which then return { seg } end
    end
    return nil
end

local function durationOf(segs)
    local d = 0
    for _, seg in ipairs(segs) do d = d + seg.duration end
    return d
end

local function allyRow(w, guid, total, duration)
    local m = w.known[guid]
    return {
        sourceGUID = guid, sourceCreatureID = m.creatureID, name = m.name,
        classFilename = (not m.isPet) and m.classFilename or nil,
        specIconID = (not m.isPet) and m.specIconID or nil,
        isLocalPlayer = m.isLocalPlayer and true or false,
        totalAmount = total, amountPerSecond = duration > 0 and floor(total / duration) or 0,
        sourceDisplayType = displayType(m.displayType or "Ally"),
    }
end

--- Per source, the sum of each segment's WHOLE amount: floored per segment, so Overall is exactly
--- the sum of the segments it spans, as the client's is.
local function sumBy(segs, statKey)
    local sums, order = {}, {}
    for _, seg in ipairs(segs) do
        for guid, amount in pairs(seg.totals[statKey]) do
            if sums[guid] == nil then order[#order + 1] = guid end
            sums[guid] = (sums[guid] or 0) + floor(amount)
        end
    end
    sort(order)
    return sums, order
end

local function allyRows(w, segs, statKey, duration)
    local sums, order = sumBy(segs, statKey)
    local rows = {}
    for _, guid in ipairs(order) do rows[#rows + 1] = allyRow(w, guid, floor(sums[guid]), duration) end
    return rows
end

local function deathRows(w, segs)
    local rows = {}
    for _, seg in ipairs(segs) do
        for _, d in ipairs(seg.deaths) do
            local row = allyRow(w, d.guid, 1, seg.duration)
            row.amountPerSecond, row.deathTimeSeconds, row.deathRecapID = 0, d.time, d.recapID
            rows[#rows + 1] = row
        end
    end
    return rows
end

local function enemyRows(segs, duration)
    -- Summed in plain locals: the rows are only written, never added to (tests/test_compat.lua's
    -- arithmetic scan reads every loaded file, and this one's numbers are all its own anyway).
    local order, sums, names = {}, {}, {}
    for _, seg in ipairs(segs) do
        local e = seg.enemy
        if sums[e.creatureID] == nil then order[#order + 1], names[e.creatureID] = e.creatureID, e.name end
        sums[e.creatureID] = (sums[e.creatureID] or 0) + floor(e.total)
    end
    local rows = {}
    for i, cid in ipairs(order) do
        local sum = sums[cid]
        rows[i] = { sourceCreatureID = cid, name = names[cid], totalAmount = sum,
            amountPerSecond = duration > 0 and floor(sum / duration) or 0, classification = "elite",
            sourceDisplayType = displayType("Enemy") }
    end
    return rows
end

--- Sort descending by totalAmount, ties kept in build order (table.sort is not stable).
local function sortDescending(rows)
    local rank = {}
    for i, row in ipairs(rows) do rank[row] = i end
    sort(rows, function(a, b)
        if a.totalAmount ~= b.totalAmount then return a.totalAmount > b.totalAmount end
        return rank[a] < rank[b]
    end)
    return rows
end

local function rowsFor(w, segs, statKey, duration)
    if statKey == "Deaths" then return deathRows(w, segs) end
    if statKey == "EnemyDamageTaken" then return enemyRows(segs, duration) end
    return allyRows(w, segs, statKey, duration)
end

--- One session for one stat, in the client's shape, built fresh.
--- @param which string|number  "current", "overall" or a simulated session id
--- @return table|nil  { combatSources, maxAmount, totalAmount, durationSeconds }
function World.Session(w, which, statEnum)
    local statKey = statKeyOf(statEnum)
    local segs = statKey and segmentsFor(w, which)
    if not segs then return nil end
    local duration = durationOf(segs)
    local rows = sortDescending(rowsFor(w, segs, statKey, duration))
    local total = 0
    for _, row in ipairs(rows) do total = total + row.totalAmount end
    return {
        combatSources = rows, maxAmount = rows[1] and rows[1].totalAmount or 0, totalAmount = total,
        durationSeconds = duration,
    }
end

local function spellsOf(m, statKey)
    if INCOMING[statKey] then
        return { ENEMY_SPELLS[1].id, ENEMY_SPELLS[2].id, ENEMY_SPELLS[3].id }
    end
    return m.spells
end

--- An enemy's breakdown: one spell per member (or pet) who hit it, each naming its caster in
--- combatSpellDetails.unitName as the client's does, which is what modules/Targets.lua reads to
--- build a Targets section (test-sim 2026-12-09, TS-5). A member's damage in a segment is the
--- damage that segment's one enemy took from them. The total is the enemy row's own, the last
--- spell taking the flooring remainder, so the breakdown sums to the row it opened from.
local function enemyDetail(w, segs, creatureID)
    local mine, total = {}, 0
    for _, seg in ipairs(segs) do
        if seg.enemy.creatureID == creatureID then
            mine[#mine + 1] = seg
            total = total + floor(seg.enemy.total)
        end
    end
    if #mine == 0 or total <= 0 then return nil end
    local sums, order = sumBy(mine, "DamageDone")
    local spells, left, duration = {}, total, durationOf(mine)
    for i, guid in ipairs(order) do
        local m = w.known[guid]
        local amount = (i == #order) and left or math.min(left, floor(sums[guid]))
        left = left - amount
        spells[i] = { spellID = m.spells[1], totalAmount = amount,
            amountPerSecond = duration > 0 and floor(amount / duration) or 0,
            combatSpellDetails = { unitName = m.name } }
    end
    sortDescending(spells)
    return { combatSpells = spells, maxAmount = spells[1].totalAmount, totalAmount = total }
end

--- A member's (or pet's) breakdown for one rated stat: the session's total split by SPELL_SHARE
--- across the source's spells, the last taking the flooring remainder. Nil for a stat with no
--- base rate, a GUID the session lacks, or a source with no amount in it.
local function memberDetail(w, which, statKey, guid)
    local segs = statKey and BASE_RATE[statKey] and guid and w.known[guid] and segmentsFor(w, which)
    if not segs then return nil end
    local sums = sumBy(segs, statKey)
    local total = sums[guid] and floor(sums[guid])
    if not total then return nil end
    local duration, spells, left = durationOf(segs), {}, total
    for i, id in ipairs(spellsOf(w.known[guid], statKey)) do
        local amount = (i == #SPELL_SHARE) and left or floor(total * SPELL_SHARE[i])
        left = left - amount
        spells[i] = { spellID = id, totalAmount = amount,
            amountPerSecond = duration > 0 and floor(amount / duration) or 0 }
    end
    return { combatSpells = spells, maxAmount = spells[1].totalAmount, totalAmount = total }
end

--- One source's spell breakdown, or nil for a death row or a source the session lacks. An enemy
--- is asked for by creature id, with no GUID.
function World.SourceDetail(w, which, statEnum, guid, creatureID)
    local statKey = statKeyOf(statEnum)
    if statKey == "EnemyDamageTaken" then
        local segs = creatureID ~= nil and segmentsFor(w, which)
        return segs and enemyDetail(w, segs, creatureID) or nil
    end
    return memberDetail(w, which, statKey, guid)
end

--- The segments the client would list, newest first.
function World.AvailableSessions(w)
    local out = {}
    for i, seg in ipairs(w.segments) do
        out[i] = { sessionID = seg.sessionID, name = seg.name, durationSeconds = seg.duration }
    end
    return out
end

local function copyEvents(events)
    local out = {}
    for i, e in ipairs(events) do
        local c = {}
        for k, v in pairs(e) do c[k] = v end
        out[i] = c
    end
    return out
end

-- ── providers ─────────────────────────────────────────────────────────────────────────────────

local function sessionWhich(sessionType)
    local ST = NS.Constants.SESSION_TYPE
    if sessionType == ST.Current then return "current" end
    if sessionType == ST.Overall then return "overall" end
    return nil
end

local function unitField(field)
    return function(w, token)
        local m = World.Unit(w, token)
        return m and m[field] or nil
    end
end

local ANSWERS = {
    IsDamageMeterAvailable = function() return true, nil end,
    GetCombatSessionFromType = function(w, sessionType, statEnum)
        local which = sessionWhich(sessionType)
        return which and World.Session(w, which, statEnum) or nil
    end,
    GetCombatSessionFromID = function(w, id, statEnum)
        if type(id) ~= "number" then return nil end
        return World.Session(w, id, statEnum)
    end,
    GetCombatSessionSourceFromType = function(w, sessionType, statEnum, guid, creatureID)
        local which = sessionWhich(sessionType)
        return which and World.SourceDetail(w, which, statEnum, guid, creatureID) or nil
    end,
    GetCombatSessionSourceFromID = function(w, id, statEnum, guid, creatureID)
        if type(id) ~= "number" then return nil end
        return World.SourceDetail(w, id, statEnum, guid, creatureID)
    end,
    GetAvailableCombatSessions = function(w) return World.AvailableSessions(w) end,
    GetSessionDurationSeconds = function(w, sessionType)
        local which = sessionWhich(sessionType)
        local segs = which and segmentsFor(w, which)
        return segs and durationOf(segs) or nil
    end,
    HasDeathRecap = function() return true end,
    HasRecapEvents = function(w, id) return w.recaps[id] ~= nil end,
    GetRecapEvents = function(w, id)
        local r = w.recaps[id]
        return r and copyEvents(r.events) or nil
    end,
    GetRecapMaxHealth = function(w, id)
        local r = w.recaps[id]
        return r and r.maxHealth or nil
    end,
    UnitGUID = unitField("guid"),
    UnitName = unitField("name"),
    -- LibKa0s-Compat minor 4's reader: a simulated unit's name, and no realm (Retail, no regional
    -- names, and the world invents no realm).
    UnitCharacterName = function(w, token)
        local m = World.Unit(w, token)
        return m and m.name or nil, nil
    end,
    UnitExists = function(w, token) return World.Unit(w, token) ~= nil end,
    UnitClass = function(w, token)
        local m = World.Unit(w, token)
        if not m or m.isPet then return nil end
        local spec = CLASSES[m.classFilename]
        return spec and spec.name or m.classFilename, m.classFilename
    end,
    UnitGroupRolesAssigned = function(w, token)
        local m = World.Unit(w, token)
        if not m or m.isPet or not w.group.inGroup then return "NONE" end
        return m.role
    end,
    GetNumGroupMembers = function(w) return w.group.size end,
    IsInRaid = function(w) return w.group.inRaid end,
    IsInGroup = function(w) return w.group.inGroup end,
    IsInInstance = function(w) return w.zone[1], w.zone[2] end,
    IsInDelve = function(w) return w.zone[4] == true end,
    UnitAffectingCombat = function(w, token)
        return (w.combat and World.Unit(w, token) ~= nil) and true or false
    end,
}

--- The keys this file answers, sorted. Every wrapped NS.Compat key that is not guarded is here.
World.PROVIDED = {}
--- key -> provider(fallback, ...), as registered on the seam.
World.PROVIDERS = {}

for key, answer in pairs(ANSWERS) do
    World.PROVIDED[#World.PROVIDED + 1] = key
    World.PROVIDERS[key] = function(fallback, ...)
        local w = NS.SimHost.world
        if not w then return fallback(...) end
        return answer(w, ...)
    end
end
sort(World.PROVIDED)

for _, key in ipairs(World.PROVIDED) do
    NS.SimSeam:SetProvider(key, World.PROVIDERS[key])
end
