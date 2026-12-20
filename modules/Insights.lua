-- modules/Insights.lua
--
-- The Insights view's PURE HALF (issue #61): one finished segment explained rather than ranked. It
-- reads the segment the way an export does, through Aggregator.Build over every catalog stat, and
-- turns the rows into a model of plain Lua numbers: the cards (group DPS and HPS, the length, the
-- interrupts, dispels, deaths and avoidable damage), each player's figures and damage rank, the
-- avoidable spells, each death's killing blow, and the same cards for Overall. modules/Insights_View.lua
-- draws the model on LibKa0s-Charts-1.0; nothing here builds a frame.
--
-- OUT OF COMBAT ONLY, AND THAT IS THE GATE, NOT A FALLBACK. While the player is in combat (TS-22,
-- test-sim 2026-12-14: a simulated pull is combat without the restriction) or the `Combat` restriction is active
-- every meter number is secret, and a sum, a division or a sort on one raises (docs/scope.md,
-- *Deferred: scoring*). So Insights.Available() asks core/Secrets.lua ONCE, before anything is read,
-- and a restricted Build answers nil with the reason and reads NOTHING: no aggregate, no column, no
-- recap, no spell breakdown (tests/test_insights.lua counts the reads). It never computes first and
-- falls back after. Past the gate every value still goes through Insights.Plain, the per-value
-- question core/Secrets.lua answers, so a restriction that lands between two reads blanks a figure
-- rather than raising; and an aggregate that came back as an identity pass (the restriction arrived
-- after the gate) is refused whole.
--
-- NOTHING IS PERSISTED (docs/scope.md, *Persisting meter numbers*). A model is built on demand, held
-- by the open view for as long as it shows that segment, and rebuilt from the client's own session
-- history when asked again.
--
-- THE MODEL CACHE (PL-R-MultiMeters, perf audit W10). The view asks Insights.Model, which answers the
-- model it built last for the same target (mode, type, segment) until Insights.Invalidate drops it; a
-- refresh, a reopen or a re-pick of an unchanged segment reads nothing. The segments a model read
-- (Overall for the cards under a Current one included) are kept beside it, so Overall is read once
-- however many targets ask for it. INVALIDATION, named here because a cache without it is a bug:
-- core/MultiMeters.lua calls Insights.Invalidate from the meter, restriction and combat handlers (the
-- edges after which a segment can read differently), whether or not the window is open, and a meter
-- reset or a profile swap wipes it with every other State cache. The view's own bus refresh calls it
-- too. Test mode, a simulation and the Merge pets setting are part of the key, so none of them
-- ever answers another's model.
-- The cache is session memory only (State.Cache), never the saved variables. Insights.Build itself
-- stays uncached: it always reads.
--
-- THE RECAP CACHE. A death recap never changes once the client has written it, so each recap id's
-- killing blow is read once a session and kept (State.Cache("InsightsRecaps"), namespaced by mode,
-- wiped at a meter reset with the other caches). A nil recap is not kept: it may not be written yet.
--
-- TEST MODE needs nothing here: Provider and the aggregator substitute the preview group at their
-- own seam, so a test-mode Build explains the placeholder rows the windows show.

local _, NS = ...

local Insights = {}
NS.Insights = Insights

local Const = NS.Constants
local L     = NS.L

-- Session-only scratch (core/State.lua): the models and segments per target, and each recap id's
-- killing blow. A load without State (a degraded install) keeps them in plain tables instead.
local State      = NS.State
local modelCache = State and State.Cache("Insights") or {}
local recapCache = State and State.Cache("InsightsRecaps") or {}

local function mod(name)
    local m = NS[name]
    if m then return m end
    if NS.GetModule then return NS:GetModule(name, true) end
    return nil
end

--- What the view says, verbatim, while the restriction holds.
Insights.AFTER_COMBAT = L["Available after combat"]

--- How many spells an avoidable-damage row names in its hover, and how many the group list holds.
Insights.ROW_SPELLS   = 3
Insights.GROUP_SPELLS = 10

--- How many deaths get their killing blow read: the deaths panel's first page, which is
--- LibKa0s-Charts-1.0's list row ceiling (K.LIST_MAX; renderListPanel draws no more). A raid night's
--- Overall can hold hundreds of deaths, and a recap read per death nobody sees was the costliest
--- part of a rebuild (perf audit W10). Every death stays in the model; those past the page carry no
--- blow. 10 where the library is missing, the figure K.LIST_MAX has always had.
do
    local Charts = LibStub and LibStub("LibKa0s-Charts-1.0", true)
    Insights.DEATH_BLOWS = Charts and Charts.K and Charts.K.LIST_MAX or 10
end

