-- tests/test_options_panel.lua
--
-- settings/OptionsSetup.lua — the addon's half of LibKa0s-Options-1.0. The
-- canvas shell, the widget makers, the flow engine and the two refresh tiers are
-- the library's and are tested there (testing-§8). What is ours, and what is
-- asserted here, is the WIRING: where a value lives, which rows belong to which
-- page, what a global reset must not touch, and the four descriptor callbacks
-- that decide whether the panel and the CLI share one code path or merely look
-- like they do.
--
-- Two timing rules carry most of the weight, and both are invisible from the
-- source alone:
--
--   REGISTRATION IS EAGER, THE BODY IS LAZY. Every page's Blizzard category is
--   claimed during CreateOptionsPanel — a category that appears only once the
--   user has already found it is no category at all — while the body waits for
--   the panel's first OnShow, because ctx.body has zero width at enable time and
--   because AceGUI widgets built inside the load window miss every skinning hook
--   installed after them (options-ui-§5, anti-pattern #42).
--
--   ENSUREDEFAULTSBUTTON RUNS AT THE TOP OF *EVERY* OnShow, OUTSIDE the
--   already-rendered guard. Move it below that guard and the button is built on
--   the first show only — which looks identical until a page is re-shown after a
--   rebuild, and then the button is simply gone.

local T = _G.MULTIMETERS_TEST
local test = T.test
local assertEqual, assertTrue, assertFalse = T.assertEqual, T.assertTrue, T.assertFalse

local NS = T.NS

-- Every page settings/ registers, by panel key. Stated here rather than derived
-- from the same registry the assertions read, so a page that silently stopped
-- registering is a failure rather than a shorter list that still agrees with
-- itself.
-- GENERAL IS FIRST, above Windows, because it is the only page that is not
-- about one window. The order here is the TOC's registration order, which is the order the tree
-- draws; the six window pages are entries of Windows since MultiMeters#55.
local PAGES = { "general", "windows", "profiles" }

-- The canvas frame name each page builds under. It dates from the years
-- `ctx.pageKey` was unset (see the `carries its page key` case below), when
-- reaching a page's ctx by key was not possible and no other case in this suite
-- should have been blocked behind that. The key resolves now; this stays as the
-- independent handle, so the cases below do not all rest on the one thing that
-- case exists to check.
local PANEL_NAME = {
    windows    = "MultiMetersWindowsPanel",
    general    = "MultiMetersGeneralPanel",
    profiles   = "MultiMetersProfilesPanel",
}

local function aceGUI(inst) return inst.mocks.__libs["AceGUI-3.0"] end

--- One page's ctx: through the library's own seam when it resolves, and by the
--- panel's frame name when it does not.
local function panelFor(inst, pageKey)
    local ctx = inst.NS.Helpers.__panelFor(pageKey)
    if ctx then return ctx end
    local name = PANEL_NAME[pageKey]
    for _, c in ipairs(inst.NS.Helpers.__panels()) do
        if c.panel and c.panel:GetName() == name then return c end
    end
    return nil
end

--- The widgets created since `from`, in creation order.
local function widgetsSince(inst, from)
    local created, out = aceGUI(inst).__created, {}
    for i = from + 1, #created do out[#out + 1] = created[i] end
    return out
end

--- The first widget of `wtype` whose label matches, among `list`.
local function findWidget(list, wtype, label)
    for _, w in ipairs(list) do
        if w.type == wtype and (label == nil or w.labelText == label or w.text == label) then
            return w
        end
    end
    return nil
end

--- Show a page's panel, driving the genuine deferred first render.
local function showPage(inst, pageKey)
    local ctx = panelFor(inst, pageKey)
    assertTrue(ctx ~= nil, "no panel registered for the '" .. pageKey .. "' page")
    ctx.panel:Hide()
    ctx.panel:Show()
    return ctx
end

--- Show the Windows page on one of its entries (MultiMeters#55): the six window pages are entries of
--- it now, so a case that drove a sub-page drives its entry.
local function showSection(inst, key)
    local ctx = showPage(inst, "windows")
    assertTrue(inst.NS.Helpers.SelectSection(key), "the Windows page lists no entry " .. key)
    assertEqual(ctx.activeSection, key)
    return ctx
end

-- ---------------------------------------------------------------------------
-- Eager registration
-- ---------------------------------------------------------------------------

test("Options: General is the FIRST page, above Windows", function()
    -- The tree order IS the registration order, and registration order is the
    -- TOC's. General is the only page that is not about one window, so it sits
    -- above the picker that retargets the other nine rather than below them.
    -- red under: moving settings\General.lua back down the TOC.
    local built = NS.Helpers.__pages()
    assertEqual(built[1] and built[1].key, "general")
    assertEqual(built[2] and built[2].key, "windows")
end)

test("Options: the tree is General, Windows, Profiles, with no nesting mark", function()
    -- MultiMeters#55: the six window pages are entries of the Windows page, so nothing is nested and
    -- the D6 mark ("  - ") went with them.
    -- red under: a window page still registering a Blizzard category of its own.
    local names = {}
    for name in pairs(T.mocks.__subcategories) do names[#names + 1] = name end
    table.sort(names)
    local want = { NS.L["General"], NS.L["Windows"], NS.L["Profiles"] }
    table.sort(want)
    assertEqual(table.concat(names, "|"), table.concat(want, "|"))
end)

test("Options: no row's text sends the player to a retired window page", function()
    -- MultiMeters#55 (02_SPEC R15): Frame, Header, Bars, Tooltip, Visibility and Columns are
    -- entries of the Windows page, so a desc that says "the Visibility page" names a place the tree
    -- no longer has. The wording is "Windows > <Entry>".
    -- red under: master.visibility's desc still saying "one window's own Visibility page".
    local RETIRED = { "Frame", "Header", "Bars", "Tooltip", "Visibility", "Columns" }
    for _, row in ipairs(NS.Schema) do
        for _, text in ipairs({ row.label or "", row.desc or "" }) do
            for _, name in ipairs(RETIRED) do
                assertTrue(not text:find(name .. " page", 1, true),
                    tostring(row.path) .. " names the retired " .. name .. " page: " .. text)
            end
        end
    end
end)

test("Options: the parent category is registered at CreateOptionsPanel time", function()
    assertTrue(T.mocks.__mainPanel ~= nil, "no canvas category was registered")
    assertEqual(T.mocks.__mainPanel:GetName(), "MultiMetersMainPanel",
        "the main panel is NAMED so /framestack attributes it to this addon")
end)

test("Options: every page's subcategory is registered eagerly, before any panel is shown", function()
    local built = {}
    for _, page in ipairs(NS.Helpers.__pages()) do built[page.key] = true end
    for _, key in ipairs(PAGES) do
        assertTrue(built[key], "the '" .. key .. "' page did not build")
    end
    assertEqual(#NS.Helpers.__pages(), #PAGES,
        "a page appeared or vanished; update PAGES deliberately rather than the count")

    -- And they really reached Blizzard's registry, not just the library's.
    local subs = 0
    for _ in pairs(T.mocks.__subcategories) do subs = subs + 1 end
    assertEqual(subs, #PAGES)
end)

-- A DEFECT THIS CASE OUTLIVED, kept because the shape that caused it can come back.
--
-- Every settings/<page>.lua used to call `H.CreatePanel(name, title,
-- { panelKey = PAGE, ... })` while the library read `opts.pageKey` — one word
-- apart, and no spelling of it raises. The key was dropped on the floor for every
-- one of the nine pages: `ctx.pageKey` was nil throughout, `Helpers.__panelFor(key)` —
-- the library's published per-page handle, which settings/OptionsSetup.lua's own
-- degradation stub also publishes — resolved nothing, and a renderer that raised
-- was reported as page "?" instead of by name. Nothing raised, which is exactly
-- why it survived: the pages drew correctly, because RenderSchema and
-- RestoreDefaults are handed the page key as an argument rather than reading it
-- off the ctx.
--
-- Every page file now spells it `pageKey` and this case is green. It stays because
-- the failure mode is a silent one -- a misspelt optional key is indistinguishable
-- from an absent one -- and this is the only thing in the repo that would notice.
test("Options: the panel's set answers what the write seam did, true or false", function()
    -- A text row's save box reads it (LibKa0s v1.151.0, options-ui-§36): false keeps the text, not saved.
    -- red under: the wrapper dropping NS.SetByPath's answer.
    local inst = T.load{}
    local set = inst.NS.OptionsDescriptor.set
    assertEqual(set("export.whisperTo", "Mockflame"), true)
    assertEqual(inst.NS.GetSetting("export.whisperTo"), "Mockflame")
    assertEqual(set("window.name", ""), false, "the row's validate refuses an empty name")
    assertEqual(set("no.such.setting", 1), false)
end)

test("Options: the panel's applyDefault answers true for a row it wrote and false for one it left alone", function()
    -- A page's Defaults reads it (LibKa0s v1.151.1, Options minor 45): exactly false keeps the unsaved
    -- text of a row that was not reset, and no answer over a row with a default counts as written.
    -- red under: the wrapper dropping NS.ApplyDefault's answer, or the minimap veto answering nothing.
    local inst = T.load{}
    local ns = inst.NS
    local reset = ns.OptionsDescriptor.applyDefault
    assertEqual(reset(ns.FindSchemaRow("window.frame.width")), true)
    assertEqual(reset(ns.FindSchemaRow("global.minimap.shown")), false, "no reset here writes this row")
    assertEqual(reset({ path = "window.frame.width" }), false, "a row with no default is not written")
    local real = ns.ApplyDefault
    ns.ApplyDefault = function() return nil, "refused" end
    assertEqual(reset(ns.FindSchemaRow("window.frame.width")), false, "a refused default is not written")
    ns.ApplyDefault = real
end)

test("Options: a page's ctx carries its page key", function()
    for _, key in ipairs(PAGES) do
        local ctx = panelFor(T, key)
        assertTrue(ctx ~= nil, "no ctx for '" .. key .. "'")
        assertEqual(ctx.pageKey, key,
            "settings/" .. key .. " passes `panelKey`; LibKa0s-Options-1.0 reads `pageKey`")
    end
end)

-- ---------------------------------------------------------------------------
-- The lazy body
-- ---------------------------------------------------------------------------

test("Options: the body is NOT built until the panel's first OnShow", function()
    local inst = T.load()
    local ctx = panelFor(inst, "windows")
    assertFalse(ctx._rendered, "the body rendered at registration time")
    assertEqual(ctx.scroll, nil, "the AceGUI ScrollFrame was created before the panel had a width")

    local before = #aceGUI(inst).__created
    ctx.panel:Hide()
    ctx.panel:Show()

    assertTrue(ctx._rendered, "first OnShow must render the body")
    assertTrue(ctx.scroll ~= nil)
    assertTrue(#aceGUI(inst).__created > before, "no widgets were created by the render")
end)

test("Options: a second OnShow does NOT re-render an already-rendered page", function()
    local inst = T.load()
    local ctx = showSection(inst, "frame")
    local after = #aceGUI(inst).__created

    ctx.panel:Hide()
    ctx.panel:Show()

    assertEqual(#aceGUI(inst).__created, after,
        "rebuilding a page on every show is the cost the rendered guard exists to avoid")
end)

test("Options: a hidden page is marked dirty and re-renders on its NEXT show", function()
    local inst = T.load()
    local ctx = showSection(inst, "frame")
    ctx.panel:Hide()

    inst.NS.Helpers.RefreshAllPanels()
    assertTrue(ctx._dirty, "a structural refresh must flag a hidden page")

    local before = #aceGUI(inst).__created
    ctx.panel:Show()
    assertFalse(ctx._dirty)
    assertTrue(#aceGUI(inst).__created > before, "the dirty page did not repaint")
end)

-- ---------------------------------------------------------------------------
-- EnsureDefaultsButton, at the top of EVERY OnShow
-- ---------------------------------------------------------------------------

test("Options: the Defaults button is built on first show, not at registration", function()
    local inst = T.load()
    local ctx = panelFor(inst, "windows")
    assertTrue(ctx.panel.wantsDefaultsButton, "the Windows page asks for a Defaults button")
    assertEqual(ctx.panel.defaultsBtn, nil,
        "a button built inside the load window misses every skinning hook installed after it")

    ctx.panel:Hide()
    ctx.panel:Show()
    assertTrue(ctx.panel.defaultsBtn ~= nil)
    assertEqual(ctx.panel.defaultsBtn.text, "Defaults")
end)

test("Options: EnsureDefaultsButton runs OUTSIDE the already-rendered guard", function()
    local inst = T.load()
    local ctx = showSection(inst, "frame")
    assertTrue(ctx.panel.defaultsBtn ~= nil)

    -- Drop the button and show the page again. The body is already rendered and
    -- not dirty, so the renderer returns early — if the Ensure call sat below that
    -- guard, nothing would rebuild the button.
    ctx.panel.defaultsBtn = nil
    local before = #aceGUI(inst).__created
    ctx.panel:Hide()
    ctx.panel:Show()

    assertTrue(ctx.panel.defaultsBtn ~= nil,
        "the Defaults button was not rebuilt — EnsureDefaultsButton is inside the render guard")
    assertEqual(#aceGUI(inst).__created, before + 1,
        "exactly one widget — the button — should have been created; more means the body "
        .. "re-rendered and this case proves nothing")
end)

test("Options: a page that declines a Defaults button never grows one", function()
    -- The Profiles page's rows are user data: restoring them would delete something the player made
    -- rather than reset a preference. The Windows page offers Defaults since MultiMeters#55 (the
    -- active entry's rows for the active window; tests/test_windows_rail.lua).
    --
    -- COLUMNS IS NO LONGER AMONG THEM. It declined for as long as its list was a subset the player
    -- assembled, when there was nothing per-row to restore and the library's row walk would have
    -- found nothing to do. The array is the catalog now, so the button has an exact meaning -- the
    -- statistics that ship ticked, in their shipped order -- and the page supplies its own handler
    -- for it, because a row walk still cannot reach an array.
    local inst = T.load()
    for _, key in ipairs({ "profiles" }) do
        local ctx = key == "profiles" and showPage(inst, key) or (key == "general" and showPage(inst, key) or showSection(inst, key))
        assertFalse(ctx.panel.wantsDefaultsButton, key .. " asked for a Defaults button")
        assertEqual(ctx.panel.defaultsBtn, nil, key .. " grew a Defaults button anyway")
    end
end)

test("Options: the Columns page's Defaults button restores the SHIPPED column list", function()
    -- The library's RestoreDefaults walks a page's schema ROWS, and this page has none, so a
    -- button wired to it would have looked live and done nothing at all.
    -- red under: defaultsOnClick left pointing at H.RestoreDefaults.
    local inst = T.load()
    local NSi = inst.NS
    local ctx = showSection(inst, "columns")

    assertTrue(ctx.panel.wantsDefaultsButton, "the Columns page must offer a Defaults button")
    assertTrue(ctx.panel.defaultsOnClick ~= nil, "and wire a handler to it")

    -- Move away from the shipped list in both ways the page can: order and which are ticked.
    local shipped = NSi.DefaultWindow(NSi.Database.GetWindows()[1].id).columns
    local scrambled = {}
    for i = #shipped, 1, -1 do
        scrambled[#scrambled + 1] = { stat = shipped[i].stat, enabled = i % 2 == 0 }
    end
    assertTrue(NSi.SetByPath("window.columns", scrambled))

    ctx.panel.defaultsOnClick()

    local after = NSi.Database.GetWindows()[1].columns
    assertEqual(#after, #shipped)
    for i, col in ipairs(shipped) do
        assertEqual(after[i].stat, col.stat, "column " .. i .. " is not the shipped statistic")
        assertEqual(after[i].enabled, col.enabled, "column " .. i .. " is not shipped-ticked")
    end
end)

test("Options: the Columns page's Defaults button ALSO restores the window.columnHeader.* schema rows",
function()
    -- This branch moved eight window.columnHeader.* schema rows onto the Columns page's "Column
    -- header" tab. options-ui-§13 makes the Defaults button page-wide, not
    -- tab-wide, so a click on the block-editor tab must still put those rows back even though they
    -- are not the tab on screen. red under: defaultsOnClick pointed only at restoreShippedColumns.
    local inst = T.load()
    local NSi = inst.NS
    local ctx = showSection(inst, "columns")

    assertTrue(ctx.panel.defaultsOnClick ~= nil, "the Columns page must wire a Defaults handler")

    assertTrue(NSi.SetByPath("window.columnHeader.font", "Skurri"))
    assertTrue(NSi.SetByPath("window.columnHeader.outline", "THICKOUTLINE"))

    ctx.panel.defaultsOnClick()

    local w = NSi.Database.GetWindows()[1]
    assertEqual(w.columnHeader.font, "Ka0s Prototype",
        "the header font must be back to shipped after the page-wide Defaults click")
    assertEqual(w.columnHeader.outline, "@skin",
        "the header outline must be back to shipped after the page-wide Defaults click")
end)

-- ---------------------------------------------------------------------------
-- A Defaults press is ONE [Set] line (debug-logging-§10)
-- ---------------------------------------------------------------------------

--- Every debug line `fn` produces, as { tag, text }. The arguments are
--- tostring()ed first because this is Lua 5.1, whose `%s` raises on a table.
local function logOf(NSx, fn)
    local original, lines = NSx.Debug, {}
    NSx.Debug = function(tag, fmt, ...)
        local a = { ... }
        for i = 1, select("#", ...) do a[i] = tostring(a[i]) end
        lines[#lines + 1] = { tag = tag, text = tostring(fmt):format(a[1], a[2], a[3], a[4], a[5]) }
    end
    local ok, err = pcall(fn)
    NSx.Debug = original
    if not ok then error(err, 0) end
    return lines
end

--- The [Set] lines alone, as text.
local function setLines(lines)
    local out = {}
    for _, l in ipairs(lines) do
        if l.tag == "Set" then out[#out + 1] = l.text end
    end
    return out
end

test("Options: every page's Defaults press logs ONE [Set] line naming the page and the rows it changed",
function()
    -- debug-logging-§10 (standard v2.44.0): a page reset through the helper is
    -- ONE `[Set] reset <scope>: N rows` line and no line per row. N is the rows
    -- whose stored value moved, so a second press on a page already at its
    -- defaults says `0 rows`. The library brackets RestoreDefaults (Options
    -- minor 16); the seam mutes and counts inside the bracket.
    -- red under: no bulkBegin/bulkEnd on the descriptor (a [Set] line per row),
    -- or N taken from bulkEnd's count (the second press still says every row).
    local inst = T.load()
    local NSi = inst.NS
    for _, key in ipairs({ "general", "frame", "header", "bars", "tooltip", "visibility" }) do
        local ctx = key == "profiles" and showPage(inst, key) or (key == "general" and showPage(inst, key) or showSection(inst, key))
        local dirty
        for _, row in ipairs(NSi.SchemaForPage(key)) do
            if row.type == "bool" and not row.sessionOnly and not row.hidden then
                dirty = row
                break
            end
        end
        assertTrue(dirty ~= nil, key .. " has no stored checkbox to move off its default")
        assertTrue(NSi.SetByPath(dirty.path, not NSi.GetSetting(dirty.path)))

        local first = setLines(logOf(NSi, ctx.panel.defaultsOnClick))
        assertEqual(#first, 1, key .. ": " .. table.concat(first, " | "))
        assertEqual(first[1], "reset " .. key .. ": 1 rows", key .. "'s Defaults line")

        local again = setLines(logOf(NSi, ctx.panel.defaultsOnClick))
        assertEqual(#again, 1, key .. ", pressed again: " .. table.concat(again, " | "))
        assertEqual(again[1], "reset " .. key .. ": 0 rows", key .. " was already at its defaults")
    end
end)

test("Options: the Columns Defaults press is ONE [Set] line, counting the column list with the rows",
function()
    -- restoreShippedColumns writes the whole array through the seam BEFORE the
    -- library's page walk, so the page brackets both halves itself and the
    -- library's bracket nests inside it: one line, at the outer close, with the
    -- array counted as one row.
    -- red under: restoreShippedColumns left outside the bracket (its own
    -- `[Set] window.columns = N shown`), or a nested close that emits (two lines).
    local inst = T.load()
    local NSi = inst.NS
    local ctx = showSection(inst, "columns")

    local shipped = NSi.DefaultWindow(NSi.Database.GetWindows()[1].id).columns
    local scrambled = {}
    for i = #shipped, 1, -1 do
        scrambled[#scrambled + 1] = { stat = shipped[i].stat, enabled = i % 2 == 0 }
    end
    assertTrue(NSi.SetByPath("window.columns", scrambled))
    assertTrue(NSi.SetByPath("window.columnHeader.font", "Skurri"))

    local lines = setLines(logOf(NSi, ctx.panel.defaultsOnClick))
    assertEqual(#lines, 1, table.concat(lines, " | "))
    assertEqual(lines[1], "reset columns: 2 rows")

    lines = setLines(logOf(NSi, ctx.panel.defaultsOnClick))
    assertEqual(#lines, 1, table.concat(lines, " | "))
    assertEqual(lines[1], "reset columns: 0 rows")
end)

test("Options: the canvas footer's Defaults control reaches the same handler as the header button",
function()
    local inst = T.load()
    local ctx = showSection(inst, "frame")
    local clicks = 0
    ctx.panel.defaultsOnClick = function() clicks = clicks + 1 end
    ctx.panel.OnDefault()
    assertEqual(clicks, 1,
        "OnDefault must FORWARD through the panel at call time; a captured reference would "
        .. "have frozen nil, because the button does not exist when the page is built")
end)

-- ---------------------------------------------------------------------------
-- The combat refusal
-- ---------------------------------------------------------------------------

test("Options: opening the panel is REFUSED under combat lockdown, with a notice", function()
    local inst = T.load()
    local opens = 0
    inst.mocks.Settings.OpenToCategory = function() opens = opens + 1 end

    inst.mocks.setRestricted(true)
    local before = #inst.mocks.__chat
    inst.NS.OpenOptionsPanel()

    assertEqual(opens, 0, "Blizzard's category switch is protected; calling it taints the panel")
    assertTrue(#inst.mocks.__chat > before, "the refusal must be legible; a silent one reads as a bug")
    assertTrue(inst.mocks.__chat[#inst.mocks.__chat]:find("combat", 1, true) ~= nil,
        "the notice should say why: " .. tostring(inst.mocks.__chat[#inst.mocks.__chat]))
end)

test("Options: a refused open is NOT deferred and replayed when combat ends", function()
    local inst = T.load()
    local opens = 0
    inst.mocks.Settings.OpenToCategory = function() opens = opens + 1 end

    inst.mocks.setRestricted(true)
    local timersBefore = #inst.mocks.__timers
    inst.NS.OpenOptionsPanel()
    assertEqual(#inst.mocks.__timers, timersBefore,
        "nothing may be scheduled: a panel that opens itself the instant combat drops "
        .. "steals focus during post-pull recovery (options-ui-§2)")

    inst.mocks.setRestricted(false)
    inst.mocks.__flushTimers()
    assertEqual(opens, 0, "the refused open was replayed")

    -- And the command still works once the user asks again.
    inst.NS.OpenOptionsPanel()
    assertEqual(opens, 1)
end)

-- The window-close spy: Blizzard's settings window must not be touched in combat. The kit mock
-- records SettingsPanel:Close; HideUIPanel is a global the kit does not stub, so it is spied here.
local function spyWindowClose(inst)
    local spy = { hides = 0 }
    inst.mocks.HideUIPanel = function() spy.hides = spy.hides + 1 end
    spy.closedBefore = inst.mocks.__settingsClosed
    return spy
end

-- Every chat line since `from` that carries the library's combat-lock notice.
local function combatNotices(inst, from)
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0", true)
    local notice = lib and lib.STRINGS and lib.STRINGS.COMBAT_LOCKED_NOTICE
    assertTrue(type(notice) == "string", "the library publishes no COMBAT_LOCKED_NOTICE")
    local out = {}
    for i = from + 1, #inst.mocks.__chat do
        if inst.mocks.__chat[i]:find(notice, 1, true) then out[#out + 1] = inst.mocks.__chat[i] end
    end
    return out, notice
end

test("Options: a page reached from the Blizzard sidebar mid-combat is COVERED and draws nothing", function()
    -- options-ui-§2 / §13, anti-pattern #88 (LibKa0s Options minor 22+): the sidebar bypasses
    -- OpenOptionsPanel's guard, so the page's own OnShow locks it. It used to close the settings
    -- window; that close ran Blizzard's close-and-commit path from addon code, tainted. Now the page
    -- is covered, nothing renders, the window is left alone, and the user reads one gray line.
    local inst = T.load()
    local ctx = panelFor(inst, "windows")
    local spy = spyWindowClose(inst)
    inst.mocks.setRestricted(true)
    local chatBefore = #inst.mocks.__chat

    ctx.panel:Hide()
    ctx.panel:Show()

    assertFalse(ctx._rendered, "a page shown under lockdown must not draw half a page")
    assertEqual(ctx.scroll, nil, "no body may be built under lockdown")
    assertTrue(ctx.__combatCover ~= nil, "the library built no combat cover for the page")
    assertTrue(ctx.__combatCover:IsShown(), "the cover is what makes the refusal legible on the page")
    assertEqual(inst.mocks.__settingsClosed, spy.closedBefore,
        "the settings window was closed from addon code in combat (anti-pattern #88)")
    assertEqual(spy.hides, 0, "HideUIPanel was called in combat (anti-pattern #88)")

    -- A second show in the same combat adds no second line: one notice per combat.
    ctx.panel:Hide()
    ctx.panel:Show()
    local lines, notice = combatNotices(inst, chatBefore)
    assertEqual(#lines, 1, "expected exactly one combat-lock notice, got " .. #lines)
    assertTrue(notice:find("|cffaaaaaa", 1, true) == 1, "the notice is gray")

    -- And it really is only the render that was refused: the Defaults button is built above the
    -- combat check, on every show.
    assertTrue(ctx.panel.defaultsBtn ~= nil)
end)

test("Options: no settings page wires its own OnShow", function()
    -- CX03. `O.SetRenderer` owns the show path: the Defaults button above the
    -- guard, the Blizzard-sidebar combat refusal, and the render-once-then-dirty
    -- rule. A page that parks its own script on ctx.panel is not merely
    -- duplicating that logic, it is REPLACING it -- SetScript overwrites -- so
    -- the refusal it copies drifts from the library's the first time the library
    -- changes and nothing says so.
    -- red under: settings/Profiles.lua's hand-rolled OnShow, which is what this
    -- case was written to catch.
    local offenders = {}
    for _, rel in ipairs(T.loadedAddonFiles) do
        if rel:match("^settings/") then
            local fh = io.open((T.root or ".") .. "/" .. rel, "r")
            local src = fh and fh:read("*a") or ""
            if fh then fh:close() end
            src = src:gsub("%-%-[^\r\n]*", "")
            if src:find('SetScript%(%s*"OnShow"') then offenders[#offenders + 1] = rel end
        end
    end
    assertEqual(table.concat(offenders, ", "), "",
        "these pages drive their own show path instead of H.SetRenderer")
end)

test("Options: the Profiles page is covered mid-combat, through the library's guard",
function()
    -- The page whose widget tree is AceConfigDialog's is reached from the
    -- Blizzard sidebar exactly like the other eight, so it needs the same
    -- lock -- and gets it from the same place rather than from a copy.
    local inst = T.load()
    local ctx = panelFor(inst, "profiles")
    local ACD = inst.mocks.__libs["AceConfigDialog-3.0"]
    local before = ACD.__opens or 0
    local spy = spyWindowClose(inst)

    inst.mocks.setRestricted(true)
    local chatBefore = #inst.mocks.__chat
    ctx.panel:Hide()
    ctx.panel:Show()

    assertEqual(ACD.__opens or 0, before, "AceConfigDialog drew into the canvas under lockdown")
    assertTrue(ctx.__combatCover ~= nil and ctx.__combatCover:IsShown(),
        "the page is not covered under lockdown")
    assertEqual(inst.mocks.__settingsClosed, spy.closedBefore,
        "the settings window was closed from addon code in combat (anti-pattern #88)")
    assertEqual(spy.hides, 0, "HideUIPanel was called in combat (anti-pattern #88)")
    assertEqual(#combatNotices(inst, chatBefore), 1, "expected exactly one combat-lock notice")

    -- And the page is still drawable once combat drops: a lock that leaves
    -- ctx._rendered set would blank the page for the rest of the session.
    inst.mocks.setRestricted(false)
    ctx.panel:Hide()
    ctx.panel:Show()
    assertTrue((ACD.__opens or 0) > before, "the page never recovered after the lock")
    assertFalse(ctx.__combatCover:IsShown(), "the cover stayed up after combat")
end)

test("Options: a profile switch re-opens the Profiles page's AceConfigDialog", function()
    -- This is the property the page's old hand-rolled OnShow was protecting, and
    -- the reason it gave for staying off SetRenderer: AceDBOptions' widget tree
    -- re-reads the active profile only when the dialog is fed again, so a switch
    -- made from anywhere else must reach it. Under SetRenderer that is
    -- H.RefreshPanel(ctx, true) on PROFILE_CHANGED -- the library's own seam for
    -- a page that repaints off its host's message bus -- and a hidden page is
    -- marked dirty and repaints on its next show.
    -- red under: SetRenderer with no PROFILE_CHANGED listener, which draws the
    -- profile list once and then shows a stale one forever.
    local inst = T.load()
    local ctx = panelFor(inst, "profiles")
    local ACD = inst.mocks.__libs["AceConfigDialog-3.0"]

    ctx.panel:Hide()
    ctx.panel:Show()
    local afterFirst = ACD.__opens or 0
    assertTrue(afterFirst > 0, "the page never drew at all")

    -- Hidden, and the profile moves under it.
    ctx.panel:Hide()
    inst.NS.db:SetProfile("Raid")
    assertEqual(ACD.__opens or 0, afterFirst, "a hidden page must not draw")

    ctx.panel:Show()
    assertTrue((ACD.__opens or 0) > afterFirst,
        "the profile list is still the one drawn for the previous profile")
end)

test("Options: the Profiles page SHOWS the container AceConfigDialog fills, even a pooled (hidden) one",
function()
    -- AceGUI:Release hides a widget's frame before pooling it, and neither
    -- AceGUI:Create nor AceConfigDialog:Open shows it again. settings/Profiles.lua
    -- creates its SimpleGroup at build time, when AceGUI's pool is usually still
    -- empty -- but any addon or page that released a SimpleGroup first hands it
    -- a pooled, hidden one, AceConfigDialog fills that hidden frame, and the page
    -- reads as blank under its header. The Create wrap below hands out every
    -- SimpleGroup hidden, which is exactly the pooled case.
    -- red under: the renderer not calling container.frame:Show().
    local inst = T.load({ mutate = function(m)
        local AceGUI = m.__libs["AceGUI-3.0"]
        local create = AceGUI.Create
        AceGUI.Create = function(self, wtype)
            local w = create(self, wtype)
            if wtype == "SimpleGroup" then w.frame:Hide() end
            return w
        end
    end })
    local ctx = panelFor(inst, "profiles")
    local ACD = inst.mocks.__libs["AceConfigDialog-3.0"]

    ctx.panel:Hide()
    ctx.panel:Show()
    assertTrue((ACD.__opens or 0) > 0, "the page never drew at all")
    assertEqual(ACD.__lastOpen.name, "MultiMeters-Profiles")
    local frame = ACD.__lastOpen.container and ACD.__lastOpen.container.frame
    assertTrue(frame ~= nil, "AceConfigDialog is handed an AceGUI container")
    assertTrue(frame:IsShown(), "the container AceConfigDialog fills is shown")
end)

-- ---------------------------------------------------------------------------
-- One write seam, shared with the CLI
-- ---------------------------------------------------------------------------

test("Options: a widget's set() routes through NS.SetByPath", function()
    local inst = T.load()
    local ctx = showSection(inst, "frame")

    -- Width is on Size and position, the page's FIRST tab (item 020). The tab is still clicked
    -- -- away and back -- and the widgets counted after it: the strip re-renders on select, and
    -- anything created before the click belongs to the tab we left.
    ctx.__tabKids[2]:__fire("OnClick")
    local before = #aceGUI(inst).__created
    ctx.__tabKids[1]:__fire("OnClick")

    local slider = findWidget(widgetsSince(inst, before), "Slider", inst.NS.L["Width (px)"])
    assertTrue(slider ~= nil, "the Frame page's Width slider was not rendered")

    local seen = {}
    local real = inst.NS.SetByPath
    inst.NS.SetByPath = function(path, value)
        seen[#seen + 1] = { path = path, value = value }
        return real(path, value)
    end
    slider:__fire("OnMouseUp", 350)
    inst.NS.SetByPath = real

    assertEqual(#seen, 1, "the panel must not reach the db behind the seam")
    assertEqual(seen[1].path, "window.frame.width")
    assertEqual(seen[1].value, 350)
    assertEqual(inst.NS.GetSetting("window.frame.width"), 350)
end)

test("Options: a checkbox's set() routes through NS.SetByPath too", function()
    local inst = T.load()
    -- The HEADER page, whose first tab (Title bar) carries a checkbox -- so this needs no tab
    -- click and is not coupled to tab order. (Frame's checkboxes live on its "Size and position"
    -- tab, and reaching them by index would break silently the day the tabs are reordered.) It
    -- used Show title bar until that row went (the owner's ruling D3, 2026-12-14); Use the skin's
    -- background is the tab's checkbox now. The file's own idiom above (panelFor, capture
    -- `before`, THEN render) rather than showPage, which renders before `before` is captured and
    -- would leave nothing in widgetsSince.
    showPage(inst, "windows")
    local before = #aceGUI(inst).__created
    assertTrue(inst.NS.Helpers.SelectSection("header"), "the Windows page lists no Header entry")

    local cb = findWidget(widgetsSince(inst, before), "CheckBox", inst.NS.L["Use the skin's background"])
    assertTrue(cb ~= nil)

    local seen = {}
    local real = inst.NS.SetByPath
    inst.NS.SetByPath = function(path, value)
        seen[#seen + 1] = path
        return real(path, value)
    end
    cb:__fire("OnValueChanged", false)
    inst.NS.SetByPath = real

    assertEqual(#seen, 1)
    assertEqual(seen[1], "window.header.bgColorFromSkin")
    assertFalse(inst.NS.GetSetting("window.header.bgColorFromSkin"))
end)

test("Options: applyDefault routes through the write seam, not around it", function()
    -- The seam is the settings runtime's Set (LibKa0s-Schema-1.0; NS.SetByPath is it too), and
    -- its ApplyDefault writes through that member rather than through the host's name, so the
    -- spy sits on the member.
    local inst = T.load()
    local S = inst.NS.SchemaRuntime
    local seen = {}
    local real = S.Set
    S.Set = function(path, value, id)
        seen[#seen + 1] = path
        return real(path, value, id)
    end
    inst.NS.Helpers.RestoreDefaults("frame", nil)
    S.Set = real

    assertTrue(#seen > 0, "the page reset wrote nothing")
    for _, path in ipairs(seen) do
        local row = inst.NS.FindSchemaRow(path)
        assertTrue(row ~= nil, path .. " is not a schema row")
        assertEqual(row.page, "frame", "a page reset must not reach past its own page")
    end
end)

test("Options: the panel and the CLI resolve a page's rows through the SAME function", function()
    -- rowsForPage is read off NS at call time; reaching for it on the library
    -- instance found nothing and fell through to a private inline loop — a second
    -- grouping rule that could not follow the schema's.
    local inst = T.load()
    local calls = 0
    local real = inst.NS.SchemaForPage
    inst.NS.SchemaForPage = function(...) calls = calls + 1; return real(...) end
    inst.NS.Helpers.RestoreDefaults("bars", nil)
    inst.NS.SchemaForPage = real
    assertTrue(calls > 0,
        "the descriptor's rowsForPage must resolve NS.SchemaForPage, not re-implement it")
end)

-- ---------------------------------------------------------------------------
-- The reset-all veto
-- ---------------------------------------------------------------------------

test("Options: skipRestoreAll vetoes the profiles page from a global reset", function()
    -- Resetting a profiles row deletes user data, which is not what "restore
    -- defaults" means to anyone (options-ui-§3). The schema ships no profiles row
    -- — AceDBOptions supplies those controls — so one is registered here, because
    -- a veto proven only against an empty set is a veto proven against nothing.
    local inst = T.load()
    inst.NS.RegisterSchemaRows({
        { path = "state.pretendProfileRow", type = "bool", default = false,
          sessionOnly = true, page = "profiles", label = "Pretend",
          get = function() return false end, set = function() end },
    })

    -- Spied on the runtime's Set, the member every reset writes through (see above).
    local S = inst.NS.SchemaRuntime
    local seen = {}
    local real = S.Set
    S.Set = function(path, value, id)
        seen[path] = (seen[path] or 0) + 1
        return real(path, value, id)
    end
    inst.NS.Helpers.RestoreAllDefaults()
    S.Set = real

    assertEqual(seen["state.pretendProfileRow"], nil,
        "a profiles row was reset — the veto is not wired to the descriptor")

    -- AND NOTHING THAT LIVES IN THE PROFILE. "Reset all settings" is a profile
    -- reset now, so writing each row's default first would announce
    -- CONFIG_CHANGED once per row for values about to be discarded whole. What
    -- the row walk is left with is the sessionOnly rows, which are the only
    -- settings a profile reset cannot reach — their storage is their own set().
    -- red under: a predicate that vetoes only the profiles page.
    assertEqual(seen["window.frame.width"], nil,
        "a profile-backed row was written just before the profile was discarded")
    assertEqual(seen["enabled"], nil)
    assertTrue(seen["state.testMode"] ~= nil,
        "the session-only rows still have to be swept row by row")
    assertTrue(seen["state.debugConsole"] ~= nil)
    assertTrue(seen["master.locked"] ~= nil,
        "Lock frame is a session row, so the sweep has to reach it too")
end)

test("Options: a global reset restores window POSITIONS, which no schema row owns", function()
    -- They come back with the rest of the profile now rather than from a
    -- ResetPositions call in afterRestoreAll, which is why this case still holds
    -- with that call gone.
    local inst = T.load()
    local NSi = inst.NS
    for _, w in ipairs(NSi.Database.GetWindows()) do
        w.frame.position = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 400, y = -300 }
    end
    NSi.Helpers.RestoreAllDefaults()
    for _, w in ipairs(NSi.Database.GetWindows()) do
        assertEqual(w.frame.position.point, "CENTER",
            "afterRestoreAll is the only hook that reaches a position")
        assertEqual(w.frame.position.x, 0)
    end
end)

-- ---------------------------------------------------------------------------
-- CreateOptionsPanel's own contract
-- ---------------------------------------------------------------------------

test("Options: CreateOptionsPanel is idempotent", function()
    local inst = T.load()
    local panelsBefore = #inst.NS.Helpers.__panels()
    inst.NS.CreateOptionsPanel()
    assertEqual(#inst.NS.Helpers.__panels(), panelsBefore,
        "a second call would double the RefreshAllPanels fan-out permanently")
end)

test("Options: CreateOptionsPanel runs the schema validator", function()
    local calls = 0
    local inst = T.load({ options = false })
    local real = inst.NS.ValidateSchema
    inst.NS.ValidateSchema = function(...) calls = calls + 1; return real(...) end
    inst.NS.CreateOptionsPanel()
    inst.NS.ValidateSchema = real
    assertEqual(calls, 1,
        "the descriptor's `validate` must reach NS.ValidateSchema; pointed at a Helpers member "
        .. "that does not exist, the check never ran in game at all")
end)

test("Options: AceGUI is resolved once and published for the page builders", function()
    local inst = T.load()
    assertTrue(inst.NS.AceGUI ~= nil,
        "library-stack-§4: resolve once and hand it over, rather than per page")
    -- Since LibKa0s v1.80.0 the handle is the skin library's proxy over AceGUI for this owner
    -- (SkinAce.lua __AttachSkinAce), so every widget a page acquires is painted for this addon's
    -- skin; it answers the real AceGUI underneath.
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    assertEqual(Skin.__aceProxy[inst.NS.AceGUI], inst.mocks.__libs["AceGUI-3.0"])
end)

test("Options: the descriptor tells the library the FOLDER name (LibKa0s#42)", function()
    -- `addonName` is the route OptionsIdList takes to this collection's own `info`
    -- help-mark art (Media.Icon builds Interface\AddOns\<addonName>\libs\LibKa0s\...).
    -- Nothing else on the descriptor is the folder: parentTitle is the brand and
    -- mainPanelName is a frame name. The value must be the first vararg, never a
    -- literal and never a display label like MasterControls' `addonName`. Latent
    -- here today -- no IdList on these pages carries `help` -- but the first help
    -- line anyone adds would otherwise draw the client's blue disc.
    -- red under: `local _, NS = ...` with no `addonName = addonName,` on the descriptor.
    local fh = assert(io.open((T.root or ".") .. "/settings/OptionsSetup.lua", "r"))
    local src = fh:read("*a"):gsub("%-%-[^\r\n]*", "")
    fh:close()
    assertTrue(src:match("^%s*local%s+addonName%s*,%s*NS%s*=%s*%.%.%.") ~= nil,
        "settings/OptionsSetup.lua must keep its first vararg as `addonName`")
    local body = src:match("local%s+descriptor%s*=%s*(%b{})")
    assertTrue(body ~= nil, "settings/OptionsSetup.lua no longer builds a `descriptor` table")
    assertTrue(body:match("addonName%s*=%s*addonName%s*,") ~= nil,
        "the Options descriptor does not pass addonName = addonName")
end)

test("Options: the help-mark and test-strip art, info, is declared and vendored", function()
    -- The library's loaded-addon guard catches a wrong folder name, not a wrong
    -- vendor path: a missing file under the right folder still draws nothing. Since
    -- LibKa0s v1.75.0 the build ships only the declared icons, so `info` must also
    -- be on the CLAUDE.md declaration, or the prune removes it.
    -- red under: an icon line without info, or a prune that removed info.tga
    local VendorSync = dofile((T.root or ".") .. "/tests/_kit/vendor_sync.lua")
    local doc = assert(io.open((T.root or ".") .. "/CLAUDE.md", "rb"))
    local decl, err = VendorSync.iconDeclaration(doc:read("*a"))
    doc:close()
    assertTrue(decl ~= nil, "CLAUDE.md carries no readable `LibKa0s icons:` line: " .. tostring(err))
    local declared = false
    for _, name in ipairs(decl.names or {}) do
        if name == "info" then declared = true end
    end
    assertTrue(declared, "the CLAUDE.md `LibKa0s icons:` line does not declare info")
    local fh = io.open((T.root or ".") .. "/libs/LibKa0s/media/icons/info.tga", "rb")
    assertTrue(fh ~= nil, "libs/LibKa0s/media/icons/info.tga is missing")
    if fh then fh:close() end
end)

test("Options: every media row asks for a Ka0sMedia_* picker, the two broadcast rows included",
function()
    -- red under: a schema row naming an LSM30_* type, or a composer that stopped writing the
    -- library's picker. The owner's ruling of 2026-11-01: Ka0sMedia_* is the one media picker.
    local inst = T.load()
    local byPath, seen = {}, { Font = 0, Border = 0, Statusbar = 0 }
    for _, row in ipairs(inst.NS.Schema) do
        byPath[row.path] = row
        local control = row.dialogControl
        assertTrue(control == nil or not control:find("^LSM30_"),
            row.path .. " still names " .. tostring(control))
        local kind = control and control:match("^Ka0sMedia_(%a+)$")
        if kind then seen[kind] = (seen[kind] or 0) + 1 end
    end
    assertEqual(byPath["window.barTexture"].dialogControl, "Ka0sMedia_Statusbar")
    assertEqual(byPath["window.font"].dialogControl, "Ka0sMedia_Font")
    assertEqual(byPath["window.frame.borderStyle"].dialogControl, "Ka0sMedia_Border")
    assertTrue(seen.Font > 1 and seen.Border > 1 and seen.Statusbar > 1,
        "the composed media rows did not arrive as Ka0sMedia_* types")
end)

test("Options: AceGUI-3.0-SharedMediaWidgets is gone from the load and the disk",
function()
    -- red under: restoring the TOC line or the folder.
    local root = T.root or "."
    local fh = assert(io.open(root .. "/MultiMeters.toc", "r"))
    local toc = fh:read("*a")
    fh:close()
    assertTrue(toc:find("SharedMediaWidgets", 1, true) == nil, "the TOC still loads the widgets")
    local xml = io.open(root .. "/libs/AceGUI-3.0-SharedMediaWidgets/widget.xml", "r")
    assertTrue(xml == nil, "libs/AceGUI-3.0-SharedMediaWidgets is still on disk")
    if xml then xml:close() end
end)
