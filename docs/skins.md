# Skins

> Ka0s Multi Meters. Part of the doc set mapped in
> [ARCHITECTURE.md](ARCHITECTURE.md#documentation-map). Moved out of the hub on 2026-12-08 to keep
> the hub a hub (`documentation-§3`); the hub's `## Skins` keeps a summary and a link back here.

Ka0s Multi Meters wears a LibKa0s skin (skinning-§1 to §7), adopted in the 2026-10-29 skinning rollout
(Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items MM-01 to MM-04; the calls are its
`DECISIONS.md`, cross-cutting X1 to X13 and the MultiMeters section's D1 to D16).

- **The seam.** `core/SkinSetup.lua` registers the owner `"MultiMeters"` (the folder name) at file load
  with its read and write seams (`NS.SkinChoice`, `NS.WriteSkinChoice`, both through the schema seam)
  and its twelve owner tokens (`NS.SKIN_TOKENS`: `mm.rowHover`, `mm.rowStripe`, `mm.tipHint`, `mm.dim`,
  `mm.testWord`, `mm.simWord`, `mm.warn`, `mm.tipBarBg`, `mm.hudShadow`, `mm.skinStripe`, `mm.skinSelfEdge`,
  `mm.barNeutral`), each holding the exact pixel Ka0s Default drew before and following the
  nearest library role token under every other skin (X1, X2, X12). It publishes `NS.Skin` (the owner's
  facade) and the call-site helpers `NS.SkinColor`, `NS.SkinEscape`, `NS.SkinWindowLooks`, `NS.SkinMediaKey`,
  `NS.SkinPaintAce` and `NS.SkinPaintAceTree`. Its degraded arm answers every facade name, its colors
  from `NS.SKIN_FALLBACK`, a host copy of the Ka0s Default values `tests/test_skinsetup.lua` holds to
  the library's.
- **The choice** is eight addon-wide profile keys under `skin` (`source`, `skin`, the Scope's
  `ignorePanel` and `ignoreFonts`, the overrides `font` and `texture`, the Font outline `outline`, and `pickerSeen`), skip-render
  rows in `settings/Schema_Skin.lua` written only through `NS.SetByPath` ([schema.md](schema.md)). A new
  profile's skin is `NS.DEFAULT_SKIN`, `Skin:DefaultSkin()` read once at file load (skinning-§2: Ka0s
  Default on Retail, `ka0s` without the library), and so is the read before the store exists. The
  library's Skin tab (key `Appearance`, `O.AppearanceTab`) draws every one but `pickerSeen` on the General page,
  after Statistic colors and before Keybindings ([settings-panel.md](settings-panel.md)).
- **Repaint flow.** `NS.ApplySkinChoice` runs right after `NS:InitDB` and on every profile event
  (`core/Database.lua`'s rebuild), applying the stored Scope, overrides and Font outline with the stored skin, and
  from each Skin tab row with only its own half. `Skin:SetChoice` repaints every frame recorded for
  this owner and then fires `NS.Skin.OnLooksChanged`, whose one listener, `WindowManager:Reskin`,
  re-runs `ApplyConfig` on every live window, so the chrome's `skin` colors are resolved again (into
  the window's `skinLooks`), `ApplyBorder` re-runs after the Shell's repaint, the player's own edge,
  fill and header are laid over the new skin where a mode says Custom or Class, and the HUD media
  resolve again.
- **The meter window** paints through `S.Shell` with no top bar (`modules/Window_Frame.lua`), and its chrome
  follows the skin (item MM-A1, the owner's ruling R-3, which overrules X4 for this window: the
  inventory's D1, D3, D4 and D16). Five color modes carry `skin` beside `class` and `custom` and ship on
  it: the fill (`frame.backdropColorMode`, `win.bg`); the edge (`frame.borderColorMode`, the skin's
  whole edge, which the Shell draws on its edge holder in `win.borderStyle`, `win.borderSize`,
  `win.border` and `win.inner`); the title and session line (`header.colorMode`, `title.text`); and
  the header controls at rest and under the pointer (`frame.controlColorMode`, `icon.tint`;
  `frame.controlHoverColorMode`, `text.link` since smoke round 1's SR-MM, `btn.hover` before it;
  the close takes `close.rest`, which follows `icon.tint`, and `close.hot`). Every control carries a
  one-line tooltip above it (`LibKa0s-Tooltip-1.0`'s `AttachTitleTip`, in `gtip.title`; the settings mark's is `W.HeaderButtons`' own). The meter window's title bar reads, left to right, its extras · settings · close (standalone-windows, *Title-bar controls*, AD-86-MM), its seven marks built by `LibKa0s-Widgets-1.0`'s `HeaderButtons`, the settings mark opening this addon's settings. The Export modal is a companion of the meter window that opened it (standard v2.119.0, *Settings is on every window but a companion*; FB-MM-01): it opens only from that window's export mark or `/mm export`, exports that window's segment and keeps no position, so `HeaderButtons` builds it with `companion = true` and it carries the close alone, as does the library's copy window it opens (WidgetsCopyWindow 7); the meter strip keeps its own placement and player options (*Documented deviations*). The Insights window is not a companion, because it stays open when its meter window hides (MM-A-48), so it carries settings · close. This addon builds no `DragHandle`, so no drag-strip settings mark is owed. The title bar background has a companion instead,
  `header.bgColorFromSkin` (`title.bg`, clear for a skin with no title band). The v21 step put every
  stored window on all six once. Under `class` or `custom` the Shell draws no edge and `ApplyBorder`
  lays the player's LSM edge and fill over it, tinting Core's inner rule from `win.inner`; the stored
  colors are never rewritten, so a mode set back to Custom draws them again. Under Ka0s Default the
  window now wears Ka0s Default's `win.*` fill and edge and its `title.bg` band, which the owner
  accepted. Without the library (`NS.SKIN_LIVE` false) a `skin` mode falls back to its swatch and the
  edge to the player's, the pre-skin look. The Shell is called with `noTopBar`: the title bar is this
  window's own band (`headerBand`, filled by the strip `headerBG`), because its height is the player's
  Padding and Header height and its color can be the player's swatch. Since R5-MM1 (Ka0sAddonsCommonTasks
  `docs/2026-11-03-SMOKE_ROUND5/`, the owner's item 2) it is laid like LootHistory's bar: flush inside
  the edge at the edge's own inset (S.Shell's rule, a flat edge's `win.borderSize` else 1, under the
  skin's edge; the player's edge size under theirs), `TitleBandHeight()` high (30 shipped), in the
  skin's title gradient (`title.bgTop` to `title.bgBottom`) while the companion is on and flat for a
  flat skin or the swatch. Every header child is anchored by its middle to the band at y 0 (R5-WIN),
  and a collapsed window is the band plus its two edges. The HUD's colors and shadows follow through their own companions (below). The notice, the
  empty state, the session line's dim notes (`mm.dim`) and the TEST MODE and SIM title words of a load without the Widgets library (`mm.testWord`, `mm.simWord`) read
  tokens, and both mode strips are handed the owner, as is each window's fold, whose marker (a minimized
  window's TEST MODE or SIM word, FF-3) wears the skin's `strip.test` / `strip.sim`. The rows' hover wash (`mm.rowHover`), their
  alternating stripe (`mm.rowStripe`), the self edge (`text.accent`) and a classless name
  (`text.highlight`) follow the skin too, each Ka0s Default's old pixel, except the hover wash and
  the stripe: AD-82-MM raised them to white .15 and .08 (were .10 and .05) to clear LibKa0s#82 and
  #84's row floors in CIE L* (a stripe 6 off the window, a hover 12 off it and 3 off a striped row),
  which `tests/test_skinsetup.lua` holds on Ka0s Default's window. With both settings off a skin
  still draws its stripe and edge through `rows.alternatingBackgroundFromSkin` and
  `rows.highlightSelfFromSkin` (`mm.skinStripe`, `mm.skinSelfEdge`), which are clear under Ka0s Default. `RefreshUpvalues` resolves
  them, the chrome's five `skin` colors and the session line's two escapes, once into the window's `skinLooks`
  (`NS.SkinWindowLooks`), so no row and no refresh pass reads a token (R2).
- **The HUD** (skinning-§6; X4 reversed by the owner's rulings of 2026-11-01, FS-MM-FLIP). The face,
  bar texture, border style and thickness, the HUD text, label and border colors, the tooltip bar's
  backdrop and the four text shadows follow the skin, each through a companion read behind any class
  or per-statistic mode. Every string takes `S.HudFont` through `NS.SkinHudFont`, since a 12.0.7 client
  draws no shadow set on a FontString; shared GameTooltip lines take it too, and `restoreFonts` puts
  `GameTooltipText` back. `mm.hudShadow` and `mm.tipBarBg` keep this addon's pixels under Ka0s Default.
  `S.BarGloss` draws gloss on cell and tooltip bars (A3): it reads no value or color off a bar, so it
  is safe on a cell holding a secret, where `S.BarTexture` is not. Each HUD media picker has the composer's "Use the skin's ..." companion beside it
  (`<key>FromSkin`: `columnHeader`, `text`, `tooltip` `.fontFromSkin` follow `hud.font`, `header.fontFromSkin` `font.title`;
  `bars.textureFromSkin` and `tooltip.barTextureFromSkin` follow `bar.texture`;
  `bars.borderStyleFromSkin` and `tooltip.barBorderStyleFromSkin` follow `bar.borderStyle`), default
  on for every new window (X3), and the Quick style tab carries a meta pair that broadcasts them
  (D11). `NS.SkinMediaKey` resolves through `S.Resolve` on `ApplyConfig` and on a tooltip's build,
  never on the refresh path, and never through `S.BarTexture`, which reads a StatusBar back (D6;
  a cell holds a secret value). The stored pick is never rewritten. The schema's v20 step put every
  stored window's companions on once through `Skin.ResetToSkin` (owner ruling O2), so under Ka0s
  Default the HUD draws Ka0s Prototype (Oxanium SemiBold until LibKa0s v1.82.0) and the Ka0s Default bar where it drew Friz Quadrata
  and Blizzard Raid Bar (X5); every other skin draws its own HUD face (LibKa0s v1.81.0). The v20 step
  names the companions themselves, so `ResetToSkin` (Skin minor 8) sets an absent one with no seeding.
  **Ignore fonts covers the HUD:** while the owner ignores fonts, `S.Resolve` answers the stored pick
  for `hud.font` whatever the companion says, so every face above draws each window's own pick, live
  through `OnLooksChanged`; a nil answer falls back to the stored pick in `NS.SkinMediaKey`. Textures
  and borders are not fonts and keep following.
- **Font flags and HUD sizes** (LibKa0s v1.82.0, rulings D-07 and D-09). Every font setting is the
  minimum set (size, color with a class option, flags, shadow), and each flags row leads with From
  skin (`"@skin"`), the default, which `NS.SkinFontFlags` draws through `S.FontFlags` and the Skin
  tab's Font outline (`skin.outline`); a picked flag wins. The schema's v22 step moved every stored
  flag still at its old default onto From skin, once. While a face follows the skin, its size draws
  at `S.HudFontSize` (`NS.SkinHudFontSize`, the skin's HUD scale; the name column's width follows the
  drawn size); its own face and Ignore fonts draw the stored size, which is never rewritten.
- **The tooltips.** GameTooltip's frame stays Blizzard's (skinning-§7); the lines this addon writes
  take `gtip.title`, `gtip.value` and `mm.tipHint` (X8), and the tooltip's bars, borders and face
  follow the HUD companions above. `modules/Tooltip.lua` still sets the font on the GameTooltip lines
  it writes and restores Blizzard's object on teardown (D10). Class and statistic colors stay theirs.
- **The export modal** is `LibKa0s-Export-1.0`'s window since FU-MM-EXPORT (LibKa0s#163): it wears the
  owner's Shell and `S.Header` (the library's chrome), this addon's `S.Button` on its two buttons
  (`makeButton`), `S.Inset`, `S.Text` and `S.EditBox` on its whisper row, and its status line in
  `mm.warn` (`statusRole`); its copy window and dropdowns take the owner. Under Ka0s Default it gains a title band and its
  buttons' fill, edge, icon and disabled gray move slightly (D8), and its strings, like the empty
  state's two lines (`S.Text`), draw Ka0s Default's own face (Ka0s Prototype since LibKa0s v1.82.0, Oxanium before it) where they drew Friz Quadrata:
  v1.79.0's Ka0s Default reaching every surface the skin paints, kept unless **Ignore fonts** is
  ticked ([SKIN-2](smoke-tests.md)).
- **The settings pages** follow the owner through the library unless **Ignore settings panel** is on
  (the shipped default). The AceGUI widgets this addon acquires itself (the Windows page's action
  dropdown and window-name box, the Columns list's one slot, the Profiles page's
  AceConfigDialog tree) are painted through `NS.SkinPaintAce` / `NS.SkinPaintAceTree`. The rule under
  the last shown column is the row's own 1 px texture, colored `NS.SkinPanelColor('divider')` on every
  bind (`settings/ColumnBlocks.lua`). The Columns
  editor's reorder list (`W.ReorderPool`, its rows, drop line, carried copy and drag handle) is panel-scoped
  by the library (WidgetsReorderPool 1, LibKa0s#161), and the three colors this addon paints there itself (the
  block labels, the carried copy's text, the glyph's tooltip line) read `NS.SkinPanelColor`, which
  answers the stock pixel while `Skin:GetIgnore` says the panel is ignored (the skin library
  follow-ups' D-03), so the page never mixes two looks.
- **The first-run picker** (owner ruling O3). `NS.MaybeShowSkinPicker` shows the library's
  `O.SkinPicker` two seconds after a login or reload, and after every profile event, while the
  profile's `skin.pickerSeen` is false and the addon stands up; a start in combat is held for the
  `PLAYER_REGEN_ENABLED` edge `core/MultiMeters.lua` already receives. A pick previews; Apply, the
  gear and Apply to all save through `NS.WriteSkinChoice`, which is what gives it the Skin tab's Font, Texture, Font outline and Scope rows (LibKa0s v1.83.0; a preview left unapplied is put back on close); the player's close sets `pickerSeen`, and
  `NS.HideSkinPicker` (the stand-down, a profile event) takes it down without setting it. Its preview
  is test mode (`spec.preview`, LibKa0s OptionsSkinPicker 11, R6-PV): shown with no meter window on
  screen, the picker puts the windows in test mode; the eye toggles it; every close (Apply, Apply to
  all, the gear, the close mark, Escape, `NS.HideSkinPicker`) puts back the state it opened on. Each
  enter and exit is `WindowManager:SetTestMode`, the switch `/mm test`, the General page's Test mode
  box and the launcher share, so its combat and simulation refusals hold and the box follows; the
  exit passes `keepShown = false`, so the windows go back where the visibility rules put them, and a
  window `/mm toggle` had closed is closed again. The library titles it "Choose a skin" and puts the owner label,
  "Ka0s Multi Meters", on its own line above the dropdown (OptionsSkinPicker minor 2). The reserved `/mm skin` verb opens the same window whatever `pickerSeen` says (`NS.RunSkinVerb`, `O.SkinVerb`).
- **The EllesmereUI provider** is the library's (`SkinEUI.lua`), chosen by `skin.source = "eui"`; when
  its gate fails the addon wears its Ka0s skin and the Skin tab names the condition.
- **What stays.** Chat output (X7), inline help markup (X9), StaticPopups, the class and spell art,
  the statistic palette (D14) and the diagnostics report's escapes (D15).

In-client checks: [smoke-tests.md](smoke-tests.md) SKIN-1 to SKIN-24, SKIN-50 to SKIN-52, INSTALL-15 and DEGRADED-11.