-- The order the cards are drawn in; Overall's are the first four.
Insights.CARD_KEYS = { "dps", "hps", "length", "interrupts", "dispels", "deaths", "avoidable", "damage" }
Insights.OVERALL_CARD_KEYS = { "dps", "hps", "length", "deaths" }

--- Whether Insights may read the meter right now: false while the Combat restriction is active, and
--- while the player is in combat. Live the two coincide; in a /mm sim session the seam answers the
--- combat read from the world, which never simulates the restriction, so a simulated pull says what a
--- live one says (test-sim 2026-12-14, TS-22). Read through NS.Compat at call time, never a sim flag.
--- @return boolean ok, string|nil reason
function Insights.Available()
    local Secrets = NS.Secrets
    if Secrets and Secrets.IsRestricted() then return false, Insights.AFTER_COMBAT end
    local Compat = NS.Compat
    if Compat and Compat.UnitAffectingCombat and Compat.UnitAffectingCombat("player") then
        return false, Insights.AFTER_COMBAT
    end
    return true, nil
end

--- `v` as a plain number, or nil: a meter value this context may not look at is nil, never a guess.
--- @param v any
--- @return number|nil
function Insights.Plain(v)
    if v == nil then return nil end
    local Secrets = NS.Secrets
    if Secrets and not Secrets.CanAccess(v) then return nil end
    if type(v) ~= "number" then return nil end
    return v
end

--- A name as a plain string, or nil.
local function plainText(v)
    if v == nil then return nil end
    local Secrets = NS.Secrets
    if Secrets and not Secrets.CanAccess(v) then return nil end
    if type(v) ~= "string" or v == "" then return nil end
    return v
end

