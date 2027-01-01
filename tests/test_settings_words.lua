-- tests/test_settings_words.lua
--
-- What a settings row says to the player who hovers it (options-ui-§21, §32, §33), read the way the
-- panel reads it: the row's words, then "Default: <value>." worked out by the library, then the fixed
-- tails. The first cases hold for every drawn row; the ones after them pin the words the owner ruled in
-- on 2026-12-31, one case per tab (docs/settings/2026-12-30/).

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- The tooltip body the panel shows for `row` (libs/LibKa0s/OptionsWidgets.lua's tooltipBody).
local function tipOf(inst, row)
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    return lib.__withDefault(row, row.tooltip or row.desc)
end

--- Every row the flow engine draws on a page of its own.
local function drawnRows(NS)
    local out = {}
    for _, row in ipairs(NS.Schema) do
        if not row.hidden and not row.skipRender then out[#out + 1] = row end
    end
    return out
end

--- The rows that say no default, and why, is settings/Schema_General.lua's `saysDefault`.
local function mayOmitDefault(L, row)
    return row.type == "color" or row.group == L["Quick style"] or row.path == "window.name"
end

test("Words: every drawn setting says its own default once, straight after what it does", function()
    -- options-ui-§32, anti-pattern #146. The library works the value out from the row's `default`, so
    -- what this holds is that every row is stamped for it and none is left out by accident.
    -- red under: dropping the `defaultAfter` stamp in settings/Schema_General.lua's last pass.
    local inst = T.load()
    local NS, L = inst.NS, inst.NS.L
    local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
    local said = 0
    for _, row in ipairs(drawnRows(NS)) do
        if not mayOmitDefault(L, row) then
            local tip, want = tipOf(inst, row), lib.__defaultSentence(row)
            assertTrue(want ~= nil, row.path .. " has a default no sentence can carry")
            local at = tip:find("Default: ", 1, true)
            assertTrue(at ~= nil, row.path .. " does not say its default")
            assertEqual(tip:sub(at, at + #want - 1), want, row.path .. "'s default sentence")
            assertTrue(tip:find("Default: ", at + 1, true) == nil, row.path .. " says its default twice")
            said = said + 1
        end
    end
    assertTrue(said >= 150, "only " .. said .. " rows were checked")
end)

test("Words: only a fixed sentence follows a default", function()
    -- options-ui-§32's order: the words, the default, then the tails and nothing else.
    -- red under: appending a tail to `desc` before the stamp is taken.
    local inst = T.load()
    local TAILS = { "Needs ", "Multiplied by ", "Per-statistic colors are set on ", "Not read while " }
    for _, row in ipairs(drawnRows(inst.NS)) do
        local tip = tipOf(inst, row) or ""
        local lib = inst.mocks.LibStub("LibKa0s-Options-1.0")
        local want = lib.__defaultSentence(row)
        local at = want and tip:find(want, 1, true)
        local rest = at and tip:sub(at + #want + 1) or ""
        if rest ~= "" then
            local known = false
            for _, tail in ipairs(TAILS) do known = known or rest:sub(1, #tail) == tail end
            assertTrue(known, row.path .. " goes on after its default with: " .. rest)
        end
    end
end)

test("Words: a Quick style broadcast and the window's name say no default", function()
    -- A broadcast holds the last value sent, and every window is created with a name of its own, so a
    -- default there would be untrue. red under: stamping every row alike.
    local inst = T.load()
    local L = inst.NS.L
    for _, row in ipairs(drawnRows(inst.NS)) do
        if row.type ~= "color" and mayOmitDefault(L, row) then
            assertTrue((tipOf(inst, row) or ""):find("Default: ", 1, true) == nil, row.path)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- The rows a setting governs (options-ui-§21: grayed, and said so)
-- ---------------------------------------------------------------------------

--- Whether `row` is gray now, read the way the panel reads `disabledIf`: a path or a predicate.
local function gray(NS, row)
    if type(row.disabledIf) == "string" then return NS.GetSetting(row.disabledIf) == true end
    return type(row.disabledIf) == "function" and row.disabledIf(row) == true
end

--- Each path is live while `parent` holds `on` and gray while it holds `off`, and ends on `tail`.
local function assertGoverned(inst, paths, parent, on, off, tail)
    local NS = inst.NS
    for _, path in ipairs(paths) do
        local row = NS.FindSchemaRow(path)
        assertTrue(NS.SetByPath(parent, on) ~= false, parent)
        assertEqual(gray(NS, row), false, path .. " is gray while " .. parent .. " is " .. tostring(on))
        assertTrue(NS.SetByPath(parent, off) ~= false, parent)
        assertEqual(gray(NS, row), true, path .. " is live while " .. parent .. " is " .. tostring(off))
        if tail then
            local tip = tipOf(inst, row)
            assertEqual(tip:sub(-#tail), tail, path .. "'s last sentence")
        end
    end
end

test("Governed: Tooltip > General's rows need Show tooltips", function()
    -- D-1. red under: a row without its `disabledIf`, or without the sentence.
    assertGoverned(T.load(), { "window.tooltip.anchor", "window.tooltip.scale", "window.tooltip.offsetX",
        "window.tooltip.offsetY", "window.tooltip.hideInCombat" }, "window.tooltip.show", true, false,
        " Needs Show tooltips.")
end)

test("Governed: the window's Border style and thickness need a color mode other than Skin", function()
    -- D-7. Under Skin the Shell draws the skin's whole edge and neither row is read.
    -- red under: either row without its predicate, or one that reads Skin only.
    local inst = T.load()
    local paths = { "window.frame.borderStyle", "window.frame.borderSize" }
    local tail = " Needs Border color mode set to Class color or Custom color."
    assertGoverned(inst, paths, "window.frame.borderColorMode", "class", "skin", tail)
    assertGoverned(inst, paths, "window.frame.borderColorMode", "custom", "skin", tail)
end)

test("Governed: Control opacity needs Reveal controls on hover", function()
    -- D-11. With nothing faded there is no faded opacity (modules/HeaderControls.lua's stripAlphas).
    -- red under: the row live with the reveal off, as it was.
    assertGoverned(T.load(), { "window.frame.controlAlpha" }, "window.frame.hoverReveal", true, false,
        " Needs Reveal controls on hover.")
end)

test("Governed: a cell border's style, thickness and skin companion need Show border", function()
    -- D-12. Shown means the stored switch, or a skin whose own bar border draws whatever it says.
    -- red under: a row live with no border drawn; the library's own rule lost (the skin's style and
    -- thickness are not the player's while Use the skin's border draws them); or the three rows gray
    -- under a skin that draws its border with Show border off.
    local inst = T.load()
    local NS = inst.NS
    local STYLE, SIZE, SKIN = "window.bars.borderStyle", "window.bars.borderThickness", "window.bars.borderStyleFromSkin"
    assertGoverned(inst, { STYLE, SIZE, SKIN }, "window.bars.border", true, false, " Needs Show border.")

    inst.mocks.LibStub("LibKa0s-Skin-1.0", true):SetChoice("MultiMeters", "ka0s", "azeroth")
    NS.SetByPath("window.bars.border", false)
    assertEqual(gray(NS, NS.FindSchemaRow(SKIN)), false, "the skin draws a border, so its companion is live")
    assertEqual(gray(NS, NS.FindSchemaRow(STYLE)), true, "the skin's style, not the player's")
    NS.SetByPath(SKIN, false)
    assertEqual(gray(NS, NS.FindSchemaRow(STYLE)), true, "neither the skin nor the switch draws a border now")
    NS.SetByPath("window.bars.border", true)
    assertEqual(gray(NS, NS.FindSchemaRow(STYLE)), false, "the player's style is drawn")
end)

test("Governed: the icon's position, border and size need Show icon", function()
    -- D-14. red under: any of the three left live with no icon drawn.
    assertGoverned(T.load(), { "window.icons.position", "window.icons.borderFromSkin", "window.icons.size" },
        "window.icons.showIcon", true, false, " Needs Show icon.")
end)

test("Governed: each Maximum row needs the list it caps", function()
    -- D-16. Show targets ships off, so its slider was dead as shipped. Maximum deaths has no switch.
    -- red under: either row live while its list is off.
    local inst = T.load()
    assertGoverned(inst, { "window.tooltip.maxSpells" }, "window.tooltip.showSpells", true, false,
        " Needs Show spell breakdown.")
    assertGoverned(inst, { "window.tooltip.maxTargets" }, "window.tooltip.showTargets", true, false,
        " Needs Show targets.")
end)

-- ---------------------------------------------------------------------------
-- The words, one case per tab (docs/settings/2026-12-30/, D-6 to D-22)
-- ---------------------------------------------------------------------------

--- Each entry is a path, its label and its whole tooltip as the player reads it.
local function assertWords(inst, want)
    for _, entry in ipairs(want) do
        local row = inst.NS.FindSchemaRow(entry[1])
        assertTrue(row ~= nil, entry[1] .. " is not in the schema")
        assertEqual(row.label:gsub("^|T.-|t ", ""), entry[2], entry[1] .. "'s label")
        assertEqual(tipOf(inst, row), entry[3], entry[1] .. "'s tooltip")
    end
end

test("Words: Windows > Frame > Size and position (D-6)", function()
    -- red under: an old sentence, or Lock window, which the game does not call the setting
    assertWords(T.load(), {
        { "window.frame.width", "Width (px)",
            "Width of the window, in pixels. Default: 694 px." },
        { "window.frame.height", "Height (px)",
            "Height of the window, in pixels. Default: 228 px." },
        { "window.frame.scale", "Window scale",
            "Scale of the whole window. Default: 1. Multiplied by Master scale on the General page > Master controls." },
        { "window.frame.alpha", "Window opacity",
            "Opacity of the whole window. Default: 100%. Multiplied by Master opacity on the General page > Master controls." },
        { "window.frame.padding", "Padding (px)",
            "Gap between the window's edge and the rows inside it, in pixels. Default: 6 px." },
        { "window.frame.locked", "Lock this window",
            "Stop this window being dragged or resized. Lock frame on the General page > Master controls does the same for every window at once. Default: off." },
        { "window.frame.clampToScreen", "Keep on screen",
            "Keep the window from being dragged off the edge of the screen. Default: on." },
        { "window.frame.strata", "Frame strata",
            "The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. Default: Medium." },
    })
end)

test("Words: Windows > Frame > Background and border (D-7)", function()
    -- red under: an old sentence, or a needs tail lost from the border rows
    assertWords(T.load(), {
        { "window.frame.backdropColorMode", "Background color mode",
            "What colors the fill inside the window. Skin is the skin's own window fill. Class color is your own class. Default: Skin." },
        { "window.frame.borderStyle", "Border style",
            "Border texture drawn around the window. Default: Blizzard Tooltip. Needs Border color mode set to Class color or Custom color." },
        { "window.frame.borderSize", "Border thickness (px)",
            "Thickness of the window's border, in pixels. Default: 2 px. Needs Border color mode set to Class color or Custom color." },
        { "window.frame.borderColorMode", "Border color mode",
            "What draws the edge around the window. Skin is the skin's own edge, with its style, thickness and color. Class color is your own class. Default: Skin." },
    })
end)

test("Words: Windows > Frame > Rows (D-8)", function()
    -- red under: an old sentence, or a label that hides what 0 means
    assertWords(T.load(), {
        { "window.rows.height", "Row height (px)",
            "Height of one row, in pixels. The column header strip is as tall as a row. Default: 16 px." },
        { "window.rows.spacing", "Row spacing (px)",
            "Gap between the rows, in pixels. Default: 1 px." },
        { "window.rows.maxRows", "Maximum rows (0 = as many as fit)",
            "The most rows this window draws, up to 40. Default: 0." },
        { "window.rows.growthDirection", "Growth direction",
            "Whether rows stack downward from the header or upward from the bottom. Default: Down." },
        { "window.rows.alwaysShowSelf", "Always show yourself",
            "Keep your own row visible even when it would fall outside the maximum row count. Default: on." },
        { "window.rows.highlightSelf", "Highlight yourself",
            "Mark your own row so it stands out at a glance. Default: off." },
        { "window.rows.highlightSelfFromSkin", "Use the skin's row marker",
            "Mark your own row in a skin that draws a marker, even with Highlight yourself off. Ka0s Default draws none. Default: on." },
        { "window.rows.alternatingBackground", "Alternating background",
            "Shade every other row slightly so the grid is easier to read across. Sits behind each cell's bar background (Windows > Bars > Bar), so a strong tint there will hide it. Default: off." },
        { "window.rows.alternatingBackgroundFromSkin", "Use the skin's row stripe",
            "Shade every other row in a skin that draws a stripe, even with Alternating background off. Ka0s Default draws none. Default: on." },
        { "window.rows.mouseoverHighlight", "Highlight on mouseover",
            "Brighten the row under the cursor. Default: on." },
    })
end)

test("Words: Windows > Header > Title bar (D-9)", function()
    -- red under: the swatch still told about a color mode it does not have, or the Layout heading back
    assertWords(T.load(), {
        { "window.header.height", "Title bar height (px)",
            "Height of the title bar, in pixels. Default: 26 px." },
        { "window.header.bgColor", "Background color",
            "Color drawn behind the title bar. The column header strip has its own, on Windows > Columns > Column header. Not read while Use the skin's background is on." },
        { "window.header.bgColorFromSkin", "Use the skin's background",
            "Draw the title bar in the skin's title bar color. Background color is kept but not read while this is on. Default: on." },
    })
end)

test("Words: the Title bar tab is one subject, under no heading", function()
    -- D-9. red under: a `subgroup` back on any of the three rows.
    local NS = T.load().NS
    local seen = 0
    for _, row in ipairs(NS.SchemaForPage("header")) do
        if row.group == NS.L["Title bar"] then
            seen = seen + 1
            assertTrue(row.subgroup == nil, row.path .. " stands under a heading")
        end
    end
    assertEqual(seen, 3)
end)

test("Words: Windows > Header > Text (D-10)", function()
    -- red under: an old sentence, or the companion naming a row called Draw shadow, which there is not
    assertWords(T.load(), {
        { "window.header.size", "Font size",
            "Height of the text, in points. Default: 12." },
        { "window.header.colorMode", "Font color mode",
            "What colors the window's title and the fight name beside it. Skin is the skin's title color. Class color is your own class. Default: Skin." },
        { "window.header.shadowFromSkin", "Use the skin's shadow",
            "Draw the title in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on." },
        { "window.header.align", "Text alignment",
            "Where the window's title and the fight name beside it sit in the title bar. Not read while Use the skin's alignment is on. Default: Left." },
        { "window.header.alignFromSkin", "Use the skin's alignment",
            "Place the title where the skin places a title. Text alignment is kept but not read while this is on. Default: off." },
    })
end)

test("Words: Windows > Header > Controls (D-11)", function()
    -- red under: an old sentence, or an opacity that argues its design
    assertWords(T.load(), {
        { "window.frame.showSegmentText", "Show fight name",
            "Name the fight this window is showing, in the header to the left of the controls. Default: on." },
        { "window.frame.showExport", "Show export",
            "Export this window's segment to CSV or to chat. Default: on." },
        { "window.frame.showReset", "Show reset",
            "Clear every recorded combat session. It asks first, because the game's own meter data goes too. Default: on." },
        { "window.frame.showSegment", "Show segment picker",
            "Choose which fight this window shows. The fight name beside the buttons is turned on and off by Show fight name. Default: on." },
        { "window.frame.showSettings", "Show settings",
            "Open this addon's settings at the window you clicked. Default: on." },
        { "window.frame.showLock", "Show lock",
            "Lock or unlock the window for dragging. Default: on." },
        { "window.frame.showMinimize", "Show minimize",
            "Collapse the window to its title bar and back. Default: on." },
        { "window.frame.closeButton", "Show close",
            "Draw a close button in the title bar. Default: on." },
        { "window.frame.controlColorMode", "Control color mode",
            "What colors the header controls at rest. Skin is the skin's icon color. Default: Skin." },
        { "window.frame.controlHoverColorMode", "Control hover color mode",
            "What colors a header control while the pointer is over it. Skin is the skin's hover color. Default: Skin." },
        { "window.frame.controlSize", "Control size (px)",
            "Size of each header control, in pixels. Default: 18 px." },
        { "window.frame.hoverReveal", "Reveal controls on hover",
            "Fade every control except the one under the pointer. Off keeps them all visible. Default: off." },
        { "window.frame.controlAlpha", "Control opacity",
            "Opacity of the controls the pointer is not over. Default: 25%. Needs Reveal controls on hover." },
        { "window.frame.controlHoverAlpha", "Control hover opacity",
            "Opacity of the control under the pointer. With Reveal controls on hover off, every control is drawn at this. Default: 100%." },
    })
end)

test("Words: Windows > Bars > Bar (D-12)", function()
    -- red under: a tooltip that tells the setting's history, or a border row without its Needs line
    assertWords(T.load(), {
        { "window.bars.colorMode", "Bar color mode",
            "Color bars by the player's class, by which statistic the column shows, or with one color everywhere. Default: Class color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.bars.fillDirection", "Fill direction",
            "Which edge of the cell each bar grows from. Default: Left." },
        { "window.bars.animate", "Animate bar fills",
            "Slide each bar to its new length between refreshes instead of jumping. It works in combat. Default: on." },
        { "window.bars.animateRank", "Slide rows to new ranks",
            "When the order changes, each row glides from its old place to its new one instead of jumping. In combat a row is followed by class and spec, so two players of the same class and spec do not slide. Watch it with /mm sim start ranks. Default: on." },
        { "window.bars.animateFade", "Fade rows in and out",
            "A player who joins the list fades in, and one who leaves it fades out. Watch it with /mm sim start ranks. Default: on." },
        { "window.bars.animatePulse", "Flash changed values",
            "Briefly light up a cell when its number changes. Out of combat only: in combat the game hides the numbers from addons, so nothing can tell that one changed. Watch it with /mm sim start ranks. Default: off." },
        { "window.bars.bgColorMode", "Bar background color mode",
            "What colors the tint behind each bar. Class color works in combat too. Default: Class color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.bars.bgAlpha", "Bar background opacity",
            "Opacity of the unfilled part of each bar. Default: 15%." },
        { "window.bars.borderStyle", "Border style",
            "Border texture drawn around each bar. None is a flat outline in the border color. Default: the skin's border. Needs Show border." },
        { "window.bars.borderThickness", "Border thickness (px)",
            "Thickness of the border around each bar, in pixels. Default: 1 px. Needs Show border." },
        { "window.bars.borderColor", "Border color",
            "Color of the border around each bar. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies." },
        { "window.bars.borderColorMode", "Border color mode",
            "What colors the border around each bar. Class color is the class of the player in the row. Default: Custom color." },
        { "window.bars.borderStyleFromSkin", "Use the skin's border",
            "Draw this border in the skin's border style and thickness. Both are kept but not read while this is on. Default: on. Needs Show border." },
        { "window.bars.borderColorFromSkin", "Use the skin's color",
            "Draw the outline in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. Default: on." },
    })
end)

test("Words: Windows > Bars > Text (D-13)", function()
    -- red under: an old sentence, or the companion naming a row called Draw shadow, which there is not
    assertWords(T.load(), {
        { "window.text.leftSlot", "Left text",
            "What to show on the left of each cell. The first smart value shows the per-second figure where the column has one, and the total elsewhere. The other shows both side by side. None leaves it empty. Default: Smart value (Per Second or Absolute)." },
        { "window.text.rightSlot", "Right text",
            "What to show on the right of each cell. Only Damage and Healing have a per-second figure, and a column without one shows nothing here. Default: None." },
        { "window.text.numberFormat", "Number format",
            "How large numbers are written, in the cells and in the tooltip. The three short forms differ in how many decimals they keep. Full writes every digit, without separators. Default: Abbreviated (12.4M)." },
        { "window.text.maxNameLength", "Maximum name length (0 = no limit)",
            "The most characters of a player's name to show. The realm is never shown. Default: 15." },
        { "window.text.size", "Font size",
            "Height of the text, in points. Default: 11." },
        { "window.text.colorMode", "Font color mode",
            "What colors the numbers and names. Class is the class of the row being drawn; Per-statistic is the color of the column each cell sits in. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.text.colorFromSkin", "Use the skin's color",
            "Draw the numbers in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. Default: on." },
        { "window.text.shadowFromSkin", "Use the skin's shadow",
            "Draw the numbers and names in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on." },
        { "window.text.alpha", "Text opacity",
            "Opacity of the numbers and names. Default: 100%." },
    })
end)

test("Words: Windows > Bars > Icons (D-14)", function()
    -- red under: an old sentence, or a row without its Needs line
    assertWords(T.load(), {
        { "window.icons.showIcon", "Show icon",
            "Show one icon beside each player's name: their specialization where it is known, and their class where it is not. Default: on." },
        { "window.icons.position", "Icon position",
            "Which side of the player's name the icon sits on. Default: Left. Needs Show icon." },
        { "window.icons.borderFromSkin", "Use the skin's icon border",
            "Draw the skin's icon border around the icon. Off, the icon has no border. Default: on. Needs Show icon." },
        { "window.icons.size", "Icon size (px)",
            "Size of the icon, in pixels. Default: 14 px. Needs Show icon." },
    })
end)

test("Words: Windows > Tooltip > General (D-15)", function()
    -- red under: an old sentence, or an offset that says nudge
    assertWords(T.load(), {
        { "window.tooltip.anchor", "Tooltip side",
            "The tooltip opens beside the window, so it never covers the rows. Choose which side it tries first; with no room there it opens on the other side. Default: Beside the window. Needs Show tooltips." },
        { "window.tooltip.scale", "Tooltip scale",
            "Scale of the tooltip. Other addons' tooltips and the game's are not changed. Default: 1. Needs Show tooltips." },
        { "window.tooltip.offsetX", "X offset (px)",
            "Horizontal offset from where the tooltip opens beside the window, in pixels. Positive is right, negative is left. It never moves over the window. Default: 0 px. Needs Show tooltips." },
        { "window.tooltip.offsetY", "Y offset (px)",
            "Vertical offset from where the tooltip opens beside the window, in pixels. Positive is up, negative is down. Default: 0 px. Needs Show tooltips." },
        { "window.tooltip.hideInCombat", "Hide tooltips in combat",
            "Show no tooltips over the meter while you are in combat. Default: off. Needs Show tooltips." },
    })
end)

test("Words: Windows > Tooltip > Contents (D-16)", function()
    -- red under: an old sentence, or a Maximum row without its Needs line
    assertWords(T.load(), {
        { "window.tooltip.showSpells", "Show spell breakdown",
            "List the individual spells behind a cell's number when you hover it. Default: on." },
        { "window.tooltip.maxSpells", "Maximum spells (0 = all)",
            "The most spells the breakdown lists. Default: 10. Needs Show spell breakdown." },
        { "window.tooltip.showTargets", "Show targets",
            "On a Damage cell, list the enemies this player hit. Not available while you are in combat. Default: off." },
        { "window.tooltip.maxTargets", "Maximum targets",
            "The most enemies the list shows. Default: 3. Needs Show targets." },
        { "window.tooltip.showAllStatsOnName", "Show all statistics on name hover",
            "Hovering a player's name shows every enabled statistic for that player at once. Default: on." },
        { "window.text.deathTimeFormat", "Death timestamps",
            "How a death is labeled in the Deaths tooltip. Also used by the death list in the window's breakdown. Default: Time of day." },
        { "window.tooltip.showDeathCaster", "Name the killer",
            "Add whoever landed the killing blow to each line of the Deaths list. Left off a death with no caster to name, such as a fall or a fire. Default: on." },
        { "window.tooltip.showDeathSpell", "Name the killing spell",
            "Add the spell that landed the killing blow to each line of the Deaths list. A melee swing is named Melee; a spell the client cannot name is left off. Default: off." },
    })
end)

test("Words: Windows > Tooltip > Bar (D-17)", function()
    -- red under: an old sentence, or a size with no unit
    assertWords(T.load(), {
        { "window.tooltip.barColorMode", "Bar color mode",
            "What colors the filled part of each tooltip bar. Class is the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Default: Class color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.tooltip.barSpacing", "Line spacing (px)",
            "Gap between the tooltip's lines, in pixels. Default: 1 px." },
        { "window.tooltip.barBgColorMode", "Background color mode",
            "What colors the unfilled part of each tooltip bar. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.tooltip.barBgColorFromSkin", "Use the skin's color",
            "Draw the unfilled part in the skin's bar background while the mode is Custom. The background color and opacity are kept but not read while this is on. Default: on." },
        { "window.tooltip.barBgAlpha", "Background opacity",
            "Opacity of the unfilled part of each tooltip bar. Default: 10%." },
        { "window.tooltip.barBorderStyle", "Border style",
            "Border texture drawn around each spell bar. Most border textures are made for windows and look heavy on a bar. Default: the skin's border." },
        { "window.tooltip.barBorderSize", "Border thickness (px)",
            "Thickness of the border around each spell bar, in pixels. Default: 1 px." },
        { "window.tooltip.barBorderColorMode", "Border color mode",
            "What colors the border around each spell bar. Class is the player you are hovering. Default: Custom color." },
        { "window.tooltip.barBorderColorFromSkin", "Use the skin's color",
            "Draw the border in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. Default: on." },
    })
end)

test("Words: Windows > Tooltip > Text (D-18)", function()
    -- red under: an old sentence, or the companion naming a row called Draw shadow, which there is not
    assertWords(T.load(), {
        { "window.tooltip.fontSize", "Font size",
            "Height of the text, in points. Default: 12." },
        { "window.tooltip.colorMode", "Font color mode",
            "What colors the tooltip's text. Class is the class of the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.tooltip.textColorFromSkin", "Use the skin's color",
            "Draw the tooltip's text in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. Default: on." },
        { "window.tooltip.fontShadowFromSkin", "Use the skin's shadow",
            "Draw the tooltip's text in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on." },
    })
end)

test("Words: Windows > Visibility > Rules (D-19)", function()
    -- red under: an old sentence, or a rule that argues for its default
    assertWords(T.load(), {
        { "window.visibility.dungeon", "Dungeons",
            "Show this window in five-player dungeons, including Mythic+. Default: on." },
        { "window.visibility.raid", "Raids",
            "Show this window in raid instances. Default: on." },
        { "window.visibility.arena", "Arenas",
            "Show this window in arena matches. Default: on." },
        { "window.visibility.battleground", "Battlegrounds",
            "Show this window in battlegrounds. Default: on." },
        { "window.visibility.delve", "Delves",
            "Show this window inside delves. Default: on." },
        { "window.visibility.scenario", "Scenarios",
            "Show this window in scenarios and follower dungeons. Delves have their own setting. Default: on." },
        { "window.visibility.world", "Open world",
            "Show this window outside instances. Default: on." },
        { "window.visibility.hideWhenSolo", "Hide when solo",
            "Hide the window whenever you are not in a party or raid. Default: off." },
        { "window.visibility.hideInVehicle", "Hide in vehicles",
            "Hide the window while you are controlling a vehicle. Default: off." },
        { "window.visibility.hideWhenMounted", "Hide when mounted",
            "Hide the window while you are mounted, including a druid's travel forms. Default: off." },
        { "window.visibility.hideWhenSkyriding", "Hide when skyriding",
            "Hide the window while you are on a skyriding mount, from the moment it can glide rather than once you are airborne. Default: off." },
        { "window.visibility.hideOnTaxi", "Hide on flight paths",
            "Hide the window while you are riding a flight path. Default: off." },
        { "window.visibility.hideInHousing", "Hide in player housing",
            "Hide the window while you are inside your house or on your plot. Default: off." },
        { "window.visibility.hideInPetBattle", "Hide in pet battles",
            "Hide the window while a pet battle is on screen. Default: off." },
        { "window.visibility.hideWhenDead", "Hide while dead",
            "Hide the window while you are dead or a ghost. Default: off." },
        { "window.visibility.hideInCombat", "Hide in combat",
            "Hide the window while you are fighting. Default: off." },
        { "window.visibility.hideOutOfCombat", "Hide out of combat",
            "Hide the window whenever you are not fighting. Default: off." },
    })
end)

test("Words: Windows > Columns > Column header (D-20)", function()
    -- red under: an old sentence, the companion naming Draw shadow, or a swatch that gives two defaults
    assertWords(T.load(), {
        { "window.columnHeader.size", "Font size",
            "Height of the text, in points. Default: 11." },
        { "window.columnHeader.colorMode", "Font color mode",
            "What colors the column labels. Per-statistic draws each label in its own column's color. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.columnHeader.colorFromSkin", "Use the skin's color",
            "Draw the column labels in the skin's HUD label color while the mode is Custom. The font color is kept but not read while this is on. Default: on." },
        { "window.columnHeader.shadowFromSkin", "Use the skin's shadow",
            "Draw the column labels in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on." },
        { "window.columnHeader.bgColor", "Background color",
            "Color drawn behind the column header strip. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies." },
        { "window.columnHeader.bgColorMode", "Background color mode",
            "What colors the strip behind the column labels. Per-statistic tints the strip behind each label in its own column's color. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors." },
        { "window.columnHeader.bgColorFromSkin", "Use the skin's color",
            "Draw the strip in the skin's list header color while the mode is Custom. The background color is kept but not read while this is on. Default: on." },
    })
end)

test("Words: Minimap button says it is account-wide, in the standard's words (D-21)", function()
    -- options-ui-§32's scope sentence. The row is the library's, and its host can only add a note after
    -- the library's words; opening with the scope is LibKa0s's change to make.
    -- red under: the note reworded, or dropped.
    local inst = T.load()
    local tip = tipOf(inst, inst.NS.FindSchemaRow("global.minimap.shown"))
    assertTrue(tip:find("Account-wide: shared by every profile.", 1, true) ~= nil, tip)
    assertTrue(tip:find("belongs to the installation", 1, true) == nil, tip)
end)

test("Words: General > Behavior (D-22)", function()
    -- red under: an old sentence, or a refresh rate described by the engine behind it
    assertWords(T.load(), {
        { "data.mergePets", "Merge pets into their owner",
            "Add a pet's numbers to its owner's row instead of giving the pet a row of its own. In combat the game hides the numbers, so a merged pet's part is missing until the fight ends. Default: off." },
        { "data.throttle", "Refresh interval (seconds)",
            "How often the windows redraw, in seconds. Lower follows the fight more closely and costs more. Default: 0.25 seconds." },
        { "sim.stepDelay", "Simulation step delay (seconds)",
            "Paces /mm sim: how long the simulator waits between two steps, in seconds. A change takes effect from the next step. Default: 1 second." },
    })
end)
