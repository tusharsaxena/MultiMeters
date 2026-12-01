-- tests/test_surface_parity.lua — the LibKa0s-absent Options stub carries the whole live surface.
--
-- settings/OptionsSetup.lua has two arms. Above the fork it builds a descriptor and hands it to
-- `lib:New(...)`; below it, for the install where `libs/LibKa0s` is missing, it hand-writes a table
-- that stands in for what `New` would have returned. That second table is a second implementation
-- of somebody else's surface, so it drifts the moment the library grows a member a page file starts
-- calling: the live path stays green and the degraded path raises in exactly the install the stub
-- exists for. Nine addons in this collection carry one of these arms, and the survey that produced
-- CX02 found the drift had already happened in a sibling — a stub missing `SetRenderer` outright,
-- with every suite in that repo green.
--
-- WHAT THIS ADDS THAT tests/test_degraded.lua DOES NOT. That suite's "the options stub publishes
-- every Helpers member the page files touch" case greps `H.Foo(` out of `settings/*.lua` and checks
-- the stub answers each one. That is a check against the addon's CALL SITES, and it is the right
-- shape for what it covers — but it can only see members this addon already calls. A member the
-- library publishes and the pages have not adopted yet is invisible to it, which means the day a
-- page starts calling one, the stub is silently a member short and nothing goes red until a player
-- with no LibKa0s opens the settings panel. This case is the other direction: it compares the stub
-- against the LIVE SURFACE, so a member arrives on the list the moment the library publishes it,
-- and stays there until this file says out loud why the stub does not carry it.
--
-- THE BY-NAME FORM. `T.assertSurfaceParity(stub, "LibKa0s-Options-1.0", ignore)` — kit 15, vendored
-- by M4-01. It looks the live half up rather than being handed one, and it compares only
-- `Kit.publicMembers`: LibStub's own MAJOR / MINOR / MODULES, and every `__`-prefixed key, are
-- dropped. Those are the library talking to itself across its own file boundary — `__AttachCompose`,
-- `__AttachWidgets`, `__print` — and a stub is obliged to carry none of them. The exemptions below
-- are therefore all HOST decisions; none of them is a library internal.
--
-- WHERE THE LIVE HALF COMES FROM, and why it is not the obvious place. `tests/run.lua` registers it
-- with `Kit.setSurfaceSource`. It has to: this stub mirrors an INSTANCE — what `lib:New(descriptor)`
-- returned, decorated in place by the page files — and not the library table LibStub answers for the
-- same name. Left to `Kit.expose`'s auto-wiring, which reaches for the mock's LibStub,
-- "LibKa0s-Options-1.0" resolves a four-member table (LAYOUT, New, PatchAlwaysShowScrollbar,
-- STRINGS) and this case goes red for three reasons that have nothing to do with the stub.
--
-- THE OTHER FOUR SEAMS ARE NOT HERE, and each has a reason rather than an omission:
--
--   * DebugLog — `tests/test_debuglogsetup.lua`'s "the stub carries the WHOLE live surface" already
--     compares the two instances, built by two real loads. Restating it here in the by-name form
--     would be one gate written twice, and the second copy is the one that goes stale.
--   * Perf — `core/PerfSetup.lua`'s stub covers EVERY MEMBER THE ADDON REACHES and deliberately no
--     more; the library's surface is the whole capture harness. Parity against it would demand a
--     stub for `Start`, `Measure`, `Save` and `FormatReport`, which is the duplicate `testing-§8`
--     forbids. `tests/test_degraded.lua` greps the reached set out of the addon instead, which is
--     the assertion that matches the contract.
--   * Core — the seam's two halves are two blocks of one file of ours, and what they have in common
--     is a set of names hung on NS, not a major's surface. There is no name to look up.
--   * Widgets — `modules/Export.lua` reaches the library table directly and degrades by REFUSING to
--     open, not by standing in for a surface. There is no stub to check.

-- SLASH IS HERE, in the two-table form (LibKa0s v1.63.0, SP-MM-02): `settings/Slash.lua` publishes
-- its dispatcher as the `NS.Slash.__dispatcher` debug seam, and the case compares a live load's
-- against a degraded load's. Not by name: the library table LibStub answers is not the instance.

-- COMPAT IS HERE TOO (LibKa0s v1.55.0), as the two calls its API document prescribes for the two
-- hosts that split its members across two tables. NS.Compat carries the readers and NS.Secrets the
-- three guards, so each call ignores what the other table carries plus what this host does not wire
-- at all. A member the major gains later is ignored by NEITHER call, so it goes red here until this
-- addon decides where it lives -- which is the pressure the gate exists to apply.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

