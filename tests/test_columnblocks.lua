-- tests/test_columnblocks.lua
--
-- settings/ColumnBlocks.lua — the ROW of a reorderable list, and its wiring.
--
-- IT KNOWS NOTHING ABOUT STATISTICS, which is why it is its own file and why
-- this suite drives it with a made-up item list. A suite that reached for
-- Const.STATS would be quietly asserting the coupling the file exists to avoid;
-- everything statistic-shaped is settings/Columns.lua's.
--
-- THE GESTURE ITSELF IS NOT TESTED HERE ANY MORE. It belongs to
-- LibKa0s-Widgets-1.0's ReorderPool since IR-R-MultiMeters (LibKa0s#161; ReorderList
-- before it) -- the rows, the handle, the carried copy, the insertion line, the
-- clamp -- and LibKa0s' own suites cover it once for every consumer. Re-asserting it here would be two suites
-- claiming the same thing, and one of them going stale.
--
-- What is left is what this file owns: the row, and the wiring. Drags still run
-- through their real scripts, because the WIRING is what is under test -- a
-- boundary passed from the wrong end, or a controller nobody cancels, both look
-- exactly like a working list right up until you drag one.

local T = _G.MULTIMETERS_TEST
local test = T.test
local assertEqual, assertTrue, assertFalse = T.assertEqual, T.assertTrue, T.assertFalse

local ITEMS = {
    { key = "a", label = "Alpha",   enabled = true  },
    { key = "b", label = "Bravo",   enabled = true  },
    { key = "c", label = "Charlie", enabled = true  },
    { key = "d", label = "Delta",   enabled = false },
    { key = "e", label = "Echo",    enabled = false },
}

