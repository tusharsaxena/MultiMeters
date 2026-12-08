# Settings rework 2026-12-09: proposal

Phase 2a of `/dev-copilot:wow-settings-rework` for Ka0s Multi Meters, against standard **v2.128.0**
and LibKa0s **v1.129.0**. The evidence is in [01_INVENTORY.md](01_INVENTORY.md). Nothing in the addon
has been edited. Phase 2b waits for the owner's approval of this file and the answers to
[the open decisions](#6-open-decisions).

**In one line:** the panel item 020 laid out still holds. This is a tidy-up of eleven small things:
one unheaded pair of rows, one Defaults button that does more than it says, two tab names, two
one-row headings, three declaration orders, one tooltip, and an optional vocabulary pass. No row
changes page, so no Defaults button changes what it resets. No schema path, default, range or value
set moves, so nothing migrates.

## 1. What is confusing now

| # | Where | What the player meets | The row and the surface it changes |
|---|---|---|---|
| D-1 | General > Behavior | *Merge pets into their owner* and *Refresh interval* sit with no heading above a *Simulator* heading, so they read as unlabeled leftovers. | `data.mergePets` (data source) and `data.throttle` (every window's refresh), `settings/Schema_General.lua:242-255`; `sim.stepDelay` under *Simulator*, `:257-266` |
| D-2 | General page header **Defaults** | The tooltip says it restores "the settings on this page". It also unlocks every window, puts the skin back, and ends test mode and the simulator. Resetting the statistic colors costs a player their window locks and their skin. | `master.locked`'s default `false`, written through its `set`, unlocks each window's own `window.frame.locked` (Windows > Frame); the eight `skin.*` rows; measured headlessly, 01 D-2 |
| D-3 | Windows > Header > **Title text** | The text tab is named for its surface where Bars and Tooltip call theirs *Text*. | the title's font block and alignment, `settings/Schema_Compose.lua:830-845`, `settings/Schema.lua:551-561` |
| D-4 | Windows > Columns > **Columns** | The breadcrumb reads *Columns > Columns*. | the block editor over `window.columns`, `settings/Columns.lua:305` |
| D-5 | Header > Controls > *Size*; Tooltip > Contents > *Player name* | Two headings over one row each. Neither says anything the row's label does not. | `window.frame.controlSize`, `settings/Schema.lua:723-726`; `window.tooltip.showAllStatsOnName`, `:1044-1046` |
| D-6 | Frame > Rows > Highlighting | *Use the skin's row stripe* lands alone on a line under *Highlight on mouseover*, away from *Alternating background*. | `settings/Schema.lua:416-447` |
| D-7 | Bars > Text > Style | *Text opacity* is wedged between the font block's companions, beside *Use the skin's font*. | `window.text.alpha` declared first of the block's `extra`, `settings/Schema_Compose.lua:1032-1042` |
| D-8 | Tooltip > Bar > Background | The skin companion and the opacity swap sides relative to Bars > Bar > Background, the tab it was built to mirror. | `settings/Schema_Compose.lua:1121-1137` against the Bars background block |
| D-9 | Bars > Text > Content > *Number format* | The row also sets the tooltip's numbers, and its tooltip does not say so. | `window.text.numberFormat`, read by `modules/Row.lua:934` and `modules/Tooltip.lua:421-426` |
| D-10 | Frame > Size and position; Bars > Text; Columns > Column header | Subsection names (*Geometry*, *Placement*, *Style*, *Text*) differ from the words the rest of the collection uses for the same blocks (*Size*, *Position*, *Layer*, *Font*). | `settings/Schema.lua:194-254`, `settings/Schema_Compose.lua:1023`, the Column header font block |

## 2. The proposed layout

Pages, rail entries and tabs not listed here stay exactly as they are: the landing page, General >
Master controls, Statistic colors, Skin and Keybindings, Profiles, the Windows band and rail, Windows
> General, Frame > Quick style and Background and border, Header > Title bar, Bars > Bar and Icons,
Tooltip > General and Text, Visibility, and Columns > Column header's rows. Lines are shown as
`[left][right]`.

### General page

**Behavior** (C-1, `options-ui-§7`). The two unheaded rows get a heading. Nothing moves.

| Subsection | Lines |
|---|---|
| **Meter data** *(new)* | [Merge pets into their owner][Refresh interval] |
| Simulator | [Simulation step delay (seconds)] |

**Defaults tooltip** (C-2, `options-ui-§13`, `options-ui-§14`). Words only, describing what the button
already does:

> Restore Master controls, Behavior, Statistic colors and Skin to their shipped values. This unlocks
> every window and ends Test mode and Sim mode. Minimap button is kept. Key bindings are not changed.

The last sentence stays the library's `O.KEYBINDS_UNCHANGED`. Because the button writes each window's
own *Lock window*, the Windows page's Defaults tooltip gains one clause after its railed sentence and
its Columns and General clauses: *The General page's Defaults also unlocks every window.* See Q2 for
the alternative of changing the behavior instead.

### Windows > Frame

**Size and position** (C-10, optional, Q1, `options-ui-§16` *Size and position*). Same rows, same
lines, collection names:

| Subsection | Lines |
|---|---|
| **Size** (was Geometry) | [Width][Height] / [Window scale][Window opacity] / [Padding] |
| **Position** (was Placement) | [Lock window][Keep on screen] |
| **Layer** *(new)* | [Frame strata] |

*Window opacity* stays beside *Window scale*: they are the two rows Master controls multiplies, and
their tooltips say so as a pair.

**Rows > Highlighting** (C-6). Declaration order only, so each skin companion sits beside the switch
it goes with:

| Subsection | Lines |
|---|---|
| Grid | unchanged |
| Highlighting | [Highlight yourself][Use the skin's row marker] / [Alternating background][Use the skin's row stripe] / [Highlight on mouseover] |

### Windows > Header

**Text** (was **Title text**; C-3, `options-ui-§16`, MUST). Rename only; rows and lines unchanged.

**Controls** (C-5, `options-ui-§7`). The one-row *Size* heading merges with *Opacity*; *Control size*
moves after the Color block.

| Subsection | Lines |
|---|---|
| Shown | unchanged (the eight toggles; the six `hidden` rows stay in the group) |
| Color | unchanged |
| **Size and opacity** *(was Size and Opacity)* | [Control size] / [Reveal controls on hover] / [Control opacity][Control hover opacity] |

### Windows > Bars

**Text > Style** (C-7, `options-ui-§16`). The block's own `extra` is reordered so the companions stay
together and *Text opacity* follows the block:

| Subsection | Lines |
|---|---|
| Content | unchanged; *Number format*'s tooltip gains "The tooltip's numbers use it too." (C-9) |
| **Font** (was Style; the rename is C-10, optional) | [Font][Font size] / [Font color][Font color mode] / [Font flags][Font shadow] / [Use the skin's font][Use the skin's color] / [Use the skin's shadow][Text opacity] |

### Windows > Tooltip

**Contents** (C-5b, `options-ui-§7`). *Player name*'s one row joins *Breakdown*, last, on its own
line:

| Subsection | Lines |
|---|---|
| Breakdown | [Show spell breakdown][Maximum spells] / [Show targets][Maximum targets] / [Show all statistics on name hover] |
| Deaths | unchanged |

**Bar > Background** (C-8). The block's `extra` is reordered to match Bars > Bar > Background:
[Background color][Background color mode] / [Use the skin's color][Background opacity].

### Windows > Columns

The block editor tab is labeled **Column list** (was **Columns**; C-4, `options-ui-§13`). The tab key
can stay; only the label the strip draws changes. **Column header**'s *Text* subsection becomes
**Font** under C-10 (optional); its *Background* subsection is unchanged.

### What moves, as a list

| Change | Rows touched | Fields that change |
|---|---|---|
| C-1 | `data.mergePets`, `data.throttle` | `subgroup` |
| C-2 | none | General Defaults tooltip; one clause on the Windows Defaults tooltip |
| C-3 | the 10 Header text rows | `group` label |
| C-4 | none (bespoke tab) | the tab label in `settings/Columns.lua` |
| C-5 | `window.frame.controlSize` and the three Opacity rows | `subgroup`, declaration order |
| C-5b | `window.tooltip.showAllStatsOnName` | `subgroup`, `startsLine` |
| C-6 | `window.rows.mouseoverHighlight` | declaration order |
| C-7 | `window.text.alpha` | order inside the block's `extra` |
| C-8 | `window.tooltip.barBgColorFromSkin` | order inside the block's `extra` |
| C-9 | `window.text.numberFormat` | tooltip words |
| C-10 *(optional)* | 8 Frame Size and position rows, the Bars Text Style rows, the Column header Text rows | `subgroup` labels |

## 3. Why it stays inside the standard

- **Landing page** (`options-ui-§5`): untouched.
- **General page and Master controls** (`options-ui-§15`, anti-pattern #68): Master controls stays
  first and exactly the composed set. C-1 touches only Behavior, which `options-ui-§15` names as the
  home for performance rows; *Simulator* keeps the heading `options-ui-§21` names for the pacing row.
- **Keybindings** (`options-ui-§20`, anti-pattern #98): still the General page's last tab, with the
  library's intro alone. C-2's tooltip still ends with `O.KEYBINDS_UNCHANGED`.
- **Profiles** (`options-ui-§3`): untouched; still excluded from the global reset.
- **Tab strip** (`options-ui-§13`, anti-pattern #69): no tab is added or removed, so the counts stay
  (largest railed strip four, General five). Every changed tab still holds two lines or more. Every
  row keeps a `group`. Defaults stays page-wide (per rail entry on Windows), and no row changes page,
  so no reset set changes; C-2 makes the General tooltip say what it already resets, as the section
  asks. The active tab stays session state. C-4 follows *Tab names under a rail*.
- **Rows reset by another page** (`options-ui-§14`, *A row is stamped to the page that draws it*):
  General's Defaults writes every window's *Lock window*; C-2 names it in both tooltips.
- **Subsection headings** (`options-ui-§7`, anti-pattern #71): C-1 removes the only unheaded pair
  that is not a master switch; C-5 and C-5b merge the two one-row subsections; every subgroup stays
  contiguous (the renderer redraws a heading for a split subgroup, 01 section 1.2). C-10's *Layer*
  is a one-row subsection that `options-ui-§16` itself names; see the gap below.
- **Load-on-demand** (`options-ui-§4`): three sub-pages, Profiles counted. Unchanged.
- **Labels** (`options-ui-§21`): the new names (*Meter data*, *Size and opacity*, *Column list*,
  *Text*, *Size*, *Position*, *Layer*, *Font*) are sentence case and join two subjects with "and". No
  location string names a renamed tab (01, *Location strings*). Units are side finding S-1.
- **Hidden sections** (`options-ui-§22`): no selector-driven group exists here; nothing changes.
- **Color swatches** (`options-ui-§17`): C-8 and C-7 do not move a swatch or its mode; each mode
  dropdown stays immediately right of its swatch.
- **Reorder list** (`options-ui-§18`, anti-pattern #75): the Columns block editor is untouched; C-4
  relabels its tab only.
- **Composed blocks** (`options-ui-§16`): C-7 and C-8 change only the order of the host's own `extra`
  rows; the composed rows, their order and their words stay the composer's. C-3 takes the MUST name.
- **Skin tab** (skinning-§3): stays after the addon's own tabs and before Keybindings.
- **Test mode and Sim mode** (preview-mode, `options-ui-§15`): untouched on Master controls.
- **Default keys** (`launcher-§6`): untouched.
- **Defaults and stored values** (`savedvariables-§1`, `savedvariables-§2`): no path, default, range
  or value set changes. A `group` or `subgroup` is not a stored path, so nothing migrates.
- **Case inventory and badge** (`testing-§5`): Phase 2b adds strip-order pin cases, so the case count
  moves; `docs/test-cases.md` and the README badge are regenerated in the same commit.
- **Doc homes** (`documentation-§3`): `docs/settings-panel.md`, `docs/schema.md`,
  `docs/module-map.md`, `docs/common-tasks.md`, `docs/smoke-tests.md` and the settings file headers
  follow the change. Nothing about the layout is written into `ARCHITECTURE.md` beyond its map.
- **Deviations:** none proposed. No register row is needed.

## 4. The trade-offs

- **Page count against the load-on-demand line.** No page is added. Every change is a heading, an
  order or a name on an existing tab.
- **What each Defaults button resets.** Unchanged, because no row changes page. The cost found is
  the existing one (D-2): the cheapest page to reset, General, reaches every window's lock. The
  proposal names it rather than moving rows to dodge it; whether to stop it is Q2.
- **Frame > Quick style stays on Frame.** It is the one tab whose rows change other entries'
  surfaces. Moving it to the rail's General entry would put write-only broadcast rows on the one
  entry whose Defaults restores nothing, and would undo item 020's MUL-L03. Its name and its *All
  surfaces* heading already say what it reaches.
- **Frame > Rows stays on Frame.** A *Rows* entry (renaming Bars and moving Grid and Highlighting
  there) was considered. It would undo item 020's MUL-L04/L05 and rename a rail entry for a gain
  this pass cannot show. Kept.
- **C-5b loses a heading.** *Player name* told the player the row is about name hover; the label says
  "on name hover" already. Merged; Q4 asks whether to keep it.
- **C-10 is vocabulary, not findability.** It brings item 020's names onto the collection's. It costs
  a locale and test sweep for no layout change, which is why it is a separate decision (Q1).
- **Cross-addon consistency.** C-3 and C-10 move toward the siblings. *Size and opacity* (C-5) and
  *Meter data* (C-1) are this addon's own headings; no library drop-in or shared page name is renamed.

## 5. Side findings (reported; changed only on the owner's word)

- **S-1. Labels without units** (`options-ui-§21`, *Units*, MUST). The value readouts say `px` or `s`
  and the labels do not: *Width*, *Height* (`settings/Schema.lua:195`, `:201`), *Padding* (`:223`),
  *Row height*, *Row spacing* (`:380`, `:386`), *Title bar height* (`:497`), *Control size* (`:726`),
  *Icon size* (`:896`), *X offset*, *Y offset* (`:932`, `:940`), *Line spacing*
  (`settings/Schema_Compose.lua:1090`), all `(px)`; *Refresh interval* (`settings/Schema_General.lua:252`),
  `(seconds)`; *Maximum name length* (`settings/Schema.lua:865`), `(characters)`; *Maximum spells*
  (`:970`), whose 0 means every spell, `(0 = all)`. A label change is never a migration.
- **S-2. A composed label overridden away from the canonical one** (`options-ui-§16`, *The canonical
  labels bind*, MUST). Three `BorderGroup` calls pass `labels = { borderSize = L["Border thickness"] }`
  (`settings/Schema_Compose.lua:800`, `:982`, `:1159`), replacing the composer's *Border thickness
  (px)*. Dropping the `borderSize` entry fixes S-1 for those rows too. The `BarGroup` `labels` at
  `:881-883` and `:1077-1079` equal the canonical words and are redundant, not wrong.
- **S-3. General's Defaults unlocks every window** (behavior, not layout). *Lock frame* is a
  session-only view whose `set` writes each window's stored lock (the ratified `options-ui-§15` row),
  and its default is `false`, so a page reset of General writes Frame-entry values. C-2 names it.
  Stopping it would be one clause beside the minimap veto in `applyDefault`
  (`settings/OptionsSetup.lua:94-96`, `:170-173`), limited to the page button; that is a behavior
  change outside this command, raised as Q2.

## 6. Open decisions

Everything not listed here is Claude's call, recorded above.

| # | Question | Options | Recommendation |
|---|---|---|---|
| Q1 | Take C-10, the vocabulary pass (Frame > Size and position: *Size*, *Position*, *Layer*; Bars > Text and Column header: *Font*)? | (a) take it in this rework; (b) leave item 020's names | **(a).** It is words and `subgroup` labels only, in files the rework already touches, and it ends the last naming difference from the siblings. |
| Q2 | General's Defaults unlocks every window (D-2, S-3). | (a) name it in both tooltips (C-2) and leave the behavior; (b) C-2 and, as a separate commit, stop the page Defaults writing *Lock frame* (an `applyDefault` clause beside the minimap veto); (c) name it and file an issue for (b) | **(c).** C-2 makes the button honest now; whether a page reset should keep window locks is a behavior call worth its own issue and test. |
| Q3 | Fold side findings S-1 and S-2 (units, the *Border thickness (px)* label) into the Phase 2b commit? | (a) yes, words only, same files and tests; (b) no, leave for the next audit | **(a).** They are label words in the rows the rework touches, they change no path, and the label pins move once instead of twice. |
| Q4 | C-5b: merge Tooltip > Contents > *Player name* into *Breakdown*? | (a) merge; (b) keep the one-row heading as one that says something the label does not | **(a).** "on name hover" is in the label already. |

## Upstream gaps recorded

Appended to the run's gap file (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/MultiMeters.md`):

- **Standard:** `options-ui-§16` puts *Frame strata* under a *Layer* subsection, and `options-ui-§7`
  says a one-row subsection SHOULD merge. A surface with a strata row and no *Frame level* row gets a
  one-row *Layer* heading, and neither section says which rule wins.
- **Standard:** `options-ui-§13` and `options-ui-§14` cover a row drawn on one page and reset by
  another page's Defaults, but not a session-only view row (*Lock frame*) whose `set` fans out to
  per-instance stored rows on another page. The standard is silent on whether a page Defaults should
  write such a row at all.

## Phase 2b, once approved

One commit, on the current run branch: the row edits above, locale keys added and removed in the
file's own order (*Meter data*, *Size and opacity*, *Position*, *Layer* in; *Title text*, *Player
name*, *Geometry*, *Placement* and *Style* out where nothing else uses them), the two Defaults
tooltips, the layout pins in `tests/test_schema.lua`, `tests/test_settings_layout.lua`,
`tests/test_columns.lua` and `tests/test_windows_rail.lua`, one strip-order case per changed tab with
a `-- red under:` comment, the docs listed in section 3, the smoke-test layout row rewritten (it owes
a new sign-off), and the regenerated `docs/test-cases.md` and badge. Gate: `luacheck` 0/0 and
`lua tests/run.lua` green through `ka0s-bounded`, plus `KA0S_KIT_CLIENT=forever`.
