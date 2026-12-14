-- tests/test_aggregator_preview.lua — modules/Aggregator_Preview.lua: the grid
-- with nobody in the group.
--
-- Peeled out of tests/test_aggregator.lua behind the module it mirrors. The
-- build pipeline stays there, the restricted build is in
-- tests/test_aggregator_identity.lua, ordering in tests/test_aggregator_sort.lua.
--
-- The one thing every case here is about: test mode substitutes the DATA, at
-- modules/Provider.lua, and NOT the render path. That is the whole design. A
-- separate preview result table built by a separate function is what shipped
-- once, and the two modes then diverged at every seam nobody thought to
-- duplicate — the tooltip found no source, the drill-down opened on nothing, and
-- every fix had to be applied twice. So the cases below assert what the preview
-- reaches (the live code) and what it must never reach (the meter API), and that
-- what it invents is deterministic, because a jittering grid cannot be laid out
-- against.
--
-- The fixtures are copies of tests/test_aggregator.lua's, small enough that a
-- duplicate is cheaper to read than a shared file to find.

local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue

local CURRENT = 1   -- Enum.DamageMeterSessionType.Current

local ALPHA = "Player-1-0000000A"
local BETA  = "Player-1-0000000B"
local GAMMA = "Player-1-0000000C"

local GROUP = {
    { guid = ALPHA, name = "Alpha", class = "PALADIN", role = "TANK"    },
    { guid = BETA,  name = "Beta",  class = "PRIEST",  role = "HEALER"  },
    { guid = GAMMA, name = "Gamma", class = "ROGUE",   role = "DAMAGER" },
}