--- The synthetic config Aggregator.Build reads: every catalog stat, ranked by damage, the
--- addon-wide pet merge, the aggregator's own row ceiling. The same shape modules/Export.lua builds.
function Insights.SessionConfig(sessionType, sessionID)
    local columns = {}
    for _, stat in ipairs(Const.STATS) do
        columns[#columns + 1] = { stat = stat.key, enabled = true }
    end
    return {
        id      = "insights",
        columns = columns,
        rows    = { maxRows = Const.MAX_ROWS },
        data    = {
            sessionType   = sessionType or Const.SESSION_TYPE.Current,
            sessionID     = sessionID or Const.NO_SEGMENT,
            sortColumn    = "DamageDone",
            sortMode      = "value",
            sortAscending = false,
            mergePets     = NS.DataSetting and NS.DataSetting("mergePets") or false,
        },
    }
end

--- One aggregate row as a player: a plain figure per stat (0 for none) and the deaths' recap ids.
local function playerOf(row)
    local p = {
        guid = row.guid, name = plainText(row.name) or L["Unknown"],
        classFilename = plainText(row.classFilename), deathIDs = {},
    }
    local values = row.values or {}
    for _, stat in ipairs(Const.STATS) do
        local cell = values[stat.key]
        p[stat.key] = cell and Insights.Plain(cell.total) or 0
    end
    for _, id in ipairs(row.deaths or {}) do p.deathIDs[#p.deathIDs + 1] = id end
    return p
end

local function byDamage(a, b)
    if a.DamageDone ~= b.DamageDone then return a.DamageDone > b.DamageDone end
    return a.name < b.name
end

--- The cards' figures out of the group totals and the length. A rate needs a length above zero.
--- @return table  { dps, hps, length, interrupts, dispels, deaths, avoidable, damage, healing }
function Insights.Cards(totals, duration)
    local rated = type(duration) == "number" and duration > 0
    return {
        damage     = totals.DamageDone or 0,
        healing    = totals.HealingDone or 0,
        dps        = rated and (totals.DamageDone or 0) / duration or nil,
        hps        = rated and (totals.HealingDone or 0) / duration or nil,
        length     = duration,
        interrupts = totals.Interrupts or 0,
        dispels    = totals.Dispels or 0,
        deaths     = totals.Deaths or 0,
        avoidable  = totals.AvoidableDamageTaken or 0,
    }
end

--- The aggregate's players, ranked by damage, and the group totals. nil for an identity pass.
local function readSegment(sessionType, sessionID)
    local Aggregator = mod("Aggregator")
    if not (Aggregator and Aggregator.Build) then return nil end
    local result = Aggregator.Build(Insights.SessionConfig(sessionType, sessionID))
    if type(result) ~= "table" or result.identityMode then return nil end
    local players, totals = {}, {}
    for _, row in ipairs(result) do
        local p = playerOf(row)
        players[#players + 1] = p
        for _, stat in ipairs(Const.STATS) do
            totals[stat.key] = (totals[stat.key] or 0) + p[stat.key]
        end
    end
    table.sort(players, byDamage)
    for i, p in ipairs(players) do p.damageRank = i end
    return players, totals, Insights.Plain(result.durationSeconds)
end

--- A spell's plain name, or "#id".
local function spellName(spellID)
    local Compat = NS.Compat
    local name = Compat and Compat.GetSpellInfo and Compat.GetSpellInfo(spellID)
    return plainText(name) or ("#" .. tostring(spellID))
end

local function byAmount(a, b)
    if a.amount ~= b.amount then return a.amount > b.amount end
    return a.spellID < b.spellID
end

--- One player's avoidable spells, read off the spell breakdown, folded into `group` by spell id.
local function avoidableSpellsOf(model, p, group)
    local Provider, Secrets = mod("Provider"), NS.Secrets
    local detail = Provider and Provider.GetSourceDetail
        and Provider.GetSourceDetail(model.sessionType, "AvoidableDamageTaken", p.guid, nil, model.sessionID)
    local list = {}
    if type(detail) ~= "table" then return list end
    Secrets.SafeIterate(detail.combatSpells, function(_, spell)
        if type(spell) ~= "table" or not Secrets.CanAccessTable(spell) then return end
        local id, amount = spell.spellID, Insights.Plain(spell.totalAmount)
        if amount == nil or amount <= 0 or not Secrets.IsSafeKey(id) then return end
        list[#list + 1] = { spellID = id, amount = amount }
        local g = group[id]
        if g == nil then g = { spellID = id, amount = 0, players = 0 } group[id] = g end
        g.amount, g.players = g.amount + amount, g.players + 1
    end)
    table.sort(list, byAmount)
    for i = #list, Insights.ROW_SPELLS + 1, -1 do list[i] = nil end
    for _, s in ipairs(list) do s.name = spellName(s.spellID) end
    return list
end

--- The avoidable spells: each hit player's top few, and the group's, ranked.
local function readAvoidable(model)
    local group = {}
    for _, p in ipairs(model.players) do
        if p.AvoidableDamageTaken > 0 then p.avoidSpells = avoidableSpellsOf(model, p, group) end
    end
    local list = {}
    for _, g in pairs(group) do list[#list + 1] = g end
    table.sort(list, byAmount)
    for i = #list, Insights.GROUP_SPELLS + 1, -1 do list[i] = nil end
    for _, g in ipairs(list) do g.name = spellName(g.spellID) end
    model.avoidSpells = list
end

--- Which data the meter answers now: "s" in a simulation, "t" under test mode, "l" for live. Part of
--- every cache key, so no mode ever answers another's model or recap.
local function modeTag()
    local Sim = NS.Sim
    if Sim and Sim.IsActive and Sim:IsActive() then return "s" end
    if NS.State and NS.State.testMode then return "t" end
    return "l"
end

--- The cache key of one target: the mode, the addon-wide Merge pets setting (Insights.SessionConfig
--- bakes it into every read, and a settings write fires no meter event, so it is keyed rather than
--- invalidated), the session type and the segment.
local function targetKey(kind, sessionType, sessionID)
    local pets = NS.DataSetting and NS.DataSetting("mergePets") and "p" or "u"
    return kind .. ":" .. modeTag() .. pets .. ":" .. tostring(sessionType) .. ":" .. tostring(sessionID)
end

--- The killing blow recap `id` names (caster, spell; plain or nil), read once a session per id.
local function blowOf(id, Provider, killingBlowOf)
    local Secrets = NS.Secrets
    local key = (Secrets == nil or Secrets.IsSafeKey(id)) and (modeTag() .. tostring(id)) or nil
    local hit = key and recapCache[key]
    if hit then return hit.caster, hit.spell end
    local recap = Provider and Provider.GetRecap and Provider.GetRecap(id) or nil
    if not recap then return nil, nil end
    local caster, spell
    if killingBlowOf then caster, spell = killingBlowOf(recap) end
    if key then recapCache[key] = { caster = caster, spell = spell } end
    return caster, spell
end

--- Every death, oldest first per player, with the killing blow the recap names (plain or nil) for
--- the first Insights.DEATH_BLOWS of them, the deaths panel's page; no recap is read past it.
local function readDeaths(model)
    local Provider = mod("Provider")
    local I = NS.TooltipInternals
    local killingBlowOf = I and I.killingBlowOf
    local deaths = {}
    for _, p in ipairs(model.players) do
        local n = #p.deathIDs
        for i = n, 1, -1 do
            local id = p.deathIDs[i]
            local caster, spell
            if id ~= nil and #deaths < Insights.DEATH_BLOWS then
                caster, spell = blowOf(id, Provider, killingBlowOf)
            end
            deaths[#deaths + 1] = { player = p, ordinal = n - i + 1, caster = caster, spell = spell }
        end
    end
    model.deaths = deaths
end

--- Whether `sessionType`/`sessionID` names Overall itself.
local function isOverall(sessionType, sessionID)
    return sessionType == Const.SESSION_TYPE.Overall and (sessionID == nil or sessionID == Const.NO_SEGMENT)
end

--- One segment's players, totals and length: read, or out of `cache` (Insights.Model's) when this
--- generation already read it. Without a cache it always reads.
local function segment(sessionType, sessionID, cache)
    if not cache then return readSegment(sessionType, sessionID) end
    local key = targetKey("seg", sessionType, sessionID)
    local hit = cache[key]
    if not hit then
        local players, totals, duration = readSegment(sessionType, sessionID)
        if not players then return nil end
        hit = { players = players, totals = totals, duration = duration }
        cache[key] = hit
    end
    return hit.players, hit.totals, hit.duration
end

--- Explain one segment. nil and the reason while restricted (nothing is read), or when the
--- aggregate could not be read plainly. Always reads, unless Insights.Model hands it its `cache`.
---
--- @param sessionType number  Current or Overall
--- @param sessionID number|nil  a stored segment, or nil for the type's own session
--- @param cache table|nil  Insights.Model's segment cache; nil reads every segment
--- @return table|nil model, string|nil reason
function Insights.Build(sessionType, sessionID, cache)
    local ok, reason = Insights.Available()
    if not ok then return nil, reason end
    if sessionID == Const.NO_SEGMENT then sessionID = nil end
    sessionType = sessionType or Const.SESSION_TYPE.Current

    local players, totals, duration = segment(sessionType, sessionID, cache)
    if not players then return nil, Insights.AFTER_COMBAT end

    local model = {
        sessionType = sessionType, sessionID = sessionID,
        players = players, totals = totals, duration = duration,
        cards = Insights.Cards(totals, duration),
        preview = NS.State and NS.State.testMode or false,
    }
    readAvoidable(model)
    readDeaths(model)

    if not isOverall(sessionType, sessionID) then
        local _, overallTotals, overallDuration = segment(Const.SESSION_TYPE.Overall, nil, cache)
        if overallTotals then model.overall = Insights.Cards(overallTotals, overallDuration) end
    end
    return model, nil
end

--- The model for one target, out of the cache when nothing has moved since it was built (see THE
--- MODEL CACHE in the header). The gate is asked first, every time: a cached model never answers
--- under the restriction or in combat.
---
--- @param sessionType number  Current or Overall
--- @param sessionID number|nil  a stored segment, or nil for the type's own session
--- @return table|nil model, string|nil reason
function Insights.Model(sessionType, sessionID)
    local ok, reason = Insights.Available()
    if not ok then return nil, reason end
    if sessionID == Const.NO_SEGMENT then sessionID = nil end
    sessionType = sessionType or Const.SESSION_TYPE.Current
    local key = targetKey("model", sessionType, sessionID)
    local hit = modelCache[key]
    if hit then return hit, nil end
    local model, why = Insights.Build(sessionType, sessionID, modelCache)
    if model then modelCache[key] = model end
    return model, why
end

--- Drop every cached model and segment (the recaps stay: a recap never changes). Called on every
--- edge after which a segment may read differently; cheap enough for the meter's hot path (a wipe
--- of a small table, empty in combat once the first edge ran).
function Insights.Invalidate()
    for k in pairs(modelCache) do modelCache[k] = nil end
end

-- ---------------------------------------------------------------------------
-- Shares, utility and the deaths, as plain rows the view hands the renderers
-- ---------------------------------------------------------------------------

--- Each player's share of one stat's group total, largest first: { player, value, share }.
--- @return table
function Insights.Shares(model, statKey)
    local total, out = model.totals[statKey] or 0, {}
    if total <= 0 then return out end
    for _, p in ipairs(model.players) do
        local v = p[statKey]
        if v > 0 then out[#out + 1] = { player = p, value = v, share = v / total } end
    end
    table.sort(out, function(a, b)
        if a.value ~= b.value then return a.value > b.value end
        return a.player.name < b.player.name
    end)
    return out
end

--- Utility against output: every player with an interrupt or a dispel, most utility first, each
--- with their damage rank. { player, interrupts, dispels, utility, damageRank }
--- @return table
function Insights.Utility(model)
    local out = {}
    for _, p in ipairs(model.players) do
        local utility = p.Interrupts + p.Dispels
        if utility > 0 then
            out[#out + 1] = { player = p, interrupts = p.Interrupts, dispels = p.Dispels,
                utility = utility, damageRank = p.damageRank }
        end
    end
    table.sort(out, function(a, b)
        if a.utility ~= b.utility then return a.utility > b.utility end
        return a.damageRank < b.damageRank
    end)
    return out
end