test("parity: the Options stub carries every public member of the live Helpers surface", function()
    -- The degraded half comes from a real load with `libs/LibKa0s` out of the load list, never from
    -- a hand-written stub — a hand-stub asserts the test author's typing (testing-§8).
    -- red under: dropping any name from settings/OptionsSetup.lua's no-op list, or degrading one to
    -- a non-function (`Helpers.Section = false`), which a plain "is the key set?" check waves past.
    local H = T.load{ libFiles = {} }.NS.Helpers
    assertEqual(type(H), "table", "the degraded load published no NS.Helpers at all")

    T.assertSurfaceParity(H, "LibKa0s-Options-1.0", {
        -- ── the composers, and the constants they publish ───────────────────────────────────────
        --
        -- Live-only ON PURPOSE, and this is the one exemption group that would look like a bug from
        -- the outside. This addon DOES use all five composers (options-ui-§15, §16) — but it does
        -- not reach them through `NS.Helpers`. settings/Schema.lua declares its rows BEFORE
        -- settings/OptionsSetup.lua has built an instance, so it takes the composers on a bare table
        -- of its own through `optlib.__AttachCompose(C)` and calls them off that (`:678-688`). With
        -- no library that attachment never happens, `compose()` answers `{}` and every composed
        -- block is empty — a documented deviation in docs/ARCHITECTURE.md, and the difference
        -- tests/test_degraded.lua measures row for row. A stub member here would have no caller.
        "MasterControls", "ColorPair", "BarGroup", "BorderGroup", "FontGroup",
        -- O.PositionBlock (v1.84.0) is a composer as well, on the same table. This addon has no
        -- position rows and does not call it, so no stub is owed.
        "PositionBlock",
        --
        -- The composers' published vocabularies. `grep -rn 'MASTER_GROUP\|CLASS_COLOR_NOTE\|
        -- FONT_FLAGS\|VISIBILITY_' core modules settings` returns nothing: the composers stamp
        -- these values onto the rows they emit, so nothing outside the library reads the tables
        -- themselves. A stub copy would be a copy with no reader and one re-vendor to go stale.
        "MASTER_GROUP", "CLASS_COLOR_NOTE", "FONT_FLAGS", "FONT_FLAGS_SORT",
        "VISIBILITY_SORT", "VISIBILITY_VALUES",

        -- ── lib.LAYOUT's scalars ────────────────────────────────────────────────────────────────
        --
        -- The stub's own header states the rule: "none of the library's LAYOUT constants. A host
        -- copy of a library constant is the copy that goes stale." None of the seven has a reader
        -- in this addon — `grep -rn 'ROW_VSPACER\|SECTION_HEADING_H\|BUTTON_PAIR_REL\|PADDING_X\|
        -- CHROME_GAP\|TAB_H\|BANNER_H' core modules settings` returns nothing — and every reader
        -- they could have sits behind an AceGUI a library-less build never gets.
        "ROW_VSPACER", "SECTION_HEADING_H", "BUTTON_PAIR_REL", "PADDING_X",
        "CHROME_GAP", "TAB_H", "BANNER_H",

        -- ── the chrome blocks this addon does not draw ──────────────────────────────────────────
        --
        -- `grep -rn 'PageHeader\|SubTabStrip' core modules settings` returns nothing. The Windows
        -- page draws its own band (`Helpers.WindowBanner`, decorated by settings/Windows.lua and
        -- carried by the stub), and no tab of any page holds a list of like subjects that would
        -- earn a sub-strip. A stub member with no caller is a copy waiting to go stale; each joins
        -- the stub on the commit that gives it a caller.
        "PageHeader", "SubTabStrip",

        -- ── the icon chooser (Options minor 39, OptionsIconChooser minor 1, LibKa0s v1.123.0) ─────
        --
        -- Attached to every instance. `grep -rn 'IconChooser' core modules settings` returns nothing:
        -- no page of this addon picks an icon, so a stub member would have no caller. Each joins the
        -- stub on the commit that gives it one.
        "IconChooser", "IconChooserLease", "IconChooserStandDown", "IconChooserStandUp",
        "IconChooserIsStoodDown",

        -- ── the panel machinery answered elsewhere ──────────────────────────────────────────────
        --
        -- `OpenOptionsPanel` is the one member a user actually reaches for, and the stub answers it
        -- on NS rather than on Helpers: `NS.OpenOptionsPanel` IS `NS.CreateOptionsPanel`, one honest
        -- "the settings panel is unavailable" line, because there is nothing to create and nothing
        -- to open. tests/test_degraded.lua exercises it there.
        "OpenOptionsPanel",

        -- The AceGUI handle the live panel stashes through the descriptor's `onAceGUI`. There is no
        -- AceGUI on the degraded path — that is the condition under test, not a divergence.
        "AceGUI",
    })
end)

