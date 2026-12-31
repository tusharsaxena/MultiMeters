# Common tasks

Recipes for the changes made most often in this addon: the files each one touches, in order, and the
thing that will bite you.

The architecture behind them is in [ARCHITECTURE.md](ARCHITECTURE.md),
[schema.md](schema.md), [settings-panel.md](settings-panel.md) and [data-flow.md](data-flow.md).
This file is the "how do I actually do it" page.

---

## House rules every recipe obeys

These are the rules that make the recipes short. Break one and the recipe stops working.

**R1 — `core/Secrets.lua` is the only file that inspects a value.** Everywhere else a number that
came out of `C_DamageMeter` is an **opaque handle**: you may store it, put it in a table *value*,
pass it to a Lua function, hand it to a widget setter (`StatusBar:SetValue`, `SetMinMaxValues`,
`FontString:SetText`) or to `modules/Format.lua`, and concatenate it with `..`. You may **not**
compare it, do arithmetic on it, boolean-test it, use it as a table **key**, apply `#` to it, index
it, or pass it to `table.concat`. Every one of those raises immediately while the Combat addon
restriction is active. The only test permitted on a non-boolean secret is `== nil`.

**`modules/Provider.lua` is the only caller of `C_DamageMeter`** (through `core/Compat.lua`'s
shims). Nothing else names the namespace.

**R2 — row order is never computed from values while comparison is illegal.** `modules/Aggregator.lua`
checks comparability in a separate pass *before* `table.sort` is entered, never inside the
comparator: a comparator that discovers an illegal comparison halfway through has already raised,
and there is no way to unwind a partially sorted array.

**R3 — layout is computed from config, never read back off a frame.** A frame handed a secret via
`SetValue` is marked `HasSecretValues`, which makes its own position and size data secret and
propagates that to everything anchored to it. There is not one `GetWidth` / `GetHeight` /
`GetLeft` / `GetPoint` call anywhere in `modules/Row.lua`, in `modules/Row_Border.lua` or in
`modules/Row_NameCell.lua`, the sibling that draws the leading cell. The single exception in the addon is
`modules/Window_Frame.lua`'s `inst.anchor`, which `modules/Window_Placement.lua` reads: an empty,
invisible, childless frame the visible window is anchored *to*, upstream of everything, which can
therefore never receive a value.

**Nothing divides a meter number.** Abbreviating is arithmetic. `C_StringUtil.CreateNumericRuleFormatter()`
does it natively and accepts secrets; `modules/Format.lua` owns the instances and is the only file
that asks for one.

**Every user-facing string goes through `NS.L`.** Never a bare literal in panel or chat code. `L`
carries the metatable fallback the standard mandates, so a missing key returns the key itself — you
can ship `L["Some New String"]` before `locales/enUS.lua` is updated, and you should still update it.

