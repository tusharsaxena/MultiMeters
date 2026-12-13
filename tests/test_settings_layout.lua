-- tests/test_settings_layout.lua
--
-- Item 020, the settings-layout pass: the words and the placements it settled,
-- pinned where tests/test_schema.lua's partition (tab order and counts) and its
-- subsection case do not already reach. tests/test_settings_pin.lua is the other
-- half: that suite proves nothing STORED moved; this one proves what the player
-- now READS. The cases at the end pin the 2026-12-09 settings rework, one per page it changed.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local function rowOf(NS, path)
    local row = NS.FindSchemaRow(path)
    assertTrue(row ~= nil, path .. " is not in the schema")
    return row
end

test("Layout: Frame's Size and position holds Size, then Position with the lock and the clamp, then Layer with the strata",
function()
    -- MUL-L01/L02, then the 2026-12-09 settings rework's C-10 (options-ui-§16's own Size, Position
    -- and Layer names; Layer stays one row, the more specific clause read over options-ui-§7).
    -- red under: the lock left on a tab of its own, strata back among the sizes, or Frame strata
    -- folded into Position.
    local NS = T.load().NS
    local L = NS.L
    local got = {}
    for _, row in ipairs(NS.SchemaForPage("frame")) do
        if row.group == L["Size and position"] then got[#got + 1] = row.subgroup .. ":" .. row.path end
    end
    assertEqual(table.concat(got, ","), table.concat({
        L["Size"] .. ":window.frame.width", L["Size"] .. ":window.frame.height",
        L["Size"] .. ":window.frame.scale", L["Size"] .. ":window.frame.alpha",
        L["Size"] .. ":window.frame.padding",
        L["Position"] .. ":window.frame.locked", L["Position"] .. ":window.frame.clampToScreen",
        L["Layer"] .. ":window.frame.strata",
    }, ","))
    assertTrue(rowOf(NS, "window.frame.strata").startsLine, "Frame strata does not open its own line")
    -- MUL-L-new3: the per-window pair names its object and says what multiplies it.
    assertEqual(rowOf(NS, "window.frame.scale").label, L["Window scale"])
    assertEqual(rowOf(NS, "window.frame.alpha").label, L["Window opacity"])
    assertTrue(rowOf(NS, "window.frame.scale").desc:find(
        "Multiplied by Master scale on the General page > Master controls.", 1, true) ~= nil)
    assertTrue(rowOf(NS, "window.frame.alpha").desc:find(
        "Multiplied by Master opacity on the General page > Master controls.", 1, true) ~= nil)
end)

