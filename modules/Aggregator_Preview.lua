-- modules/Aggregator_Preview.lua
--
-- The invented meter, for a player laying their columns out at a target dummy.
--
-- ---------------------------------------------------------------------------
-- WHY THIS FILE EXISTS
-- ---------------------------------------------------------------------------
--
-- Placeholder data is required of any addon with a positionable display, and
-- modules/Aggregator.lua is where it lived until that file went over layout-§1's
-- 1500-line cap. Issue #30's identity seam was the first cut and did not get it
-- under on its own, so this block — the file's own `Test rows` banner, whole —
-- is the second. It is the cheapest one available: these four tables and four
-- functions read nothing the aggregator holds and are read by nobody through a
-- file-local, so no upvalue crosses the line in either direction. All this file
-- needs is the module table to hang the four public functions on.
--
-- The consumers — modules/Provider.lua, modules/Roster.lua, modules/Tooltip.lua
-- and modules/DrillDown.lua — reach them as `NS.Aggregator.TestColumn` and the
-- like, at call time and behind an `and`, exactly as they did before the move.

local _, NS = ...

local Aggregator = NS.Aggregator


-- ---------------------------------------------------------------------------
-- Test rows
-- ---------------------------------------------------------------------------
--
-- Placeholder data, required of any addon with a positionable display: a player
-- who unlocks a window at a target dummy must see a full grid to lay their
-- columns out against, and `/mm test` gives the same thing on demand.
--
-- The numbers are DETERMINISTIC — derived from the row's index and the column's
-- position, never randomized. Test data that jitters every refresh is unusable
-- for the exact job it exists to do, which is judging column widths.