**One sender per bus message.** The owner of each is named in `core/Constants.lua`'s `MSG` block. A
second sender is a bug, not a convenience. Receivers that are not AceAddon modules take a private
target from `NS.NewBusTarget()` — CallbackHandler keys callbacks by `(message, target)`, so two
receivers on the same object silently clobber each other (anti-pattern #32).

**Modules subscribe; they never register game events.** `core/MultiMeters.lua` is the addon's single
game-event listener and fans everything onto the bus.

**Perf brackets are Shape A, inline, with a load-time upvalue.** `local Perf = NS.Perf` at file
scope, then `local t0 = Perf.on and debugprofilestop()` … `if t0 then Perf.Note(key, debugprofilestop() - t0) end`.
Never an `NS.Perf` lookup on a hot path (`performance-§2`).

**Debug lines defer their formatting.** `NS.Debug("Tag", "fmt %d", n)` — arguments only, never a
string built at the call site, and one line per pass rather than one per row (`debug-logging-§3/§4`).

**A path that repeats — a timer, the refresh tick, an edge that fires in bursts — logs through
`NS.DebugSteady(key, "Tag", "fmt %d", n)` instead.** One line per *change* and nothing while the
summary holds; when a run ends, its line comes out once more carrying `(xN)` for the passes it stood
for. That is `debug-logging-§9`'s quiet steady state: the refresh loop runs four times a second and
the console buffer holds 3000 lines, so `NS.Debug` on that path spends the whole buffer on one steady
state. There is no heartbeat — `/mm diagnostics`'s `age=` answers "is the pass alive". `key`
separates emitters that share a call site (pass the window id); the call site itself is identified
by the format string, so two `NS.Debug` calls under one tag do not need distinct keys. Still gated at
the call site exactly as `NS.Debug` is — the arguments are evaluated to get there. Every tag and its
emitter is listed in [debug.md](debug.md#coverage).

---

## Add a new statistic column

The stat catalog in `core/Constants.lua` is the single source of truth for which
`Enum.DamageMeterType` values this addon is willing to show. Nothing else in the addon enumerates
them.

**1. Add one row to `Constants.STATS`.** Position in the array is the order the column editor offers
it *and* the order it lands in a new window if it ships enabled.

```lua
{
    key = "Absorbs", enumValue = Constants.STAT_TYPE.Absorbs,
    label = "Absorbs", shortLabel = "ABS",
    isRate = false, defaultWidth = 78, defaultEnabled = false,
},
```

- `key` is the enum name **on purpose**, so a reader holding Blizzard's documentation can map a row
  to an API value without a lookup table. It is what a window's column config stores, what `/mm`
  accepts, and what a test asserts on.
- `enumValue` comes from `Constants.STAT_TYPE`, which resolves each enum defensively with the
  documented numeric literal as a fallback. Add the entry there too if the stat is new: a bare
  `Enum.DamageMeterType.Whatever` is an index into nil on a client that lacks the namespace and
  raises at **file load**, taking the whole addon down before it can render the notice it already
  knows how to show.
- `label` is the **English** string, and `core/Constants.lua` deliberately does not call `L` itself —
  `locales/` may load either side of it, and a value frozen at load would miss a locale that
  registers later. Localize at the use site: `L[stat.label]`.
- `isRate` is true **only** where `amountPerSecond` is meaningful — `DamageDone` and `HealingDone`.
  Counting stats do carry the field, but "0.42 interrupts per second" is noise, and this flag is
  what makes the right-hand text slot stay empty for them.
- `defaultWidth` must fit the abbreviated form the formatter produces at that magnitude, and it must
  fall inside the column editor's **24–240** range or `NS.SetByPath` will refuse to store it.

**2. Add `label` and `shortLabel` to `locales/enUS.lua`.**

**3. Nothing else.** Derived automatically:

| Surface | How |
|---|---|
| `Constants.STAT_BY_KEY` | built from the array |
| `Constants.DEFAULT_STAT_KEYS` | derived from `defaultEnabled`; chooses which of `NS.DefaultWindow`'s columns ship **ticked** — every catalog statistic gets an entry either way |
| The Columns entry | `settings/Columns.lua` draws one block per entry of the window's array, which normalizeColumns keeps equal to `Const.STATS` |
| The name tooltip's all-statistics list | `modules/Tooltip_Builders.lua` walks `Const.STATS` |
| The aggregator's per-stat read | `columnKeys(window)` filters the window's columns through `STAT_BY_KEY` |

**4. Optionally add a color** to `Constants.STAT_COLORS` in `core/Constants.lua`. Doing so has two
consequences, and the second one is easy to miss:

- **Four surfaces wear it**, all of them through the one reader `NS.StatColor` (`core/Namespace.lua`):
  a bar under `bars.colorMode == "stat"`, cell text under `text.colorMode == "stat"`, the
  column-header strip under `columnHeader.colorMode` / `bgColorMode`, and — always, whatever any of
  those are set to — the statistic's whole line in the name tooltip's all-statistics list, taken down
  by `Constants.STAT_DIM` when the hovered window has no column for it.
- **It generates a settings row.** `settings/Schema_General.lua` appends one `color` row per palette entry to
  General → Statistic colors, and `defaults/Profile.lua`'s `statColorDefaults()` seeds the stored
  table from the same place. A statistic with no palette entry gets **no swatch** and cannot be
  recolored, which is the honest outcome rather than a black one.

Absent, the bar falls back to the shared neutral and the tooltip line to plain white or gray —
correct rather than broken, but it means two columns read alike.

**Gotchas.**
- `defaultEnabled = true` changes what a **new** window ships with. It does **not** appear in an
  existing profile: `Database.EnsureWindowShape` deliberately leaves the `columns` array alone,
  because key-filling it would re-add columns the user removed. Existing users add it from the
  Columns entry, or `/mm resetall`.
- Removing a stat from the catalog is safe: `WindowProto:BuildLayout` and
  `Aggregator.columnKeys` both drop a column whose key `STAT_BY_KEY` does not answer, and the
  Columns entry still **lists** it (labeled with its raw key) so the player can remove it.
- Never add `Dps` or `Hps`. `amountPerSecond` ships on the same source row as `totalAmount`, so one
  `DamageDone` read fills both halves of the column; querying them would double the session reads
  for a number the addon already holds.

---

## Export a segment

Two destinations, one modal, and a hard refusal in combat.

**In the client.** Click the **export glyph** in any window's title bar — the fourth button, one slot
left of the padlock — or type `/mm export` (`/mm export <window>` for a window that is not the one
the settings picker is on). The modal that opens offers **Metric**, **Channel** and **Lines**, plus a
whisper-name box that appears only while the channel is Whisper, and two actions:

| Action | Where it goes |
|---|---|
| **Export to CSV** | A copy-paste window: monospace, whole text pre-selected, Ctrl+C then Esc. There is no file I/O in WoW, so this is the only way a file can leave the client. |
| **Print to Chat** | One metric, ranked and capped, as a header line plus N ranked lines, sent on the chosen channel. |

What comes out is **the whole segment and every stat in the catalog**, not the invoking window's
column set, sort or row cap: what is on screen is a display choice, and "export this" means the data.
The one thing that *is* inherited is the **segment** — exporting from a window pinned to a stored
fight exports that fight, not the live pull. The four choices are remembered addon-wide at `export.*`
in the profile. **The settings panel draws none of them**: all four are `hidden` rows filed on page
`general` (`Export.Open` also reseeds `export.metric` from the invoking window), so `/mm list` and
the defaults validator see them and no tab ever does. The modal writes all four back through `NS.SetByPath`, which is what
keeps them one preference rather than two.

**In code**, the entry points are all on `NS.Export`, a plain table on `NS` like `NS.Slash` rather
than an AceAddon module, all in `modules/Export.lua`. The modal, its Print to Chat and the send
policy are `LibKa0s-Export-1.0`'s export window (ExportWindow 4, ExportChat 1; FU-MM-EXPORT,
LibKa0s#163); the file hands it a descriptor (its Metric and Lines rows, the channel list, the words,
the printer, the sender seam, the `export.*` memory and the `Export.Available` gate):

```lua
local result = NS.Export.Build(win, "HealingDone")        -- an Aggregator.Build result
local csv    = NS.Export.CSV(result, NS.Export.SessionLabel(win))
local lines  = NS.Export.ChatLines(result, "HealingDone", 5, label)
NS.Export:Open(win)                                       -- the modal (the library's window)
NS.Export.Handle():Print("PARTY")                         -- Print to Chat, headless
```

Every one of them takes **either a Window instance or a bare config table** — the glyph has only the
instance, the slash verb has only the config, and each unwraps with `(win and win.config) or win`.

**Four things about it are load-bearing.**

- **It has no data path of its own.** `Export.SessionConfig` builds a *synthetic* window config —
  every catalog stat enabled, the invoking window's segment, `rows.maxRows = Const.MAX_ROWS` — and
  hands it to `Aggregator.Build`. Nothing here touches `Provider`, `core/Compat.lua`'s meter shims or
  `C_DamageMeter`; an export is a **consumer** of the grid's data, never a second producer, and R1
  allows exactly one producer.
- **The whole thing refuses while the Combat restriction is active.** A CSV cell is
  `tostring(value)`, and `tostring` is not on R1's permitted list — it neither raises nor launders,
  it answers a *secret string*, which then poisons the `find`, the `gsub` and the `..` that RFC-4180
  quoting is made of. So `Export.Available()` is asked at the top of the serializers, when the modal
  opens, **and again inside each click handler**, because the restriction can activate while the
  modal sits open. Underneath that, every field passes `Secrets.CanAccess` on its way in and yields
  `""` when it fails: a race can produce a blank cell, never an error.
- **Nothing in it sorts.** Ranking is a comparison, and the aggregator has already done it under its
  own guards. To rank by a different stat, pass that stat as `Export.Build`'s `sortColumn` — which is
  exactly what Print to Chat does, so "top 5 healing" is the top five healers rather than the top
  five damage dealers with their healing beside them.
- **The serializers are pure; the window is the library's.** The serializers in `modules/Export.lua`
  are unit-tested (`tests/test_export.lua`); the window is built lazily on the first `Open` by
  `LibKa0s-Export-1.0`, which answers nil with no client, so the file loads in a harness with none.
  `tests/test_export_modal.lua` drives the hand-off: the rows in O1 order, the memory, the refusals,
  the chat lines. Its choices are the four `export.*` rows through `NS.GetSetting` / `NS.SetByPath`
  (`memory`), so no SavedVariables key moved.

**Gotchas.**
- **The 40-row ceiling** is `Constants.MAX_ROWS`, inherited from `Aggregator.ApplyRowLimit`. A raid of
  more than 40 exports 40 rows. Documented rather than worked around.
- **`SELF` is the default channel and must stay so.** The trigger is a glyph in a title bar, and a
  misclick that reaches a raid is a wipe-night apology where a misclick that prints to your own frame
  is three lines nobody else sees.
- The modal and its copy window are **the library's**, and what stays in `modules/Export.lua` is the
  descriptor: global names, face, title, strata, anchor, rows, words and seams. Both used to be local
  copies; copies are skins to keep in step, which is how a collection stops reading as one author's
  work. Do not re-localize them.
- The header glyph is **not** wired to the restriction, on purpose: an icon that grays and ungrays
  four times a second through a pull is worse than a modal that opens and says why.

---

## Add a CSV column

Most of the time the answer is **do nothing**. The stat half of the column set is derived, so a new
row in `Constants.STATS` brings its own CSV columns with it — see
[Add a new statistic column](#add-a-new-statistic-column). `Export.Columns()` emits, per catalog stat
and in catalog order:

| Kind | Header | When |
|---|---|---|
| `total` | `damage_done` | every stat |
| `rate` | `damage_done_ps` | `isRate` stats only — "0.42 interrupts per second" is noise, and an always-blank column is worse than an absent one |
| `pct` | `damage_done_pct` | every stat, blank when the share cannot be computed |

Header names come from `Export.HeaderName`, which lowercases and underscores the stat key
(`AvoidableDamageTaken` → `avoidable_damage_taken`). It is a **rule rather than a table** on purpose:
a hand-written list of eight names goes stale the first time the catalog grows a ninth stat, and it
goes stale silently. It is also emphatically **not** `L[stat.label]` — a CSV is a data interchange,
and a German client must produce a file a colleague on an English client can open with the same
formulas.

**A genuinely new column** — one that is not a stat — is two edits.

**1. An identity column** (something the row already knows: guild, realm, item level) is one entry
in the identity block at the top of `Export.Table`'s column list, in the position it should export
at, declaring its header and its plain `export` cell:

```lua
{ key = "realm", export = function(row) return row.realm end },
```

**2. A fourth *kind* of stat column** (a per-stat maximum, say) is a case in `Export.Columns`'s `add`
loop and a matching branch in `Export.Table`'s per-column `export`. Both are three lines, and both
must be touched — a kind emitted by one and unknown to the other produces a header with no data
under it.

**The CSV is the library's.** `Export.CSV` hands `Export.Table` to `LibKa0s-Export-1.0`'s
`Serialize` (LibKa0s#159), and the library's `Cell` is the laundering point: it asks `CanAccess`
before any `tostring`, so a column's `export` returns the raw value (an opaque meter handle
included) and never formats, compares or concatenates it. `Export.CsvField` is one library cell, for
a caller that needs a single field.

**Gotchas.**
- **Raw values, never formatted ones.** `4821993`, not `Format.Number`'s `4.8M`. A spreadsheet wants
  the integer; the abbreviated form belongs to `Export.ChatLines`.
- **A percentage is a bare two-decimal number, not `Format.Percent`'s string** — the `%` sign makes
  the column unaverageable. `percentField` does that formatting, and `cell.percent` is already scaled
  0..100 and is a plain number or nil, because the aggregator computes it only when the division
  behind it was legal.
- **A nil field is `""`, never `"nil"`.** The library's `Cell` answers the empty string for nil and
  for an inaccessible value alike, and an absent cell is the common case rather than an error — most players
  have no row in Dispels, Interrupts or Deaths.
- **Do not strip the realm.** `modules/Row_NameCell.lua` gates its realm strip on the GUID for
  display; a CSV is interchange and `Name-Realm` is the more useful answer. It needs no quoting
  either — the library's csv rule quotes only on `[,"\r\n]`, so `Crenna Earth-Daughter` travels unquoted and intact.
- **Add the case to `tests/test_export.lua`.** The pure half of that file is reachable from the
  headless harness, so a new column is one assertion on the header line and one on a row, and the
  suite already asserts the `_ps`/`_pct` invariants that a careless `add` breaks.

---

## Add a new setting

One row, one default, one locale entry. A schema row automatically gains `/mm get`, `/mm set`,
`/mm list`, `/mm reset`, its page widget, the per-page **Defaults** button and its place in the
profile reset behind `/mm resetall`, so **do not** write a parallel mutator for a field that already
has a row.

**1. `settings/Schema.lua`, or `settings/Schema_General.lua` for the Visibility, Columns and General pages** — add the row in the block for its page **and tab**: `group` is now the
tab label, not just a section heading, so the row lands wherever an existing row already carries that
`group` on that `page` (positioned where you want it to render within the tab — the flow engine pairs
consecutive rows two to a line, so neighbors here are neighbors on screen). Use an existing group to
add to an existing tab; see [Split an over-full tab](#split-an-over-full-tab) below for a new one.

```lua
{
    path = "window.rows.compactMode", type = "bool", default = false,
    page = "frame", group = L["Rows"], subgroup = L["Grid"],
    label = L["Compact mode"], desc = L["Draw rows without spacing."],
},
```

Use a `window.`-prefixed path for anything per-window, which is nearly everything; an absolute path
only for the genuinely addon-wide. See
[schema.md](schema.md#the-window-relative-path-model).

**2. `defaults/Profile.lua`** — add the same literal at the matching path. For a `window.` row that
is inside `WINDOW_TEMPLATE`, at `WINDOW_TEMPLATE.rows.compactMode`; for an absolute row it is inside
`NS.defaults.profile`. **The two values must be identical** — they are restated in two files on
purpose, and `NS.ValidateSchema` compares them.

**3. `locales/enUS.lua`** — the `label` and `desc` strings. Type no default into `desc`: the last pass
in `settings/Schema_General.lua` stamps `defaultAfter`, and the library adds *Default: ...* from the
row's own default. A row that only works while another is on carries `tail = L["Needs ..."]` beside its
`disabledIf = unless("<path>")`; on a composed block `composeNeeding()` does both
([settings-panel.md](settings-panel.md#the-composed-blocks)).

**4. Where the value is read**, wire the behavior. Not in the row: the row's job is storage plus a
`CONFIG_CHANGED` announcement, and every window already re-applies itself on that message. Add an
`onChange` **only** if the effect is something the message genuinely cannot express — today that is
the visibility ladder needing a re-run, and LibDBIcon needing to be told to look again.

**5. `lua tests/run.lua`.** It asserts `NS.ValidateSchema() == 0`, which is what catches a typo'd
path (writes land on a key nothing reads — the panel renders, the widget shows the row's default,
the write succeeds, and nothing anywhere says so) and a default that disagrees with the tree.

**Gotchas.**
- A number row that carries `values` is inferred as an **enum** by both library majors and
  constrained rather than clamped. That is what an enum-valued number row needs; it is not what a
  slider needs.
- `type` is the widget dispatch key for the panel **and** the value parser for the CLI. There is
  deliberately no separate `widget` field.
- A color default is a table, so it must be deep-copied on the way out. `NS.ApplyDefault` does that;
  do not hand `row.default` to anything directly.
- Adding a leaf is **additive** and needs no `schemaVersion` bump. Renaming or restructuring one
  does — and needs a migrator beside it.
- A brand-new `group` value is a brand-new **tab**, and nothing else — `RenderTabbedSchema` draws one
  tab per distinct `group` on a page automatically, in the order each group's first row appears. There
  is no second place that lists a page's tabs.
- A `group` whose every row is `hidden` never becomes a tab at all — `rowsForPage` drops hidden rows
  before grouping runs, so the group is real for `/mm list` and the schema-vs-defaults check and
  invisible in the panel (General's `Export` group is the shipped example). That is not a
  strip-less page and does not need arguing about.
- **Every row carries a `group`** (`options-ui-§13`). A page whose rows declare none cannot draw a
  strip; the library reports it and renders the page flat. `tests/test_schema.lua` asserts it in
  three lines, which is the case that catches a forgotten one.

**If what you are adding is a COLOR, a FONT, a BORDER or a BAR, stop and read
[settings-panel.md](settings-panel.md#the-composed-blocks) first.** Those four are fixed row-sets
across the whole Ka0s collection (`options-ui-§16`, `§17`) and are **composed**, not written out —
hand-writing one is anti-pattern #73. In practice:

- **A color swatch is never alone.** It needs a companion immediately after it, on the same line,
  and in this addon that companion is a color-**mode** dropdown rather than a checkbox. Use
  `C.ColorPair{...}` and then `withMode(rows, "<swatch path>", <mode row>)`; the composer sets
  `startsLine` on the swatch so the pair can never be split.
- **Stamp `classColorSource` on both halves.** `"unit"` when the surface is about the row's player (a
  cell, its outline, the tooltip), `"player"` when it is about the window (chrome, both header
  strips, the backdrop, the border). The path does not decide this and an audit reads the stamp.
- **Never `disabledIf` a color row.** Its alpha is still read under every mode, so graying it would
  say something untrue. The sentence that replaces it is appended to every swatch that has a color
  mode (all but `statColors.*` and `window.header.bgColor`) automatically by the `SWATCH_NOTE` pass at the foot of `settings/Schema_General.lua`.
- **A palette swatch is the one exemption** — one color per statistic identifies a column, not a
  player, so `statColors.*` takes no companion and no note.
- **A group over a background is not a bar group.** A backdrop with no fill texture takes the swatch
  and its mode and nothing else; inventing a texture picker for it is a control wired to nothing.
- **A tab holding more than one kind of these** carries a `subgroup` per kind (`options-ui-§7`),
  contiguous, named for the kind and never for its own tab.

---

## Split an over-full tab

Worth doing once a tab is long enough to scroll past comfortably. Item 020 went the other way and
merged tabs (no Windows entry has more than four now, under `options-ui-§13`'s six for a railed page),
so first ask whether a subsection heading (`subgroup`) inside the existing tab says enough; a tab that
covers more than one subject needs those headings anyway (`options-ui-§7`).

**1. `settings/Schema.lua`** — pick the rows moving to the new tab and give them a `group` no other
row on that `page` uses. `RenderTabbedSchema` draws the new tab in the position its first row's
declaration order puts it — there is no separate ordering list to update.

**2. `locales/enUS.lua`** — the new group's string is the tab's label; nothing else needs a name.

**3. `lua tests/run.lua`.** `NS.ValidateSchema()` does not care about tab shape, but a row that moved
`page` as well as `group` needs its default checked against `defaults/Profile.lua` again like any
other row.

**Gotchas.**
- `/mm list` headings are `page › group` (`settings/Slash.lua`'s `groupKey`), so splitting a group
  also splits the CLI heading — `frame › Row` becomes two headings if `Row` splits into two groups,
  same as the panel gaining a tab.
- If every row moving to the new group is `hidden`, the split produces a tab nobody sees — check the
  `Export` case above before assuming a new group is a new tab.

---

## Add a settings page (an addon-wide one)

Only worth doing for a genuinely new group of settings that is **not about one window**, like
General. A group of settings about one window is an entry of the Windows page instead: see
[Add an entry to the Windows page](#add-an-entry-to-the-windows-page). The tree is General, Windows,
Profiles, and nothing nests under Windows since MultiMeters#55.

**1. `settings/<Name>.lua`.** The minimal shape for a schema-driven, addon-wide page:

```lua
-- `_` and not `addonName`: the first vararg is the folder name, and a page file has no use
-- for it. Ten files in this addon do read it and spell it out; every other file spells it
-- `_`, and `luacheck` reports the difference since `M4c-06` removed the blanket that hid it.
local _, NS = ...
local L = NS.L
local PAGE = "<pagekey>"

local function Build(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return nil end
    local H = NS.Helpers
    if not (H and H.CreatePanel) then return nil end

    local ctx = H.CreatePanel("MultiMeters<Name>Panel", L["<Name>"], {
        pageKey        = PAGE,
        defaultsButton = true,
    })
    ctx.panel.defaultsOnClick = function() H.RestoreDefaults(PAGE, ctx) end

    H.SetRenderer(ctx, function(c)
        H.ClearScroll(c)
        H.RenderTabbedSchema(c, PAGE)
    end)

    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["<Name>"])
end

if NS.RegisterOptionsPage then
    NS.RegisterOptionsPage(PAGE, L["<Name>"], Build)
end
```

**2. `MultiMeters.toc`** — add the file in the `# Settings` block, **after** `settings/Schema.lua`
and `settings/OptionsSetup.lua`, in the position you want the page to appear in the **tree** — the
tree's order is registration order, and it is not the same order as the schema array's own row
order (General registers first and is declared last in `settings/Schema_General.lua`; see
[settings-panel.md](settings-panel.md#the-pages)).

**3. `settings/Schema.lua`** — the rows, with `page = "<pagekey>"` and a `group` for each: one
distinct `group` value on the page is one tab, drawn by `RenderTabbedSchema` in the order each
group's first row appears. A page with only one visible group draws a **one-tab strip** — the
`#groups < 2` fallback to a strip-less `RenderSchema` is gone as of LibKa0s v1.24.0
(`options-ui-§13`), so there is nothing to opt into or out of and no page can render strip-less.

**4. `defaults/Profile.lua`** — a new config group if the page owns one.

**5. `locales/enUS.lua`** — the page name, group (tab) headings, labels and descriptions.

**6. `tests/test_options_panel.lua`** — add the key to `PAGES` and its frame name to `PANEL_NAME`,
and the name to the tree case's expected list.

**Gotchas.**
- **Build lazily.** `SetRenderer` is not optional: a builder that runs at registration lays its
  children out against a zero-width body and loses the AceGUI skinning race (`options-ui-§5`).
- **`H.ClearScroll(c)` first.** `RenderTabbedSchema`/`RenderSchema` append; they do not clear.
  Without it, a re-render after a tab click stacks a second copy of the page under the first.
- **No `H.WindowBanner(c)` and no `c.unit`.** An addon-wide page has no `window.` rows. If the new
  rows are about one window, they belong on the Windows page, under its band.
- If you draw anything past the end of a `RenderTabbedSchema` call — a button, a bespoke control —
  end with `H.Relayout(c)`. `RenderRows` runs its own layout pass and `InlineButtonPair` appends
  after it, so the appended child has no measured height until you ask.
- A page with **no** schema rows must pass `defaultsButton = false`. There is nothing for the button
  to restore, and a button that appears to do nothing is worse than no button — unless the page
  gives the button bespoke work to do (`ctx.panel.defaultsOnClick` can be any function, not only
  `H.RestoreDefaults`).
- A tab click needs no combat guard and none may be added — `options-ui-§2`/`§13`: the library
  locks a page shown in combat whole (cover, refused writes, refused tab clicks, one gray line) and
  a host guard beside it is a second place for the lock to disagree with itself.
- If the page has destructive controls, add its key to `vetoedFromResetAll` in
  `settings/OptionsSetup.lua` — and remember that predicate is enforced twice, in the descriptor and
  in the degradation stub's own reset loop.

---

## Add an entry to the Windows page

An entry is a page key whose rows are about one window (`window.*` paths).

1. Declare the rows in `settings/Schema.lua` with `page = "<key>"` and a `group` each. The groups
   become the entry's tabs, in declaration order.
2. Create `settings/<Entry>.lua` and register the entry at file load:
   `NS.RegisterWindowSection("<key>", L["<Label>"], { tooltip = L["<what the entry holds>"] })`.
   A bespoke entry also passes `render = fn(ctx)` (it draws its own strip and body under the band and
   the rail) and, if its Defaults is not the row walk, `defaults = fn(ctx)`.
3. Add `settings\<Entry>.lua` to `MultiMeters.toc` below `settings\Windows.lua`, and the key to
   `SECTION_ORDER` in `settings/OptionsSetup.lua`, where the rail should list it.
4. Add the rail tooltip and the label to `locales/enUS.lua`, and a case to
   `tests/test_windows_rail.lua`'s registry list.

If the entry owns a new per-window config group, add it to `WINDOW_TEMPLATE` in
`defaults/Profile.lua` **and** to `COPY_GROUPS` in `modules/WindowManager.lua` and `COPY_GROUPS` in
`settings/Windows.lua`. A group in the template but not in those lists simply never copies, silently.

---

## Add a slash verb

**1. `settings/Slash.lua`** — append to `NS.COMMANDS`, after the reserved verbs
(`slash-commands-§2` fixes their order).

```lua
{ "status", "Print what each window is doing", function(rest) doStatus(rest) end },
```

The entries are **ordered positional triples** `{ name, description, handler }`, which is the shape
`LibKa0s-Slash-1.0` reads (`entry[1]`, `entry[2]`, `entry[3]`). A table of named fields
(`{ name =, desc =, fn = }`) **does not fail loudly**: it loads, dispatches nothing, and answers
every verb the user types with "unknown command". There is no error to read and nothing in the log.

**2. Forward-declare the handler** as a local above the table and assign it below. The verb table
sits above the dispatcher it dispatches through, and the host verbs reach
`modules/WindowManager.lua`, which loads long after this file. A handler that closes over an upvalue
resolves at call time; one that closes over a value resolves to nil forever.

**3. The handler takes `(rest)` only** — everything after the verb, case and internal spacing
preserved. Lowercase a sub-verb (it is an identifier); leave the remainder exactly as typed if it is
a window name (that is user data, and folding it resolves something the user did not name).

**4. Name every sub-verb in the entry's own `desc`.** The generated help index, the settings landing
page and the README's command table all read that string and nothing else — a sub-verb missing there
is a sub-verb nobody can discover (`slash-commands-§4`).

**5. Decide nothing about the disabled state — the library already has.** `settings/Slash.lua` hands
LibKa0s-Slash-1.0 an `isEnabled`, a `brandName` and a `liveVerbs` built from the library's own
`LIVE_VERBS` (the standard's thirteen reserved verbs) plus `profile` and `probe`. Any verb this addon ships that is
*not* on that list is refused while the addon is off, on one tagged line naming `/mm enable`
(`slash-commands-§2`). A new host verb is therefore gated by default and there is nothing to
remember. **Never narrow the reserved set** — standard v2.57.0 reversed exactly such a narrowing, and
the list reads it from the library for that reason. The same list decides
what answers during a performance capture: the descriptor's `isPerfHeld` refuses every other verb with
*Not available during a performance capture.* Widening it is a deliberate choice with a reason
written beside it, as `profile` has (a profile switch can turn the addon back on); a verb without such
a reason is a feature, and features refuse.

**Gotchas.**
- `perf` is a **reserved** verb across the collection and is already registered here. It is
  registered **by the addon**, never by the harness: `NS.COMMANDS` is the one place every command in
  this addon is declared, and a verb registered behind its back is a verb the help index, the landing
  page and the README all miss.
- Registration goes through AceConsole (`Sl:Register`), never a raw `SLASH_*` global. AceConsole owns
  the deregistration a `/reload` needs and the collision check two addons claiming one token need.
- `/multimeters` is a real alias reaching the same dispatcher, not a second command.
- If the verb acts on windows, route it through `modules/WindowManager.lua` rather than
  reimplementing anything. The panel calls the same methods, and duplicating the rule gives the CLI
  and the panel two ideas of what "delete a window" means.

---

## Add a bus message

**1. `core/Constants.lua`** — add the constant to `Constants.MSG`, with the sender named in the
comment beside it and the payload shape after it.

```lua
SESSION_PICKED = "Ka0s_MultiMeters_SessionPicked",   -- { windowId, sessionID }
```

The key is SCREAMING_SNAKE, and the wire string is `Ka0s_MultiMeters_` followed by a **PascalCase**
event (naming-cheatsheet). `LibKa0s-Bus-1.0`'s `Catalog` validates the table at load and refuses
anything else, naming the key it refused. Every name is declared here so that the catalog in
[message-bus.md](message-bus.md) has one place to be checked against. Because `Catalog` hands back a strict table,
a mistyped key raises at the call site, and that holds for a sender as well as a subscriber.

**2. Send it from exactly one place**, and say so in that file's header. The existing owners:

| Message | Sole sender |
|---|---|
| `METER_UPDATED` `METER_SESSION` `METER_RESET` `ROSTER_CHANGED` `ZONE_CHANGED` `ENTERING_WORLD` `RESTRICTION_CHANGED` `COMBAT_CHANGED` `PLAYER_STATE_CHANGED` | `core/MultiMeters.lua` (the addon's only game-event listener) |
| `PROFILE_CHANGED` | `core/Database.lua` |
| `CONFIG_CHANGED` | `settings/Schema_Paths.lua` (`NS.SetByPath`'s tail) |
| `WINDOWS_CHANGED` | `modules/WindowManager.lua` |
| `TEST_MODE_CHANGED` | `core/State.lua` |
| `DRILLDOWN_CHANGED` | `modules/DrillDown.lua` |
| `SIM_CHANGED` | `modules/Sim.lua` |

`METER_RESET` is the documented near-exception: `Provider.Reset()` announces it *and*
`DAMAGE_METER_RESET` fans onto the same message, so it can dispatch twice. Every handler on it is
idempotent, and a duplicate wipe is a far smaller problem than a window that keeps drawing rows for
sessions that no longer exist.

**3. Subscribe.** An AceAddon module (`Provider`, `Roster`, `Aggregator`, `WindowManager`,
`Visibility`, `Tooltip`, `DrillDown`) is its own AceEvent target and registers in `OnEnable`.
Anything else — a window instance, `modules/Format.lua` — takes a private target from
`NS.NewBusTarget()`.

**4. Name it from the catalog and only the catalog.** Never write `Const.MSG.X or "Ka0s_MultiMeters_X"`.
A hand-spelled fallback defeats the exact protection the catalog exists to give: a misspelled or
removed key must fail loudly, not quietly ship a name no subscriber is listening on. Under the strict
catalog the probe itself raises, which is the point.

**Gotchas.**
- Distinguish *shape* from *value*. `WINDOWS_CHANGED` means the registry changed shape and forces a
  rebuild; `CONFIG_CHANGED` means a setting moved inside a window that already exists and forces a
  refresh. Collapsing them would make every settings edit rebuild every window.
- Carry `windowId` in the payload for anything window-scoped, and have subscribers ignore a
  mismatched id. A twenty-window profile must not re-apply nineteen windows because one was edited.
- A message handler should do the **minimum**: invalidate what the message invalidated, then set the
  dirty flag. The throttle decides when work happens.

---

## Add a perf bucket

**1. `core/PerfSetup.lua`** — add the key to the `buckets` array, in report order. Declare nesting
with `within` **only** when the bucket runs inside exactly one parent. A bucket reached from more
than one bracket declares none: `providerRead` runs inside `aggregate` on a refresh and inside
`targets` on a tooltip.

```lua
buckets = {
    { key = "meterEvent" },
    { key = "refresh" },
    { key = "providerRead" },
    { key = "aggregate",    within = "refresh" },
    { key = "render",       within = "refresh" },
    { key = "renderRow",    within = "render"  },
    { key = "tooltip" },
    { key = "targets",      within = "tooltip" },
},
```

Whatever it declares, the call site passes the bracket it actually runs inside as `Perf.Note`'s
third argument (`Perf.Note("renderRow", ms, "render")`). That is what lets a capture report the
nesting as observed rather than claimed. `tests/test_perfsetup.lua` scans every bracket for it.

These keys are the contract the module layer brackets against. **A bracket naming a key that is not
here still records — it just never appears in the report**, which is the quiet failure this list
exists to prevent.

**2. Bracket the call site**, Shape A, inline, with the load-time upvalue:

```lua
local Perf = NS.Perf              -- file scope, once

local t0 = Perf.on and debugprofilestop()
-- ... the work ...
if t0 then Perf.Note("myBucket", debugprofilestop() - t0) end
```

**Gotchas.**
- **Never double-count.** A parent must never be summed with its children, and one span must never
  land in two buckets. `modules/Roster.lua` carries no bracket at all for exactly this reason: its
  rebuild is lazy, so it happens *inside* the aggregator's `aggregate` bracket and is already
  counted there.
- **Declare the nesting rather than leaving it as prose.** A reader comparing two captures months
  apart cannot be expected to know which totals overlap.
- **Do not bracket three-line functions.** `modules/Format.lua` deliberately has no bracket: the cost
  a reader wants attributed is "what did rendering this row cost", which `renderRow` already gives,
  and a second bracket inside it would cost more than the work it measured.
- **`core/Secrets.lua` has no bracket either**, and must not grow one: `core/PerfSetup.lua` loads
  after it in the core block, so a load-time upvalue there would capture nil forever, and an `NS`
  lookup per value is exactly the per-call cost the perf contract forbids.
- If the new bucket covers work that must stop while the addon is inert, wire that into
  `core/LifecycleSetup.lua`'s `standDown` / `standUp` — **not** into the perf descriptor, which no
  longer carries `suspend` or `resume`. One teardown serves both holds. Remember `standUp` rebuilds
  from **current** state, so a window created while the addon was down comes back correctly.

---

## Add a test suite

**1. Write `tests/test_<name>.lua`.**

```lua
local T = _G.MULTIMETERS_TEST
local NS = T.NS

T.test("aggregator drops an unattributable pet", function()
    ...
    T.assertEqual(#rows, 4)
end)
```

The exposed surface is `T.test`, `T.skip`, `T.fail`, `T.assertEqual`, `T.assertTrue`,
`T.assertFalse`, `T.assertNil`, `T.assertNear`, `T.assertError`, `T.assertSurfaceParity`,
`T.assertSuiteInventory`, plus `T.NS` / `T.mocks` (the shared instance), `T.load(opts)` (a fresh
isolated instance), `T.root`, `T.suites`, `T.libFiles`, `T.loadedAddonFiles` and `T.Loader`.

**2. Declare the basename in `SUITES` in `tests/run.lua`**, in the block it belongs to. `Kit.run`
asserts the list against `tests/` **in both directions** before it loads a single case: a declared
suite with no file is a hard error, and a `tests/test_*.lua` that is not declared is one too.
Neither is a skip.

A suite still being written is declared as `{ name = "test_foo", pending = "why" }` and **must** lose
that field the moment its file lands.

**3. `lua tests/run.lua`**, then the new suite alone at its own `--shard I/N` (N the number of
entries in `SUITES`, I its place in it), so it is shown to stand on its own (`docs/testing.md`,
*Suite order and `--jobs`*).

**Gotchas.**
- **The collect-then-run split.** `T.test()` only *records*; nothing executes until `Kit.run`. That
  is why `lua tests/run.lua --list` cannot disagree with the run it enumerates.
- **Use `T.load{...}` when you need a different world.** The shared instance is fully loaded, DB
  built, options panel created, modules **not** enabled. Options:
  `initDB = false`, `options = false`, `enable = true` (runs every module's `OnEnable` and flushes
  timers), `libFiles = {}` (loads the addon with **LibKa0s absent** — the degraded scenario
  `testing-§8` requires to be exercised by a real load rather than by hand-stubbing the member under
  test), and `mutate = function(mocks) ... end`.
- **`mutate` runs before any source loads**, and that matters: the enum fallbacks in
  `core/Constants.lua` and `core/Secrets.lua` are resolved at **load**, so `Enum` has to be wrong
  before the file runs, not after.
- **Testing the secret path means testing the guards, not the values.** The mock can return
  secret-like opaque values; the point is to prove that `modules/Provider.lua` never inspects one,
  that `Aggregator` refuses the value sort, and that `Secrets.SafeIterate` never applies `#`.
- Do not edit anything under `tests/_kit/` — it is vendored, and `tests/test_vendor_sync.lua` is a
  byte-identity gate that will fail.

---

## Re-vendor LibKa0s

Two things move, and **they must move in the same commit.**

**1. Copy the payload.** From a clean checkout of the LibKa0s repo **at the tag you are adopting**:

```sh
LIBKA0S=/path/to/LibKa0s          # checked out at the tag, e.g. v1.8.4
MM=/path/to/MultiMeters

rm -rf "$MM/libs/LibKa0s" "$MM/tests/_kit"
cp -r "$LIBKA0S/LibKa0s" "$MM/libs/LibKa0s"
cp -r "$LIBKA0S/testkit"  "$MM/tests/_kit"
```

**2. Move the provenance line in `CLAUDE.md`** — near the end of the file, with the
`LibKa0s icons:` and `LibKa0s forever:` lines under it:

```
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.8.3 (MIT).
```

`tests/test_vendor_sync.lua` **reads that line and uses it as the input to the check.** It diffs
`libs/LibKa0s/` and `tests/_kit/` against what the LibKa0s repo published **at that tag**, not
against its working tree — LibKa0s can be several commits and a pile of uncommitted work ahead of
anything it has tagged, and diffing against the tree would redden this suite for upstream progress
this addon has not adopted. The natural "fix" for that red is to vendor uncommitted work, shipping
bytes that exist at no ref anybody can check out.

So a provenance line and a payload that disagree is precisely the drift the gate exists to catch,
which is why bumping one without the other fails the suite. **Bump the line and the bytes in the same
commit.**

**3. Check the load list.** `tests/run.lua` derives `LIB_FILES` from `libs/LibKa0s/LibKa0s.xml` and
then asserts the 37 expected files are present by name (its `EXPECTED` list; a re-vendor that peels a
new file off a shell the addon reaches adds it there, in `LibKa0s.xml` order):

```
Core.lua  DebugLog.lua  Slash.lua  Options.lua  OptionsWidgets.lua  OptionsCompose.lua
OptionsScroll.lua  OptionsFlow.lua  OptionsTabbed.lua  OptionsSkinPickerRows.lua  SkinDefsOthers.lua
SkinOwnerTokens.lua  SimPanelRender.lua  OptionsTabs.lua  OptionsMedia.lua  OptionsRegistry.lua
OptionsCombat.lua  OptionsNav.lua  Launcher.lua  Perf.lua  PerfPanel.lua  SlashParse.lua
PerfSampler.lua  PerfCommands.lua  WidgetsReorder.lua  Lifecycle.lua  Schema.lua  Sim.lua
SimTimeline.lua  SimPanel.lua  CorePixel.lua  SkinPaintHud.lua  SkinAceConfirm.lua  WidgetsDropdown.lua
OptionsComposeMaster.lua  WidgetsSaveBox.lua  OptionsSaveBox.lua
```

That assertion is not decoration. A short load list does not raise — it leaves the dependent major
unregistered, the host's setup file falls back to its degradation stub, and the suite happily
measures the stub: green, and testing nothing (`testing-§9`). This addon has **five** seams that
degrade that way — `core/CoreSetup.lua`, `core/PerfSetup.lua`, `core/DebugLogSetup.lua`,
`settings/Slash.lua`, `settings/OptionsSetup.lua`.

**4. Line endings.** The repo pins CRLF via `.gitattributes`, and `tests/_kit/run-automated-tests.sh`
**must stay LF** — a `#!/usr/bin/env bash` line followed by CRLF makes the kernel look for an
interpreter literally named `bash\r`. The carve-out is `*.sh text eol=lf`. Note that
`vendor_sync.lua` normalizes line endings and **only** line endings: a vendored copy differing from
the blob only in CR passes, and one differing by a single content byte fails.

**5. `lua tests/run.lua`**, then update `DEPENDENCIES.md` if the toolchain moved.

---

## Run the green gate

Three commands, all must be clean, before every commit:

```sh
lua tests/run.lua                                   # exits non-zero on any failure
lua tests/run.lua --jobs auto                       # sharded; every suite must stand on its own
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # must be 0 warnings / 0 errors
```

`luacheck` loads no kit, so it goes through the bounded runner (`testing-§15`). The `--jobs auto`
line catches a suite that leans on state an earlier one left behind; `docs/testing.md`'s *Suite order
and `--jobs`* says how sharding splits `SUITES` and how to run one suite alone with `--shard I/N`.

If `lua` is not 5.1 on your box, use `lua5.1` explicitly. **Lua 5.1 exactly** is a requirement, not
a preference: `tests/_kit/loader.lua` sandboxes each source file with `setfenv`, which was removed in
5.2.

Useful variants:

```sh
lua tests/run.lua --list     # emit docs/test-cases.md's body; exit 0
lua tests/perf.lua           # the offline scenario runner — NOT part of the gate
```

`tests/perf.lua` is deliberately outside the gate. It asserts the **deterministic** half — how many
`C_DamageMeter` reads a refresh makes, how many refreshes a burst of events produces, how many
unit-API walks a roster change costs, how many bytes a dormant perf bracket allocates. It asserts no
wall-clock threshold, ever: those vary with the machine and the CPU governor, and a gate that flakes
is a gate everyone learns to bypass. Its timings are for orientation only — read them as ratios
between scenarios inside one run, never as absolute numbers across machines.

The one scenario worth knowing by name is `refresh20x7`, which asserts that **one refresh makes
exactly one `Provider.GetColumn` call per enabled column**. It used to make two —
`modules/Window.lua` re-entered the provider for each column's group total so the cells could divide
by it, while `modules/Aggregator.lua` already held both operands and already divided. That was a
doubling of the addon's entire session-read cost on its hot path, and it was invisible because
nothing counted.

---

## Produce an automated-test bundle

```sh
tests/_kit/run-automated-tests.sh                             # all four suites, writes a bundle
tests/_kit/run-automated-tests.sh --suite lint --suite tests  # a subset
tests/_kit/run-automated-tests.sh --no-bundle                 # print only, write nothing
```

Four suites — **lint**, **tests**, **perf**, **complexity** — recorded as one frozen bundle under
`docs/automated-tests/<YYYYMMDD-HHMMSS>/`, then rolled into `docs/automated-tests/RESULTS.md`. Write
the `ANALYSIS.md` alongside it; the `/dev-copilot:wow-automated-tests` command drives the whole flow and
fetches the living playbook.

Three things about the runner are load-bearing:

- **`lint` and `tests` gate; `perf` and `complexity` do not.** They are measured, recorded and
  diffed, never used to fail the run. A wall-clock or complexity threshold that fails a run teaches
  everyone to reach for `--no-verify`, after which the gate protects nothing and the habit remains
  (`performance-§9`/`§10`).
- **A missing tool is a skip, and is recorded as one** — so a green run that actually measured
  nothing cannot read as a green run that measured everything. Install `lizard` via **pipx**, not
  pip: Ubuntu 24.04 marks its Python `EXTERNALLY-MANAGED` (PEP 668).
- **The bundle is written to whatever `.gitattributes` declares**, read per path at the end of the
  run. Everything the runner writes goes down a plain shell redirect, which bypasses git's filters
  entirely.

A release bundle is gated harder: `/dev-copilot:bump-version` runs all four first and refuses to bump
anything unless lint, tests, perf and complexity all pass with **zero functions above CCN 15**.