-- ── LibKa0s-Compat-1.0 ──────────────────────────────────────────────────────────────────────────

--- The six readers the major publishes, all of which live on NS.Compat when they are wired at all.
local COMPAT_READERS = {
    "GetSpellInfo", "GetSpellName", "GetSpellTexture", "GetSpellCooldown",
    "GetSpecialization", "GetSpecializationInfo",
    -- LibKa0s v1.92.0 (Compat minor 2) added these four client helpers. No caller here: the addon is Retail only by decision (clients-§7).
    "IsForever", "IsRetail", "ClientKey", "ForClient",
    -- LibKa0s v1.94.0 (Compat minor 4) added these four identity readers, wired on NS.Compat.
    "RegionalNames", "UnitCharacterName", "CharacterKey", "RealmKey",
    -- LibKa0s v1.110.0 (Compat minor 6): the container groups and bank readers (LibKa0s#101). No
    -- caller here: a meter reads no bag or bank.
    "ContainerGroups", "CONTAINER_PATTERNS_BY_CLIENT", "CanViewCharacterBank", "NumPurchasedBankTabs",
    "BankerKind", "UnreadyBankContainers",
}

--- What NS.Compat deliberately does not carry: the guard trio (it lives on NS.Secrets) and the two
--- readers this addon has no caller for. `grep -rn 'GetSpellName\|GetSpellCooldown' core modules
--- settings` answers nothing: the meter hands over spellIDs and the tooltip wants a name AND an
--- icon, which is GetSpellInfo's pair, and nothing here draws a cooldown.
local COMPAT_NOT_ON_NS_COMPAT = {
    "IsSecret", "CanAccess", "IsSafeKey",
    "GetSpellName", "GetSpellCooldown",
    -- LibKa0s v1.92.0 (Compat minor 2) added these four client helpers. No caller here: the addon is Retail only by decision (clients-§7).
    "IsForever", "IsRetail", "ClientKey", "ForClient",
    -- LibKa0s v1.110.0 (Compat minor 6): the container groups and bank readers. No caller here.
    "ContainerGroups", "CONTAINER_PATTERNS_BY_CLIENT", "CanViewCharacterBank", "NumPurchasedBankTabs",
    "BankerKind", "UnreadyBankContainers",
}

test("parity: NS.Compat and NS.Secrets carry every LibKa0s-Compat-1.0 member between them", function()
    -- Both loads, because the two tables are built differently on each: bound to the library on a
    -- full load, and to the reader arm and the guard arm on a degraded one. A member missing from
    -- either arm raises on exactly the load it exists for.
    -- red under: dropping any `Compat.X = CompatLib and ... or absent` line from core/Compat.lua, or
    -- any guard assignment from core/Secrets.lua.
    for _, inst in ipairs({ T.load{}, T.load{ libFiles = {} } }) do
        T.assertSurfaceParity(inst.NS.Compat, "LibKa0s-Compat-1.0", COMPAT_NOT_ON_NS_COMPAT)
        T.assertSurfaceParity(inst.NS.Secrets, "LibKa0s-Compat-1.0", COMPAT_READERS)
    end
end)

-- ── LibKa0s-Bus-1.0 ─────────────────────────────────────────────────────────────────────────────

test("parity: the bus stub carries the LibKa0s-Bus-1.0 surface, and its record the instance's", function()
    -- Two layers, because core/Namespace.lua's stub stands in for both: the library table
    -- (`New`, `Catalog`) and what `New` answers (`NewTarget`, `StandDown`, `StandUp`, `name`).
    -- The first by name through the runner's surface source; the second as two tables, the
    -- live NS.busRecord against the degraded one, since an instance has no name to look up.
    -- red under: a stub missing `Catalog`, or a stub record missing `StandUp`.
    local live, degraded = T.load{}, T.load{ libFiles = {} }
    assertEqual(type(degraded.NS.BusLib), "table", "the degraded load published no bus stub")
    assertEqual(degraded.mocks.LibStub("LibKa0s-Bus-1.0", true), nil, "the library is not absent")
    T.assertSurfaceParity(degraded.NS.BusLib, "LibKa0s-Bus-1.0")
    T.assertSurfaceParity(live.NS.busRecord, degraded.NS.busRecord, "NS.busRecord")
end)

-- ── LibKa0s-Schema-1.0 ──────────────────────────────────────────────────────────────────────────
--
-- settings/Schema_Paths.lua's degradation stub, in the shape LibKa0s docs/api/Schema/
-- version-2-docs.md "The degradation stub" prescribes, trimmed to what this addon calls. The
-- instance surface is not in the library's member manifest, so it is pinned the way that document
-- says: the two-table form, a live instance against the stub's, both from real loads. The stub
-- LIBRARY is pinned against the live library table beside it.

--- Live-only on purpose, each with no caller here; the stub's header comment names the same list.
local SCHEMA_INSTANCE_TRIMMED = {
    "AllRows",            -- both descriptors read NS.Schema itself
    "Reindex",            -- nothing splices the array by hand
    "Default",            -- NS.ApplyDefault takes the row, never the path
    "BulkAdd", "InBulk",  -- no host write goes around Set, and nothing asks
    -- The profile reset logs its own line without a count (core/Database.lua).
    "CountOffDefault", "ResetCounted", "ConsumeResetCount",
    "Validate",           -- NS.ValidateSchema is this addon's own check
}

test("parity: the Schema stub carries the live runtime's surface, and a degraded batch lands", function()
    -- red under: dropping any member the addon calls from the stub's New (SetMany, BulkRun, ...),
    -- or a lib-level primitive (SplitPath, Read, Write, SameValue) from the stub library.
    local live, degraded = T.load{}, T.load{ libFiles = {} }
    assertEqual(degraded.mocks.LibStub("LibKa0s-Schema-1.0", true), nil, "the library is not absent")
    T.assertSurfaceParity(live.NS.SchemaRuntime, degraded.NS.SchemaRuntime, "NS.SchemaRuntime",
        SCHEMA_INSTANCE_TRIMMED)
    -- STRINGS is live-only: the stub's refusals are the descriptor's own words.
    T.assertSurfaceParity(live.NS.__schemaLib, degraded.NS.__schemaLib, "NS.__schemaLib",
        { "STRINGS", "MAJOR", "MINOR", "MODULES" })

    -- And the degraded write itself: all or nothing, one announce, the window id honored.
    local NS = degraded.NS
    assertTrue(NS.WindowManager:Create("Second"))
    local second = NS.Database.GetWindows()[2].id
    local seen = {}
    NS.NewBusTarget():RegisterMessage(NS.Constants.MSG.CONFIG_CHANGED, function(_, p) seen[#seen + 1] = p end)
    assertEqual(NS.SetByPaths({ { "window.frame.width", 391 }, { "window.frame.scale", 99 } }, second), false)
    assertEqual(#seen, 0, "a refused degraded batch announced")
    assertTrue(NS.SetByPaths({ { "window.frame.width", 391 }, { "window.frame.height", 222 } }, second))
    assertEqual(NS.Database.FindWindow(second).frame.width, 391)
    assertEqual(#seen, 1, "a degraded batch announces once")
    assertEqual(seen[1].windowId, second)
end)

-- ── LibKa0s-Slash-1.0 ───────────────────────────────────────────────────────────────────────────
--
-- settings/Slash.lua's stub stands in for what `lib:New(descriptor)` answers. Two real loads, the
-- live dispatcher against the stub's, so a member the library adds to the instance goes red here
-- until the stub carries it or the list below says why not. Slash minor 17 added two, CliProfile
-- and ProfileSwitch, and the stub carries both (LibKa0s docs/api/Slash/version-17-docs.md, "The
-- degradation stub").

--- Live-only on purpose, each with no caller outside the dispatcher itself.
local SLASH_INSTANCE_TRIMMED = {
    "BuildListLines", -- the schema CLI's listing; the stub's CliList names the missing library
    "HelpHeader",     -- the stub's PrintHelp prints its own plain header
    "Text",           -- lib.STRINGS; a stub carries no library string but DISABLED_LINE_FORMAT
}

test("parity: the Slash stub carries the live dispatcher's surface", function()
    -- red under: dropping CliProfile or ProfileSwitch (or any other member) from the stub's New in
    -- settings/Slash.lua, or degrading one to a non-function.
    local live, degraded = T.load{}, T.load{ libFiles = {} }
    assertEqual(degraded.mocks.LibStub("LibKa0s-Slash-1.0", true), nil, "the library is not absent")
    assertEqual(type(live.NS.Slash.__dispatcher), "table", "no live dispatcher published")
    assertTrue(live.NS.Slash.__dispatcher ~= degraded.NS.Slash.__dispatcher)
    T.assertSurfaceParity(live.NS.Slash.__dispatcher, degraded.NS.Slash.__dispatcher,
        "NS.Slash.__dispatcher", SLASH_INSTANCE_TRIMMED)
end)