-- THE PEOPLE (AD-87-MM, LibKa0s#87 and #104, preview-mode's naming convention). Every
-- named row comes from LibKa0s-Sim-1.0, never from a list of this addon's own (FB2-MM-01;
-- the convention's rule 6 is retired from Sim minor 5). The first five are the collection's
-- shared protagonists, `Sample("retail")`, in its order: the same people every Ka0s test mode
-- and sim draws. The other five are the library's shared crowd, `SampleCrowd("retail", 13,
-- PREVIEW_SEED)`, the first five whose class the grid does not hold yet: a Retail crowd of 13
-- holds every class, so the grid's ten rows are always ten classes to lay columns out against,
-- and the fixed seed draws the same five on every load. This addon ships Retail only, so the
-- Retail set, and the client is named rather than asked. Names are data and never pass through `L`.
--
-- Without the library (an install missing its vendored copy) the grid still has ten rows, one
-- per class of FALLBACK_CLASSES, each named by its class as the client spells it: placeholder
-- rows, with no sample names of this addon's own to drift from the library's.
--
-- `spec` is a real specialization icon file id, so the spec-icon slot has
-- something to draw. Test mode is used to judge how a row LOOKS, and a row
-- missing one of its three icons is not the row the player is laying out. Keyed
-- by class: the icon is a look, not a claim about the sample's spec.
local SPEC_ICON = {
    WARRIOR = 132342, PRIEST = 135940, MAGE = 135846, ROGUE = 132320, HUNTER = 461112,
    WARLOCK = 136186, MONK = 608951, DRUID = 625336, PALADIN = 135873, DEATHKNIGHT = 135771,
    SHAMAN = 136052, DEMONHUNTER = 1247264, EVOKER = 4511811,
}

local PREVIEW_SIZE = 10
local PREVIEW_SEED = 1
local CROWD_DRAW = 13   -- a Retail crowd this large holds every class (Sim minor 5)

-- The library-absent grid: a class and a role per row, no names.
local FALLBACK_CLASSES = {
    { "HUNTER", "DAMAGER" }, { "PALADIN", "DAMAGER" }, { "MAGE", "DAMAGER" }, { "PRIEST", "HEALER" },
    { "WARRIOR", "TANK" }, { "ROGUE", "DAMAGER" }, { "WARLOCK", "DAMAGER" }, { "MONK", "DAMAGER" },
    { "DRUID", "DAMAGER" }, { "DEATHKNIGHT", "DAMAGER" },
}

--- The library's rows: the five, then the crowd's first people of a class the grid lacks.
--- @return table|nil  rows shaped as Sample()'s, or nil without the library
local function libraryPeople()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    if not (Sim and type(Sim.Sample) == "function" and type(Sim.SampleCrowd) == "function") then return nil end
    local ok, five = pcall(Sim.Sample, "retail")
    local okCrowd, crowd = pcall(Sim.SampleCrowd, "retail", CROWD_DRAW, PREVIEW_SEED)
    if not (ok and okCrowd and type(five) == "table" and type(crowd) == "table") then return nil end
    local rows, used = {}, {}
    for _, row in ipairs(five) do
        rows[#rows + 1] = row
        used[row.classFile] = true
    end
    for _, row in ipairs(crowd) do
        if #rows >= PREVIEW_SIZE then break end
        if not used[row.classFile] then
            rows[#rows + 1] = row
            used[row.classFile] = true
        end
    end
    return rows
end

--- A class as the client spells it, else its token.
local function className(classFile)
    local names = _G.LOCALIZED_CLASS_NAMES_MALE
    return type(names) == "table" and names[classFile] or classFile
end

local function previewMembers()
    local members = {}
    local people = libraryPeople()
    if people then
        -- THE CROSS-REALM ROWS (test-sim 2026-12-09, TS-10). The local player is the
        -- last row (LOCAL_INDEX below), and every person whose library realm differs
        -- from theirs is from another realm: named `Name-Realm` (the library's
        -- `fullName`), as a live grid names a player from another realm, so the name
        -- cell's realm strip and the CSV's kept realm both run on a test grid.
        local home = people[#people].realm
        for _, row in ipairs(people) do
            local name = (row.realm ~= home and row.fullName) or row.name
            members[#members + 1] = { name = name, class = row.classFile, role = row.role,
                spec = SPEC_ICON[row.classFile], pet = row.pet }
        end
        return members
    end
    for _, pair in ipairs(FALLBACK_CLASSES) do
        local class, role = pair[1], pair[2]
        members[#members + 1] = { name = className(class), class = class, role = role, spec = SPEC_ICON[class] }
    end
    return members
end
local PREVIEW_MEMBERS = previewMembers()

-- The local player is the LAST row (test-sim 2026-12-09, TS-8), so any Maximum
-- rows below the grid's ten shows Always show yourself pinning it into the last
-- slot. As row 3 it took a cap below 3 to see the pin in test mode at all.
local LOCAL_INDEX = #PREVIEW_MEMBERS

-- THE PET (test-sim 2026-12-09, TS-9). The first member the library gives a pet
-- (the protagonist Hunter's, `Sample("retail")`'s `pet`) brings it as its own
-- Damage Done source, owned through the test roster (Aggregator.TestPets, read
-- by modules/Roster.lua), so Merge pets folds it into its owner or draws it as
-- its own row exactly as it does live. Without the library there is no pet
-- name, so there is no pet.
local PET_SHARE = 0.25
local PET_INDEX
for index, member in ipairs(PREVIEW_MEMBERS) do
    if member.pet and not PET_INDEX then PET_INDEX = index end
end

local function memberGuid(index) return string.format("Player-9999-TEST%04d", index) end
local function petGuid(index) return string.format("Pet-0-9999-TEST%04d", index) end

-- HOW MUCH OF EACH STAT A ROLE ACTUALLY PRODUCES.
--
-- The first version gave every row the same smooth falloff in every column, so
-- the tank out-healed the healer and the healer out-damaged the rogue. That is
-- fine for judging a column WIDTH and useless for judging anything else — colors,
-- sort order, which columns are worth showing — because it does not look like a
-- fight. These multipliers make it look like one: a tank does little damage and
-- takes most of it, a healer heals and does neither.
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

-- The spells of the test breakdown and the test recap, so hovering a test row
-- shows a tooltip rather than "No data yet".
--
-- The tooltip and the drill-down both go to modules/Provider.lua for a spell
-- list, and the provider has nothing to say about a `Test-N` guid — correctly,
-- because there is no such source. So test mode publishes its own, in the shape
-- the provider would have returned, and Aggregator.TestSourceDetail is what the
-- two consumers ask FIRST.
--
-- A BREAKDOWN SPELL IS ITS ID. The tooltip and the drill-down name and draw it
-- through Compat.GetSpellInfo, as they do a live one, so the breakdown carries
-- the id alone (preview-mode, Kept current, Fidelity; test-sim 2026-12-09, TS-4).
-- Every id below is one the client really holds, never an invented one
-- (preview-mode, *MUST NOT hand an invented game-content id to the client*,
-- standard v2.129.0).
-- The `name` is for the test RECAP, whose events carry the client's own spell
-- name exactly as a live recap's do; each is the name wago.tools' SpellName
-- gives at 12.0.5.67823.
local PREVIEW_SPELLS = {
    { id = 116858, name = "Chaos Bolt"   },
    { id = 348,    name = "Immolate"     },
    { id = 17962,  name = "Conflagrate"  },
    { id = 29722,  name = "Incinerate"   },
    { id = 5740,   name = "Rain of Fire" },
    { id = 6353,   name = "Soul Fire"    },
}

-- Per-stat magnitude, so the test grid looks like a meter rather than like ten
-- copies of one number: damage and healing are in the millions, kicks and deaths
-- are single digits. Anything absent falls back to the counting shape.
local PREVIEW_SCALE = {
    DamageDone           = 4200000,
    HealingDone          = 2600000,
    Absorbs              =  480000,
    DamageTaken          =  910000,
    AvoidableDamageTaken =  120000,
    Interrupts           =       9,
    Dispels              =       7,
    Deaths               =       3,
}

-- THE ENEMIES, for the one column whose rows are not group members:
-- EnemyDamageTaken, which modules/Targets.lua walks to build a damage dealer's
-- Targets section (test-sim 2026-12-09, TS-5). Non-person data: Magisters'
-- Terrace's own encounters (wago.tools JournalEncounter, 12.0.5.67823), the
-- dungeon the simulator's `dungeon` scenario enters. The creature ids are
-- invented, as the simulator's are; nothing resolves them. `share` is the part
-- of each member's damage that enemy took, so the three sum to the member's
-- Damage Done row.
local PREVIEW_ENEMIES = {
    { creatureID = 299101, name = "Arcanotron Custos", share = 0.5 },
    { creatureID = 299102, name = "Seranel Sunlash",   share = 0.3 },
    { creatureID = 299103, name = "Gemellus",          share = 0.2 },
}

-- OVERALL IS THE SAME GROUP OVER A LONGER RUN (test-sim 2026-12-14, TS-26). Test mode's Overall was a
-- copy of Current, so Insights' Overall cards repeated the segment's and an Overall window drew
-- Current's numbers. Overall now answers the same rows, ranks and people at OVERALL_FACTOR times each
-- total (a count included, deaths excepted: their recap ids are the drill-down's) over OVERALL_FACTOR
-- times the length, so every rate, and so every DPS card, matches Current's.
local TEST_LENGTH, OVERALL_FACTOR = 212, 3

--- The test segment's length in seconds: TEST_LENGTH for Current, OVERALL_FACTOR times it for
--- Overall. modules/Provider.lua's GetSessionDuration answers it under test mode.
--- @param sessionType number
--- @return number
function Aggregator.TestDuration(a, b)
    local sessionType = a
    if a == Aggregator then sessionType = b end
    if sessionType == NS.Constants.SESSION_TYPE.Overall then return TEST_LENGTH * OVERALL_FACTOR end
    return TEST_LENGTH
end

--- How many times Current's totals a session type's test column carries.
local function factorOf(sessionType)
    return sessionType == NS.Constants.SESSION_TYPE.Overall and OVERALL_FACTOR or 1
end

--- One member's test total for one stat: the role-shaped falloff TestColumn draws.
local function memberTotal(index, member, statKey, top)
    local shape = ROLE_SHAPE[member.role] or ROLE_SHAPE.DAMAGER
    local total = math.floor(top * (1 - (index - 1) * 0.085) * (shape[statKey] or 1))
    if total < 0 then total = 0 end
    return total
end

--- The EnemyDamageTaken column: one source per enemy, a creature id and no GUID,
--- in the provider's shape.
local function enemyColumn(factor)
    -- Summed in plain locals and only written to the rows: tests/test_compat.lua's
    -- arithmetic scan reads every loaded file, and these numbers are all this file's own.
    local top, sum, most = PREVIEW_SCALE.DamageDone, 0, 0
    factor = factor or 1
    local column = { stat = "EnemyDamageTaken", sources = {} }
    for _, enemy in ipairs(PREVIEW_ENEMIES) do
        local total = 0
        for index, member in ipairs(PREVIEW_MEMBERS) do
            total = total + math.floor(memberTotal(index, member, "DamageDone", top) * enemy.share)
        end
        local rate = math.floor(total / 300)
        total = total * factor
        column.sources[#column.sources + 1] = {
            creatureID        = enemy.creatureID,
            name              = enemy.name,
            totalAmount       = total,
            amountPerSecond   = rate,
            classification    = "elite",
            sourceDisplayType = NS.Constants.SOURCE_DISPLAY_TYPE and NS.Constants.SOURCE_DISPLAY_TYPE.Enemy,
        }
        sum = sum + total
        if total > most then most = total end
    end
    column.totalAmount, column.maxAmount = sum, most
    return column
end

--- One enemy's breakdown: one spell per member who hit it, each naming its
--- caster in combatSpellDetails.unitName, as the live client's does.
local function enemyDetail(creatureID)
    local enemy
    for _, e in ipairs(PREVIEW_ENEMIES) do
        if e.creatureID == creatureID then enemy = e end
    end
    if not enemy then return nil end
    local top, spells, total = PREVIEW_SCALE.DamageDone, {}, 0
    for index, member in ipairs(PREVIEW_MEMBERS) do
        local amount = math.floor(memberTotal(index, member, "DamageDone", top) * enemy.share)
        if amount > 0 then
            total = total + amount
            spells[#spells + 1] = {
                spellID            = PREVIEW_SPELLS[(index - 1) % #PREVIEW_SPELLS + 1].id,
                totalAmount        = amount,
                amountPerSecond    = math.floor(amount / 300),
                combatSpellDetails = { unitName = member.name },
            }
        end
    end
    if #spells == 0 then return nil end
    return { combatSpells = spells, maxAmount = spells[1].totalAmount, totalAmount = total }
end

--- The test roster's pets, in the shape modules/Roster.lua's live pet map has.
--- @return table  { [petGuid] = ownerGuid }
function Aggregator.TestPets()
    if not PET_INDEX then return {} end
    return { [petGuid(PET_INDEX)] = memberGuid(PET_INDEX) }
end

--- The test GROUP, in exactly the shape modules/Roster.lua builds.
---
--- The unit API is a data source too, and mocking only the meter would have left
--- the roster filter dropping every test row as "not in your group" — which is
--- the live behavior, correctly applied to invented data, and useless. So both
--- sources are mocked and everything between them is the live path.
---
--- @return table  array of { guid, unit, name, classFilename, role, isPlayer }
function Aggregator.TestGroup()
    local group = {}
    for index, member in ipairs(PREVIEW_MEMBERS) do
        group[index] = {
            guid          = string.format("Player-9999-TEST%04d", index),
            unit          = (index == 1) and "player" or ("party" .. (index - 1)),
            name          = member.name,
            classFilename = member.class,
            role          = member.role,
            isPlayer      = (index == LOCAL_INDEX),
        }
    end
    return group
end

--- One test COLUMN, in exactly the shape modules/Provider.lua returns.
---
--- This is where test mode now lives. It used to be a whole parallel result
--- table handed to the renderer (BuildTestRows), which made test mode and normal
--- mode two code paths that looked alike and diverged at every seam nobody
--- thought to duplicate. Substituting the PROVIDER's output instead means the
--- aggregator, the sorter, the row pool, the tooltip and the drill-down are all
--- the live code, reading numbers that happen to be invented.
---
--- The GUIDs are `Player-…` shaped rather than `Test-N`: modules/Roster.lua's
--- membership filter and modules/Row.lua's realm strip both key off that prefix,
--- and a test grid that skipped them would be testing a layout the live path
--- never produces.
---
--- @param sessionType number
--- @param statKey string
--- @return table  a provider column
function Aggregator.TestColumn(a, b, c)
    local sessionType, statKey = a, b
    if a == Aggregator then sessionType, statKey = b, c end
    local factor = factorOf(sessionType)
    if statKey == "EnemyDamageTaken" then return enemyColumn(factor) end

    local top = PREVIEW_SCALE[statKey or ""] or 8
    local column = { stat = statKey, maxAmount = top * factor, totalAmount = top * 6 * factor, sources = {} }

    for index, member in ipairs(PREVIEW_MEMBERS) do
        local shape = ROLE_SHAPE[member.role] or ROLE_SHAPE.DAMAGER
        local total = math.floor(top * (1 - (index - 1) * 0.085) * (shape[statKey] or 1))
        if total < 0 then total = 0 end

        -- DEATHS EMITS ONE SOURCE PER DEATH, because that is what the client
        -- does — see the catalog note in core/Constants.lua. Emitting one per
        -- member made every preview player die exactly once, and a list of
        -- length one is the length at which every ordering bug hides. `total`
        -- is already the role-shaped figure, so it doubles as how many times
        -- this member died.
        if statKey == "Deaths" then
            local deaths = total
            if deaths < 1 then deaths = 1 end
            for n = deaths, 1, -1 do
                column.sources[#column.sources + 1] = {
                    guid            = string.format("Player-9999-TEST%04d", index),
                    name            = member.name,
                    classFilename   = member.class,
                    specIconID      = member.spec,
                    isLocalPlayer   = (index == LOCAL_INDEX),
                    totalAmount     = 0,
                    -- Newest first, so the ids descend exactly as the live
                    -- client's do.
                    deathRecapID    = 100 + index * 10 + n,
                }
            end
        else
            column.sources[#column.sources + 1] = {
                guid            = string.format("Player-9999-TEST%04d", index),
                name            = member.name,
                classFilename   = member.class,
                specIconID      = member.spec,
                isLocalPlayer   = (index == LOCAL_INDEX),
                totalAmount     = total * factor,
                amountPerSecond = math.floor(total / 300),
            }
            if index == PET_INDEX and statKey == "DamageDone" then
                local petTotal = math.floor(total * PET_SHARE)
                column.sources[#column.sources + 1] = {
                    guid            = petGuid(index),
                    name            = member.pet,
                    isLocalPlayer   = false,
                    totalAmount     = petTotal * factor,
                    amountPerSecond = math.floor(petTotal / 300),
                }
            end
        end
    end

    return column
end

-- The largest recap id TestColumn can draw: `100 + index * 10 + n` with n
-- under 10. The death clock counts back from it.
local NEWEST_RECAP_ID = 100 + PREVIEW_SIZE * 10 + 9

-- The anchor when test mode was turned on without SetTestMode (a case that sets
-- the flag directly): read once, then kept, so one id keeps one timestamp.
local fallbackAnchor
local function clockAnchor()
    if fallbackAnchor == nil then fallbackAnchor = (_G.time and _G.time()) or 0 end
    return fallbackAnchor
end

--- The death recap behind one preview death, in the client's own shape.
---
--- Test mode substitutes the DATA SOURCE and nothing else — that is the whole
--- reason the mock lives at the one function that talks to the client. Without
--- this, a preview death list is a column of dashes and every tooltip in it is
--- empty, which is precisely the "two code paths that look alike and behave
--- differently at every seam nobody duplicated" failure modules/Provider.lua's
--- header describes.
---
--- Deterministic, like every other preview: the same id gives the same recap on
--- every run, so a screenshot of the preview is reproducible.
---
--- @param recapID number  a preview id, `100 + index * 10 + n`
--- @return table|nil  { events = newest first, maxHealth }
function Aggregator.TestRecap(a, b)
    local recapID = a
    if a == Aggregator then recapID = b end
    if type(recapID) ~= "number" or recapID < 100 then return nil end

    local maxHealth = 700000
    -- Wall-clock, spread so two deaths never share a timestamp: the drill-down
    -- labels its rows with these and identical labels would read as a bug.
    --
    -- COUNTED BACK FROM NOW (test-sim 2026-12-09, TS-6). The anchor is the time
    -- test mode started (core/State.lua's SetTestMode), so Death timestamps on
    -- *ago* reads each death under an hour ago; the spacing, which is what a
    -- sign-off compares, stays fixed: the newest id is the most recent death,
    -- 30 s apart. A fixed epoch read every death a hundred thousand minutes ago.
    local anchor = (NS.State and NS.State.testModeSince) or clockAnchor()
    local died = anchor - (NEWEST_RECAP_ID - recapID) * 30

    local events, hp = {}, maxHealth
    for i = 1, #PREVIEW_SPELLS do
        local spell = PREVIEW_SPELLS[i]
        local amount = math.floor(maxHealth * (0.30 - (i - 1) * 0.04))
        if amount < 1000 then amount = 1000 end
        -- Built oldest-first so health falls, then reversed: the client returns
        -- newest first, and a fixture that did not would let a bug in the
        -- reversal pass unnoticed.
        events[#events + 1] = {
            spellId    = spell.id,
            spellName  = spell.name,
            sourceName = (i % 3 == 0) and nil or "Preview Trash",
            hideCaster = (i % 3 == 0) or nil,
            amount     = amount,
            currentHP  = hp,
            event      = "SPELL_DAMAGE",
            timestamp  = died - (#PREVIEW_SPELLS - i) * 4.7,
        }
        hp = hp - amount
        if hp < 0 then
            events[#events].overkill = -hp
            hp = 0
        end
    end

    local newestFirst = {}
    for i = #events, 1, -1 do newestFirst[#newestFirst + 1] = events[i] end
    return { events = newestFirst, maxHealth = maxHealth }
end

--- The spell breakdown behind one test row, in the provider's own shape.
---
--- modules/Tooltip.lua and modules/DrillDown.lua ask this BEFORE the provider
--- whenever test mode is on. Without it, hovering a test row reached
--- Provider.GetSourceDetail with a `Test-N` guid, got nil — correctly, there is
--- no such source — and drew "No data yet", which reads as a broken tooltip
--- rather than as placeholder data.
---
--- Deterministic, like every other number in this section, and derived from the
--- row's own guid so the same row always shows the same breakdown.
---
--- @param guid string|nil    a `Test-N` guid
--- @param statKey string|nil
--- @param creatureID number|nil  an enemy's, for EnemyDamageTaken
--- @return table|nil  { combatSpells, maxAmount, totalAmount }
function Aggregator.TestSourceDetail(a, b, c, d)
    local guid, statKey, creatureID = a, b, c
    if a == Aggregator then guid, statKey, creatureID = b, c, d end
    if statKey == "EnemyDamageTaken" then return enemyDetail(creatureID) end
    if type(guid) ~= "string" then return nil end

    local index = tonumber(guid:match("^Player%-9999%-TEST(%d+)$"))
    local share = 1
    if index == nil then
        index, share = tonumber(guid:match("^Pet%-0%-9999%-TEST(%d+)$")), PET_SHARE
    end
    if index == nil then return nil end

    local top = PREVIEW_SCALE[statKey or ""] or 8
    local scaled = math.floor(top * (1 - (index - 1) * 0.085) * share)
    if scaled < 1 then scaled = 1 end

    local spells, total = {}, 0
    for i, spell in ipairs(PREVIEW_SPELLS) do
        local amount = math.floor(scaled * (1 - (i - 1) * 0.14))
        if amount < 1 then amount = 1 end
        total = total + amount
        spells[i] = {
            spellID     = spell.id,
            totalAmount = amount,
            -- THE RATE IS NOT OPTIONAL, and its absence is what a live capture
            -- caught: the preview breakdown drew bars with no numbers on them
            -- while the same view against the meter drew both. The bar comes off
            -- the total; the TEXT, on a rate stat, comes off the rate --
            -- `leftSlot` ships as `smart`, and modules/Row.lua's `smart` answers
            -- the per-second figure on a stat that has one, with no fallback to
            -- the total. A spell carrying only `totalAmount` renders an empty
            -- cell. This is the identical defect
            -- modules/Aggregator_Identity.lua's header records for the
            -- correlated columns, reaching the screen a second time through the
            -- fixture instead of through the join.
            --
            -- SET ON EVERY STAT, counting ones included, and divided by the same
            -- notional 300-second fight `TestColumn` uses for a preview SOURCE
            -- so a breakdown cannot disagree with the row it opened from.
            -- Whether a per-second figure is ever DRAWN is `isRate`'s business
            -- (core/Constants.lua) and modules/Row.lua refuses one on a counting
            -- stat whatever the cell holds -- which is exactly why the fixture
            -- does not try to decide it here.
            amountPerSecond = math.floor(amount / 300),
            isAvoidable = (statKey == "AvoidableDamageTaken") and (i % 2 == 1) or nil,
            isDeadly    = (statKey == "AvoidableDamageTaken") and (i == 1) or nil,
        }
    end

    return { combatSpells = spells, maxAmount = spells[1].totalAmount, totalAmount = total }
end