--- A rendered block list, plus a log of what it asked its host for.
---
--- `ctx` is optional and is how the recycling cases are written: passing the SAME
--- context back re-renders into the same scroll, which is what makes AceGUI hand
--- the same pooled SimpleGroups over and the raw blocks on them come back. A
--- fresh panel per render would never pool anything, and the stacking bug this
--- widget was rebuilt for would be invisible.
local function render(inst, items, ctx)
    local NS  = inst.NS
    local log = { toggled = {}, moved = {} }

    ctx = ctx or NS.Helpers.CreatePanel("MultiMetersBlockTestPanel", "Blocks", {})
    -- Exactly what settings/Columns.lua's render does, and in that order: cancel, THEN clear. A
    -- helper that skipped the cancel would be testing a page nobody ships.
    if NS.CancelReorder then NS.CancelReorder(ctx) end
    NS.Helpers.ClearScroll(ctx)

    local blocks = NS.ReorderableBlocks(ctx, {
        items    = items or ITEMS,
        onToggle = function(i) log.toggled[#log.toggled + 1] = i end,
        onMove   = function(from, to) log.moved[#log.moved + 1] = { from, to } end,
    })
    return blocks, log, ctx
end

--- Pick block `from` up, move the cursor `rows` rows DOWN, and release.
--- Negative `rows` drags upward. Screen y DECREASES downward.
---
--- Driven the way the client drives it: press, move, let go. The drop is decided
--- by the OnUpdate that first sees the button released, not by a separate
--- OnDragStop -- which is the whole reason the widget stopped using
--- RegisterForDrag.
---
--- THE POLL IS THE LIBRARY'S DRAG GHOST, not the block. From LibKa0s-Widgets-1.0
--- minor 10 the OnUpdate lives on the carried copy (`__DragGhost`, the internal
--- the library publishes for exactly this), because setting it on the host's row
--- frame wiped any OnUpdate the host had put there. Firing the block's OnUpdate
--- now drives nothing, and a drag driven that way lands nowhere.
local function drag(inst, blocks, from, rows)
    local block  = blocks[from]
    local handle = block.handle
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)

    inst.mocks.setMouseDown("LeftButton", true)
    inst.mocks.setCursor(0, 1000)
    handle:_run("OnMouseDown")
    local ghost = W and W.__DragGhost
    assertTrue(ghost ~= nil, "the press built no drag ghost to carry the poll")

    inst.mocks.setCursor(0, 1000 - rows * inst.NS.BLOCK_STRIDE)
    ghost:_run("OnUpdate", 0.1)

    inst.mocks.setMouseDown("LeftButton", false)
    ghost:_run("OnUpdate", 0.1)
end

test("Blocks: one block per item, each carrying its index and its label", function()
    local inst = T.load()
    local blocks = render(inst)

    assertEqual(#blocks, #ITEMS)
    for i, item in ipairs(ITEMS) do
        assertEqual(blocks[i].mmIndex, i)
        assertEqual(blocks[i].mmLabel:GetText(), item.label)
    end
end)

test("Blocks: the glyph says enabled or disabled, and clicking it toggles", function()
    local inst = T.load()
    local blocks, log = render(inst)

    assertFalse(blocks[1].mmGlyphTexture == blocks[4].mmGlyphTexture,
        "an enabled block and a disabled one must not wear the same glyph")

    blocks[4].mmGlyph:_run("OnClick")
    assertEqual(#log.toggled, 1)
    assertEqual(log.toggled[1], 4, "the glyph must report ITS OWN index")
end)

test("Blocks: the glyph's tooltip says what the CLICK will do", function()
    -- A tick that said "shown" would describe the thing you are already looking at. The question a
    -- player has over a control is what happens if they press it.
    -- red under: keying the tooltip on the glyph's meaning instead of its effect, or reading the
    -- enabled flag at wire time rather than at hover time.
    local inst = T.load()
    local L = inst.NS.L
    local blocks = render(inst)

    blocks[1].mmGlyph:_run("OnEnter")
    assertEqual(inst.mocks.GameTooltip.__lines[1].text, L["Click to hide this column"],
        "a shown column's glyph must offer to hide it")

    inst.mocks.GameTooltip.__lines = {}
    blocks[4].mmGlyph:_run("OnEnter")
    assertEqual(inst.mocks.GameTooltip.__lines[1].text, L["Click to show this column"],
        "a hidden column's glyph must offer to show it")
end)

test("Blocks: the glyph's tooltip is placed beside its group, like the drag handle's, never at a corner", function()
    -- AD-92-MM. The page sits on the Settings canvas, which standalone-windows *Tooltip placement*
    -- does not bind, but the glyph shares its row with LibKa0s' reorder handle, whose tooltip
    -- LibKa0s-Tooltip-1.0's PlaceBeside places (the library's own sites); the glyph now matches it
    -- instead of hanging off its own top-right corner. red under: SetOwner(glyph, "ANCHOR_RIGHT"),
    -- or a tooltip owned at ANCHOR_NONE and never placed.
    local inst = T.load()
    local blocks = render(inst)
    local tip = inst.mocks.GameTooltip
    local glyph = blocks[1].mmGlyph
    glyph:_run("OnEnter")
    assertTrue(tip:GetOwner() == glyph, "the glyph does not own its tooltip")
    assertEqual(tip.__anchor, "ANCHOR_NONE", "the glyph's tooltip is still at a client anchor token")
    -- The suite's frames carry no geometry, so the placers write nothing and the fallback attaches
    -- the tooltip above the glyph.
    local p, rel, relP, x, y = tip:GetPoint(1)
    assertEqual(p, "BOTTOM")
    assertTrue(rel == glyph, "the fallback is not attached to the glyph")
    assertEqual(relP, "TOP")
    assertEqual(x, 0)
    assertEqual(y, 2)
end)

test("Blocks: the glyph's tooltip is one line in the panel skin's gtip.value color, shown", function()
    -- RV124A-MM characterization. The words are one AddLine colored by NS.SkinPanelColor, never
    -- through a skin owner, so the Ignore-panel fallback still applies. red under: a ShowLines call
    -- passing opts.skin instead of the explicit color, or a title line ahead of the words.
    local inst = T.load()
    local blocks = render(inst)
    local tip = inst.mocks.GameTooltip
    tip.__lines = {}
    blocks[1].mmGlyph:_run("OnEnter")
    assertEqual(#tip.__lines, 1, "the glyph's tooltip is not exactly one line")
    local r, g, b = inst.NS.SkinPanelColor("gtip.value")
    local line = tip.__lines[1]
    assertEqual(line.r, r); assertEqual(line.g, g); assertEqual(line.b, b)
    assertTrue(tip:IsShown(), "the glyph's tooltip is not shown")
end)

test("Blocks: leaving the glyph hides the tooltip it owns", function()
    -- RV124A-MM characterization. red under: an OnLeave that never hides.
    local inst = T.load()
    local blocks = render(inst)
    local tip = inst.mocks.GameTooltip
    local glyph = blocks[1].mmGlyph
    glyph:_run("OnEnter")
    assertTrue(tip:IsShown())
    glyph:_run("OnLeave")
    assertFalse(tip:IsShown(), "leaving the glyph left its tooltip up")
end)

test("Blocks: leaving the glyph leaves a tooltip another frame took over", function()
    -- RV124A-MM (LibKa0s-Tooltip-1.0 minor 2 HideFor). Between the glyph's OnEnter and its OnLeave
    -- another frame may own GameTooltip; that tooltip is not the glyph's to hide.
    -- red under: an unconditional GameTooltip:Hide() in OnLeave.
    local inst = T.load()
    local blocks = render(inst)
    local tip = inst.mocks.GameTooltip
    local glyph = blocks[1].mmGlyph
    glyph:_run("OnEnter")
    local other = {}
    tip:SetOwner(other, "ANCHOR_NONE")
    tip:Show()
    glyph:_run("OnLeave")
    assertTrue(tip:IsShown(), "the glyph's OnLeave hid a tooltip another frame owns")
end)

test("Blocks: a repaint gives every block back before it takes any out", function()
    -- THE GHOST LABEL OVER ROW ONE. The blocks are CreateFrame children, not AceGUI widgets, so
    -- ClearScroll's ReleaseChildren neither hides them nor knows they exist -- they ride a released
    -- SimpleGroup into whatever asks for one next. On an options page that is almost everything,
    -- and what it was in practice was the SPACER between the page's intro line and the first block:
    -- a container handed out with a live block still parented to it, drawn exactly over row one.
    --
    -- So the blocks are pooled here and released on the next render. The count out must equal the
    -- count in, or something is still parented to a frame the page has already given away.
    -- red under: caching a block on slot.frame instead of pooling it.
    local inst = T.load()
    local first, _, ctx = render(inst)
    assertEqual(#first, #ITEMS)

    local before = {}
    for i, b in ipairs(first) do before[i] = b end

    local second = render(inst, nil, ctx)
    assertEqual(#second, #ITEMS, "the repaint must still draw one block per item")

    -- Every block from the first render came back and went out again: the pool is the only source.
    local seen = {}
    for _, b in ipairs(second) do seen[b] = true end
    for i, b in ipairs(before) do
        assertTrue(seen[b], "block " .. i .. " was abandoned rather than released")
    end
end)

test("Blocks: a parked list is off its AceGUI frame, not merely hidden", function()
    -- Hiding is not enough. The frame goes back to a process-wide pool and the next widget to take
    -- it inherits whatever is still parented to it -- shown or not, a stray child is a stray child
    -- the moment something calls Show on the container. So CancelReorder, which runs before every
    -- clear, takes the pooled list off the page's SimpleGroup as well as hiding it.
    -- red under: a CancelReorder that only calls the list's Cancel.
    local inst = T.load()
    local _, _, ctx = render(inst)
    local frame = ctx.mmPool.list.frame
    local slot  = frame:GetParent()
    assertTrue(slot ~= nil)

    inst.NS.CancelReorder(ctx)

    assertFalse(frame:IsShown(), "a parked list must not be visible")
    assertFalse(frame:GetParent() == slot,
        "a parked list is still on the AceGUI frame the page is about to give away")
end)

test("Blocks: a reused block reports the index it now carries, not the one it was built with", function()
    -- The other half of the stacking bug. Every script reads block.mmIndex at
    -- FIRE time; a closure over the index it was wired with meant the glyph you
    -- could see belonged to the newest block while the click it delivered carried
    -- an older render's index -- so ticking one statistic toggled a different one.
    -- red under: glyph:SetScript closing over `index`.
    local inst = T.load()
    local _, _, ctx = render(inst)

    -- Same slots, ITEMS reversed, so every block now carries a different index.
    local reversed = {}
    for i = #ITEMS, 1, -1 do reversed[#reversed + 1] = ITEMS[i] end
    local blocks, log = render(inst, reversed, ctx)

    blocks[1].mmGlyph:_run("OnClick")
    assertEqual(log.toggled[1], 1, "the block reported a stale index")
    assertEqual(blocks[1].mmLabel:GetText(), reversed[1].label,
        "and it must be showing the item that index now names")
end)

test("Blocks: a drag reports where it landed", function()
    local inst = T.load()
    local blocks, log = render(inst)

    drag(inst, blocks, 1, 2)
    assertEqual(#log.moved, 1)
    assertEqual(log.moved[1][1], 1)
    assertEqual(log.moved[1][2], 3, "two rows down from index 1 is index 3")
end)

test("Blocks: the page hands LibKa0s the boundary, so a shown column stops at the rule", function()
    -- THE CLAMP IS THE LIBRARY'S; passing it the right divide is this file's. A shown column may
    -- not be dragged among the hidden ones -- the tick is what moves a block between them, and a
    -- drag that crossed would have to silently turn a column off.
    -- red under: boundary not passed, or counted from the wrong end.
    local inst = T.load()
    local blocks, log = render(inst)   -- ITEMS is three enabled, then two disabled

    drag(inst, blocks, 1, 4)
    assertEqual(log.moved[1][2], 3, "an enabled block stopped somewhere other than the divide")
end)

test("Blocks: a hidden column has no handle, because its order means nothing", function()
    -- The hidden group HAS an order -- it is where a column lands when you tick it back on -- but
    -- nothing reads it, so dragging one was a gesture that appeared to do something and did not.
    --
    -- The row is still a ROW of the list, which is why the case checks both halves: a hidden
    -- column's row still counts for indices, and the rule a shown column clamps against is under
    -- the last shown row.
    -- red under: draggable not answered from bind, or the hidden rows not counted.
    local inst = T.load()
    local blocks, _, ctx = render(inst)

    assertTrue(blocks[1].handle:IsShown(), "a shown column must be draggable")
    assertTrue(blocks[3].handle:IsShown(), "the last shown column too")
    assertFalse(blocks[4].handle:IsShown(), "a hidden column must not offer a handle")
    assertFalse(blocks[5].handle:IsShown())
    assertEqual(ctx.mmPool.list:Stats().count, #ITEMS, "the hidden rows are not rows of the list")
end)

test("Blocks: a repaint ends a drag in flight and binds the SAME list again (LibKa0s#161)", function()
    -- A drag must not outlive the render it was describing: the chrome it leaves on screen -- the
    -- carried copy, the insertion line -- names rows that may not be there any more. The pooled
    -- list ends it on the park before the clear and on the Refresh, and keeps every row: a repaint
    -- makes no frame, it binds.
    -- red under: a new ReorderPool per render, or a repaint that leaves the drag live.
    local inst = T.load()
    local blocks, _, ctx = render(inst)

    inst.mocks.setMouseDown("LeftButton", true)
    inst.mocks.setCursor(0, 1000)
    blocks[1].handle:_run("OnMouseDown")

    local list = ctx.mmPool.list
    assertTrue(list:IsDragging(), "the press started no drag")
    local built, binds = list:Stats().built, list:Stats().binds

    render(inst, nil, ctx)
    inst.mocks.setMouseDown("LeftButton", false)
    assertFalse(list:IsDragging(), "the previous render's drag was left live")
    assertTrue(ctx.mmPool.list == list, "a repaint must bind the one list, never build a new one")
    assertEqual(list:Stats().built, built, "a repaint made row frames")
    assertEqual(list:Stats().binds, binds + #ITEMS, "a repaint binds every row once")
end)

test("Blocks: a drag that lands where it started reports nothing", function()
    -- Reporting it would rewrite the array and repaint the page for no change.
    local inst = T.load()
    local blocks, log = render(inst)

    drag(inst, blocks, 2, 0)
    assertEqual(#log.moved, 0, "a drag with no movement is not a reorder")
end)

test("Blocks: an enabled block cannot be dragged past the last enabled one", function()
    -- The tick is what moves a block between groups. A drag that crossed the rule
    -- would have to silently disable it -- a state change from a gesture that
    -- means "move", not "turn off".
    local inst = T.load()
    local blocks, log = render(inst)

    drag(inst, blocks, 1, 4)
    assertEqual(#log.moved, 1)
    assertEqual(log.moved[1][2], 3, "clamped to the last enabled index, not index 5")
end)

test("Blocks: a list with nothing disabled drags end to end", function()
    local inst = T.load()
    local allOn = {}
    for i, item in ipairs(ITEMS) do
        allOn[i] = { key = item.key, label = item.label, enabled = true }
    end
    local blocks, log = render(inst, allOn)

    drag(inst, blocks, 1, 4)
    assertEqual(log.moved[1][2], 5, "with no rule to clamp against, every index is reachable")
end)

-- ---------------------------------------------------------------------------
-- The row box belongs to the library (options-ui-§18)
-- ---------------------------------------------------------------------------

test("Blocks: this file draws NO row background of its own", function()
    -- It used to. `block.bg` was a texture at 1,1,1 / 0.06 -- the exact fill
    -- options-ui-§8 now pins and LibKa0s-Widgets-1.0 minor 9 draws for every
    -- draggable list in the collection -- so keeping it would paint two fills over
    -- each other and make every row a shade darker than the standard says.
    -- red under: re-adding the texture "so the list looks right without the
    -- library", which is exactly the drift the shared widget exists to end.
    local inst = T.load()
    local blocks = render(inst)
    for i, block in ipairs(blocks) do
        assertTrue(block.bg == nil, "block " .. i .. " still carries a host-drawn background")
    end
end)

test("Blocks: the library's box is behind every row, muted for a hidden column", function()
    -- The box is the widget's and the values are options-ui-§8's; what this file
    -- still decides is WHICH rows are dimmed, and it says so with one word on the
    -- row's spec rather than by painting anything.
    -- red under: dropping `dimmed`, which would draw a hidden column at full
    -- strength and lose the only thing telling it from a shown one at a glance.
    local inst = T.load()
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    assertTrue(W ~= nil, "the fixture needs the vendored widget library")

    local blocks = render(inst)
    assertEqual(#blocks, #ITEMS, "the list bound every row")

    for i, item in ipairs(ITEMS) do
        local box = blocks[i].box
        assertTrue(box ~= nil, "row " .. i .. " got no box")
        local want = item.enabled and W.ROW_BOX.FILL or W.ROW_BOX.FILL_DIM
        local got = box.fill.__colorTexture
        assertEqual(got[4], want[4],
            "row " .. i .. " (" .. item.label .. ") is painted at the wrong strength")
    end
end)

test("Blocks: the handle's gutter is the library's, never restated here", function()
    -- options-ui-§8 pins it at 30 and `Widgets.ROW_BOX.HANDLE_W` is where it lives;
    -- a host copy is the copy that goes stale the day the collection retunes it.
    -- red under: passing `handleSize` again, with any number in it.
    local inst = T.load()
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local blocks = render(inst)
    assertEqual(blocks[1].handle:GetWidth(), W.ROW_BOX.HANDLE_W)
end)

test("Blocks: the rule is drawn once, under the last enabled block", function()
    -- It marks where the shown columns stop. A list with nothing disabled has no
    -- boundary to mark, and drawing one would claim a group that is not there.
    -- red under: showing the rule on every row, or on the last row rather than the last enabled.
    local inst = T.load()
    local blocks = render(inst)
    assertEqual(#blocks, #ITEMS, "the rule must not be counted as a block")
    for i = 1, #ITEMS do
        assertEqual(blocks[i].mmRule:IsShown(), i == 3, "row " .. i .. "'s rule is wrong")
    end
end)

-- ---------------------------------------------------------------------------
-- Characterization: the shape of ReorderableBlocks, ahead of its split (#44)
-- ---------------------------------------------------------------------------
--
-- The member is CCN 28 and its loop body does three jobs at once -- the AceGUI
-- slot, the library row descriptor and the boundary rule. A later wave splits
-- those apart. The cases below exist for that wave: they pin the arms and the
-- exact values a split can drop without any of the cases above going red, and
-- they were written and run AGAINST THE UNSPLIT CODE (performance-§11).

test("Blocks: a spec that is not a table is refused, and refused without touching the page",
function()
    -- The guard is the first line of the member and it runs BEFORE ctx.mmPool is written -- which
    -- is the half that matters. A refusal that replaced it would strand the live list on an AceGUI
    -- frame the page is free to hand out, with nothing left holding a reference to park it. That is
    -- the ghost-label bug arriving through the door marked "bad input".
    -- red under: moving the ctx writes above the guard, or returning nil instead of {}.
    local inst = T.load()
    local blocks, _, ctx = render(inst)
    local state, list, items = ctx.mmPool, ctx.mmPool.list, ctx.mmPool.items

    for _, bad in ipairs({ "nope", 7, true }) do
        local got = inst.NS.ReorderableBlocks(ctx, bad)
        assertEqual(type(got), "table", "a refusal must still answer a list")
        assertEqual(#got, 0)
    end
    local got = inst.NS.ReorderableBlocks(ctx)   -- and no spec at all
    assertEqual(#got, 0)

    assertTrue(ctx.mmPool == state, "a refusal replaced the page's list state")
    assertTrue(state.list == list, "a refusal dropped the live list on the floor")
    assertTrue(state.items == items, "a refusal rewrote the items the list binds")
    assertEqual(list:Stats().count, #blocks, "and the list must still hold every row")
end)

test("Blocks: with AceGUI absent the page refuses rather than half-drawing", function()
    -- The other arm of the same three-way guard. Nothing here can be built without the widget
    -- factory -- the slot is an AceGUI SimpleGroup -- so the member answers an empty list and
    -- leaves the ctx alone, exactly as it does for a bad spec.
    -- red under: splitting the guard so the loop is entered and each slot creation fails on its own.
    local inst = T.load()
    local ctx = inst.NS.Helpers.CreatePanel("MultiMetersBlockNoAceGUI", "Blocks", {})
    local saved = inst.NS.AceGUI
    inst.NS.AceGUI = nil
    local ok, got = pcall(inst.NS.ReorderableBlocks, ctx, { items = ITEMS })
    inst.NS.AceGUI = saved

    assertTrue(ok, "the refusal raised instead of returning: " .. tostring(got))
    assertEqual(#got, 0)
    assertEqual(ctx.mmPool, nil, "no list may be built on a page that cannot draw rows")
end)

test("Blocks: an empty item list still builds the list, with no rows", function()
    -- `items` absent is not the same refusal as a bad spec: the member falls through to an empty
    -- list and the ctx still owns it, because it is what the next render binds again and what
    -- the next clear parks. An early return for the empty case would leave the page's next render
    -- building a second list.
    -- red under: an early return for the empty case.
    local inst = T.load()
    local ctx = inst.NS.Helpers.CreatePanel("MultiMetersBlockEmptyPanel", "Blocks", {})
    local blocks = inst.NS.ReorderableBlocks(ctx, { items = {} })

    assertEqual(#blocks, 0)
    assertTrue(ctx.mmPool and ctx.mmPool.list ~= nil, "an empty list is still a list")
    assertEqual(ctx.mmPool.list:Stats().count, 0)
    assertEqual(ctx.mmPool.list:Height(), 0)
    assertEqual(ctx.mmPool.list.boundary, 0)
end)

test("Blocks: the boundary is a COUNT of enabled items, never a scan for the first disabled",
function()
    -- normalizeColumns guarantees the shown ones come first, so on any list the page actually
    -- renders the two agree and the difference is invisible. It stops being invisible the moment a
    -- caller hands over an unsorted list -- a half-migrated profile, a test fixture, a future
    -- caller that has not normalized yet -- and the two answers diverge. This file COUNTS, and the
    -- comment above the loop says so: the ordering is normalizeColumns' guarantee rather than
    -- something arranged here.
    -- red under: `for i, item ... if not item.enabled then boundary = i - 1; break end`, which is
    -- the obvious simplification and answers 1 for the list below instead of 2.
    local inst = T.load()
    local mixed = {
        { key = "a", label = "Alpha", enabled = true  },
        { key = "b", label = "Bravo", enabled = false },
        { key = "c", label = "Charlie", enabled = true  },
    }
    local _, _, ctx = render(inst, mixed)
    assertEqual(ctx.mmPool.list.boundary, 2, "the boundary counted, it did not scan")
end)

test("Blocks: the rule is the last enabled row's own line, in the gap under it", function()
    -- What "the rule" IS, rather than what it is not. The pooled list's rows are one stack at one
    -- stride (LibKa0s#161), so the rule is no longer an AceGUI Heading between two slots: it is a
    -- 1 px line the row carries, centered in the stride's gap under the row, and the page holds the
    -- whole list in ONE SimpleGroup.
    -- red under: an AceGUI Heading back in the scroll, or the line anchored inside the row.
    local inst = T.load()
    local blocks, _, ctx = render(inst)          -- ITEMS is three enabled, then two disabled
    local NS = inst.NS
    local kids = ctx.scroll.children

    assertEqual(#kids, 1, "one slot holds the whole list, and no Heading sits in it")
    assertEqual(kids[1].type, "SimpleGroup")
    local rule = blocks[3].mmRule
    assertEqual(rule:GetHeight(), 1)
    local p, rel, relP, _, y = rule:GetPoint(1)
    assertEqual(p, "TOPLEFT")
    assertTrue(rel == blocks[3], "the rule hangs off a row that is not the last enabled one")
    assertEqual(relP, "BOTTOMLEFT")
    assertEqual(y, -math.floor((NS.BLOCK_STRIDE - NS.BLOCK_HEIGHT) / 2), "the rule is not in the gap")
end)

test("Blocks: no rule is drawn when there is no divide to mark, at either end", function()
    -- Two arms of `index == boundary and boundary < count`, and they fail differently. All enabled:
    -- boundary equals count, so the rule would sit under the last row with nothing beneath it.
    -- All disabled: boundary is 0, so `index == boundary` is never true and there is no
    -- last-enabled row to hang it from.
    -- red under: dropping the `boundary < count` half, or rewriting the test as `index > boundary`.
    local inst = T.load()

    local function shown(items)
        local blocks = render(inst, items)
        local n = 0
        for _, b in ipairs(blocks) do if b.mmRule:IsShown() then n = n + 1 end end
        return n
    end

    local allOn, allOff = {}, {}
    for i, item in ipairs(ITEMS) do
        allOn[i]  = { key = item.key, label = item.label, enabled = true }
        allOff[i] = { key = item.key, label = item.label, enabled = false }
    end

    assertEqual(shown(allOn), 0, "a list with nothing hidden has no boundary to mark")
    assertEqual(shown(allOff), 0, "a list with nothing shown has no boundary to mark either")
end)

test("Blocks: the label is gold when the column is shown and gray when it is not", function()
    -- Grayed rather than hidden, and the exact pair is the contract: a label you cannot read is a
    -- block you cannot aim at, and aiming at it is how you turn the column back on. The gold is the
    -- collection's 1, 0.82, 0.
    -- red under: hiding the label for a disabled column, or dimming it by alpha on the block --
    -- which would take the glyph down with it.
    local inst = T.load()
    local blocks = render(inst)

    local function color(block)
        local r, g, b = block.mmLabel:GetTextColor()
        return string.format("%.2f,%.2f,%.2f", r, g, b)
    end
    assertEqual(color(blocks[1]), "1.00,0.82,0.00", "a shown column's label must be gold")
    assertEqual(color(blocks[3]), "1.00,0.82,0.00")
    assertEqual(color(blocks[4]), "0.50,0.50,0.50", "a hidden column's label must be gray")
    assertTrue(blocks[4].mmLabel:IsShown(), "a hidden column's label is dimmed, never hidden")
end)

test("Blocks: the carried copy says the same thing the row does", function()
    -- The ghost is drawn by the library out of what this file put on the row descriptor, and it is
    -- the only part of a drag the player reads while the drag is in flight. Text, icon and color
    -- all come off the SAME item the block was applied from -- a ghost that named a different row
    -- than the one under the cursor is a drag you cannot trust.
    -- red under: a split that builds the row descriptor from `items[i]` while the block was applied
    -- from something else, or that forgets ghostIcon and leaves the carried copy blank.
    local inst = T.load()
    local blocks, _, ctx = render(inst)
    local rows = ctx.mmPool.list.rows

    for i, item in ipairs(ITEMS) do
        assertEqual(rows[i].ghostText, item.label, "row " .. i .. " carries the wrong name")
        assertEqual(rows[i].ghostIcon, blocks[i].mmGlyphTexture,
            "row " .. i .. "'s ghost wears a different glyph than the block does")
        local c = rows[i].ghostTextColor
        assertTrue(c ~= nil, "row " .. i .. " got no ghost color")
        assertEqual(c[1], item.enabled and 1 or 0.5)
        assertEqual(c[2], item.enabled and 0.82 or 0.5)
        assertEqual(c[3], item.enabled and 0 or 0.5)
    end
end)

test("Blocks: the page's own colors stand down with Ignore settings panel, and follow the skin without it",
function()
    -- The Columns editor is a settings page, and three of its colors are this file's own, read off
    -- the skin: the block label, the carried copy's text and the glyph's tooltip line. The library's
    -- reorder list gives its own colors back while the owner ignores its settings panel (WidgetsReorder
    -- minor 3), so a host color that kept the skin would mix two looks on one page (Ka0sAddonsCommonTasks
    -- 2026-10-30-SKIN_LIBRARY_FOLLOWUPS DECISIONS D-03). Ember, because its accent is not the gold.
    -- red under: any of the three read through NS.SkinColor rather than NS.SkinPanelColor.
    local inst = T.load()
    local NS = inst.NS
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    Skin:SetChoice("MultiMeters", "ka0s", "ember")

    local function rgb(r, g, b) return string.format("%.3f,%.3f,%.3f", r, g, b) end
    local function looks()
        inst.mocks.GameTooltip.__lines = {}
        local blocks, _, ctx = render(inst)
        blocks[1].mmGlyph:_run("OnEnter")
        local tip = inst.mocks.GameTooltip.__lines[1]
        local ghost = ctx.mmPool.list.rows[4].ghostTextColor
        return rgb(blocks[1].mmLabel:GetTextColor()), rgb(blocks[4].mmLabel:GetTextColor()),
            rgb(ghost[1], ghost[2], ghost[3]), rgb(tip.r, tip.g, tip.b)
    end

    Skin:SetIgnore("MultiMeters", false, nil)
    local accent, disabled = rgb(NS.Skin.Color("text.accent")), rgb(NS.Skin.Color("text.disabled"))
    assertTrue(accent ~= "1.000,0.820,0.000", "the fixture needs a skin whose accent is not the gold")
    local label, dim, ghost, tip = looks()
    assertEqual(label, accent, "a skinned page's shown label is the skin's accent")
    assertEqual(dim, disabled, "a skinned page's hidden label is the skin's disabled text")
    assertEqual(ghost, disabled, "a skinned page's carried copy is the skin's")
    assertEqual(tip, rgb(NS.Skin.Color("gtip.value")), "a skinned page's glyph tip is the skin's")

    Skin:SetIgnore("MultiMeters", true, nil)
    label, dim, ghost, tip = looks()
    assertEqual(label, "1.000,0.820,0.000", "an ignored panel's shown label is the stock gold")
    assertEqual(dim, "0.500,0.500,0.500", "an ignored panel's hidden label is the stock gray")
    assertEqual(ghost, "0.500,0.500,0.500", "an ignored panel's carried copy is the stock gray")
    assertEqual(tip, "1.000,1.000,1.000", "an ignored panel's glyph tip is the stock white")
end)

test("Blocks: the carried copy wears the block's mark and tint with the Scope cleared, the art without", function()
    -- red under: the ReadyCheck path on the ghost, which the library draws as given.
    local inst = T.load()
    local NS = inst.NS
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    Skin:SetIgnore("MultiMeters", false, nil)
    local _, _, ctx = render(inst)
    local rows = ctx.mmPool.list.rows
    assertEqual(rows[1].ghostIcon, NS.Icon("confirm"))
    assertEqual(rows[4].ghostIcon, NS.Icon("close"))
    local good = { NS.Skin.Color("sem.good") }
    assertEqual(rows[1].ghostIconColor[1], good[1])
    assertEqual(rows[1].ghostIconColor[2], good[2])

    Skin:SetIgnore("MultiMeters", true, nil)
    _, _, ctx = render(inst)
    rows = ctx.mmPool.list.rows
    assertEqual(rows[1].ghostIcon, "Interface\\RaidFrame\\ReadyCheck-Ready")
    assertEqual(rows[4].ghostIcon, "Interface\\RaidFrame\\ReadyCheck-NotReady")
    assertEqual(rows[1].ghostIconColor, nil, "the client's art takes no tint of ours")
end)

test("Blocks: a block's glyph and label go through S.Mark and S.Text on every apply", function()
    -- red under: the render dropping either call, which leaves the page stock with the Scope cleared.
    local inst = T.load()
    local NS = inst.NS
    local marks, texts = {}, {}
    local realMark, realText = NS.Skin.Mark, NS.Skin.Text
    NS.Skin.Mark = function(tex, o) marks[#marks + 1] = { tex = tex, o = o }; return realMark(tex, o) end
    NS.Skin.Text = function(fs, token, o) texts[#texts + 1] = { fs = fs, token = token, o = o }; return realText(fs, token, o) end
    local blocks = render(inst)
    NS.Skin.Mark, NS.Skin.Text = realMark, realText

    assertEqual(#marks, #blocks)
    assertEqual(marks[1].tex, blocks[1].mmGlyph:GetNormalTexture())
    assertEqual(marks[1].o.token, "sem.good")
    assertEqual(marks[4].o.token, "sem.bad")
    assertEqual(#texts, #blocks)
    assertEqual(texts[1].fs, blocks[1].mmLabel)
    assertEqual(texts[1].token, "text.accent")
    assertEqual(texts[4].token, "text.disabled")
    assertEqual(texts[1].o.panel, true)
end)

test("Blocks: every hidden row is a row of the list, so the indices the library moves are the real ones",
function()
    -- The half the handle case cannot see. A count that answered only the shown columns would
    -- leave the hidden rows unbound -- while the library's row list silently lost two entries, the
    -- boundary stopped matching anything, and a shown column dragged down ran off the end of a
    -- three-row list.
    -- red under: `count = function() return state.boundary end`.
    local inst = T.load()
    local blocks, _, ctx = render(inst)
    local rows = ctx.mmPool.list.rows

    assertEqual(#rows, #ITEMS, "the hidden rows are not rows of the list")
    local handles = 0
    for i = 1, #ITEMS do
        assertEqual(rows[i].index, i, "row " .. i .. " is bound out of order")
        assertTrue(rows[i].frame == blocks[i], "row " .. i .. " names a frame that is not its block")
        if blocks[i].handle:IsShown() then handles = handles + 1 end
    end
    assertEqual(handles, 3, "exactly the three shown columns may be picked up")
end)

test("Blocks: the geometry handed to the library is the published pair, not a private copy",
function()
    -- settings/Columns.lua's suite computes drop distances from NS.BLOCK_STRIDE, so the number the
    -- list does its arithmetic on and the number that is published have to be the one number.
    -- red under: `stride = 34` or `rowHeight = 30` written out in the options.
    local inst = T.load()
    local NS = inst.NS
    local blocks, _, ctx = render(inst)
    local list = ctx.mmPool.list

    assertEqual(NS.BLOCK_STRIDE, NS.BLOCK_HEIGHT + 4, "the stride is the height plus its gap")
    assertEqual(list.stride, NS.BLOCK_STRIDE, "the library is doing its arithmetic on a copy")
    assertEqual(list.rowHeight, NS.BLOCK_HEIGHT)
    for i = 1, #ITEMS do
        assertEqual(blocks[i]:GetHeight(), NS.BLOCK_HEIGHT, "row " .. i .. " is the wrong height")
    end
    -- The SLOT is a stride a block: the list's height plus the gap under its last row, so what the
    -- page draws next sits a block's gap below, as it did when each block had its own slot.
    assertEqual(ctx.scroll.children[1].height, #ITEMS * NS.BLOCK_STRIDE,
        "the list's slot is not one stride a block")
end)

test("Blocks: the handle offers the localized drag tooltip, and the cataloged icon", function()
    -- Both are passed once, on the descriptor, and neither is visible anywhere else: a split that
    -- dropped `handleTooltip` leaves a control with no explanation, and one that dropped
    -- `handleIcon` falls back to the library's own art and quietly leaves this list wearing
    -- different furniture than the rest of the collection.
    -- red under: either key going missing from the ReorderPool options.
    local inst = T.load()
    local blocks = render(inst)
    local handle = blocks[1].handle

    assertEqual(handle.__tooltip, inst.NS.L["Drag to reorder"])
    assertEqual(handle.art:GetTexture(), inst.NS.Icon("segment"),
        "the handle is wearing art the media catalog did not hand it")
end)

test("Blocks: the glyph sits clear of the library's handle gutter", function()
    -- The gutter is the library's 30px and the glyph is this file's, so the one thing that keeps
    -- them off each other is an inset larger than the gutter -- computed nowhere, just chosen. It
    -- is pinned as a RELATION rather than as the literal 42, because the number that matters is
    -- "outside the gutter" and the day options-ui-§8 retunes the gutter is the day a literal here
    -- would still pass while the glyph sat under the handle.
    -- red under: retuning the gutter without moving the glyph, or anchoring the glyph to LEFT 0.
    local inst = T.load()
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local blocks = render(inst)

    local point, _, _, x = blocks[1].mmGlyph:GetPoint(1)
    assertEqual(point, "LEFT")
    assertTrue(x > W.ROW_BOX.HANDLE_W,
        "the glyph is inside the drag gutter (at " .. tostring(x) .. ", gutter "
        .. tostring(W.ROW_BOX.HANDLE_W) .. ")")
end)

test("Blocks: a reused block comes back at full alpha", function()
    -- A row the library faded for a drag is a row the pool binds again. The library restores the
    -- row it was carrying, but nothing else speaks for a row's alpha but bind: skipping the restore
    -- left a ghost-pale row on the next render, which reads as a disabled column that is not one.
    -- red under: dropping SetAlpha from bindRow on the grounds that the library already did it.
    local inst = T.load()
    local blocks, _, ctx = render(inst)
    blocks[1]:SetAlpha(0.35)

    local again = render(inst, nil, ctx)
    for i, block in ipairs(again) do
        assertEqual(block:GetAlpha(), 1, "block " .. i .. " came out of the pool faded")
        assertTrue(block:IsShown(), "block " .. i .. " came out of the pool hidden")
    end
end)

test("Blocks: an item with no label draws an empty string, not a nil", function()
    -- FontString:SetText(nil) is a raise in the client, and a column key that outlived its locale
    -- entry is exactly how a nil label arrives -- a migrated profile naming a statistic this build
    -- no longer has a name for. An empty row is a row you can still tick back off; a raise takes
    -- the whole options page down mid-render.
    -- red under: `block.mmLabel:SetText(item.label)`.
    local inst = T.load()
    local nameless = { { key = "x", enabled = true }, { key = "y", enabled = false } }
    local ok, blocks = pcall(render, inst, nameless)

    assertTrue(ok, "a label-less item raised: " .. tostring(blocks))
    assertEqual(blocks[1].mmLabel:GetText(), "")
    assertEqual(blocks[2].mmLabel:GetText(), "")
end)

test("Blocks: CancelReorder survives a page that never rendered a list", function()
    -- It is called unconditionally at the top of every render, including the first one and including
    -- pages that turn out to have no list on them at all. A guard that assumed a live ctx would turn
    -- the first paint of the columns page into a raise.
    -- red under: `ctx.mmPool.list:Cancel()` without the nil check, or indexing ctx before testing it.
    local inst = T.load()
    local NS = inst.NS

    assertTrue(pcall(NS.CancelReorder), "CancelReorder(nil) raised")
    assertTrue(pcall(NS.CancelReorder, {}), "CancelReorder on a bare table raised")

    local ctx = NS.Helpers.CreatePanel("MultiMetersBlockVirginPanel", "Blocks", {})
    assertTrue(pcall(NS.CancelReorder, ctx), "CancelReorder on an unrendered page raised")
    assertEqual(ctx.mmPool, nil)
end)

test("Blocks: parking twice parks once, and the next render binds the same rows", function()
    -- Cancel runs at the top of every render AND from the page's own teardown, so it must be
    -- idempotent: the second park finds the list already off the page. The next render puts the
    -- one list back and binds the rows it already has -- every block the same frame, each once.
    -- red under: a park that rebuilt or re-pooled the rows, or one that raised on a parked list.
    local inst = T.load()
    local blocks, _, ctx = render(inst)
    local built = ctx.mmPool.list:Stats().built
    inst.NS.CancelReorder(ctx)
    inst.NS.CancelReorder(ctx)

    local again = render(inst, nil, ctx)
    local seen = {}
    for i, b in ipairs(again) do
        assertFalse(seen[b], "block " .. i .. " is the same frame as an earlier one in the same render")
        seen[b] = true
        assertTrue(b == blocks[i], "row " .. i .. " is not the frame it was")
    end
    assertEqual(#again, #ITEMS)
    assertEqual(ctx.mmPool.list:Stats().built, built, "the repaint built rows")
    assertTrue(ctx.mmPool.list.frame:IsShown(), "the list did not come back onto the page")
end)

test("Blocks: the park is announced on the debug log, with the row count", function()
    -- debug-logging: the park is the one event that says the list left the page before a clear.
    -- It is gated on the flag and on there being a list -- a render with no list must stay silent,
    -- or every first paint in the game logs a zero.
    -- red under: logging unconditionally, or losing the count from the line.
    local inst = T.load()
    local NS = inst.NS
    NS.State.debug = true

    local ctx = NS.Helpers.CreatePanel("MultiMetersBlockDebugPanel", "Blocks", {})
    NS.CancelReorder(ctx)
    assertEqual(NS.DebugLog:FindLine("parked the list"), nil,
        "a page with no list must say nothing")

    NS.Helpers.ClearScroll(ctx)
    NS.ReorderableBlocks(ctx, { items = ITEMS, onToggle = function() end, onMove = function() end })
    NS.CancelReorder(ctx)
    NS.State.debug = false

    local line = NS.DebugLog:FindLine("parked the list (" .. #ITEMS .. " rows)")
    assertTrue(line ~= nil, "the park never reached the log; last line: "
        .. tostring(NS.DebugLog:LastLine()))
end)

test("Blocks: the returned list is the caller's own, and a park does not empty it", function()
    -- The caller gets a list it may keep; settings/Columns.lua holds on to what it was given.
    -- Handing back the library's own frames table would let the next Refresh rewrite it.
    -- red under: `return list.frames`.
    local inst = T.load()
    local blocks, _, ctx = render(inst)

    assertFalse(blocks == ctx.mmPool.list.frames, "the caller was handed the library's own table")
    inst.NS.CancelReorder(ctx)
    assertEqual(#blocks, #ITEMS, "the caller's list was emptied by a park it does not own")
end)

test("Blocks: the library's list lines follow the debug flag as it is NOW, not at first paint", function()
    -- The list is built once and kept on the ctx for the session, so its `debug` option must
    -- read the flag at FIRE time. Resolved at construction, a page first opened with debug off
    -- never logs the list's bind and drag lines after the player turns it on -- and the reverse.
    -- red under: `debug = (NS.State.debug and NS.Debug) and function ... end or nil`.
    local inst = T.load()
    local NS = inst.NS
    NS.State.debug = false
    local _, _, ctx = render(inst)
    assertEqual(NS.DebugLog:FindLine("bound " .. #ITEMS .. " rows"), nil,
        "a bind with debug off must say nothing")

    NS.State.debug = true
    render(inst, nil, ctx)
    NS.State.debug = false
    assertTrue(NS.DebugLog:FindLine("bound " .. #ITEMS .. " rows") ~= nil,
        "the list's bind line never reached the log after debug was turned on; last line: "
        .. tostring(NS.DebugLog:LastLine()))
end)