--- A window config shaped exactly like a stored one, but small enough that a
--- case names only what it is about.
local function makeWindow(opts)
    opts = opts or {}
    local columns = {}
    for _, key in ipairs(opts.columns or { "DamageDone" }) do
        columns[#columns + 1] = { stat = key, width = 80, showBar = true }
    end
    return {
        id      = opts.id or 1,
        name    = "Test",
        columns = columns,
        rows    = opts.rows or {},
        data    = {
            sessionType = CURRENT,
            sortMode    = opts.sortMode or "provider",
            sortColumn  = opts.sortColumn,
        },
    }
end

--- A loaded instance with the standard three-player group.
local function loaded(opts)
    opts = opts or {}
    local inst = T.load()
    inst.mocks.setGroup(opts.group or GROUP)
    inst.NS.Roster.Refresh()
    return inst
end

-- ---------------------------------------------------------------------------
-- Preview
-- ---------------------------------------------------------------------------

test("Test mode substitutes the DATA, and the render path stays one path", function()
    -- It used to hand the renderer a whole separate result table built by a
    -- separate function, and the two modes then diverged at every seam nobody
    -- thought to duplicate: the tooltip found no source and said "No data yet",
    -- the drill-down opened on nothing, and every fix had to be applied twice.
    -- Substituting modules/Provider.lua's output instead means everything
    -- downstream is the live code reading invented numbers.
    -- red under: a `if testMode then BuildTestRows()` branch in the renderer.
    local inst = loaded()
    inst.NS.State.SetTestMode(true)

    local result = inst.NS.Aggregator.Build(makeWindow{ columns = { "DamageDone" } })
    assertTrue(#result > 1, "test mode must produce a full grid through Build")
    assertTrue(result[1].values.DamageDone ~= nil, "shaped exactly like live rows")
    assertTrue(result[1].name ~= nil)
end)

test("A test row's tooltip finds a breakdown, because it goes to the provider", function()
    -- The seam that was broken for a release. The tooltip asks the provider; the
    -- provider is what test mode replaces; so the tooltip needs no idea which
    -- mode it is in.
    local inst = loaded()
    inst.NS.State.SetTestMode(true)

    local result = inst.NS.Aggregator.Build(makeWindow{ columns = { "DamageDone" } })
    local detail = inst.NS.Provider.GetSourceDetail(CURRENT, "DamageDone", result[1].guid)
    assertTrue(type(detail) == "table", "a test row must have a spell breakdown")
    assertTrue(#detail.combatSpells > 0)
end)

test("Test mode reaches no meter API at all", function()
    -- The substitution is at the provider, so nothing behind it is ever asked.
    local inst = loaded()
    inst.NS.State.SetTestMode(true)
    inst.mocks.resetMeterCalls()

    inst.NS.Aggregator.Build(makeWindow{ columns = { "DamageDone", "Deaths" } })
    for name, count in pairs(inst.mocks.__meter.calls) do
        assertEqual(count, 0, "test mode called " .. name)
    end
end)

test("Test data is deterministic — a jittering grid cannot be laid out against", function()
    local inst = loaded()
    inst.NS.State.SetTestMode(true)
    local window = makeWindow{ columns = { "DamageDone" } }

    local first  = inst.NS.Aggregator.Build(window)
    local second = inst.NS.Aggregator.Build(window)
    assertEqual(#first, #second)
    for i = 1, #first do
        assertEqual(first[i].values.DamageDone.total, second[i].values.DamageDone.total)
    end
end)

test("Test mode produces a player with several deaths to drill into", function()
    -- The preview is how the drill-down is looked at without dying repeatedly in
    -- a dungeon. One death per member exercises the list at length 1 only, which
    -- is the length at which every ordering bug hides.
    -- red under: TestColumn emitting one Deaths source per member.
    local inst = T.load()
    inst.NS.State.testMode = true
    local rows = inst.NS.Aggregator.Build(makeWindow{ columns = { "Deaths" } })

    local most = 0
    for _, row in ipairs(rows) do
        local n = row.deaths and #row.deaths or 0
        if n > most then most = n end
        if row.deaths then
            assertEqual(n, row.values.Deaths.total, "preview count and list disagree")
        end
    end
    assertTrue(most > 1, "no preview player has more than one death")
end)

-- ---------------------------------------------------------------------------
-- The preview BREAKDOWN, and the figure it was missing
-- ---------------------------------------------------------------------------
--
-- Test mode drew a drill-down with bars and no numbers on them, while the same
-- view against the live meter drew both. The bar comes off `total`; the TEXT, on
-- a rate stat, comes off the RATE -- `leftSlot` ships as `smart`, and
-- modules/Row.lua's `smart` answers the per-second figure on a stat that has one
-- and the total on every other, with no fallback in either direction. So a
-- preview spell carrying only `totalAmount` renders a bar and an empty cell.
--
-- This is the same defect modules/Aggregator_Identity.lua's header already
-- records for the correlated columns ("a cell carrying only the total draws its
-- bar and renders no text at all"), arriving a second time through the preview
-- fixture. `Aggregator.TestColumn` had always set `amountPerSecond` on a preview
-- SOURCE; `Aggregator.TestSourceDetail` never set it on a preview SPELL.

test("Preview: a breakdown spell carries a RATE, not just a total", function()
    -- red under: the fixture that shipped -- bars, no numbers, in test mode only.
    local inst = T.load()
    local detail = inst.NS.Aggregator.TestSourceDetail("Player-9999-TEST0001", "DamageDone")

    assertTrue(detail ~= nil, "the preview breakdown must exist")
    assertTrue(#detail.combatSpells > 0, "and carry spells")
    for i = 1, #detail.combatSpells do
        local spell = detail.combatSpells[i]
        assertTrue(spell.totalAmount ~= nil, "spell " .. i .. " has no total")
        assertTrue(spell.amountPerSecond ~= nil,
            "spell " .. i .. " has no amountPerSecond, so its cell renders no text")
    end
end)

test("Preview: the breakdown's rate uses the same clock as the preview grid", function()
    -- `TestColumn` divides a source's total by a notional 300-second fight. A
    -- spell breakdown that used a different divisor would sum to a rate that
    -- disagreed with the row it drilled into -- invented data, but not
    -- self-contradicting data.
    local inst = T.load()
    local detail = inst.NS.Aggregator.TestSourceDetail("Player-9999-TEST0001", "DamageDone")
    local first = detail.combatSpells[1]
    assertEqual(first.amountPerSecond, math.floor(first.totalAmount / 300))
end)

test("Preview: a COUNTING stat's breakdown carries a rate too, and Row hides it", function()
    -- The fixture does not get to decide which stats have rates. `isRate` is a
    -- property of the STAT (core/Constants.lua) and modules/Row.lua refuses a
    -- per-second figure on a counting stat whatever the cell holds -- so the
    -- fixture stays uniform and the render path stays the one thing that decides.
    local inst = T.load()
    local detail = inst.NS.Aggregator.TestSourceDetail("Player-9999-TEST0001", "Interrupts")
    assertTrue(detail.combatSpells[1].amountPerSecond ~= nil)
end)

-- ---------------------------------------------------------------------------
-- The sample characters (AD-87-MM, LibKa0s#87, preview-mode's naming convention)
-- ---------------------------------------------------------------------------
--
-- Test mode's people are the collection's shared sample characters, LibKa0s-Sim-1.0's
-- `Sample("retail")`, first and in their order, then five of the library's crowd (`SampleCrowd`;
-- tests/test_sample_names.lua holds which five, and the library-absent grid, FB2-MM-01). Every one
-- follows the convention: one capitalized word of 2 to 12 letters starting `Sample` or `Mock`.
-- They used to be `Ka0stank`, `Ka0smage` and the rest, names that read as the author's own characters.

test("Preview: test mode's first five are LibKa0s-Sim's shared sample characters, in order", function()
    -- red under: the old Ka0s-named roster, or a host copy that drifted from the library's rows.
    local inst = T.load()
    local Sim = inst.mocks.LibStub("LibKa0s-Sim-1.0", true)
    assertTrue(Sim and type(Sim.Sample) == "function", "the premise: the library ships Sample")
    local shared = Sim.Sample("retail")
    local group = inst.NS.Aggregator.TestGroup()
    for i, row in ipairs(shared) do
        -- A cross-realm row carries the library's fullName (TS-10); the person is the same.
        assertTrue(group[i].name == row.name or group[i].name == row.fullName, "member " .. i .. "'s name: "
            .. group[i].name)
        assertEqual(group[i].classFilename, row.classFile, "member " .. i .. "'s class")
        assertEqual(group[i].role, row.role, "member " .. i .. "'s role")
    end
end)

test("Preview: every test-mode name follows the sample convention", function()
    local inst = T.load()
    local group = inst.NS.Aggregator.TestGroup()
    assertEqual(#group, 10, "ten rows, so a column can be laid out against a full grid")
    local seen = {}
    for _, m in ipairs(group) do
        -- A cross-realm row is `Name-Realm` (TS-10), its realm the library's own sample realm.
        local name, realm = m.name:match("^([^-]+)%-?(.*)$")
        assertTrue(name:match("^Sample%l*$") or name:match("^Mock%l*$"),
            "starts Sample or Mock, one word: " .. name)
        assertTrue(#name >= 2 and #name <= 12, "2 to 12 letters: " .. name)
        assertTrue(realm == "" or realm:match("^Sample%l*$") or realm:match("^Mock%l*$"), "a sample realm: " .. m.name)
        assertTrue(not seen[name], "names are unique: " .. name)
        seen[name] = true
    end
end)

test("Preview: the test column draws the same people as the test group", function()
    local inst = T.load()
    local column = inst.NS.Aggregator.TestColumn(1, "DamageDone")
    local group = inst.NS.Aggregator.TestGroup()
    local people = {}
    -- The Hunter's pet (TS-9) is a source too, and not a member.
    for _, src in ipairs(column.sources) do
        if not src.guid:match("^Pet%-") then people[#people + 1] = src end
    end
    assertEqual(#people, #group, "one source per member")
    for i, src in ipairs(people) do
        assertEqual(src.name, group[i].name, "source " .. i)
    end
end)

-- ---------------------------------------------------------------------------
-- Fidelity (test-sim 2026-12-09, TS-4): no field the display stopped reading
-- ---------------------------------------------------------------------------

test("Preview: a breakdown spell carries the provider's fields and no others", function()
    -- The tooltip and the drill-down name and draw a spell off its spellID through
    -- Compat.GetSpellInfo; nothing reads a `name` or a `spellIcon` on a spell, and the live
    -- provider's breakdown carries neither (preview-mode, Kept current, Fidelity).
    -- red under: the fixture that wrote `name` and `spellIcon` on every spell.
    local inst = T.load()
    local allowed = { spellID = true, totalAmount = true, amountPerSecond = true }
    for _, stat in ipairs({ "DamageDone", "AvoidableDamageTaken" }) do
        local detail = inst.NS.Aggregator.TestSourceDetail("Player-9999-TEST0001", stat)
        for i, spell in ipairs(detail.combatSpells) do
            for key in pairs(spell) do
                local ok = allowed[key] or (stat == "AvoidableDamageTaken" and (key == "isAvoidable" or key == "isDeadly"))
                assertTrue(ok, ("%s spell %d carries %s, which no renderer reads"):format(stat, i, key))
            end
        end
    end
end)

test("Preview: a test recap names its spells as the client does", function()
    -- A live recap carries the client's own spell names; spell 348 is Immolate
    -- (wago.tools SpellName, 12.0.5.67823).
    -- red under: the `Immolation` literal.
    local inst = T.load()
    local recap = inst.NS.Aggregator.TestRecap(111)
    local names = {}
    for _, e in ipairs(recap.events) do names[e.spellId] = e.spellName end
    assertEqual(names[348], "Immolate")
end)

-- ---------------------------------------------------------------------------
-- The Targets section (test-sim 2026-12-09, TS-5)
-- ---------------------------------------------------------------------------

test("Preview: under test mode a damage dealer's Targets section lists the enemies", function()
    -- modules/Targets.lua builds the section from the EnemyDamageTaken column: one source per
    -- enemy, whose breakdown names each caster in combatSpellDetails.unitName. Test mode answered
    -- the ten player rows there and spells with no caster, so the section never drew.
    -- red under: a TestColumn that answers player rows for EnemyDamageTaken.
    local inst = T.load()
    local NS = inst.NS
    NS.State.testMode = true
    NS.Targets.Invalidate()
    local enemies = NS.Aggregator.TestColumn(1, "EnemyDamageTaken").sources
    assertTrue(#enemies >= 3, "three enemies")
    for _, e in ipairs(enemies) do
        assertTrue(e.guid == nil and type(e.creatureID) == "number", "an enemy row carries a creature id and no GUID")
        assertEqual(e.sourceDisplayType, NS.Constants.SOURCE_DISPLAY_TYPE.Enemy)
    end
    local dealer = NS.Aggregator.TestGroup()[1]
    local list = NS.Targets.ForPlayer(makeWindow(), dealer.name)
    assertTrue(type(list) == "table" and #list == #enemies, "the dealer's Targets section is empty")
    for i = 2, #list do assertTrue(list[i - 1].total >= list[i].total, "not ordered biggest first") end
    NS.State.testMode = false
end)

-- ---------------------------------------------------------------------------
-- The death clock (test-sim 2026-12-09, TS-6)
-- ---------------------------------------------------------------------------

test("Preview: a test death reads under an hour ago", function()
    -- Death timestamps on *ago* counts from time(). Test recaps were stamped at a fixed
    -- August 2026 epoch, so every test death read a hundred thousand minutes ago and more each day.
    -- red under: the fixed 1787380000 epoch.
    local inst = T.load()
    local NS = inst.NS
    NS.State.SetTestMode(true)
    for _, id in ipairs({ 111, 153, 203 }) do
        local newest = NS.Aggregator.TestRecap(id).events[1]
        local label = NS.Format.DeathTime(newest.timestamp, "ago")
        local n, unit = tostring(label):match("^(%d+)([sm]) ago$")
        assertTrue(n ~= nil, "recap " .. id .. " reads " .. tostring(label))
        assertTrue(unit == "s" or tonumber(n) < 60, "recap " .. id .. " reads " .. label)
    end
    local a, b = NS.Aggregator.TestRecap(111), NS.Aggregator.TestRecap(111)
    assertEqual(a.events[1].timestamp, b.events[1].timestamp, "one test-mode session stamps one id once")
    NS.State.SetTestMode(false)
end)

-- ---------------------------------------------------------------------------
-- The self pin (test-sim 2026-12-09, TS-8)
-- ---------------------------------------------------------------------------

test("Preview: with Maximum rows 5 the local player is pinned into the last slot", function()
    -- The local player was row 3, so only a cap below 3 showed Always show yourself at work in
    -- test mode. As the last of the ten, any cap below ten shows the pin.
    -- red under: `isLocalPlayer = (index == 3)`.
    local inst = loaded()
    inst.NS.State.SetTestMode(true)
    local rows = inst.NS.Aggregator.Build(makeWindow{ columns = { "DamageDone" },
        rows = { maxRows = 5, alwaysShowSelf = true } })
    assertEqual(#rows, 5, "the cap")
    assertTrue(rows[5].isLocalPlayer, "the local player is not pinned into the last slot")
    for i = 1, 4 do assertTrue(not rows[i].isLocalPlayer, "row " .. i .. " is the local player") end
    local group = inst.NS.Aggregator.TestGroup()
    assertTrue(group[#group].isPlayer, "the test group's local player is not its last member")
    inst.NS.State.SetTestMode(false)
end)

-- ---------------------------------------------------------------------------
-- A pet in test mode (test-sim 2026-12-09, TS-9)
-- ---------------------------------------------------------------------------

test("Preview: Merge pets folds the test pet into its Hunter", function()
    -- Test mode drew no pet, so Merge pets changed nothing on a test grid. The protagonist
    -- Hunter's pet (Sim.Sample's `pet`) is now its own source, owned through the test roster.
    -- red under: a test column with no pet source.
    local inst = loaded()
    local NS = inst.NS
    NS.State.SetTestMode(true)
    local hunter = NS.Aggregator.TestGroup()[1]
    assertEqual(hunter.classFilename, "HUNTER", "the premise: the first protagonist is the Hunter")
    local window = makeWindow{ columns = { "DamageDone" }, sortMode = "value", sortColumn = "DamageDone" }

    NS.SetByPath("data.mergePets", false)
    local split = NS.Aggregator.Build(window)
    local pet, owner
    for _, row in ipairs(split) do
        if row.isPet then pet = row end
        if row.guid == hunter.guid then owner = row end
    end
    assertTrue(pet ~= nil, "no pet row with Merge pets off")
    assertEqual(pet.ownerGuid, hunter.guid, "the pet row is not the Hunter's")
    assertTrue(pet.values.DamageDone.total > 0, "the pet dealt nothing")

    NS.SetByPath("data.mergePets", true)
    local merged = NS.Aggregator.Build(window)
    for _, row in ipairs(merged) do assertTrue(not row.isPet, "a pet row with Merge pets on") end
    local folded
    for _, row in ipairs(merged) do if row.guid == hunter.guid then folded = row end end
    assertEqual(folded.values.DamageDone.total, owner.values.DamageDone.total + pet.values.DamageDone.total,
        "the Hunter's merged cell is not its own plus its pet's")
    NS.State.SetTestMode(false)
end)

-- ---------------------------------------------------------------------------
-- A cross-realm row (test-sim 2026-12-09, TS-10)
-- ---------------------------------------------------------------------------

test("Preview: a Mockrealm row reaches the grid with its realm and draws without it", function()
    -- The live meter names a cross-realm player "Name-Realm" and the name cell strips the realm.
    -- Test mode drew every bare `name`, so the strip never ran on a test grid.
    -- red under: a TestColumn that answers the bare `name` for a Mockrealm person.
    local inst = loaded()
    local NS = inst.NS
    NS.State.SetTestMode(true)
    local rows = NS.Aggregator.Build(makeWindow{ columns = { "DamageDone" } })
    local cross
    for _, row in ipairs(rows) do
        if not row.isPet and tostring(row.name):find("-Mockrealm", 1, true) then cross = row end
    end
    assertTrue(cross ~= nil, "no test row carries a Mockrealm name")
    local window = NS.Window.New(NS.Database.GetWindows()[1])
    local cell = NS.Row.New(window)
    cell:ApplyLayout(window.layout)
    cell:Update(cross, 1)
    assertEqual(cell.nameCell.left:GetText(), (tostring(cross.name):match("^([^-]+)")),
        "the name cell did not strip the realm")
    NS.State.SetTestMode(false)
end)

-- ---------------------------------------------------------------------------
-- The segment picker (test-sim 2026-12-09, TS-13)
-- ---------------------------------------------------------------------------

test("Preview: test mode's segment list is empty, so the picker offers Current and Overall only", function()
    -- The provider answered the real client's stored fights under test mode, and every pick drew
    -- the same test grid while pinning a real segment.
    -- red under: a GetAvailableSessions with no test-mode branch.
    local inst = loaded()
    local NS = inst.NS
    inst.mocks.setAvailableSessions({ { sessionID = 7, name = "Real fight", durationSeconds = 30 } })
    assertEqual(#NS.Provider.GetAvailableSessions(), 1, "the premise: the client holds a stored fight")
    NS.State.SetTestMode(true)
    assertEqual(#NS.Provider.GetAvailableSessions(), 0, "test mode listed the real client's fights")
    NS.State.SetTestMode(false)
    assertEqual(#NS.Provider.GetAvailableSessions(), 1, "the real list returns with test mode off")
end)

test("Preview: Overall is the same group over a longer run", function()
    -- test-sim 2026-12-14, TS-26: test mode's Overall was a copy of Current, so Insights' Overall
    -- cards repeated the segment's. Now the same rows at three times each total over three times the
    -- length: the grid looks the same, the rates match, the totals and the length grow.
    -- red under: a TestColumn that ignores the session type, or a 212 s answer for every type.
    local inst = loaded()
    local NS = inst.NS
    local ST = NS.Constants.SESSION_TYPE
    NS.State.SetTestMode(true)
    local P = NS.Provider
    assertEqual(P.GetSessionDuration(ST.Current), 212)
    assertEqual(P.GetSessionDuration(ST.Overall), 636, "Overall's length is Current's")
    for _, key in ipairs({ "DamageDone", "HealingDone", "Interrupts", "EnemyDamageTaken" }) do
        local c, o = P.GetColumn(ST.Current, key), P.GetColumn(ST.Overall, key)
        assertEqual(#o.sources, #c.sources, key .. ": Overall has other rows")
        assertEqual(o.totalAmount, 3 * c.totalAmount, key .. ": Overall's total is Current's")
        for i, src in ipairs(c.sources) do
            assertEqual(o.sources[i].guid, src.guid, key .. ": row " .. i .. " is someone else")
            assertEqual(o.sources[i].totalAmount, 3 * src.totalAmount, key .. ": row " .. i .. "'s total")
            assertEqual(o.sources[i].amountPerSecond, src.amountPerSecond, key .. ": row " .. i .. "'s rate moved")
        end
    end
    local cd, od = P.GetColumn(ST.Current, "Deaths"), P.GetColumn(ST.Overall, "Deaths")
    assertEqual(#od.sources, #cd.sources, "Overall's deaths are not the test group's")
    local model = NS.Insights.Build(ST.Current, nil)
    assertEqual(model.cards.length, 212)
    assertEqual(model.overall.length, 636, "Insights' Overall length repeats the segment's")
    assertTrue(math.abs(model.overall.dps - model.cards.dps) <= 1e-6 * model.cards.dps,
        "Overall's DPS card is not the segment's rate")
    NS.State.SetTestMode(false)
end)
