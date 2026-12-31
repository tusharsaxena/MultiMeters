# Settings panel

Nine pages, registered as **canvas-layout subcategories** under one parent category so they share
the header, the breadcrumb, the scroll and the flow engine. Within a page, `settings/Schema.lua`'s
`group` field is a **tab**: `LibKa0s-Options-1.0`'s `RenderTabbedSchema` partitions a page's rows
by `group`, in declaration order, and draws one tab per distinct group — there is no second field
naming a tab, because one tab *is* one group. **Every page draws a strip**, including a page with a
single group, which draws a one-tab strip: the tab that cannot be clicked is that page's section
label, which is what it always was (`options-ui-§13`). The only exemption is a page the host does not
render through the flow engine — here, Profiles, which AceConfigDialog draws whole.

Within a tab, a row may also carry a **`subgroup`**, which draws an `H.Section` heading whenever it
changes. That is what a tab mixing kinds of control uses to say where one kind stops and the next
starts (`options-ui-§7`); since item 020 (the 2026-10-24 settings-layout pass) most of the Windows
rail's tabs do. A `subgroup` is never a second tab level and never
repeats its own tab's name.

`settings/Schema.lua` and the eight skin rows `settings/Schema_Skin.lua` appends currently carry
**215 rows across 8 page keys** (windows 1, frame 31, header 35, bars 40, tooltip 41, visibility 17,
columns 13, general 37; `settings/Schema_Paths.lua` appends the hidden `window.columns` row); the Profiles page
hosts no schema rows at all — see [The pages](#the-pages) below for the per-page breakdown,
read straight out of the schema rather than carried over from any design document.

**Roughly a third of those rows are COMPOSED, not written out.** `options-ui-§15`, `§16` and `§17`
fix the master-controls set and the font, border and bar blocks across the whole collection, and
`LibKa0s-Options-1.0`'s composers emit them from one declaration each — see
[The composed blocks](#the-composed-blocks) below.

Almost none of the panel machinery is in this repo. The shell, the header, the lazy Defaults button,
the five widget makers, the tab strip, the page banner, the flow engine, the landing-page builder and
the always-shown scrollbar patch belong to `LibKa0s-Options-1.0` (`libs/LibKa0s/Options*.lua`, at the tag
the `CLAUDE.md` provenance line names), and so do the five schema composers (`OptionsCompose.lua`). What lives under `settings/` is only the part that is this addon's: **where a value lives,
which rows belong to which page and which tab, what the window picker does, and what a reset has to
clear that no schema row owns.**

`NS.Helpers` **is** the library instance, decorated in place by the page files with the pieces that
did not generalize (`options-ui-§1`). It is never a fresh table copying members across: a page
helper added later has to be able to call `Helpers.RenderRows` like any other page does, and a suite
that swaps a member out to spy on it must be swapping the one the library's own callers see.

Companion docs: [schema.md](schema.md) for the row shape and the window-relative path model,
[common-tasks.md](common-tasks.md) for the recipes.

---

## The pages

Registration order is the order they appear in the tree: `MultiMeters.toc` loads `General` before
`Windows`, so General is the one page that is **not** where `settings/Schema.lua` declares it —
Schema.lua's own row order runs Windows, Frame, Header, Bars, Tooltip, Visibility, Columns, then
General last. The two orders exist for different readers: the tree is what a player clicks through,
the schema file is grouped so a row's neighbors on the page are its neighbors in the file. See
[locales/enUS.lua](../locales/enUS.lua)'s header comment for the same reconciliation on the locale
side, and do not assume the two ever have to match — they answer different questions.

Counts below are read out of `settings/Schema.lua` directly (see this task's extraction), and split
into schema rows (what `/mm list` sees, including `hidden` ones) versus rendered tabs (what a click
in the panel sees — a schema `group` with every one of its rows `hidden` is real for the CLI and
invisible in the panel, because `RenderTabbedSchema` groups only the rows `rowsForPage` hands it, and
that filter drops `hidden` rows before grouping runs).

| # | Page | Panel key | Schema rows | Tabs | Defaults | Banner | What is on it |
|---|---|---|---|---|---|---|---|
| 1 | General | `general` | 37 (25 drawn + 4 `hidden` + 8 `skipRender`) | 6 — **Master controls**, **Behavior**, **Statistic colors**, **Window**, **Skin**, **Keybindings** | yes | no | **Master controls** — `options-ui-§15`'s canonical set, first on this page in every Ka0s addon and [composed rather than written out](#the-composed-blocks): Enable Multi Meters, General visibility, Master scale, Master opacity, Lock frame, Debug console, Minimap button, Test mode, Sim mode — and nothing of this addon's own after them, closed by the **Reset position** / **Reset all settings** button pair the composer hands back, with no explanatory prose under it. **Behavior** holds, under a *Meter data* heading (the 2026-12-09 settings rework, C-1, so neither reads as an unlabeled leftover), the two rows that used to sit on Master controls, **Merge pets** and **Refresh interval (seconds)** (both addon-wide since schemaVersion 5): `options-ui-§15` fixes Master controls' set, and neither of those is canonical or about turning the addon up and down — one says what a pet's damage IS, the other is a refresh rate. Under its own **Simulator** heading it then holds **Simulation step delay (seconds)** (`sim.stepDelay`, 0.5 to 10 s, 1 s by default, R3-SIM-MM), the pace of `/mm sim`, as the other sims have it. Master scale and Master opacity are ADDON-WIDE multipliers, not the per-window Window scale and Window opacity under Windows > Frame > Size and position, and **Lock frame** is a session-only view over every window's own lock rather than a second lock — see [The Master controls tab](#the-master-controls-tab). **Statistic colors** — one swatch per entry of `Constants.STAT_COLORS`, [generated rather than written out](#the-statistic-palette), read back through `NS.StatColor`, with a note under the grid saying where those colors are actually worn (drawn through the same `afterGroup` hook, keyed to this tab). **Window** (LibKa0s#98, standard v2.133.0: after the page's schema-drawn tabs, before Skin) holds the library's three fade rows, `LibKa0s-Options-1.0`'s `FadeRows` over `general.fade`, `general.fadeIn` and `general.fadeOut`: **Fade windows and displays** (on), **Fade-in duration (s)** and **Fade-out duration (s)** (0.2 s each, 0 to 1 in 0.05 steps, 0 = no fade; both disabled while the fade is off); every meter window, the Insights window, the Export modal and the library's own windows follow them. Its fourth row is **Tool window scale** (`general.toolScale`, 0.5 to 2 in 0.05 steps, 1 by default, LibKa0s#167): one size for the debug console, the copy windows, the Export modal, the simulation and perf panels and the skin picker, open ones at once; the meter windows keep Master scale, the Insights window has its own row, and the fade switch does not gray it. Its tooltip is the library's, composed from the windows `settings/Schema_General.lua`'s `TOOL_SCALE` names (LibKa0s#179): "Scales this addon's debug console, copy, export, simulator, performance and skin picker windows. Separate from Master scale." The fifth row is this addon's own, **Insights window scale** (`insights.scale`, 0.5 to 2 in 0.05 steps, 1 by default): that window follows neither Master scale nor Tool window scale, takes its row at once while open and keeps its place on screen. **Skin** is the library's own tab (skinning-§3), `O.AppearanceTab({ key = NS.SKIN_TAB, owner, get = NS.SkinChoice, set = NS.WriteSkinChoice })` in `opts.tabs` (`settings/General.lua`): its key `Appearance` is the group of the eight `skipRender` skin rows (`settings/Schema_Skin.lua`), so it takes that group's place, after Statistic colors and before Keybindings. It draws the skin source (Ka0s skins, or EllesmereUI when it can skin the addon), the nine Ka0s skins with their swatches under a *Look* heading, **Font and texture** (a Font and a Texture picker over the skin's default, each row previewing its entry, led by "Skin's default (<key>)", LibKa0s v1.83.0, and the **Font outline**, `skin.outline`: HUD text only, the default since v1.83.0, All text or Off, LibKa0s v1.82.0), the Scope (**Ignore settings panel**, on for a new profile, and **Ignore fonts**), **Copy to every Ka0s addon...** and a note that skins change every visual element; the eighth row, `skin.pickerSeen`, is the first-run skin picker's memory and is drawn by nothing. Per profile, like every other setting, and reached by the page's Defaults and Reset all settings. **Keybindings** is the strip's LAST tab (`options-ui-§20`): a host tab drawn by the library, `O.KeybindingsTab({ bindings = NS.BINDINGS })` in `RenderTabbedSchema`'s `opts.tabs` with no `before`, one row per `NS.BINDINGS` entry (`core/LauncherSetup.lua`, today the one *Toggle meter windows*), one key button and Clear (OptionsKeybinds minor 4): the button binds the first key and reads *<key> +1*, with a tooltip naming every key, when the game's own page holds a second. It edits the client's own key store, the same one Options → Keybindings → Ka0s Multi Meters edits, saved to the binding set in force; no key is in the profile, so the page's Defaults (whose tooltip ends *Key bindings are not changed.*, `O.KEYBINDS_UNCHANGED`) and Reset all settings never reach it. The Defaults tooltip names what the press does beyond the page (C-2, `options-ui-§13`, `options-ui-§14`): *Restore Master controls, Behavior, Statistic colors, Window and Skin to their shipped values. This unlocks every window and ends Test mode and Sim mode. Minimap button is kept.* Lock frame's default is unticked and its `set` writes every window's own Lock this window, so the press unlocks every window; the Windows page's tooltip names that too. `tests/test_options_tabs.lua` measures each named effect against the words. A fourth schema group, **Export**, holds the export modal's four remembered choices — all four `hidden`, so the group is real for `/mm list` and the schema-vs-defaults validator and never appears as a tab: this is the one *section that is not a tab*, and a wholly hidden group is not a strip-less page. General is not a window page, so it draws no banner. |
| 2 | Windows | `windows` | 1 (`window.name`) | 1 — **General**, the rail's first entry; every other entry keeps its own strip ([The Windows page](#the-windows-page-band-rail-entry)) | yes — the active entry's rows, for the active window | yes | One page per window (MultiMeters#55): the Active window band, a nav rail, and the selected entry's own strip. The band carries the picker and **New window** beside it (`O.PageBanner`'s `action`, `options-ui-§14`'s create control). **General** holds the name box, then Duplicate window and Delete window… on one line, and a *Copy settings from* block (the source window, the group filter and Copy). Bespoke rather than schema rows, so its one tab is drawn directly with `H.TabStrip`. The group filter's labels name what is copied, in rail order (*Frame and header buttons*, *Rows*, *Title bar and title text*, *Bars*, *Bar text and death timestamps*, *Icons*, *Tooltip*, *Visibility*, *Column list*, *Sort and segment*), because a copy follows where a setting is STORED: header buttons are `window.frame.*` and copy with the frame. Only the labels and their order are the panel's; the keys are `modules/WindowManager.lua`'s `COPY_GROUPS`. The page's Defaults tooltip reads "Restore every tab of the entry selected on the left, for the window in the band, to its defaults.", then says Columns includes the shipped column list and General has nothing to restore. |
| 3 | Profiles | `profiles` | 0 | none | no | no | AceDBOptions' create / switch / copy / reset / delete. The one page with no tab strip at all — see [Profiles — the one place AceConfigDialog is permitted](#profiles--the-one-place-aceconfigdialog-is-permitted). |

### The Windows page's entries

| Entry | Key | Schema rows | Tabs | What is on it |
|---|---|---|---|---|
| General | `windows` | 1 (`window.name`) | 1 — **General** | The window acts and Copy settings from; see row 2 above. |
| Frame | `frame` | 31 | 4 — Size and position, Quick style, Background and border, Rows | **Size and position** — three headings, `options-ui-§16`'s own names (the 2026-12-09 settings rework, C-10; *Geometry* and *Placement* before it): *Size* (Width (px) and Height (px), Window scale and Window opacity, then Padding (px)), *Position* (Lock this window and Keep on screen) and *Layer* (Frame strata, whose tooltip is the library's `O.StrataTooltip`). *Layer* is one row and keeps its heading: on a *Size and position* tab `options-ui-§16`'s strata bullet keeps the *Layer* subsection even with *Frame strata* alone, the one standing exception to `options-ui-§7`'s one-row merge (standard v2.129.0). Everything about where the window sits is on one tab, so placing a window is one visit. **Quick style** — the six **meta rows** (Color mode, Bar texture, Font, Font outline, Use the skin's texture, Use the skin's font, each "(all surfaces)") under the *All surfaces* heading `options-ui-§16`'s broadcast exemption requires; they broadcast one value to every surface with a setting of that kind and are read by nothing, and the heading is what stops a broadcast being mistaken for a font group. Second, not last: the retired end-of-strip *All surfaces* tab was the last place a player looked. **Background and border** — the fill inside the window under a *Background* heading and the LSM edge around it under a *Border* heading, both composed. Each color mode offers Skin, Class color and Custom color and ships on Skin: the skin's window fill, and the skin's whole edge (its style, thickness and color, so Border style and Border thickness apply under Class or Custom color). **Rows** — two headings: *Grid* (Row height (px) and Row spacing (px), Column spacing (px) and Maximum rows (0 = as many as fit), then Growth direction and Always show yourself) and *Highlighting* (Highlight yourself and Use the skin's row marker, Alternating background and Use the skin's row stripe, then Highlight on mouseover; C-6 put each skin companion beside its switch). |
| Header | `header` | 35 (29 visible + 6 `hidden`) | 3 — Title bar, Text, Controls | **Title bar** — three rows under no heading: Title bar height (px) (the title bar always draws, and Show title bar is gone, the owner's ruling D3 of 2026-12-14), Background color (the one swatch in the addon with no color mode beside it — a [documented deviation](ARCHITECTURE.md#documented-deviations) — so its tooltip carries no sentence about one), then **Use the skin's background** on its own line, shipped on: the skin's `title.bg` while ticked, the swatch, never disabled, read while not. There is no *Divider* heading: no Ka0s window draws a line under its title (R4-SEP), so its four rows are gone. **Text** (*Title text* until the 2026-12-09 settings rework, C-3: `options-ui-§16` names a tab styling a surface's text *Text*) — `options-ui-§16`'s composed font block with its canonical labels (Font, Font size, Font color, Font flags, Font shadow), the color mode (Skin, Class color or Custom color, Skin shipped; never per-statistic) immediately right of the swatch, **Use the skin's font** (the composer's companion, on its own line), then **Text alignment** appended after the block on its own line. **Controls** — three headings. *Shown*: every toggle for the icon strip, **in the order the strip reads left to right except Show settings**, which sits before Show lock while its button draws after minimize (the strip reads export, reset, segment, lock, minimize, settings, close), and each carrying **its own icon in front of its label** (`controlLabel`) except **Show fight name** (the fight's name, which is text), plus six `hidden` rows the window's own header controls write: `window.frame.minimized`, the sort and session type (`window.data.sessionType`, `.sortColumn`, `.sortMode`, `.sortAscending`, issue #50) and the pinned segment (`window.data.sessionID`). *Color*: rest color and its mode, then hover color and its mode (each Skin, Class color or Custom color, Skin shipped: the skin's icon and hover colors), each state one line so the swatch and its companion can never be split. *Size and opacity*: Control size (px) on its own line, then Reveal controls on hover on its own line, then Control opacity and Control hover opacity, the two values the reveal fades between (C-5 merged a one-row *Size* heading into what was *Opacity*, `options-ui-§7`). Choosing and styling the buttons was two tabs (Controls, Button style) and is one task. |
| Bars | `bars` | 40 | 3 — Bar, Text, Icons | **Everything drawn inside a cell.** **Bar** — one tab per styled surface (`options-ui-§16`), three headings over three composed blocks: *Fill* (the bar group — texture, opacity, color, mode — plus fill direction and **Animate bar fills**, issue #23, appended after it, then the three row animations of issue #62: **Slide rows to new ranks**, **Fade rows in and out** and **Flash changed values**, the last off by default and out of combat only, each description ending *Watch it with /mm sim start ranks.* because test mode is static and only that scenario plays them, test-sim 2026-12-14 TS-25), *Background* (a backdrop with no fill texture, so a color pair and its opacity, never a bar group) and *Border* (the **Show border** toggle leading the border group). **Text** — two headings: *Content* (the two text slots, Number format, whose tooltip says the tooltip's numbers use it too, and Maximum name length (0 = no limit)) and *Font* (*Style* until C-10: the composed font block with its canonical labels, its three *Use the skin's ...* companions together, then Text opacity last, C-7). **Icons** — the row icon, Icon size (px) and which side of the name it sits on. Death timestamps is not here: no cell reads it, so it moved to Tooltip > Contents > Deaths. |
| Tooltip | `tooltip` | 41 | 4 — General, Contents, Bar, Text | **General** — **Show tooltips** first (off, none opens over the window, and the five rows below gray out), Tooltip side (beside the window, right or left first), scale, X offset (px) and Y offset (px), and hide-in-combat. **Contents**, second because what the tooltip shows comes before how it looks — two headings: *Breakdown* (spell breakdown and Maximum spells (0 = all); targets and Maximum targets; then Show all statistics on name hover on its own line, which had a one-row *Player name* heading until C-5b) and *Deaths* (**Maximum deaths (0 = all)** beside **Death timestamps** — the second stored at `window.text.deathTimeFormat`, so Copy settings from carries it with the bar text — then Name the killer and Name the killing spell). **Bar** — the spell line's own surfaces, configured separately from the grid's, with the same three headings as Bars > Bar: *Fill* (the bar group plus Line spacing (px)), *Background* (Background color and its mode, then Use the skin's color and Background opacity, the order Bars > Bar > Background has, C-8) and *Border* (Border style, Border thickness (px), Border color and its mode). **Text** — the composed font block with its canonical labels. |
| Visibility | `visibility` | 17 | 1 — Rules | **Rules** — every rule that can show or hide the window on one screen, which is the question "why is my window hidden?" needs answered. Three headings: *Show in* (dungeon / raid / arena / battleground / delve / scenario / world, all on), *Hide when* (solo, vehicles, mounted, skyriding, flight paths, player housing, pet battles, while dead, all off) and *Combat* (hide in combat, hide out of combat, both off — the one pair that can contradict each other, so it keeps a heading of its own). |
| Columns | `columns` | 13 (12 Column header + 1 `hidden`, `window.columns`) | 2 — **Column list** (bespoke block editor), Column header | **Column list** (labeled *Columns* until the 2026-12-09 settings rework, C-4: the breadcrumb read *Columns > Columns*, and `options-ui-§13` names a tab under a rail for what it holds) — one block per statistic, a drag handle, a tick/cross toggle and a name; ticked ones are the columns, in block order. The row's **bounded box and its handle are the library's** (`options-ui-§18`), not this addon's. This is the *entry that is not tabbed by `RenderTabbedSchema`*: the strip is drawn directly with `H.TabStrip` and each tab renders its own filtered row list. Options minor 4's host tabs (`opts.tabs`) could carry the block editor, but the library's tab click clears the scroll itself and never re-enters the page's renderer, so the reorder cancel could no longer run before the clear. Declined in [issue #53](https://github.com/tusharsaxena/MultiMeters/issues/53). **Column header** — the `window.columnHeader.*` rows that used to sit under Windows > Header, under two headings: *Font* (the composed font block; *Text* until C-10) and *Background* (a composed color pair). It renders through `RenderRows` with `noHeadings`, which drops only the group heading that would repeat the tab; the two subsection headings are drawn regardless. The name cannot be mistaken for the Header rail entry, which "Header text" could. |

**215 schema rows total.** Every HUD media picker on Header, Bars, Tooltip and Columns has its "Use the skin's ..." companion after its block (see [The composed blocks](#the-composed-blocks)), which is the one row each of those counts gained in the skinning rollout, three on Bars and Tooltip. Five of the Windows page's seven entries — Frame, Header, Bars, Tooltip,
Visibility — draw their entire body from one `H.RenderTabbedSchema(c, key)` call, made by the page's
renderer under the band and the rail, and nothing else. Adding an option to any of them means adding
one row in `settings/Schema.lua` — with the `group` you want it to land on — and touching no entry
file at all; adding an option to a *new*
tab on one of them means adding one row with a `group` no existing row uses, and nothing else either.

Three surfaces are not schema-driven bodies:

- **The General entry** and **Columns**' block editor act on the *registry* and on an *array*, neither of which
  a flat path addresses, so both are bespoke — Columns' other tab is ordinary schema rows.
- **Profiles** hosts an options table this addon does not own.

**General is not one of them any more.** Its four session-only toggles (Test mode, Sim mode, the debug
console and Lock frame) are `sessionOnly` rows the `MasterControls` composer emits, each dressed with its own
`get`/`set` — so none can accidentally become a stored value — and its reset buttons are drawn by the hook `H.MasterControls` returns rather
than by an `InlineButtonPair` written out in the page file. What the page file still supplies is one
sentence under each of two tabs: the per-window meaning of *Reset position*, and where the statistic
palette is actually worn.

## The composed blocks

`options-ui-§15`, `§16` and `§17` fix four row-sets across the whole collection — the master
controls, and the font, border and bar groups — so that a player who has set a font in one Ka0s addon
finds the same rows in the same order in the next one. `LibKa0s-Options-1.0`'s composers emit each
block from one declaration; a hand-written copy beside them is **anti-pattern #73**.

| Composer | Where it is used |
|---|---|
| `MasterControls` | General → Master controls |
| `FontGroup` | Header → Text · Bars → Text → Font · Tooltip → Text · Columns → Column header → Font |
| `BorderGroup` | Frame → Background and border → Border · Bars → Bar → Border · Tooltip → Bar → Border |
| `BarGroup` | Bars → Bar → Fill · Tooltip → Bar → Fill |
| `ColorPair` | Frame → Background and border → Background · Bars → Bar → Background · Tooltip → Bar → Background · Columns → Column header → Background |

Five things about how this addon calls them are worth knowing before editing a block:

- **Every HUD media picker follows the skin** (skinning-§6). The eight font, bar and bar-border
  blocks over the HUD (Header → Text, Bars → Text → Font, Tooltip → Text, Columns → Column
  header → Font; Bars → Bar → Fill and Border, Tooltip → Bar → Fill and Border) ask the composer for
  its `fromSkin` companion (`followsSkin()` in `settings/Schema_Compose.lua`), labeled *Use the skin's
  font*, *Use the skin's texture* or *Use the skin's border*, default on: while it is ticked the
  picker beside it is disabled (`disabledIf`, the one the schema carries) and shows the skin's value,
  and the surface draws the skin's token. A font companion is the exception while Skin → **Ignore
  fonts** is ticked: the picker then shows the stored pick and the surface draws it (LibKa0s
  v1.81.0's `S.Resolve`), as the companion's tooltip says. Frame → Background and border → Border has none: the
  composer's companion would follow `bar.borderStyle`, the wrong token for a window edge, so the
  window's edge follows the skin through its color mode's **Skin** value instead (MM-A1). A border's
  companion governs its thickness too. Colors and shadows have companions of their own (*Use the
  skin's color*, *Use the skin's shadow*), written as `extra` rows on their blocks, or, for the three
  swatches LibKa0s v1.108.0 added (Bars > Bar's fill and background, Tooltip > Bar's fill; the owner's
  R-2), the composer's own row, dressed in this addon's words: a swatch stays live
  and is never grayed (options-ui-§17), and a class or per-statistic mode wins. *Use the skin's
  alignment* grays Text alignment, and *Use the skin's icon border* is the icon's only border
  setting. Font sizes are never governed. Every picker
  previews its entries: every media row in the panel, the Skin tab's Font and Texture and the
  first-run picker's rows are the library's `Ka0sMedia_*` pickers (`OptionsMedia.lua`), which read
  LibSharedMedia and wear the skin.

- **Nothing stored moved.** Each call passes `keys` and `defaults`, so the composed rows land on this
  addon's existing paths at this addon's shipped values. `dress()` in `settings/Schema_Compose.lua`
  then puts back what the composers have no override for — the slider bounds, the `%d px` or `%d pt`
  suffix, the validator, the stored value set behind a dropdown, and this addon's own sentence in the
  tooltip of a row that is not the library's. A size or border row's sentence goes in the call's own
  `tooltips` instead (anti-pattern #106).
  A `fontFlags` row that arrived carrying the library's flag vocabulary would refuse this addon's
  stored `"NONE"`; a `borderSize` slider that stopped at 16 would put a stored 24 out of reach.
- **A row that needs another says so and grays out** (`options-ui-§32`, the 2026-12-30 settings review).
  A row written here carries `tail = L["Needs ..."]` beside its `disabledIf`; `unless(path)` answers
  that predicate for a plain switch. A composed row takes the tail from the composer's `needs`, which
  puts it on every row of the block, so `composeNeeding()` composes the block twice and takes the
  dependent rows from the second. The border rows count a border the skin draws as shown
  (`needShownBorder()`), and the window's own style and thickness need a color mode other than Skin.
- **No default is typed into a tooltip.** The last pass in `settings/Schema_General.lua` stamps each row
  with `defaultAfter`, and the library's `OptionsDefaultLine.lua` inserts *Default: ...* there from the
  row's own default. A new row gets it for nothing; the *Quick style* setters, the color swatches,
  the window name and the hidden rows go without.
- **The boolean companion is swapped for a dropdown.** The composers emit a `Use class color`
  checkbox beside every swatch; this addon ships the **color-mode dropdown** instead, which
  `options-ui-§17` names as the richer form of the same control and forbids converting back — `stat`,
  `skin` and `none` are answers a checkbox cannot give, and `core/Database_Migrations.lua`'s v10 and v13 steps
  are what migrated this addon's booleans into them. So every call omits the companion and
  `withMode()` splices the mode into the slot it vacated, immediately right of the swatch.
- **The composers are reached off a table of this file's own**, not off `NS.Helpers`.
  `lib.__AttachCompose` is what `lib:New` calls, and `settings/OptionsSetup.lua` does not build an
  instance until after all three schema files have run. The composers and the blocks they emit live
  in `settings/Schema_Compose.lua`, which is what the array in `settings/Schema.lua` is declared out
  of. Two instance members are forwarded onto that table at **call** time and they are the whole of
  what the composers reach for: `LSMValues`, read
  while a media dropdown opens, and `InlineButtonPair`, called by the one composer product that is
  not a pure function — `MasterControls`' `afterGroup` hook, which draws the tab's closing button
  pair and therefore has to touch a widget. With no library at all there are no composers and the
  blocks are **empty** — a [documented deviation](ARCHITECTURE.md#documented-deviations), and one
  that costs nothing a player can reach, because a degraded install has neither a settings panel nor
  a schema CLI.
- **Two `Ka0sMedia_*` pickers survive outside a composer call, and they are not a group.**
  `grep -rn 'Ka0sMedia_Font\|Ka0sMedia_Border\|Ka0sMedia_Statusbar' settings/` returns two
  DECLARATIONS — the `window.barTexture` and `window.font` rows in `settings/Schema.lua` — and
  neither is composer-able. They are two of the
  four **broadcast meta rows** on Frame → Quick style, under the *All surfaces* heading: each one *writes*
  a value into every surface that has a setting of that kind and is then read by nothing, which is
  what the note above them in `settings/Schema.lua` ("TWO OF THEM CARRY A `Ka0sMedia_*` dialogControl") says at length. `options-ui-§16` fixes
  the shape of a **group** — a contiguous font block, a border block, a bar block, each over one
  surface, each with a color row and a companion. A single write-only setter over six surfaces —
  these two rows between them, `BAR_TEXTURE_PATHS`' two targets and `FONT_PATHS`' four, in
  `settings/Schema_Compose.lua` — has none of that shape: there is no size, no color, no flags
  and no second surface to be contiguous with, and a composer asked to emit one would have to emit
  five rows this addon must not store. The
  headings are the guard — a reader who sees *All surfaces* over them cannot mistake them for the font
  group on Header → Text. **This is a judgment about scope, not a deviation**, so it carries no
  register row; if `options-ui-§16` ever grows a clause about broadcast setters, this bullet is what
  gets re-read.

## The Master controls tab

Every Ka0s addon's General page opens on a tab named exactly `Master controls`, carrying the same
rows in the same order, so that the one thing every player looks for first — how do I turn this off,
how do I make it smaller, how do I put it back — is in the same place under the same words
(`options-ui-§15`).

| | |
|---|---|
| Enable Multi Meters (`enabled`) | General visibility (`master.visibility`) |
| Master scale (`master.scale`) | Master opacity (`master.alpha`) |
| Lock frame (`master.locked`, session-only: every window's own lock) | Debug console (`state.debugConsole`, session-only) |
| Minimap button (`global.minimap.shown`, the GLOBAL store, [inverted](schema.md#the-minimap-row--exactly-one-inverted-row)) | Test mode (`state.testMode`, session-only) |
| Sim mode (`state.sim`, session-only: the sim window shown or a sim running) | |
| Reset position | Reset all settings |

**This tab is now EXACTLY the canonical set, and this addon has no rows of its own on it.** All
three that used to follow it are gone from the tail: *Merge pets into their owner* and *Refresh
interval* have their own **Behavior** tab, and the minimap toggle became **canonical** in standard
v2.53.0 (`launcher-§3`), emitted by the composer from `minimapPath` exactly as *Test mode* is
emitted from `testModePath`. With *Test mode* those three were once a tab called **General**: four
rows with nothing in common but "addon-wide", behind a click, next to the tab everybody opens — the
same argument that retired **Data** and **Maintenance** before it, arriving one tab later.

**Minimap button OPENS the fourth line and Test mode pairs beside it**, which is `§15`'s column
order and not a preference: every addon has a minimap button and only some have a test mode, so the
always-present row takes column 1 — put the other way round, an addon with no test mode draws a hole
in the first column with a lone control to its right. Both halves are the composer's, which is what
changed: this addon drew the pair in the OTHER order while its minimap row was hand-written, and the
composer now drops `startsLine` from *Test mode* whenever a minimap row was emitted.

`§15` forbids **reordering**, **renaming** and **splitting** the canonical set, and
`tests/test_schema.lua` pins the nine as the tab's rows with nothing after them.
`tests/test_options_panel.lua` pins the LAID-OUT pairs above, which is the half the schema order
cannot see. A `group` is not a stored path; the minimap row's **store** did move, from
`db.profile.minimap` to `db.global.minimap`, and `core/Database_Migrations.lua`'s v15 step carries it.

**Minimap button is the one row on this page the Defaults button does not touch.** Whether the
button is shown is a per-installation display preference — the same class of thing as the angle the
player dragged it to, which LibDBIcon keeps in the very same table — so `launcher-§3` (standard
v2.54.0) states as a **property** of the setting that it survives both *Reset all settings* and a
page-scoped **Defaults** press. Here only the second was ever a threat: *Reset all settings* is a
profile reset and this table is global, while **Defaults** walks every row of the page it is handed
and consults no veto at all, so until this exemption landed, pressing it to reset something else on
General put a deliberately hidden button back on the minimap at the library's default angle. The
exemption is one clause on the options descriptor's `applyDefault` (`settings/OptionsSetup.lua`) —
see [schema.md → `minimap`](schema.md#minimap--and-it-lives-under-global). Nothing else on the page
changes, and `/mm reset global.minimap.shown` still resets the row.

**The button the row shows answers a hover with the library's status tooltip**, including while the
addon is disabled (`launcher-§1`, standard v2.66.0; `LibKa0s-Launcher-1.0` minor 3). The library draws
it and `core/LauncherSetup.lua` only answers its questions: the title is *Ka0s Multi Meters* and the
TOC's version; **Enabled** reads the `enabled` row (`not NS.IsDisabled()`); **Locked** reads this
page's *Lock frame* accessor (`WindowManager:IsLocked()`, so Yes only while every window is locked);
**Test mode** reads the *Test mode* row's `state.testMode`; then the fixed hints *Left-click: Open
settings* and *Right-click: Options menu* (minor 4). The addon adds no lines of its own. Every value
is read on each show, so the tooltip and this page cannot disagree.

**Its clicks are `launcher-§2`'s (standard v2.67.0, Launcher minor 4).** Left-click opens this panel,
in either state, through `NS.OpenOptionsPanel` (the `config` verb's seam, with its combat refusal).
Right-click opens the client's context menu, titled *Ka0s Multi Meters*, with the five toggles
`ADDONS.md` records for this addon, then two plain actions, *Open settings* and *Open skin selector* (Launcher minor 7):

| Entry | Checked when | Clicking it runs | Grayed while disabled |
|---|---|---|---|
| **Enabled** | the `enabled` row is on | `/mm enable` or `/mm disable` | no |
| **Locked** | every window is locked (the *Lock frame* row's accessor) | `/mm lock` | yes |
| **Test mode** | `state.testMode` is on (the *Test mode* row) | `/mm test` | yes |
| **Sim mode** | the sim window (the step panel) is shown or a simulation runs (`NS.IsSimMode`, the *Sim mode* row's own accessor, R7-SIM) | `NS.ToggleSim`: the bare `/mm sim` (which opens the window) when neither, otherwise `/mm sim stop` if one runs, then the window closes | yes |
| **Show window** | any meter window is on screen (`WindowManager:AnyShown()`) | `/mm toggle`; the same function is the *Toggle meter windows* key binding (`CLICK MultiMetersToggleWindows:LeftButton`, `launcher-§6`), set under Options → Keybindings → Ka0s Multi Meters or General → Keybindings in this addon's settings, which, since a key cannot be grayed, refuses while stood down with `/mm toggle`'s own line | yes |

Each entry calls the verb's own handler out of `NS.COMMANDS`, so the chat acknowledgment, the write
through this page's seam and any refusal (test mode will not start in combat) are the verb's. During a
perf capture every feature entry prints *Not available during a performance capture.* and does nothing. A grayed entry reads *(enable the addon first)*
and does nothing. With no context-menu API, right-click opens this panel instead.

**The `master.*` rows are ADDON-WIDE, and none of them is a promoted per-window row.** A window
here is an instance (design §6), and its own **Lock this window**, **Window scale** and **Window opacity**
stay on the Frame entry (Size and position) where the banner says which window they mean — promoting one would give the General page,
which draws no banner, a control that retargeted silently every time the picker moved. The scale and
opacity pairs are different settings, and `modules/Window_Frame.lua` **composes** each pair rather than
choosing between them; the lock works differently:

- `master.scale` and `master.alpha` **multiply** into `frame.scale` / `frame.alpha`, so a window at
  0.80 under a master of 0.50 draws at 0.40, and putting the master back to 1.00 gives every window
  exactly the size it was set to.
- **Lock frame (`master.locked`) is a view over every window's own lock, not a second lock.** That
  is a ratified deviation from `options-ui-§15`'s per-instance clause
  ([ARCHITECTURE.md → Documented deviations](ARCHITECTURE.md#documented-deviations)). The box reads
  ticked only while every window's **Lock this window** is on, and ticking or unticking it locks or
  unlocks every window through `WindowManager:SetLocked`, the switch `/mm lock on` and
  `/mm lock off` use. It is `sessionOnly` because its value is derived: what persists is each
  window's `frame.locked`. A window's own padlock (in its header, or Frame → Lock this window) still
  locks that window alone, and the box then reads unticked. It used to be a stored lock ORed over
  every window's own, and after `/mm lock` the box could neither unlock a window nor visibly lock
  one.
- `master.visibility` is read by `core/MultiMeters.lua`'s show ladder, **below test mode** so a
  layout can still be made anywhere: `never` answers `hidden` and cannot be overridden by an explicit
  `/mm toggle`, and the two combat values answer in the same words the per-window `hideInCombat` pair
  uses, so `/mm diagnostics` reads one vocabulary either way.

**`enabled`, `state.debugConsole` and `state.testMode` MOVED here** and are declared nowhere else —
two controls over one setting is the thing this pass removed. None of the three paths changed,
because a `group` is not a stored path.

**The words on this tab are the composer's** (`options-ui-§15`, MUST; anti-pattern #106). Every
row's label and tooltip is the library's canonical text, with this addon's one sentence per row
appended through the composer's `notes` (`settings/Schema_Compose.lua`): what the master switch
tears down, that the multipliers multiply into each window's own scale and opacity, that Lock frame
locks every window, and so on. Nothing writes a `labels` entry or dresses a `desc` onto these rows;
the dress table under them carries behavior only (onChange, get / set, values, validators).
`tests/test_schema.lua` composes a bare `MasterControls` of the same shape and pins each row's label
to the composer's and its tooltip to the composer's words plus at most one sentence (MM-6).

**Reset position keeps its per-window meaning.** It moves the window the Windows page has selected,
and only that one, and its tooltip says so: *Move the window selected on the Windows page back to
where it started.*, through the composer's `resetPositionTooltip`, the one canonical text that has
to name the addon's own frames.

## The statistic palette

The General page's **Statistic colors** tab is the one **generated** block in `settings/Schema.lua`:
a loop after the literal appends one `color` row per entry of `Constants.STAT_COLORS`, in catalog
order, at `statColors.<StatKey>`. The rows are not a design decision — they are one swatch per
palette entry — and writing them by hand would be a second copy of that table that goes stale the
day a statistic is added. A stat with no palette entry gets no row rather than a black swatch.

The palette is **addon-wide**, not per-window, which makes it the third exception to "everything
display-related is per-window" alongside `data` and `export`: its whole job is telling one column
from another *at a glance*, and two windows disagreeing about what green means is the one thing that
breaks it. The tooltip's all-statistics block also lists every stat whether the hovered window has a
column for it or not, so there is no window to read a color off in the first place.

Every surface that wears a statistic color reads it through **one seam**, `NS.StatColor(statKey)`
in `core/Namespace.lua` — the grid's bars and cell text (`modules/Row.lua`), the column-header strip
(`modules/Window_Header.lua`) and both tooltip paths (`modules/Tooltip_Lines.lua` for a bar's fill,
`modules/Tooltip_Builders.lua` for the all-statistics list). `Constants.STAT_COLORS` stays
the shipped palette and the **fallback**: it answers for a key nothing has stored, for a stat added to
the catalog after a profile was written, and for a degraded install with no database to read.

## The Windows page: band, rail, entry

The Windows page is **one page per window** (MultiMeters#55, `options-ui-§13` and `options-ui-§14`).
It has three pinned pieces, drawn in the library's order on every full render: `PageBanner`,
`NavRail`, `TabStrip`.

- **The band** is `H.WindowBanner` (`settings/Windows.lua`), the Active window picker. It is the
  page's only picker, full width above the rail and the strip. It writes `NS.State.activeWindowId`
  through `NS.State.SetActiveWindow` and forces a structural refresh.
- **The rail** (LibKa0s `O.NavRail`, 120 wide) lists the page's **entries**: General · Frame ·
  Header · Bars · Tooltip · Visibility · Columns. The order is `SECTION_ORDER`
  (`settings/OptionsSetup.lua`), not the TOC's. An entry **is** a page key (`windows`, `frame`,
  `header`, `bars`, `tooltip`, `visibility`, `columns`). Its schema rows keep `page`, their
  window-relative paths and their defaults, so `/mm get`, `/mm set`, `/mm list`, profiles and the
  resets never see the rail. Each file registers its entry at load with
  `NS.RegisterWindowSection(key, label, spec)`. The registry sits above the library fork, so a
  library-absent load knows the entries too.
- **The strip** is the entry's own. Frame, Header, Bars, Tooltip and Visibility use
  `H.RenderTabbedSchema(ctx, key)`. General (one **General** tab) and Columns (Columns, Column
  header) draw their bespoke strips through the entry's `spec.render`.

`Helpers.RenderWindowPage` draws the page. Its **first** statement is `NS.CancelReorder(ctx)`. The
seven entries share one ctx, and a rail click, a window switch and Columns' own tab click all
re-render the page. A live drag handle must be released before `ClearScroll` hands the Columns
containers back to AceGUI's pool (see [Column editing](#column-editing-is-settings-panel-only-and-out-of-combat-only)).

**Session state, never persisted.** `ctx.activeSection` is the entry on screen, and
`ctx.sectionTabs[entry]` holds each entry's tab. The tab is stashed **before anything moves the
entry**, because the library's own strip click never calls back into the host. So Frame -> Size and
position, then Bars, then Frame again lands on Size and position. Picking another window in the band
keeps the entry and its tab (`options-ui-§14`: the rail is not a picker).

**Defaults** reads the entry **at click time** (`Helpers.RestoreActiveSection`), because the library
captures the handler once, at the first show:

| Entry | What Defaults restores |
|---|---|
| Frame, Header, Bars, Tooltip, Visibility | The entry's rows, every tab of it (`H.RestoreDefaults(entry, ctx)`), for the **active window** only, because the rows are window-relative. *Death timestamps* (`window.text.deathTimeFormat`) is a `tooltip` row since item 020, drawn on Tooltip > Contents > Deaths, so Tooltip's Defaults resets it and Bars' does not; `/mm list` lists it under tooltip and its `CONFIG_CHANGED` section is `tooltip` (no reactor reads the section). |
| Columns | The shipped column list **and** the `window.columnHeader.*` rows, in one bulk bracket, so the press logs one `[Set] reset columns: N rows` line. |
| General | Nothing. Its one schema row is the window's name, which a reset would overwrite. It prints *General has no settings to restore. The window's name is kept.* |

The button carries one tooltip that fits every entry, `options-ui-§13`'s railed wording: "Restore every
tab of the entry selected on the left, for the window in the band, to its defaults.", then the Columns
and General clauses. `tests/test_windows_rail.lua` pins all of it.

**Deep links.** `NS.OpenOptionsPage(key)` opens the settings window at one page. A former sub-page
key (`frame`, `bars`, …) opens Windows **on that entry**, and `windows` itself keeps the entry the
player left. `Helpers.SelectSection(key, tab)` is the one seam that moves the entry, and the host's
`Helpers.SelectTab` routes an entry key to it, so a link written against a page key still lands. A
hidden page is marked owed a render and draws the entry on its next show. Both refuse under combat,
through the library's refusal. Each page's Blizzard category is captured by the
`NS.RegisterOptionsPage` wrapper, because the library's registry drops the builder's return value.
Nothing in the addon calls `OpenOptionsPage` yet: the header gear still opens the main panel.

## The tab strip and the banner

**One tab is exactly one group.** `RenderTabbedSchema(ctx, pageKey)` reads `rowsForPage(pageKey,
ctx.unit)`, collects the distinct `group` values in the order their first row appears, and draws one
`H.TabStrip` tab per group — there is deliberately no second field naming a tab; the group heading
that used to sit over a scrolling section *is* the tab label now. **A page with a single group draws a
one-tab strip** — the `#groups < 2` fallback to the library's plain `RenderSchema` is gone as of
LibKa0s v1.24.0 (`options-ui-§13`), so no page in this addon can render strip-less. The General entry's
single schema row is not an exception to that: the entry is bespoke and draws its own one-tab
`H.TabStrip` under the band and the rail.

**A tab that mixes kinds of control carries a subsection heading per kind** (`options-ui-§7`), drawn
by the flow engine whenever a row's `subgroup` changes within a group — declared by the row, exactly
as the tab is. Since item 020 most of the Windows rail's tabs carry them: Frame → Size and position
(*Size*, *Position*, *Layer*), Frame → Quick style (*All surfaces*, the one heading `options-ui-§16`'s
broadcast exemption requires), Frame → Background and border (*Background*, *Border*), Frame → Rows
(*Grid*, *Highlighting*), Header → Controls
(*Shown*, *Color*, *Size and opacity*), Bars → Bar and Tooltip → Bar (*Fill*, *Background*, *Border*),
Bars → Text (*Content*, *Font*), Tooltip → Contents (*Breakdown*, *Deaths*), Visibility → Rules
(*Show in*, *Hide when*, *Combat*) and Columns → Column header (*Font*, *Background*); and on the
General page, Behavior (*Meter data*, *Simulator*). The 2026-12-09 settings rework renamed or
merged the ones it touched (`docs/settings-rework/2026-12-09/`). `tests/test_schema.lua` pins every one of them. A `subgroup` names
the **kind** of control, never repeats its own tab's name, and is never used to fake a second tab
level. It must also be **contiguous** within its group, for the same reason a group must be: the
heading is emitted on a change, so an interleaved block prints one twice.

**The strip wraps.** `H.TabStrip` lays tabs out left to right and wraps onto a second row at the
panel's width rather than shrinking or scrolling. Since item 020 no Windows entry carries more than
four tabs (Frame and Tooltip), well under `options-ui-§13`'s six for a railed page; whether a strip
wraps at default UI scale is still a client check, not something this doc can assert from the
schema.

**The active tab is session-only, per page.** `ctx.activeTab` lives on the page's own render context,
not in the schema or the profile — switching a window while sat on Bars' *Text* tab keeps you
on *Text* for the new window, and reloading or closing the panel forgets which tab you were on.
A tab pointing at a group the current page no longer has (a stale `activeTab` surviving a schema
change) heals to the first group rather than rendering a blank page under the strip.

**A tab click in combat is refused, and the library does the refusing (`options-ui-§13`).** Since
LibKa0s v1.46.0 (standard v2.60.0) a page shown in combat is locked whole — the tab strip under the
same cover as everything else — so a tab click does nothing until `PLAYER_REGEN_ENABLED`. No page here
carries a tab guard of its own, and none may: a second guard is a second place for the lock to
disagree with itself. See
[Combat lockdown: the panel refuses, it never defers](#combat-lockdown-the-panel-refuses-it-never-defers).

**The band is the only window picker.** The Windows page opens with `H.WindowBanner(ctx)` above the
rail and the entry's tab strip — a dropdown naming the window every entry edits, backed by
`H.PageBanner` (`options-ui-§14`). Every entry reads the same `NS.State.activeWindowId` the band
writes, so moving it retargets the Windows page's seven entries at once. The Windows page's old
"Active window" dropdown, which used to be the *only* picker, was **deleted** in the banner redesign.
General and Profiles are not about a window and draw no band.

### Where a setting is edited is not where it is stored

Two groups make the point, and both are deliberate:

- **Header controls** are edited on **Header** and stored at `window.frame.*`. Every one of them
  draws a control into the title bar, which is what a player looks for under Header — but renaming
  the keys to `window.header.*` for symmetry would migrate every saved profile in exchange for a
  tidiness nobody can see.
- **Reset position** sits on **General**'s **Master controls** tab and acts on the **selected
  window**. It is the one control on that page that is not addon-wide, which is why its tooltip
  names the window rather than saying "the frame" — through the composer's `resetPositionTooltip`.

### What is no longer here

- **The Data page is gone.** Session, sort mode, sort column and sort ascending were all reachable
  from the window itself long before they were rows: the header's segment picker writes
  `sessionType`, and one click on a column header writes all three sort fields
  (`modules/Window_Header.lua`'s `SortByColumn`). They were deleted then, because the click wrote
  those fields directly and a CLI beside it was a second writer. **They are back as `hidden` rows
  under Windows > Header** (issue #50): the click and the segment menu choose them, which makes them
  preferences, so both now write through `NS.SetByPath` with the window's id and `/mm set
  window.data.sortColumn` reaches the same row. No control draws for them on the panel.
  Merge pets and Refresh interval moved to General and became addon-wide; the page's
  **Reset meter data** button was **deleted rather than moved**: a reset that wipes the sessions
  Blizzard's own meter is reading does not belong one click from the addon's front door, beside two
  resets that touch only this addon. Its dialog lives on in `settings/General.lua` because the
  header's own reset control still opens it — which is the deliberate way to reach it, on the window
  whose numbers you are looking at.

### The page with no Defaults button

The Columns entry once declined one and **no longer does**: the array became the whole catalog (every statistic ships
on the page; only which are ticked, and in what order, can differ from the shipped list), which gives
"restore this page's defaults" something exact to mean, so the page now carries its own Defaults
button that ticks and orders the block editor back to the shipped list. Its `defaultsOnClick` is
bespoke, because `H.RestoreDefaults` walks a page's *schema rows* and the block editor is not one:
it runs `restoreShippedColumns` for the array, then `H.RestoreDefaults` for the page's other tab
(Column header), which is ordinary schema rows. Both halves run inside one
`NS.Bulk.run("reset", "columns", …)` bracket, and the library's own page bracket nests inside it, so
the press logs a single `[Set] reset columns: N rows` with the array counted as one row
(debug-logging-§10).

**Every page's Defaults press is one log line.** `H.RestoreDefaults` brackets its page walk through
the descriptor's `bulkBegin` / `bulkEnd` (LibKa0s-Options-1.0 minor 16). Inside the bracket the write
seam mutes its per-row `[Set]` line. At the close it logs `[Set] reset <page>: N rows`, where N is
the rows whose stored value actually moved, so a second press on a page already at its defaults
reads `0 rows`. Each row's validation and `onChange` still run.

The Windows page has Defaults since MultiMeters#55. It restores the active entry's rows, for the active
window; see [The Windows page](#the-windows-page-band-rail-entry).

- **Profiles** — restoring here would delete the player's profiles, which is not what anyone means
  by restoring a default (`options-ui-§3`). This is enforced **twice**: the button is suppressed on
  the page, and `settings/OptionsSetup.lua`'s `skipRestoreAll` predicate
  (`row.page == "profiles"` **or** `row.path == "window.name"`) vetoes those rows from `/mm resetall`, the General page's
  "Reset all settings" popup and the header Defaults sweep alike. Two enforcements of one rule,
  because the destructive controls this page hosts are the library's rather than ours — and because
  the degradation stub in `settings/OptionsSetup.lua` runs its own reset loop with **the same
  named predicate**, so a profiles row is safe on both paths rather than on the one somebody
  remembered.

---

## Eager category, lazy body, lazy Defaults button

The three happen at three different moments, and they are three because they answer two different
problems.

```
addon load        →  NS.RegisterOptionsPage(key, name, Build)     -- queued
OnInitialize      →  NS.CreateOptionsPanel()                      -- categories registered
first OnShow      →  the page's renderer runs                     -- widgets built
first OnShow      →  H.EnsureDefaultsButton(panel)                -- button built
```

### Why the category is eager

The parent category and its three subcategories (General, Windows, Profiles) are registered during `OnInitialize`, before
anything is drawn. That is what makes the addon appear in the Blizzard AddOns list, what makes
`/mm config` (and a bare `/mm`, which runs it) have somewhere to go, and what makes the Settings
window's own search find the pages.
A category registered lazily is a category the player cannot find until they have already found it.

### Why the body is lazy — reason one: zero width

A builder that ran at registration time would lay its children out against a `ctx.body` that still
has **zero width**, because the canvas has never been shown. AceGUI measures relative widths against
the parent it is given, so every `SetRelativeWidth(0.5)` on the page would resolve to half of
nothing.

### Why the body is lazy — reason two: the skinning race

UI-skinning addons restyle AceGUI widgets by hooking `AceGUI:RegisterAsWidget`. A widget built during
load, when this addon happens to load before the skinner, keeps Blizzard's stock art forever —
visibly different from every other AceGUI widget on the player's screen, and only in game
(`options-ui-§5`, anti-pattern #42).

`H.SetRenderer(ctx, fn)` hands both problems to the library, which owns **when** a page draws: on
first show, and again after a refresh marked it dirty while it was hidden. Every page file in this
addon uses it, the Profiles page included — [profiles.md](profiles.md#the-profiles-page--the-one-place-aceconfigdialog-is-permitted)
has the one thing it needs on top.

### Why the Defaults button is lazy for reason two only

The Defaults button is an AceGUI `Button`, so it is subject to the skinning race like any other
widget, but it is not laid out against the body and does not care about width. It is therefore built
on the panel's first `OnShow` by `Helpers.EnsureDefaultsButton(panel)`.

Builders **park** the handler rather than wiring it:

```lua
ctx.panel.defaultsOnClick = function() H.RestoreDefaults(PAGE, ctx) end
```

A plain function, parked on the frame — `EnsureDefaultsButton` wires it with
`:SetCallback("OnClick", …)` and **not** `:SetScript`, because the AceGUI widget object is not a
Blizzard Frame. Parking rather than wiring is also what lets the Settings window's own **footer**
Defaults control work: `CreatePanel` stamps an `OnDefault` forwarder on the canvas that reads
`panel.defaultsOnClick` at click time, not at `CreatePanel` time — the only ordering that works when
every builder parks its handler after `CreatePanel` has returned.

---

## Combat lockdown: the panel refuses, it never defers

`NS.OpenOptionsPanel` forwards to `Helpers.OpenOptionsPanel`, and the library **refuses** under
combat lockdown. It does not queue the request and replay it when the pull ends.

This is the standard's one documented exception to "gate and defer" (`options-ui-§1`). A panel that
opened three seconds after the fight finished — because the player asked for it mid-pull and the
addon helpfully queued it — is a window nobody asked for at a moment nobody wanted it, and in this
addon it would land on top of the meter the player was reading. The refusal prints one gray notice
line and stops.

**A page reached anyway is locked, not closed** (`options-ui-§2`, anti-pattern #88; LibKa0s
v1.46.0+). The Blizzard AddOns sidebar reaches a page's `OnShow` without passing through
`NS.OpenOptionsPanel`. Through LibKa0s v1.45 that `OnShow` closed the Settings window, which ran
Blizzard's close-and-commit path from addon code, tainted. Now the library puts a cover over the whole
page — header, band, rail and tab strip included — draws nothing under it, prints one gray line
(`settings are locked during combat …`) per combat, and refuses every write, Defaults press and tab
click until `PLAYER_REGEN_ENABLED`, when the cover lifts and the page on screen renders from current
state. The same cover falls over a page already open when a pull starts. The Settings window itself
is never touched, and nothing is re-opened. The lock is the library's alone: no page here carries a
cover, refusal or render guard of its own.

**A confirmation the page opens is refused at its accept too** (`options-ui-§2`, anti-pattern #132;
LibKa0s v1.130.0, `O.RefuseInCombat`). A `StaticPopup` sits at `DIALOG`, above the cover, so one opened
before a pull can be accepted during it, where no write seam sees it. The two the settings pages open,
*Reset all settings* (`MULTIMETERS_RESET_ALL`, `settings/General.lua`) and *Delete window…*
(`MULTIMETERS_DELETE_WINDOW`, `settings/Windows.lua`), ask `H.RefuseInCombat` at the top of `OnAccept`,
which prints the same gray line once per combat and writes one `Cfg` refusal line; the host prints no
sentence of its own. The press needs no guard of its own: both buttons are library buttons, whose click
asks the same function. `/mm resetall` still opens the reset popup in combat (the verb's own rule), and
the shared accept refuses it. *Clear every recorded combat session?* is opened from a window's header,
not from a settings page, so the rule does not reach it. `tests/test_confirm_combat.lua` pins both
halves.

Two other places re-state a combat rule, and neither is a second copy of the page lock:

1. **`settings/Columns.lua`'s `commit()`**, `options-ui-§2`'s *"same gate for any settings setter
   that creates or destroys frames"*. Adding, removing or reordering a column rebuilds the window's
   cells, and doing that while they hold secret values is what the design exists to avoid. The
   library's cover already takes the mouse off a page open when a pull starts, so this is a backstop
   for a write that gets past it (a drag already in flight): every column mutation re-checks
   `InCombatLockdown()` and prints "Columns cannot be changed during combat." rather than rebuilding
   the cells.
2. **`modules/Tooltip.lua`'s `hideInCombat`**, which is a preference rather than a guard, and uses
   `UnitAffectingCombat("player")` rather than `InCombatLockdown()` because the two differ at both
   ends of a pull and the setting is a statement about the player.

Nothing else in this addon has a combat gate beyond those and the two accepts above, and `modules/DrillDown.lua` deliberately has none:
those are unprotected frames, and the moment a raider most wants to know what killed them is the
moment they are still fighting.

---

## The window picker

`settings/Windows.lua` is the **only writer** of `NS.State.activeWindowId`, and that single integer
is what every entry resolves against. The picker itself is `H.WindowBanner`, decorated onto the
library instance by `settings/Windows.lua` and drawn at the top of the Windows page for the Windows
page's seven entries (General, Frame, Header, Bars, Tooltip, Visibility and Columns), above the rail
and the entry's tab strip. The band is drawn once, above the rail: every entry edits the window it
names. The General entry keeps the name box (a [save box](#the-name-box-is-a-save-box)) and the registry buttons.

```
picker OnValueChanged
    → NS.State.SetActiveWindow(id)
    → NS.RefreshOptionsPanel()          -- STRUCTURAL, every panel
```

Every `window.`-prefixed schema row resolves through `NS.GetSetting` / `NS.SetByPath` against that
id (see [schema.md](schema.md#the-window-relative-path-model)). Move the picker and the Windows page's seven entries
retarget together, along with `/mm set window.frame.width 300` typed in chat. **No path is
rewritten, and no page filters rows per window** — the panel moves the window the rows resolve
against.

### Structural refresh, not scalar

This is the one place the distinction matters, and getting it wrong is invisible in the worst way.

| | What changed | Refresh |
|---|---|---|
| A slider moved, `/mm set` ran | a **value** | `Helpers.RefreshScalars()` — re-read widget values in place |
| The picker moved, a window was created / deleted / renamed / duplicated, columns were edited | the **subject**, or which rows exist | `NS.RefreshOptionsPanel()` → `Helpers.RefreshAllPanels()` — rebuild |

A scalar refresh after a picker move would leave every widget on the Windows page's seven entries
showing the previous window's numbers under the new window's name. A structural refresh after a slider move would rebuild
the page under the cursor mid-drag.

Each page's renderer also stamps `c.unit = NS.State.activeWindowId`. That is the library's `ctx.unit`
row filter, passed through to `NS.SchemaForPage(pageKey, filter)` — which accepts it and
deliberately ignores it. The parameter exists so the descriptor's signature is honest and so a later
per-window row exclusion has somewhere to go; today the retargeting is entirely the active-window
pointer's job.

### A stale pointer heals itself

`activeWindowId` can outlive the window it names: deleted from this page, deleted by
`/mm window delete`, or dropped by a profile switch that brought a different registry. Every reader
falls back to the first window in the registry rather than resolving against nothing —
`settings/Schema_Paths.lua`'s `activeWindow()`, `settings/Windows.lua`'s and
`settings/Columns.lua`'s.
`M:Delete` **clears** the pointer rather than reassigning it, so there is one rule for where the
selection lands instead of two.

### The registry actions route through WindowManager

New, Duplicate, Rename, Delete and Copy all call `modules/WindowManager.lua`. Creating a window is
not a table insert: it has to mint a non-reused id, deep-copy the template so two windows never
share a sub-table, build the frame, and announce `WINDOWS_CHANGED`. All of that is the module's, and
it is also what `/mm window new` calls — one implementation, so the panel and the CLI cannot drift
into disagreeing about what "new window" means.

Details that are the page's rather than the module's:

- **The picker is keyed by id, labeled by name.** Nothing stops two windows being called "Raid";
  ids are minted monotonically and never reused, so they are the only thing here that is actually a
  key.
- **Rename fires on Enter or Save only**, never as the player types — renaming fires
  `WINDOWS_CHANGED` and rebuilds the picker, and doing that per keystroke would pull focus out of
  the box ([The name box is a save box](#the-name-box-is-a-save-box)).
- **Delete confirms** through a `StaticPopup`, because it discards every setting on the Windows
  page's seven entries and cannot be undone. The last window is not deletable, refused in both the page and the module: an
  empty registry would leave every window-relative path unresolvable and the panel would render
  pages of dead widgets.
- **The active window is removed from its own "Copy settings from" list.** Copying a window onto
  itself is a no-op that looks like a bug when nothing changes.
- **Copy is filterable to one group** — "Everything" or one of the ten config groups. Copying one
  window's columns onto another while leaving its position and visibility rules alone is the actual
  request behind "copy settings from". The target's `id`, `name` and `frame.position` are never
  copied; a copy that landed exactly on top of its source reads as "the copy did nothing".

`H.ActionDropdown` and `H.Relayout` are decorated onto the library instance by this page because
`settings/Columns.lua` needs both. The library's own dropdown maker reads and writes a stored path,
which is right for a setting and wrong for everything on these two pages: the picker writes
**session state**, and the column editor rewrites a whole array through its one hidden row. Neither
has a scalar path to name.

### The name box is a save box

**Window name** on the General entry is the one text box this addon makes, and it is the library's
**save box** (`options-ui-§36`, LibKa0s v1.151.0): `renderNameBox` hands its AceGUI EditBox to
`H.SaveBox`. The name is stored only on Enter or the **Save** button inside the box's right end, never
on leaving the box, and the box always shows whether it is: an orange edge and a lit **Save** while the
text is not stored, a green edge for two seconds after a save, then a check mark and **Saved**. Escape
puts the stored name back.

- **Unsaved text stays with its window.** The draft key names the window's id, so another rail entry,
  another window in the band, a redraw or the settings window closing keeps the text, and it never shows
  on another window. `/reload` ends it, and so does a profile switch, copy or reset (`core/Database.lua`).
- **A rename from elsewhere never wipes it.** The box's refresher hands the same opts back to the
  library, which moves only the stored name the box compares with.
- **An empty name is refused**: the reason is said in chat and the box stays not saved. A name another
  window has is stored with a number after it, and the box shows the stored one.

The other text settings are not text boxes on a settings page: `export.whisperTo` is part of the export
window's form, whose Print to Chat button acts on it, and `skin.font` and `skin.texture` are dropdowns.
`tests/test_save_boxes.lua` drives the box on the real page.

---

## Column editing is settings-panel-only, and out of combat only

Every other meter lets you drag a column edge in the window itself. This one deliberately does not,
and the reason is not effort — **the drag editor is unimplementable against this data source.**

Resizing a column by dragging means reading the cell's current geometry back: `GetWidth`, `GetLeft`,
`GetPoint`. A cell that has been handed a secret meter value through `StatusBar:SetValue` is marked
`HasSecretValues`, and **from that moment its own position and size data are secret too**, and that
propagates to everything anchored to it. So the read that a drag editor is built out of is exactly
the read this addon may never perform on a live cell.

Confining column management to the settings panel removes the hazard rather than guarding against
it. Layout is computed from config on the way **out** (`WindowProto:BuildLayout`, which consults not
one widget) and never read back on the way **in** — design rule R3. There is no code path where a
cell's geometry is a question anyone asks. The one place the addon *does* call `GetPoint` is
`modules/Window_Placement.lua`'s `SavePosition`, on the `inst.anchor` `modules/Window_Frame.lua` builds:
an empty, invisible, childless frame that the visible window is anchored **to**, upstream of
everything, and which can therefore never receive a value.

The out-of-combat rule is the same constraint at the other end. Adding or removing a column rebuilds
the window's cells, and doing that while those cells are holding secret values is the operation the
whole design is arranged to avoid. `commit()` refuses under `InCombatLockdown()` and says so.

### How the editor works

The page is **one block per statistic in the catalog**, always all of them, in the order the window
draws them left to right. A block is a drag handle, a state glyph (`ReadyCheck-Ready` /
`ReadyCheck-NotReady`, the same pair ConsumableMaster's priority list wears) and a right-aligned
name. A thin rule sits under the last ticked block, marking where the shown columns stop.

There is no add, no remove, no move-left, no move-right, no width slider and no show-bar checkbox.
The array *is* the catalog, so there is nothing to add and nothing to remove — only an order, and
which of them you want to see.

Five details worth knowing:

- **Every mutation snapshots, edits, and hands the whole array to `NS.SetByPath("window.columns", …)`.**
  Mutating the live table in place and then "writing" it would hand the seam a table it already
  holds, and any change detection would correctly conclude that nothing happened.
- **The seam's answer is checked, not discarded.** It can legitimately say no — no window selected,
  or an edit that would leave nothing ticked. A refusal followed by an unconditional repaint is the
  worst outcome: the page redraws from the unchanged stored array, so the control looks like it did
  nothing rather than like it failed. Repainting is conditional on success and the reason is printed.
- **A toggle is also a move.** Ticking sends a block to the end of the ticked group — it becomes the
  rightmost column, which is where a column you just added belongs. Unticking sends it to the top of
  the unticked group, the shortest travel available, so the player watches it drop just below the
  rule rather than hunting the list for where it went.
- **A drag that would cross the rule is clamped to it.** You reorder within your own group and the
  tick is what moves you between them. Without the clamp, dropping a ticked block into the unticked
  half would have to silently untick it — a state change from a gesture that means "move".
- **The drop target is index arithmetic, not a hit test.** Every block is `NS.BLOCK_STRIDE` tall, so
  where the cursor landed is a division. Nothing asks which block is under the pointer, so nothing
  depends on the blocks having been laid out yet, on the scroll position, or on AceGUI having
  finished its layout pass — all three of which are true at different moments during a drag.

The **gesture** — the handle, the copy carried under the cursor, the insertion line, the index
arithmetic and the clamp — is `LibKa0s-Widgets-1.0`'s reorder engine (`ReorderList` until IR-R-MultiMeters, the pooled `ReorderPool` since, LibKa0s#161), shared with ConsumableMaster's
priority list since Widgets minor 8. **`settings/ColumnBlocks.lua`** keeps the row: the glyph, the
label, the dimming and the rule. The library owns no row content at all, deliberately — the two
adopting lists draw nothing alike, and a callback wide enough for both would be a hole shaped like
two addons.

---

## The bespoke controls

Three things are commands rather than settings — they have no stored value to get, set or restore,
so none of them can be a schema row. The two on the General page are drawn by the hook
`H.MasterControls` hands back, not by this repo.

| Control | Page | Tab | What it does |
|---|---|---|---|
| **Reset position** | General | Master controls | `WindowManager:ResetPosition(activeWindowId)` — the active window only. Positions are not rows (four values, one concept, and never read back off a live frame), so `NS.ApplyDefault` cannot reach them. |
| **Reset meter data** | *the window header, not a page* | — | Confirms, then `NS.Provider.Reset()`. Irreversible and reaches **outside** this addon: `C_DamageMeter.ResetAllCombatSessions` wipes the data Blizzard's own meter is showing too. Routed through the provider and never straight at the Compat shim — the provider is the only permitted caller of the meter shims, and it also forgets the memoized availability answer and announces `METER_RESET`. |
| **Reset all settings** | General | Master controls | Confirms through `NS.ShowResetAll`, the opener `/mm resetall` calls too, then runs `Helpers.RestoreAllDefaults()` on accept, so the two cannot drift. The descriptor's `resetProfile` hands the profile to `db:ResetProfile()`, which makes this the **equivalent of a new profile**: every setting back to shipped, extra windows **deleted**, names reset, one fresh window left. Other profiles are untouched. The debug console shows one line, `[Set] reset profile '<name>' to defaults`, from `OnProfileReset`. See *Reset all settings vs Reset Profile* below. |
| **Test mode** | General | Master controls | The composed `sessionOnly` row `H.MasterControls` emits from `testModePath = "state.testMode"`, directly after Debug console on a line of its own. The composer call hands in its label and `default = false`, so Reset all settings ends it; its `dress()` entry adds the description and both accessors, which read `NS.State.testMode` and write through `WindowManager:SetTestMode`, the same switch `/mm test` uses. Fills every window with placeholder rows so columns can be laid out without being in combat. Session-only: persisting it would mean logging in to a screen full of fake numbers. **Combat ends it, and will not start it**: at `PLAYER_REGEN_DISABLED`, `core/MultiMeters.lua` calls `WindowManager:EndTestModeForCombat`, which turns the mode off (the flag, `TEST_MODE_CHANGED`, a panel repaint) and prints *Test mode off — combat started*, then leaves every window to the show ladder, so a window set to hide in combat hides. Only a manual turn-off (`/mm test off`, unticking the box) keeps windows on screen; the skin picker's preview (its eye, and the put-back at its close) turns it off with `keepShown = false`, so the windows the preview showed go back where the ladder puts them. Ticking the box, `/mm test on` or a bare `/mm test` while the player is fighting (read with `UnitAffectingCombat`, as the ladder reads it) is refused with *Cannot start test mode during combat*, and the panel repaints so the box redraws unticked; turning it off in combat stays allowed. Every start and stop repaints the panel, so the box follows `/mm test` and the combat ending, not only its own click. **Not** implied by unlocking a window any more — `WindowManager:SetLocked` used to also switch it on, which made `/mm lock off` silently turn placeholder data on and made unchecking Test mode a no-op while any window was unlocked; locking is now about movement and nothing else, and a player who wants a grid to aim at asks for one with `/mm test`. |
| **Sim mode** | General | Master controls | The composed `sessionOnly` row `H.MasterControls` emits (LibKa0s compose minor 19, R6-SIM) from `isSimMode = NS.IsSimMode` and `toggleSim = NS.ToggleSim`, at its default path `state.sim`, straight after Test mode on a line of its own. The pair is the SAME two functions the launcher's *Sim mode* entry carries (`core/LauncherSetup.lua`), so the box, the menu entry and `/mm sim` are one act: the box reads ticked exactly while the sim window (the step panel) is shown or a sim runs (the owner's round 7 rule, R7-SIM). Ticking runs the bare verb (its status line and the step panel, from which the fight starts), so the box stays ticked; unticking runs `/mm sim stop` if a sim runs and then closes the step panel, and a write that matches the live state does nothing. The composer builds the get / set from the pair and stores nothing; `dress()` adds only the description. The default is `false`, so Reset all settings stops a running sim, closes the step panel and never starts one. `modules/Sim.lua` registers a `Sim:AddListener` that calls `RefreshScalars`, so a sim started or stopped elsewhere (the verb, the step panel, the launcher, an auto-stop on combat, a group or an instance) shows on an open page at once, and it passes the step panel's descriptor an `onShown` (LibKa0s-Sim-1.0 minor 7, LIB-ABT-13) that does the same, called once per edge of the window's shown flag, so the panel's close mark or Escape unticks an open page's box. The composer re-reads the box on each show of the page. A sim that stops, by itself or from the panel's Stop, leaves the box ticked while the panel stays open. |
| **Debug console** | General | Master controls | The console **window's** visibility, not the logging flag. Logging runs with the console closed so a bug can be reproduced first and the log read afterwards; the flag itself is `/mm debug on\|off`'s and is never written to SavedVariables (`debug-logging-§5`). The row is emitted by `H.MasterControls` under the path `state.debugConsole`, and this repo dresses the rest back on — the label in the `MasterControls` composer call's `labels` table (`settings/Schema_Compose.lua`, `MASTER_ROWS`), and the description and both accessors in its `dress(MASTER_ROWS, …)` block's `["state.debugConsole"]` entry, where `get` asks `NS.DebugLog:IsShown` and `set` calls `Show`/`Hide`. `LibKa0s-DebugLog-1.0`'s own `D:ConsoleCheckbox()` is no longer what draws it: nothing under `settings/` calls it, and the only `ConsoleCheckbox` left in this repo is the degraded stub's (`core/DebugLogSetup.lua`, the stub table `D`), kept so a library-less load still answers the member. |

The three Master controls toggles are composed `sessionOnly` schema rows (`state.testMode`, `state.sim`, `state.debugConsole`) so that
`/mm list` and `/mm get` can reach them — a toggle that exists only in the panel is a toggle the CLI
cannot reach. Each row carries its own `get`/`set`, which IS its whole storage, and neither is drawn
bespoke: `Helpers.SessionCheckbox` was retired from this page when the duplicate checkboxes it
produced were removed, and the debug console is now emitted by the master-controls composer with the
row's accessors dressed back on.

---

## Profiles — the one place AceConfigDialog is permitted

The Profiles page hosts AceDBOptions-3.0's own tree, rendered by AceConfigDialog into this addon's canvas.
It draws through `SetRenderer` like every other page and repaints on `PROFILE_CHANGED`. Why it is the
exception, and how it stays fresh: [profiles.md](profiles.md#the-profiles-page--the-one-place-aceconfigdialog-is-permitted).

---

## Refresh routing

```
NS.SetByPath(path, value)
    ├─ row.onChange(value, windowId)          -- only where CONFIG_CHANGED cannot express it
    ├─ NS.Debug("Set", …)                     -- logged ONCE, here
    ├─ SendMessage(CONFIG_CHANGED,            -- the ONE sender
    │       { section = row.page, windowId })
    │       └─ every window instance re-applies IF the id matches (or is nil)
    └─ Helpers.RefreshScalars()               -- in-place widget re-read
```

Downstream reactors must not re-echo the value: a settings change that appears three times in the
debug log is three changes as far as a reader can tell. And each window subscribes on its **own**
private bus target from `NS.NewBusTarget()` — CallbackHandler keys callbacks by
`(message, target)`, so several windows registering the same message on the shared addon object
would silently clobber each other and only the last one would ever refresh (anti-pattern #32).

`NS.RefreshOptionsPanel` (→ `Helpers.RefreshAllPanels`) is called from three places and three only:
the Windows page's registry actions and picker (`settings/Windows.lua`), the Columns entry after a
successful commit (`settings/Columns.lua`), and test mode's switch or refused start
(`modules/WindowManager.lua`).

---

## The degradation stub is load-completing, not member-answering

Every other setup file in this addon degrades to a table whose members each print an honest "not
installed" line. `settings/OptionsSetup.lua` **must not**, and the reason is not importance but
**when** the missing code is reached (`options-ui-§1`, the documented exception).

The page files evaluate `Helpers` members **inside schema-row literals, at file load** —
`lsmValues("font")` on every font row, `H.ActionDropdown` referenced by the Windows and Columns
pages. With those members nil the page file **raises**, so its registration never runs, so a third
of `NS.Schema` is simply missing — and `/mm list`, `/mm get`, `/mm set`, `/mm reset` and the profile
defaults break with it, silently. The addon would not degrade; it would half-load and say nothing.

So the stub's job is to let every page file **finish loading**:

- members reached at load return something a row can hold (`Helpers.LSMValues` keeps its deferred
  shape and answers a single `{ None = "None" }` placeholder, because the library never answers
  empty either — a dropdown with no options cannot be opened, and the CLI would then refuse even the
  value already stored);
- members reached from a builder or a user action are no-ops, because by then there is no panel to
  draw into and a no-op is honest;
- `Helpers.RestoreAllDefaults` stays **real**, using the same `vetoedFromResetAll` predicate the
  live descriptor uses. The user whose panel will not open is exactly the user who needs "reset
  everything", and the schema loaded fine.

What is deliberately **not** in the stub: no widget maker, no flow engine, no header, and none of
the library's layout constants. A host copy of a library constant is the copy that goes stale, and
hand-copying the code whose drift the extraction exists to end is the one duplicate `testing-§8`
most specifically forbids.

---

## Panel and CLI are one event

`settings/OptionsSetup.lua`'s descriptor and `settings/Slash.lua`'s descriptor point at **the same
three seams**:

```lua
get          = function(path) return NS.GetSetting(path) end,
set          = function(path, value)
    if not NS.SetByPath then return false end
    return (NS.SetByPath(path, value))
end,
applyDefault = function(row)
    if survivesEveryReset(row) or not NS.ApplyDefault then return false end
    return NS.ApplyDefault(row) == true
end,
```

Both answers are read: on a refused write a settings text box keeps what was typed and says it is not
saved, and on a `false` from `applyDefault` a page's **Defaults** keeps that row's unsaved text
(LibKa0s-Options-1.0 minor 45). The snippet is the panel's; the CLI's `set` also passes the refusal's
reason back.

So a panel click and a `/mm set` are one event: same validation, same debug line at the write seam,
same `onChange`, same refresh. The window-relative resolution lives **behind** the seam rather than
in either descriptor, which is exactly why the CLI can be as thin as it is —
`/mm set window.frame.width 300` is one path lookup from the library's point of view, and the
active-window question is the schema's to answer.

`row.page` is the shared grouping key: it feeds the panel's `rowsForPage` and the CLI's `groupKey`,
so `/mm list`'s sections and the panel's pages cannot disagree about which page a row belongs to.

The landing page's command list is **generated** from `NS.COMMANDS` through `Sl:LandingRows()` — the
same formatter `/mm help` prints through, minus the chat indent. Never a second hand-written list,
which is how a panel and a help block drift into disagreeing about what the addon can do. It is
passed as a **function** rather than an array because the library calls it at render time, so a
re-render picks up a verb registered since the descriptor was declared.

Two descriptor callbacks were nil once and failed silently, which is why both are resolved off `NS`
rather than off `helpers()`, at call time:

- `rowsForPage` → `NS.SchemaForPage`. Reaching for it on the library instance found nothing and fell
  through to an inline loop forever — a silent second grouping rule that could not follow the
  schema's. The inline loop survives as the last resort for a half-loaded install, using the same
  predicate.
- `validate` → `NS.ValidateSchema`. Read off `helpers()` it was nil, so the path-resolution and
  default-agreement checks never ran in game and the one bug they exist to catch could only ever
  surface in the headless suite.

## Reset all settings vs Reset Profile

They are now the **same act**, deliberately: **General → Reset all settings** hands the profile to
AceDB and is the equivalent of starting a brand-new profile.

The button's tooltip says so, verbatim: *"Reset the current profile to its defaults — the same thing
Profiles → Reset Profile does. Your other profiles are not affected."* The composer is its only writer
and words it from the descriptor it was attached with (LibKa0s-Options-1.0 minor 18). This addon
attaches the composers itself, at `settings/Schema_Compose.lua` load and before
`settings/OptionsSetup.lua` builds the real descriptor, so it hands `__AttachCompose` a **compose
descriptor** of two fields: `profilesPage = true`, and a `resetProfile` that forwards at call time to
the real descriptor's (published as `NS.OptionsDescriptor`) rather than restating the reset.
Without it the tooltip read *"Restore every setting in this addon to its default."*, which
overstated the blast radius; `tests/test_options_panel.lua` pins the new text off the real button.

```lua
resetProfile = function()
    local db = NS.db
    if db and db.ResetProfile then db:ResetProfile() end
end,
```

`resetProfile` is `LibKa0s-Options-1.0` **minor 9**'s descriptor field, added so this policy stops
being restated once per addon — nine repos were writing the same hand-rolled `afterRestoreAll`. With
it supplied the library narrows its own row walk to the `sessionOnly` rows *before* consulting
`skipRestoreAll`, so the veto below is belt to that braces on the live path and the whole policy on
the degraded one, where there is no library to do the narrowing.

`db:ResetProfile()` empties the **active** profile — and only that one; the profile *list* is
untouched, which is the line the Profiles veto has always been about — the defaults merge back, and
`OnProfileReset` lands on `core/Database.lua`'s `OnProfileChanged`, which runs the migrations,
re-seeds a single default window through `SeedWindows` and publishes `PROFILE_CHANGED`. Every window,
the open panel and the aggregator's caches rebuild off that one message, exactly as they do for a
profile switch (`architecture-§4`).

So it is **destructive in a way the old sweep was not**: your extra windows are **deleted**, not
restyled, and window names go back to the shipped one. The popup says so out loud, because "reset
settings" does not sound like "delete my three windows" and an OnAccept that does something the text
did not warn about is how a player loses a layout they spent an evening on.

**The row walk is vetoed down to the session rows.** `skipRestoreAll` refuses the Profiles page as it
always did, and now also refuses everything else that lives in the profile: writing each row's
default first would announce `CONFIG_CHANGED` once per row for values about to be discarded whole,
and would still leave the extra windows behind. What is left for the walk is exactly what a profile
reset **cannot** reach — the `sessionOnly` rows (`state.testMode`, `state.debugConsole`), whose
storage is their own `set()` rather than the db.

Window positions come back with the rest of the profile, so `afterRestoreAll` no longer calls
`ResetPositions`.

**`/mm resetall` is this act too, and was not until 2026-09-12.** The verb went to the library's
`CliResetAll`. That walks the schema once through `NS.ApplyDefault`, and every `window.` path resolves
against the active window. So the verb reset the window the picker was on, left every other window
alone, deleted nothing, and logged a `[Set]` line per row. The four docs that called it a profile
reset were describing the popup. The verb now opens that popup, through `NS.ShowResetAll`
(`settings/General.lua`), the opener the button calls. Nothing is reset until the player accepts, and
No or Escape changes nothing. `tests/test_slash.lua` pins all three outcomes with two windows.

**It logs one line.** `RestoreAllDefaults` runs the session-row walk and `resetProfile` inside the
library's bulk bracket (Options minor 16). The seam mutes the session rows it writes, and the close
adds nothing because `info.profileReset` is set. The one line is `OnProfileReset`'s:
`[Set] reset profile '<name>' to defaults`. The degraded stub brackets its own walk the same way.

The **Reset position** button — on General since it moved off Frame — is unaffected and still moves
the active window alone.

**What was wrong before.** Every `window.` path resolves against ONE window — whichever
`NS.State.activeWindowId` names — which is exactly right for a panel click and for `/mm set`. The
library's reset sweep walks the schema **once**, so "Reset all settings" reset the window you happened
to have selected and left every other one untouched, while `afterRestoreAll`'s `ResetPositions`
re-centered **all** of them: one action with two different scopes, and nothing on the button to say
which you would get. Column arrays were missed entirely, because `window.columns` carries no
`default` (it was a seam carve-out then, and is a hidden row with no default now), so no
`ApplyDefault` can address it.

## Fixed by design

What the addon draws or does with no setting, and why it has none (`options-ui-§27`). A row goes back to the
owner when its *Re-open when* comes true. A color or texture the skin suite already allows is not listed here.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Meter window: Smallest window size | `modules/Window_Placement.lua`, from `Constants.COLUMN_MIN_WIDTH` | name column plus 50 px a column | Below it a number no longer fits its column | A column can hold a shorter number format | 2026-12-31, `settings/2026-12-30` |
| Title bar: Always drawn | `modules/Window_Header.lua` | on | The owner ruled on 2026-12-14 that the title bar always draws; it carries the drag, the menus and the controls | A player asks for a bar-free window | 2026-12-31, `settings/2026-12-30` |
| Title bar: Fight name's widest width | `modules/Window_Header.lua`, `SESSION_LINE_WIDTH` | 220 px | Title bar geometry: a longer name would push the controls out | The title bar gets a second line | 2026-12-31, `settings/2026-12-30` |
| Title bar: Fold marker's gap | `modules/Window_Header.lua`, `FOLD_MARKER_GAP` | 12 px | Title bar geometry | The title bar is laid out again | 2026-12-31, `settings/2026-12-30` |
| Header controls: Art size inside a button | `modules/HeaderControls.lua`, `ART_SCALE` | 0.72 of the button | Button geometry; Control size sets the size a player sees | The icon set changes its padding | 2026-12-31, `settings/2026-12-30` |
| Column header strip: Always drawn | `modules/Window_Header.lua` | on | The strip names each number and is where sorting is chosen | Sorting gets another control, or a player asks for a bare grid | 2026-12-31, `settings/2026-12-30` |
| Column header strip: Height | `modules/Window.lua`, `HEADER_ROW_FACTOR` | one row's height | It follows Row height, so the grid keeps one rhythm | The header font no longer fits a row at a size a player uses | 2026-12-31, `settings/2026-12-30` |
| Columns: Narrowest column | `core/Constants.lua`, `COLUMN_MIN_WIDTH` | 50 px | Below it a number is cut | A column can hold a shorter number format | 2026-12-31, `settings/2026-12-30` |
| Columns: Equal widths; the Player column follows the name length | `core/Constants.lua`, `NAME_COLUMN_WIDTH`, `_MIN` and `_PAD` | 118 px reference, 46 px floor, 9 px pad | Column geometry; Width and Maximum name length already move it | A player asks to size one column | 2026-12-31, `settings/2026-12-30` |
| Rows: Most rows a window draws | `core/Constants.lua`, `MAX_ROWS` | 40 | The largest group is 40 players, and the cap bounds the frame pool | The game adds a larger group | 2026-12-31, `settings/2026-12-30` |
| Rows: Width of the own-row edge | `modules/Row.lua`, `SELF_EDGE_WIDTH` | 3 px | Row geometry; the skin draws its own marker | A player reports the edge is hard to see | 2026-12-31, `settings/2026-12-30` |
| Cells: Percent shown to one decimal | `modules/Format.lua`, `Format.Percent` | 0.1% | Column width is measured against it | A player asks for whole percents | 2026-12-31, `settings/2026-12-30` |
| Row motion: Length, share of a refresh, smallest slide, flash strength | `core/Constants.lua`, `ROW_ANIM` | 0.2 s, 80%, 0.5 px, 30% | A motion must end before the next refresh; a longer one would show old numbers | The refresh no longer redraws the whole grid | 2026-12-31, `settings/2026-12-30` |
| Meter tooltip: Icon and bar height | `modules/Tooltip.lua`, `TOOLTIP_ICON_SIZE` | 14 px | Tooltip line geometry: icon, bar and text share one line height | Tooltip font size grows past the line | 2026-12-31, `settings/2026-12-30` |
| Meter tooltip: Name, spell and killer columns | `modules/Tooltip.lua`, `NAME_COLUMN_CHARS`, `EVENT_SPELL_CHARS`, `EVENT_CASTER_CHARS` | 25, 22 and 16 characters | Tooltip geometry: it keeps the number columns lined up | A player reports a cut name that matters | 2026-12-31, `settings/2026-12-30` |
| Meter tooltip: Spells and enemies read per tooltip | `modules/Tooltip.lua`, `COLLECT_LIMIT` | 64 (enemies the same, modules/Targets.lua) | A limit on work per hover; the lists shown are far shorter | A Maximum row is allowed past 40 | 2026-12-31, `settings/2026-12-30` |
| Print to Chat: What a line carries | `modules/Export.lua`, `chatLine` | rank, name, total, then per second and percent | The game limits a chat line's length, and hidden numbers cannot be measured first | A player asks for a shorter line | 2026-12-31, `settings/2026-12-30` |
| Insights window: Size | `modules/Insights_View.lua`, `WIDTH`, `HEIGHT` | 600 by 640 px | The charts and cards are laid out for this width | Insights gains a second layout | 2026-12-31, `settings/2026-12-30` |
| Insights window: Position | `modules/Insights_View.lua`, `ensureFrame` | centered at the first open of a session; can be dragged, and is not remembered | It is opened, read and closed; it is not part of the display | A player asks for it to stay where they put it | 2026-12-31, `settings/2026-12-30` |
| Insights window: Cards in a line, padding, wheel step, cause column | `modules/Insights_View.lua`, `CARD_COLS`, `PAD`, `WHEEL_STEP`, `DEATH_RIGHT_W` | 4, 10 px, 40 px, 150 px | Geometry of a complex window | Insights is laid out again | 2026-12-31, `settings/2026-12-30` |
| Settle time after mounting, dying or a zone change | `core/Constants.lua`, `PLAYER_STATE_SETTLE` | 0.5 s | The game reports the old state for a moment; a shorter wait reads it wrong | The game sends a settled event | 2026-12-31, `settings/2026-12-30` |
| Insights refresh delay | `modules/Insights_View.lua`, `REFRESH_DELAY` | 0.2 s | It gathers one fight's burst of updates into one rebuild | Insights shows live numbers in combat | 2026-12-31, `settings/2026-12-30` |
| Players remembered for names and roles | `modules/Roster.lua`, `REMEMBER_CAP` | 160 | A memory limit with no meaning for a player | Names go missing in a large group | 2026-12-31, `settings/2026-12-30` |
| Spells listed in a breakdown | `modules/DrillDown.lua`, `MAX_SPELL_ROWS` | 40 | The same cap as the rows of a window; the list scrolls | A player uses more than 40 spells in one fight | 2026-12-31, `settings/2026-12-30` |
| Wheel step in a meter window | `modules/Window_Frame.lua`, `ScrollBy` | one row | The list moves in whole rows, so a step is one row | A player asks for faster scrolling | 2026-12-31, `settings/2026-12-30` |
| Clicks on a row | `modules/Row.lua`, `rowOnMouseUp` and `cellOnMouseUp` | left opens the breakdown, right leaves it | The one way in and the one way out of a breakdown | A second action is added to a row | 2026-12-31, `settings/2026-12-30` |
| First-run skin picker delay | `core/MultiMeters.lua`, `NS.MaybeShowSkinPicker` | 2 s, once | It runs once, after the loading screen | The picker is opened from the idle queue (LibKa0s#182) | 2026-12-31, `settings/2026-12-30` |