test("Layout: Death timestamps lives on Tooltip > Contents > Deaths, first and on its own line", function()
    -- MUL-L09/L13. The PATH is unchanged (window.text.deathTimeFormat); only its page moved.
    -- red under: the row left on Bars, or the killer pair sharing its line.
    local NS = T.load().NS
    local L = NS.L
    local row = rowOf(NS, "window.text.deathTimeFormat")
    assertEqual(row.page, "tooltip")
    assertEqual(row.group, L["Contents"])
    assertEqual(row.subgroup, L["Deaths"])
    assertTrue(row.startsLine, "Death timestamps does not open its own line")
    assertTrue(row.desc:find("Also used by the death list in the window's breakdown.", 1, true) ~= nil)
    local deaths = {}
    for _, r in ipairs(NS.SchemaForPage("tooltip")) do
        if r.subgroup == L["Deaths"] then deaths[#deaths + 1] = r.path end
    end
    assertEqual(table.concat(deaths, ","),
        "window.text.deathTimeFormat,window.tooltip.showDeathCaster,window.tooltip.showDeathSpell")
    assertTrue(rowOf(NS, "window.tooltip.showDeathCaster").startsLine,
        "Name the killer does not open the line after Death timestamps")
    assertEqual(rowOf(NS, "window.tooltip.showDeathSpell").label, L["Name the killing spell"])
    assertEqual(rowOf(NS, "window.tooltip.showAllStatsOnName").label, L["Show all statistics on name hover"])
end)

test("Layout: the composed font blocks wear options-ui-§16's canonical labels", function()
    -- MUL-L-new1: the overrides are gone, so the composer's words show. red under: a `labels`
    -- override put back on any of the four font blocks, or a mode row still saying Text color mode.
    local NS = T.load().NS
    local L = NS.L
    local blocks = {
        { "window.header.", { color = "color", outline = "outline", shadow = "shadow" } },
        { "window.text.", { color = "color", outline = "outline", shadow = "shadow" } },
        { "window.tooltip.", { color = "textColor", outline = "fontOutline", shadow = "fontShadow" } },
        { "window.columnHeader.", { color = "color", outline = "outline", shadow = "shadow" } },
    }
    for _, b in ipairs(blocks) do
        local p, k = b[1], b[2]
        assertEqual(rowOf(NS, p .. k.color).label, "Font color", p .. " color")
        assertEqual(rowOf(NS, p .. k.outline).label, "Font flags", p .. " flags")
        assertEqual(rowOf(NS, p .. k.shadow).label, "Font shadow", p .. " shadow")
        assertEqual(rowOf(NS, p .. "colorMode").label, L["Font color mode"], p .. " color mode")
    end
end)

test("Layout: the relabels of the pass", function()
    -- One assertion per relabel, so a reverted word is a named failure.
    local NS = T.load().NS
    local L = NS.L
    local want = {
        ["window.header.align"]             = "Text alignment",           -- L06
        ["window.header.height"]            = "Title bar height (px)",    -- L25, S-1
        ["window.header.bgColor"]           = "Title bar background",     -- L25
        ["window.bars.border"]              = "Show border",              -- L26
        ["window.text.maxNameLength"]       = "Maximum name length (characters)", -- L27, S-1
        ["window.tooltip.offsetX"]          = "X offset (px)",            -- L-new2, S-1
        ["window.tooltip.offsetY"]          = "Y offset (px)",            -- L-new2, S-1
        ["window.tooltip.barSpacing"]       = "Line spacing (px)",        -- L12, S-1
        ["window.tooltip.barBorderStyle"]   = "Border style",             -- L12
        ["window.tooltip.barBorderSize"]    = "Border thickness (px)",    -- L12, S-2
        ["window.tooltip.barBorderColor"]   = "Border color",             -- L12
        ["window.tooltip.barBorderColorMode"] = "Border color mode",      -- L12
        ["window.tooltip.barBgColor"]       = "Background color",         -- L12
        ["window.tooltip.barBgColorMode"]   = "Background color mode",    -- L12
        ["window.tooltip.barBgAlpha"]       = "Background opacity",       -- L12
        ["window.frame.showSegmentText"]    = "Show fight name",          -- L08
        ["master.alpha"]                    = "Master opacity",           -- CALL-02, quoted by L-new3
    }
    for path, label in pairs(want) do
        assertEqual(rowOf(NS, path).label, L[label], path)
    end
    -- Text alignment moved to the END of its tab, after the composed block (L06). The tab is
    -- Header > Text since the 2026-12-09 settings rework (C-3).
    local last
    for _, r in ipairs(NS.SchemaForPage("header")) do
        if r.group == L["Text"] then last = r end
    end
    assertEqual(last.path, "window.header.alignFromSkin", "its companion closes the tab, behind it")
    local align
    for _, r in ipairs(NS.SchemaForPage("header")) do
        if r.path == "window.header.align" then align = r end
    end
    assertTrue(align.startsLine, "Text alignment does not open its own line")
    -- L07, L29: the tooltips that described the wrong surface or a removed click target.
    -- The title bar's dependent tail follows it (LibKa0s#135, MM-RV130-1).
    assertEqual(rowOf(NS, "window.header.font").desc, L["Font for the window's title and the fight name beside it."]
        .. " " .. L["Needs Show title bar (Header > Title bar)."])
    assertTrue(rowOf(NS, "window.frame.showSegment").desc:find("turned on and off by Show fight name", 1, true) ~= nil)
    -- L28: the fade toggle opens its own line under Control size, and the pair below it opens
    -- its own. One Size and opacity heading since the 2026-12-09 settings rework (C-5).
    local hover, alpha = rowOf(NS, "window.frame.hoverReveal"), rowOf(NS, "window.frame.controlAlpha")
    assertEqual(hover.subgroup, L["Size and opacity"])
    assertTrue(hover.startsLine and alpha.startsLine, "Reveal controls on hover does not sit alone")
end)

test("Layout: every color mode that offers Per-statistic says where that palette is edited", function()
    -- MUL-L21. red under: a mode row with `stat` in its values and no route to the palette.
    local NS = T.load().NS
    local n = 0
    for _, row in ipairs(NS.Schema) do
        if type(row.values) == "table" and row.values.stat ~= nil then
            n = n + 1
            assertTrue((row.desc or ""):find("Per-statistic colors are set on the General page > Statistic colors.", 1, true) ~= nil,
                row.path .. " offers Per-statistic and does not say where the palette is")
        end
    end
    assertTrue(n >= 8, "fewer Per-statistic modes than the bars, text, tooltip and column header carry")
end)

-- ---------------------------------------------------------------------------
-- The 2026-12-09 settings rework (docs/settings-rework/2026-12-09/): one case per page it
-- changed, pinning the page's strip and, for each tab it touched, every row in declaration
-- order with its heading. A row's place on a line follows from that order (the flow pairs rows
-- two to a line and a `startsLine` row opens one), so the order IS the layout the player reads.
-- ---------------------------------------------------------------------------

--- The page's tab strip, in partition order.
local function stripOf(NS, page)
    local order, seen = {}, {}
    for _, r in ipairs(NS.SchemaForPage(page)) do
        if not seen[r.group] then seen[r.group] = true; order[#order + 1] = r.group end
    end
    return table.concat(order, "|")
end

--- One tab's rows, as "heading:path" in declaration order ("-" for an unheaded row).
local function tabOf(NS, page, group)
    local out = {}
    for _, r in ipairs(NS.SchemaForPage(page)) do
        if r.group == group then out[#out + 1] = (r.subgroup or "-") .. ":" .. r.path end
    end
    return table.concat(out, ",")
end

--- "heading:path" for each path under one heading.
local function under(heading, paths)
    local out = {}
    for i, p in ipairs(paths) do out[i] = heading .. ":" .. p end
    return table.concat(out, ",")
end

test("Rework: General's strip, and Behavior heads its two data rows Meter data over Simulator", function()
    -- C-1. red under: the Meter data heading dropped (the pair unheaded over Simulator again), or
    -- a Behavior row moved off the page.
    local NS = T.load().NS
    local L = NS.L
    assertEqual(stripOf(NS, "general"), table.concat({ L["Master controls"], L["Behavior"],
        L["Statistic colors"], NS.SKIN_TAB }, "|"))
    assertEqual(tabOf(NS, "general", L["Behavior"]), table.concat({
        under(L["Meter data"], { "data.mergePets", "data.throttle" }),
        under(L["Simulator"], { "sim.stepDelay" }) }, ","))
    assertEqual(rowOf(NS, "data.throttle").label, L["Refresh interval (seconds)"], "S-1")
end)

test("Rework: Frame's strip, Size and position under Size, Position and Layer, and Rows' companions beside their switches",
function()
    -- C-10 and C-6. red under: Geometry or Placement back, Frame strata folded into Position,
    -- or Highlight on mouseover declared between the two skin pairs again (which pushes Use the
    -- skin's row stripe onto a line of its own, away from Alternating background).
    local NS = T.load().NS
    local L = NS.L
    assertEqual(stripOf(NS, "frame"), table.concat({ L["Size and position"], L["Quick style"],
        L["Background and border"], L["Rows"] }, "|"))
    assertEqual(tabOf(NS, "frame", L["Size and position"]), table.concat({
        under(L["Size"], { "window.frame.width", "window.frame.height", "window.frame.scale",
            "window.frame.alpha", "window.frame.padding" }),
        under(L["Position"], { "window.frame.locked", "window.frame.clampToScreen" }),
        under(L["Layer"], { "window.frame.strata" }) }, ","))
    assertEqual(tabOf(NS, "frame", L["Rows"]), table.concat({
        under(L["Grid"], { "window.rows.height", "window.rows.spacing", "window.rows.maxRows",
            "window.rows.growthDirection", "window.rows.alwaysShowSelf" }),
        under(L["Highlighting"], { "window.rows.highlightSelf", "window.rows.highlightSelfFromSkin",
            "window.rows.alternatingBackground", "window.rows.alternatingBackgroundFromSkin",
            "window.rows.mouseoverHighlight" }) }, ","))
    -- S-1: the pixel dials name their unit.
    for path, label in pairs({ ["window.frame.width"] = "Width (px)", ["window.frame.height"] = "Height (px)",
                               ["window.frame.padding"] = "Padding (px)", ["window.rows.height"] = "Row height (px)",
                               ["window.rows.spacing"] = "Row spacing (px)" }) do
        assertEqual(rowOf(NS, path).label, L[label], path)
    end
    -- S-2: the window border's thickness wears the composer's canonical label, no override.
    assertEqual(rowOf(NS, "window.frame.borderSize").label, "Border thickness (px)")
end)

test("Rework: Header's strip reads Title bar, Text, Controls, and Controls ends on one Size and opacity heading",
function()
    -- C-3 and C-5. red under: the tab still named Title text (options-ui-§16 names a tab styling a
    -- surface's text Text), or Control size back under a one-row Size heading of its own.
    local NS = T.load().NS
    local L = NS.L
    assertEqual(stripOf(NS, "header"), table.concat({ L["Title bar"], L["Text"], L["Controls"] }, "|"))
    local shown = {}
    for _, r in ipairs(NS.Schema) do
        if r.page == "header" and r.group == L["Controls"] and r.subgroup == L["Shown"] and not r.hidden then
            shown[#shown + 1] = r.path
        end
    end
    assertEqual(tabOf(NS, "header", L["Controls"]), table.concat({
        under(L["Shown"], shown),
        under(L["Color"], { "window.frame.controlColor", "window.frame.controlColorMode",
            "window.frame.controlHoverColor", "window.frame.controlHoverColorMode" }),
        under(L["Size and opacity"], { "window.frame.controlSize", "window.frame.hoverReveal",
            "window.frame.controlAlpha", "window.frame.controlHoverAlpha" }) }, ","))
    assertTrue(rowOf(NS, "window.frame.controlSize").startsLine, "Control size does not open the heading's line")
    assertEqual(rowOf(NS, "window.frame.controlSize").label, L["Control size (px)"], "S-1")
end)

test("Rework: Bars' strip, and Text > Font keeps the three skin companions together, Text opacity last", function()
    -- C-7 and C-10. red under: Text opacity declared first of the block's extra again (it wedges
    -- itself between Use the skin's font and the two companions), or the heading still Style.
    local NS = T.load().NS
    local L = NS.L
    assertEqual(stripOf(NS, "bars"), table.concat({ L["Bar"], L["Text"], L["Icons"] }, "|"))
    assertEqual(tabOf(NS, "bars", L["Text"]), table.concat({
        under(L["Content"], { "window.text.leftSlot", "window.text.rightSlot",
            "window.text.numberFormat", "window.text.maxNameLength" }),
        under(L["Font"], { "window.text.font", "window.text.size", "window.text.color",
            "window.text.colorMode", "window.text.outline", "window.text.shadow",
            "window.text.fontFromSkin", "window.text.colorFromSkin", "window.text.shadowFromSkin",
            "window.text.alpha" }) }, ","))
    -- C-9: the number format says it reaches the tooltip too.
    assertTrue(rowOf(NS, "window.text.numberFormat").desc:find("The tooltip's numbers use it too.", 1, true) ~= nil,
        "Number format does not say the tooltip reads it")
    assertEqual(rowOf(NS, "window.icons.size").label, L["Icon size (px)"], "S-1")
    assertEqual(rowOf(NS, "window.bars.borderThickness").label, "Border thickness (px)", "S-2")
end)

test("Rework: Tooltip's strip, Contents on two headings, and Bar > Background mirroring Bars > Bar", function()
    -- C-5b and C-8. red under: a one-row Player name heading back over Show all statistics on name
    -- hover, or the background companion declared after its opacity again.
    local NS = T.load().NS
    local L = NS.L
    assertEqual(stripOf(NS, "tooltip"), table.concat({ L["General"], L["Contents"], L["Bar"], L["Text"] }, "|"))
    assertEqual(tabOf(NS, "tooltip", L["Contents"]), table.concat({
        under(L["Breakdown"], { "window.tooltip.showSpells", "window.tooltip.maxSpells",
            "window.tooltip.showTargets", "window.tooltip.maxTargets", "window.tooltip.showAllStatsOnName" }),
        under(L["Deaths"], { "window.text.deathTimeFormat", "window.tooltip.showDeathCaster",
            "window.tooltip.showDeathSpell" }) }, ","))
    assertTrue(rowOf(NS, "window.tooltip.showAllStatsOnName").startsLine,
        "Show all statistics on name hover shares a line with Maximum targets")
    local bg = {}
    for _, r in ipairs(NS.SchemaForPage("tooltip")) do
        if r.group == L["Bar"] and r.subgroup == L["Background"] then bg[#bg + 1] = r.path end
    end
    assertEqual(table.concat(bg, ","), "window.tooltip.barBgColor,window.tooltip.barBgColorMode,"
        .. "window.tooltip.barBgColorFromSkin,window.tooltip.barBgAlpha")
    assertEqual(rowOf(NS, "window.tooltip.maxSpells").label, L["Maximum spells (0 = all)"], "S-1")
end)

test("Rework: Columns' Column header tab heads its font block Font", function()
    -- C-10 (the strip itself, Column list then Column header, is tests/test_columns.lua's). red
    -- under: the heading still Text, the word the collection uses for the tab rather than the block.
    local NS = T.load().NS
    local L = NS.L
    local heads, seen = {}, {}
    for _, r in ipairs(NS.SchemaForPage("columns")) do
        if r.group == L["Column header"] and not seen[r.subgroup] then
            seen[r.subgroup] = true; heads[#heads + 1] = r.subgroup
        end
    end
    assertEqual(table.concat(heads, "|"), L["Font"] .. "|" .. L["Background"])
end)

test("Layout: every Header row but Show title bar says it needs the title bar", function()
    -- LibKa0s#135, MM-RV130-1 (options-ui-§21, Dependent rows). With Show title bar off the title,
    -- its text and every control are hidden, so each row says so in its own tooltip: the bare tail
    -- on the Title bar tab, the tail with its location on Text and Controls. Composed rows take it
    -- through the composer's `needs`, the dressed and hand-written ones through needsTitleBar.
    -- red under: a Header row whose tooltip lacks its tail, or carries the other form.
    local NS = T.load().NS
    local L = NS.L
    local here = " " .. L["Needs Show title bar."]
    local away = " " .. L["Needs Show title bar (Header > Title bar)."]
    local checked, composed = 0, 0
    for _, r in ipairs(NS.SchemaForPage("header")) do
        if not r.hidden and r.path ~= "window.header.show" then
            local tip = r.tooltip or r.desc or ""
            local tail = (r.group == L["Title bar"]) and here or away
            -- Present, not necessarily last: settings/Schema_General.lua's one pass appends the
            -- swatch note to every color row after this tail.
            assertTrue(tip:find(tail, 1, true) ~= nil, r.path .. " has no title bar tail: " .. tip)
            assertEqual(select(2, tip:gsub("Needs Show title bar", "")), 1, r.path .. " carries the tail twice")
            checked = checked + 1
            if r.composed then composed = composed + 1 end
        end
    end
    assertTrue(checked >= 25, "the Header page lost rows: " .. checked)
    assertTrue(composed > 0, "no composed row was checked, so the composer's `needs` went untested")
    assertEqual(rowOf(NS, "window.header.show").desc, L["Draw the title strip along the top of the window."],
        "the parent itself carries no tail")
end)
