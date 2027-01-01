# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_loadorder.lua (10)

- loadorder: every file the TOC names exists on disk
- loadorder: AceGUI-3.0 loads before AceConfig-3.0
- loadorder: every shipped .lua on disk is named by the TOC
- loadorder: the TOC declares no duplicate file line
- loadorder: no file captures an NS symbol a later file publishes
- loadorder: locales/ loads ahead of every file that captures NS.L
- loadorder: the LibKa0s seams load in the order their headers pin
- loadorder: core/MultiMeters.lua loads after every core/ setup file
- loadorder: the file-scope readers of CoreSetup, EnvSetup and OptionsSetup load after them
- loadorder: each load-bearing seam line carries a LOAD-BEARING comment at the line

### test_clients.lua (4)

- clients: the TOC carries one interface number and both Retail gating lines
- clients: the README says Retail only and why, with no port-pending wording
- clients: docs/ARCHITECTURE.md records the reason and files Clients as Retail
- clients: no shipped file reads the Forever client

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_complexity_register.lua (4)

- complexityregister: the stated folder tally matches the table under it
- complexityregister: every row points at a file that still exists
- complexityregister: no function is entered twice
- complexityregister: every disposition can be followed

### test_deviation_register.lua (1)

- every deviation id the register cites is assigned by a bundle in docs/audits/

### test_texture_paths.lua (6)

- texturepaths: every hard-coded path in authored source is named in the texture-paths.md census
- texturepaths: no census row outlives the path it records
- texturepaths: every census row carries a disposition that can be followed
- texturepaths: the deviation register carries the row the ColumnBlocks sites point at
- texturepaths: the register row's ColumnBlocks citation names the lines the pair is on
- texturepaths: the register carries a library-stack-§8 row for the Tooltip decline

### test_docmap.lua (1)

- doc map: every Tier 2 row agrees with what docs/ holds

### test_doc_structure.lua (6)

- docs/ARCHITECTURE.md carries the ten sections documentation-§3 names
- every mandated hub section that has a topic doc has spilled into it
- every anchor pointing into docs/ARCHITECTURE.md resolves to a heading
- the player-facing history has the ONE home documentation-§1 allows, and no second
- README.md's top-level sections are the ones documentation-§1 names, in its order
- the hub's file count matches git ls-files

### test_lintconfig.lua (4)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lintconfig: no source file carries a bare inline luacheck ignore

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_constants.lua (25)

- Constants: NS.Const and NS.Constants are the same table
- Constants: the chat prefix is the cyan [MM] tag and closes its color code
- Constants: the notice gray is a bare color opener with no closer
- Constants: the monospace font comes from the LibKa0s payload
- Constants: the font it names exists in the vendored payload
- Constants: the LSM font key is a name, not the path
- Constants: every STATS row is fully populated and correctly typed
- Constants: no two STATS rows share a key or an enum value
- Constants: STAT_BY_KEY holds exactly the catalog, by identity
- Constants: EnemyDamageTaken is READABLE but is NOT a column
- Constants: READABLE_STAT_BY_KEY is a superset of STAT_BY_KEY
- Constants: each stat key is the name of the enum value it carries
- Constants: DEFAULT_STAT_KEYS is derived from defaultEnabled, in catalog order
- Constants: the six default columns are the design's six
- Constants: only the two rate stats carry isRate
- Constants: every stat label and short label has an enUS entry
- Constants: the resolved enums match the client's when it has them
- Constants: the hardcoded fallbacks equal the live enum values
- Constants: Dps and Hps are deliberately absent from STAT_TYPE
- Constants: every bus message is uniquely named under the addon's prefix
- Constants: every wire string is Ka0s_MultiMeters_<PascalCase>
- Constants: the bus catalog is strict, so a mistyped key fails at the call site
- Constants: every declared bus message is sent somewhere in the addon
- Constants: the throttle window is a real range around the shipped default
- Constants: the row cap covers a full raid and the pool step covers a party

### test_secrets.lua (42)

- Secrets: core/Secrets.lua is the only file that names a detection API
- Secrets: IsRestricted tracks the client's restriction state
- Secrets: IsRestricted answers a plain boolean, never the API's raw return
- Secrets: with no C_RestrictedActions, IsRestricted falls back to combat lockdown
- Secrets: with neither API nor lockdown, IsRestricted is false rather than an error
- Secrets: a raising IsAddOnRestrictionActive degrades instead of propagating
- Secrets: GetRestrictionState forwards the raw state, including Activating
- Secrets: GetRestrictionState answers nil — not a state — when the API is absent
- Secrets: STATE republishes the client's enum, and falls back to the documented literals
- Secrets: IsSecret is true for a secret and false for every plain value
- Secrets: IsSecret answers a boolean, not the client's raw return
- Secrets: CanAccess permits plain values and refuses an inaccessible secret
- Secrets: CanAccess permits a secret during the Activating edge
- Secrets: CanCompare refuses a secret and permits a plain value
- Secrets: CanCompare2 refuses when EITHER operand is secret
- Secrets: IsSafeKey refuses a secret even when this context may READ it
- Secrets: no inspector ever compares or measures the value it is handed
- Secrets: IsSecretTable distinguishes a secret table from a table of secrets
- Secrets: CanAccessTable refuses everything that is not a table
- Secrets: CanAccessTable refuses a secret table under enforcement
- SafeIterate: walks an ordinary array in order and reports how many it visited
- SafeIterate: stops at the first nil rather than running to the limit
- SafeIterate: never applies the length operator to the table
- SafeIterate: a secret table is refused before it is ever indexed
- SafeIterate: hands secret VALUES to the callback untouched
- SafeIterate: a callback returning false stops the walk
- SafeIterate: a callback returning nil does NOT stop the walk
- SafeIterate: bad arguments are refused rather than raising
- SafeIterate: an unbounded array stops at the hard ceiling
- SafeCount: counts an ordinary array and stops at the first nil
- SafeCount: never applies the length operator
- SafeCount: answers nil — not 0 — when the count is not obtainable
- SafeCount: counts a table of secret values without touching one
- SafeCount and SafeIterate agree on the same array
- Secrets degraded: with no detection APIs, nothing is secret and everything compares
- Secrets degraded: SafeIterate and SafeCount are ordinary array walks
- Secrets degraded: canaccessvalue alone missing still refuses a known secret
- Secrets degraded: canaccesstable alone missing still refuses a secret table
- Secrets: PlainTruth answers a plain boolean for every plain value
- Secrets: PlainTruth reads an inaccessible secret as false without testing it
- Secrets: no file outside core/Secrets.lua defines its own plainTruth
- Secrets: the Provider's field probes truth-test a secret isLocalPlayer through PlainTruth

### test_compat.lua (45)

- Compat: GetSpellInfo flattens C_Spell's struct to the old multi-return
- Compat: GetSpellInfo answers nil for an unknown spell rather than raising
- Compat: GetSpellInfo and GetSpellTexture fall back to the bare globals
- Compat: the spell shims answer nil with no API at all
- Compat: the spec shims prefer C_SpecializationInfo and fall back to the globals
- Compat: the spec shims answer nil with no API at all
- Compat: the moved readers answer the same values in the same count
- Secrets: IsSecret, CanAccess and IsSafeKey answer the same table as before the move
- Compat: with the library loaded, each wired member IS LibKa0s-Compat-1.0's
- Compat degraded: the four readers answer the absent table, one nil each
- Compat degraded: the three guards answer what the live library answers
- Compat: IsDamageMeterAvailable forwards Blizzard's own failure reason verbatim
- Compat: with no C_DamageMeter, IsDamageMeterAvailable is false and the addon still loads
- Compat: every session shim answers nil with no C_DamageMeter
- Compat: GetAvailableCombatSessions answers an EMPTY TABLE, never nil
- Compat: ResetAllCombatSessions reports whether the call was actually made
- Compat: a half-present C_DamageMeter degrades per function
- Compat: every meter shim survives a fully secret session
- Compat: the join key comes back SECRET under the restriction
- Compat: the optional source arguments are forwarded, never defaulted
- Compat: CreateNumericRuleFormatter does NOT abbreviate on its own
- Compat: CreateAbbreviatedNumberFormatter is the one that abbreviates
- Compat: the client's default breakpoints are reachable as a fallback
- Compat: CreateNumericRuleFormatter answers nil rather than a Lua lookalike
- Compat: no file in this addon divides a meter value
- Compat: the recap shims answer safely on a client with no C_DeathRecap
- Compat: a namespace present but missing one member does not take the rest down
- Compat: a recap call that raises is a nil answer, not a raise
- Compat: HasRecapEvents is a PLAIN boolean, whatever the client returns
- Compat: the recap shims never inspect what they carry
- Compat.HasDeathRecap keys on the EVENTS, not on the namespace
- Compat.IsInDelve answers on any ONE rung of the ladder
- Compat.IsInDelve is false in an ordinary scenario
- Compat.IsInDelve is false on a client with none of the delve APIs
- Compat.IsSkyriding reads glide CAPABILITY, not altitude
- Compat.IsSkyriding is a PLAIN boolean, and false with no C_PlayerInfo
- Compat.IsInHousing follows C_Housing, and is false without it
- Compat.BarInterpolation answers the client's ease-out, and nil below 12.0 (#23)
- Compat.ChatSender prefers C_ChatInfo, falls back to the global, and is nil with neither
- Compat: a delve namespace present but missing its member does not raise
- Compat: the unit reads answer the mock's group
- Compat: the group, instance and combat reads answer the mock's knobs
- Compat: OpenDeathRecap calls the client's recap UI and answers true
- Compat: every world read answers its absent value when the global is gone
- Compat: the simulator's world reads are named nowhere but core/Compat.lua

### test_state.lua (17)

- State: every flag starts at its shipped default on a fresh load
- State: no state flag leaks into the profile defaults tree
- State: the SavedVariables globals never carry a state flag after a full load
- State: SetRestricted normalizes to a plain boolean
- State: core/Secrets.lua stays the authority, and State is only its mirror
- State: only core/MultiMeters.lua writes the restriction mirror
- State: SetTestMode flips the flag and publishes TEST_MODE_CHANGED once
- State: SetTestMode no-ops when the flag is already in the requested state
- State: SetTestMode coerces truthy values to a boolean before comparing
- State: SetTestMode is the only sender of TEST_MODE_CHANGED
- State: SetActiveWindow moves the pointer and publishes NOTHING
- State: Cache creates a named sub-table on first use and returns the same one after
- State: two modules' caches are independent
- State: WipeCache empties one cache IN PLACE, keeping the caller's upvalue live
- State: WipeCache with no name empties every cache, still in place
- State: WipeCache on a cache that was never created is a no-op, not an error
- State: loading core/State.lua creates no frame and registers no game event

### test_locale.lua (12)

- Locale: a missing key returns the key itself
- Locale: the fallback never returns nil, for any key shape
- Locale: NS.L is published before any consumer can read it
- Locale: every declared entry is a non-empty string
- Locale: no key is declared twice
- Locale: every translated value carries the same format specifiers as its key
- Locale: every stat label and short label in the catalog is declared
- Locale: every slash verb's help text goes through NS.L and is declared
- Locale: keys are the English strings, not opaque identifiers
- Locale: NS.L is never handed to a LibKa0s descriptor as its `L`
- Locale: the locale file registers no second table over NS.L
- Locale: enUS is the only locale shipped, and it is unconditional

### test_database.lua (28)

- Database: InitDB publishes the live instance under both names
- Database: the profile is the SHARED Default, not a per-character one
- Database: with AceDB absent, InitDB says so and leaves NS.db nil
- Database: a stored false, "" and 0 all survive the window shape merge
- Database: the same false survives a REAL login — SavedVariables to merged profile
- Database: the merge fills every key the stored window is missing
- Database: the merge deep-copies, so no window shares a sub-table with the template
- Database: the three profile callbacks are registered in the method-name form
- Database: each profile event is logged ONCE, in words chosen by the event
- Database: the reset line carries NO row count -- never the rows the profile stores
- Database: the reset line is logged AFTER the rebuild, not before it
- Database: a reset whose rebuild raises is logged once, marked, and re-raised
- Database: a stored columns array is left exactly as the user ordered it
- Database: an ABSENT columns array becomes an empty array, never nil
- Database: EnsureWindowShape is idempotent
- Database: EnsureWindowShape refuses a non-table without raising
- Database: GetWindows answers an empty table before the database is up
- Database: a fresh profile is seeded with exactly one window
- Database: the seed window is NOT an AceDB default, so a deleted last window stays deleted
- Database: FindWindow answers the window and its index, and nil for anything else
- Database: window ids are monotonic and never reused
- Database: NextWindowId answers 1 with no database rather than raising
- Database: a stored window with no id is given one rather than dropped
- Database: a profile swap publishes PROFILE_CHANGED exactly once, with the new key
- Database: core/Database.lua is the only sender of PROFILE_CHANGED
- Database: a profile swap clears the session state derived from the old profile
- Database: the profile a swap lands on is migrated and normalized before anything reads it
- Database: a profile RESET re-seeds rather than leaving an empty registry

### test_database_migrations.lua (52)

- Database: RunMigrations stamps and holds the current schema version
- Database: the schema version is account-wide, not per-profile
- Database: a version ahead of any registered step is walked forward, not spun on
- Database v1: a v1 account walks all the way to the catalog shape
- Database v2: the frame is widened to hold the new grid
- Database v2: a frame that already fits the grid is left alone
- Database v2: a frame already wider than the grid is left alone
- Database: EVERY saved profile is walked, not just the active one
- Database v2: the step is idempotent and survives a malformed window
- Database: RunMigrations with no database is a no-op, not an error
- Database: RunMigrations normalizes every window whatever the version claims
- Database v3: ANY of the three old icon flags means the icon stays on
- Database v3: all three off stays off
- Database v3: the three dead keys are REMOVED, not left to rot
- Database v4: a stored AUTO channel folds to SELF, in EVERY profile
- Database v4: every other channel is left exactly as the player set it
- Database v4: a profile with no export block at all survives the step
- Database v5: the FIRST window's values are the ones lifted
- Database v5: the per-window keys are REMOVED from EVERY window
- Database v5: the window's value beats whatever sits at the profile address
- Database v5: a profile whose windows never carried the keys survives
- Database v6: the two dead row-background keys are pruned from every window
- Database v7: a class-color boolean becomes a color mode, on every surface
- Database v7: a window that never set one is left to the shipped default
- Database v8: the four redundant header keys are pruned from every window
- Database v8: a typed header title becomes the window's NAME, not nothing
- Database v8: a window that was named itself keeps its own name
- Database v9: the title bar's background mode is pruned, the column strip's is kept
- Database v10: a stored cursor anchor becomes TOP, and other anchors are left alone
- Database: v12 -> v13 prunes the old title-bar toggle, and the bar ends shown
- Database: v12 -> v13 leaves a window that never stored the toggle alone
- Database: v12 -> v13 turns the control class-color flags into modes
- Database v2: the widening uses the window's OWN padding, not the template's
- Database v2: a frame with no numeric width is given one, and every window gets its own
- Database v5: a stored false and a stored 0 are lifted, not read as unset
- Database v5: only the key the window actually carried is lifted
- Database v5: only the FIRST window is consulted, even when it carries neither key
- Database v5: a first window whose data block is not a table lifts nothing
- Database v5: EVERY profile lifts from its OWN first window
- Database: v12 -> v13 keeps the rest of an existing header block
- Database: v12 -> v13 overwrites a control color mode that was already there
- Database: v12 -> v13 maps each control flag on its own
- Database: v12 -> v13 leaves a window with no frame block at all alone
- Database: v12 -> v13 walks every saved profile, not just the active one
- Database: v13 -> v14 turns a stored master lock into every window's own lock
- Database: v13 -> v14 clears an unticked master lock and leaves the windows alone
- Database: v13 -> v14 walks every saved profile, not just the active one
- Database: v13 -> v14 survives a profile with no master block and a junk window
- Database: v23 -> v24 turns a stored window's title alignment off the skin, once
- Database: v25 -> v26 prunes the title bar divider's four keys from every stored window
- Database: v26 -> v27 moves every stored tooltip anchor to BESIDE, in every profile
- Database: v29 -> v30 prunes Show title bar, so a stored off comes back shown, in every profile

### test_migrations.lua (17)

- migrations: the defaults declare schemaVersion 0, never the current version
- migrations: a fresh install runs every step and lands on the default profile
- migrations: a step that raises leaves the stamp at its from value
- migrations: the stamp is stored raw and survives AceDB's logout strip
- migrations: a legacy unstamped account migrates every stored profile
- migrations: v16 moves both minimize keys onto the US spelling in every window of every profile
- migrations: the v16 step run twice is a no-op, and never overwrites a US key
- migrations: a fresh install stores frame.minimized and no British key
- migrations: v17 moves every window still on the old shipped header onto the DPS Race match
- migrations: v17 leaves every value a player chose for themselves
- migrations: the v17 step run twice is a no-op, and survives a junk window
- migrations: v18 moves every window still on the 18px header onto the 30px bar
- migrations: v18 leaves a header height a player chose
- migrations: the v18 step run twice is a no-op, and survives a junk window
- migrations: v19 moves every window still on the 220px height to 228, in every profile
- migrations: v19 leaves a frame height a player chose
- migrations: the v19 step run twice is a no-op, and survives a junk window

### test_diagnostics.lua (37)

- Diagnostics: the sections are handed to the LibKa0s helper, not run by hand
- Diagnostics: the report carries both markers with the addon's brand
- Diagnostics: the report is plain text, with no color escapes left in it
- Diagnostics: the report prints exactly one chat line, with its count
- Diagnostics: with LibKa0s absent both forms print the placeholder and nothing else
- Diagnostics: every section appears
- Diagnostics: the rejected event names are printed, or `none`
- Diagnostics: it reports what the CLIENT has, not what the addon wants
- Diagnostics: a number that misses the ladder is FLAGGED, not just printed
- Diagnostics: one broken section cannot take the report down
- Diagnostics: it never renders a meter value
- Diagnostics: one visibility line per window, from the debug pass's last answer
- Diagnostics: with no window it says so rather than erroring
- Diagnostics: the header probe names the rung each control drew and what it drew
- Diagnostics: the header probe prints no setting the migrations deleted
- Diagnostics: the report lands in the debug console, not in chat
- Diagnostics: the console is OPENED, so the report is not written out of sight
- Diagnostics: a font size read back as 10.000000953674 is not called a failure
- Diagnostics: a font the layout reverted is named as such
- Diagnostics: a walk that never reached a spell does not blame the build
- Diagnostics: the number probes expect what the SHIPPING ladder renders
- Diagnostics: the enemy column's display types are printed, not assumed
- Diagnostics: an enemy column filed under None is described, not called a grid risk
- Diagnostics: the enemies carrying a real player class are counted and named
- Diagnostics: the enemies the grid's unowned gate would admit are counted (issue #56)
- Diagnostics: a readable enemy whose detail is nil gets the detail-nil verdict
- Diagnostics: spells with no combatSpellDetails get the missing-field verdict
- Diagnostics: a walk that reaches casters names them beside the roster
- Diagnostics: an empty enemy column says no enemies and stops
- Diagnostics: a display-type check that could not run says so
- Diagnostics: the provider-order probe reports a RANKED column as ranked
- Diagnostics: the probe NAMES the position where the order breaks
- Diagnostics: the probe REFUSES mid-pull rather than reporting a false all-clear
- Diagnostics: a secret renders as the library's sentinel, on both paths
- Diagnostics: the zero-reader SECRET alias is gone
- Diagnostics: the last-pass line says it is the rule's answer, and names a forced show
- Diagnostics: the last-pass line names no override when General visibility Never hides the window

### test_diagnostics_deathrecap.lua (31)

- Diagnostics: `/mm debug recap` reaches the probe without the debug log
- Diagnostics: the probe lists EVERY death, not just the newest per player
- Diagnostics: it probes a NON-LOCAL id and an OLDER id, not only the newest
- Diagnostics: a SECRET isLocalPlayer fills no slot, whatever type() answers
- Diagnostics: a client with no reader is the answer that RE-SCOPES the issue
- Diagnostics: a reader that refuses an id is reported, not swallowed
- Diagnostics: the probe survives a client that answers nothing at all
- Diagnostics: a secret id is described rather than called
- Diagnostics: the full report names the recap probe's command and leaves its lines out
- Diagnostics: the probe prints the whole namespace surface, unfiltered
- Diagnostics: an absent namespace reads absent, not empty
- Diagnostics: it says WHICH search found each reader
- Diagnostics: with both searches empty the verdict says so CONCLUSIVELY
- Diagnostics: a reader that answers NOTHING is not a green light
- Diagnostics: the verdict names WHICH of the four slots answered
- Diagnostics: a reader found by name is actually CALLED
- Diagnostics: an ARRAY of events is described as one, with its fields
- Diagnostics: an empty array is not mistaken for an answer
- Diagnostics: a slot with no death is not counted as a slot that refused
- Diagnostics: a slot that WAS probed and refused still raises the warning
- Diagnostics: the recap probe reports why a death is dated the way it is
- Diagnostics: the dating header prints the format the window is ACTUALLY set to
- Diagnostics: the formatter is resolved as Numbers first, and asked for both styles by name
- Diagnostics: with NS.Numbers gone the dating falls through to NS.Format
- Diagnostics: with no formatter at all it says so and dates nothing
- Diagnostics: the dating stops at four deaths
- Diagnostics: a secret id costs the row its dating, and still spends one of the four
- Diagnostics: a death the client holds no recap for still gets its row
- Diagnostics: the death is dated off the NEWEST event, which is events[1]
- Diagnostics: the header section covers every control, by walking them
- Diagnostics: a window with no controls says so rather than printing nothing

### test_diagnostics_identity.lua (23)

- Diagnostics: the identity report is published and reachable
- Diagnostics: `/mm debug identity` reaches it without the debug log
- Diagnostics: the identity report prints the last pass's rectangle
- Diagnostics: the identity report prints the rows-per-key histogram
- Diagnostics: the identity report prints the seats of every collided key
- Diagnostics: the identity report asks whether a SECRET GUID resolves
- Diagnostics: the lookup section draws the verdict rather than leaving counts
- Diagnostics: out of combat the lookup section refuses to draw a verdict
- Diagnostics: the identity report audits what the CLIENT annotates secret
- Diagnostics: an un-audited field is named as a CANDIDATE for the key
- Diagnostics: with NO field outside the key, the audit closes the direction
- Diagnostics: with no identity pass measured, the report says so honestly
- Diagnostics: the identity report survives a provider that answers nothing
- Diagnostics: an ABSENT field the addon reads is called out, loudly
- Diagnostics: a rectangle from a pull that has ENDED is marked stale
- Diagnostics: a field on SOME rows reads PARTIAL, and names the local row
- Diagnostics: a candidate with ONE value across the raid is called useless
- Diagnostics: a candidate that DOES vary is called out as worth trying
- Diagnostics: the audit says how many rows it sampled
- Diagnostics: a missing isLocalPlayer is NOT called a degraded key
- The projection carries no factionGroup: the client does not send it and nothing reads it (#48)
- Diagnostics: sourceCreatureID absent on an all-player session reads as EXPECTED (#48)
- Diagnostics: sourceGUID absent on an all-NPC session reads as EXPECTED (#48)

### test_diagnostics_feign.lua (19)

- Diagnostics: the feign report is published and reachable
- Diagnostics: the feign trace records nothing until it is armed
- Diagnostics: an armed trace records the cast and the unit token it arrived under
- Diagnostics: an armed trace records what prune saw and what it decided
- Diagnostics: the entry that simply LEFT THE GROUP says so, instead of going quiet
- Diagnostics: an evicted entry still reads noted or down, never <evicted>
- Diagnostics: arming a trace clears the one before it
- Diagnostics: an empty armed trace is reported as a FINDING, not as a failure
- Diagnostics: the feign report prints the group beside the trace
- Diagnostics: the feign report survives a client with none of the unit APIs
- Diagnostics: a secret GUID costs one field and not the line
- Diagnostics: every roster row carries all six fields, in one fixed order
- Diagnostics: with no group the roster says so instead of printing a bare header
- Diagnostics: a unit read that REFUSES is named, and the row survives it
- Diagnostics: the roster is printed BELOW the entries, on the armed path too
- Diagnostics: a judge row for a GUID no cast line named is counted, not recorded
- Diagnostics: a judge row for a GUID a cast line named is recorded
- Diagnostics: a cast line survives a full ring of judge rows
- Diagnostics: the ring keeps its newest entries and reads them oldest first

### test_diagnostics_runtime.lua (23)

- Diagnostics runtime: the addon's state leads, the probes follow, rejected events close
- Diagnostics runtime: the state section prints the latch, its holds and the schema stamps
- Diagnostics runtime: while disabled the state section names the hold and says stood down
- Diagnostics runtime: the restriction is printed as mirror, authority and raw state
- Diagnostics runtime: profile settings print the three always-rows and only what changed
- Diagnostics runtime: each window is diffed against NS.DefaultWindow, position from config
- Diagnostics runtime: a window's column list diffs as one compact line
- Diagnostics runtime: one inventory line per window, with the ladder's answer
- Diagnostics runtime: the inventory never reads geometry off a window frame
- Diagnostics runtime: the sessions the client holds are listed, and a stale pin names its fallback
- Diagnostics runtime: secret session names and durations print as <secret>, not a failure
- Diagnostics runtime: the aggregator's last render pass is reported per window
- Diagnostics runtime: an export build does not overwrite the window's last render pass
- Diagnostics runtime: roster and cache counts are printed without building the roster
- Diagnostics runtime: the report resets, invalidates, refreshes and dirties nothing
- Diagnostics runtime: while stood down the runtime sections say so instead of printing empty
- Diagnostics runtime: an over-cap report ends in the truncated line, then the end marker
- Diagnostics runtime: under the restriction with secret values no runtime section fails
- Diagnostics runtime: the sim section follows roster and caches and reads idle when idle
- Diagnostics runtime: during a simulation the sim section names the scenario and the step
- Diagnostics runtime: with LibKa0s absent the sim section says so and does not raise
- Diagnostics runtime: a seam with keys that escaped the wrap names each of them
- Diagnostics runtime: the window line labels the rule's answer and prints the effective one

### test_defaults.lua (24)

- Defaults: DefaultWindow stamps the id and the name it is given
- Defaults: DefaultWindow falls back to the template's name
- Defaults: two windows share NO sub-table, at any depth
- Defaults: a window shares NO sub-table with the shipped template
- Defaults: editing one window leaves the other and the template untouched
- Defaults: a new window carries the WHOLE catalog, defaults ticked and first
- Defaults: no column carries a width or a show-bar flag
- Defaults: two windows' column entries are separate tables
- Defaults: the template carries every group the settings pages edit
- Defaults: no template leaf is nil, and no leaf is a function
- Defaults: every stored color is a keyed RGBA table with all four channels
- Defaults: the grid and the header ship the SAME face
- Defaults: the shipped fonts are LSM keys, not paths
- Defaults: the shipped sort column is a stat the window ships enabled
- Defaults: the shipped session type is Overall, which is never empty
- Defaults: the shipped sort mode is `value`, which R2 may fall back from
- Defaults: the shipped position is stored, never read back off a frame
- Defaults: the profile itself is nearly empty — almost everything is per-window
- Defaults: the shipped registry is empty and the id counter starts at 1
- Defaults: the minimap table uses LibDBIcon's own `hide` key, in the GLOBAL store
- Defaults: global carries only what is genuinely account-wide
- Defaults: the remembered roster ships EMPTY and with both of its maps
- Defaults: NS.C aliases the profile defaults rather than copying them
- Defaults: the debug flag is NOT a profile default

### test_coresetup.lua (33)

- CoreSetup: the harness loads the vendored LibKa0s majors, so nothing measures a stub
- CoreSetup: the runner FEEDS the derived library list, and it is not empty
- CoreSetup: the TOC-derived addon list leaks no libs/ entry
- CoreSetup: the suite list and tests/test_*.lua on disk agree in both directions
- CoreSetup: NS.Print and NS.Util.print are the SAME function object
- CoreSetup: the printer survives AceConsole's embed
- CoreSetup: the prefix is re-read on every call, not frozen at load
- CoreSetup: NS.Format renders through the same printer
- CoreSetup: IsConcatSafe rejects a value table.concat would raise on
- CoreSetup: SafeToString renders a secret as the sentinel rather than raising
- CoreSetup: the secret-safe members are the library's own, published by reference
- CoreSetup: the icon crop is the library's, published by reference (skinning-§11)
- CoreSetup: without the library the icon crop degrades to whole art, never a host number
- CoreSetup: NS.SECRET is the library's sentinel, published by reference
- CoreSetup: SafeToString's sentinel IS NS.SECRET on both paths
- CoreSetup: no addon file spells the secret sentinel outside the degraded stub
- CoreSetup: RGBA reads the keyed shape the profile ships
- CoreSetup: RGBA reads the positional shape the options color widget writes
- CoreSetup: a stored ZERO channel survives as zero
- CoreSetup: presence of any of r/g/b makes the keyed shape win for all four
- CoreSetup: channels fall back independently, so a three-element color keeps its alpha
- CoreSetup: RGBA answers the four defaults for a non-table
- CoreSetup: the fallback color reader stands behind the library's
- CoreSetup: NS.MakeResizable is the library's grip on Core 10, by reference
- CoreSetup: a Core below minor 10 yields no grip rather than a grip on the anchor
- CoreSetup: the class color is the LIBRARY's one resolver, not a private copy
- CoreSetup: the classFilename reader is KEPT, because the library has no equivalent
- CoreSetup: the class color degrades to a working reader, not to nothing
- CoreSetup: the window edge comes from the library, never from a private lookalike
- CoreSetup: the close button is the library's, told which addon is asking
- CoreSetup: no addon file restates a Core.SKIN value
- CoreSetup: NS.LIBKA0S_MISSING is set on BOTH paths, not only the degraded one
- CoreSetup: all six seams append to the shared clause rather than re-spelling it

### test_perfsetup.lua (26)

- PerfSetup: NS.Perf is the library instance, with the gate as a plain boolean field
- PerfSetup: the capture ring is a SECOND SavedVariables global, outside the AceDB tree
- PerfSetup: the capture record is stamped from the TOC manifest
- PerfSetup: the manifest is read through NS.Version, never by naming C_AddOns
- PerfSetup: no locale table is handed to the library
- PerfSetup: the descriptor names the FOLDER and leaves the close control to the library
- PerfSetup: every declared bucket is reached by a real bracket in the addon's source
- PerfSetup: every bracket in the addon names a bucket the descriptor declares
- PerfSetup: one UNIT_SPELLCAST_SUCCEEDED records one spellEvent sample
- PerfSetup: one CHAT_MSG_SYSTEM records one systemEvent sample
- PerfSetup: the bucket nesting is declared, so a reader never sums a parent with a child
- PerfSetup: every bracket passes the parent it runs inside, and a top-level one passes none (#47)
- PerfSetup: a capture OBSERVES the tree, and a column read reached two ways is mixed (#47)
- PerfSetup: every instrumented module takes the probe as a file-scope upvalue
- PerfSetup: every bracket is gated, so an unstarted capture costs one boolean read
- PerfSetup: perf output is deliberately NOT gated on the debug flag
- PerfSetup: suspend stops the provider ASKING the meter, not just discarding the answer
- PerfSetup: suspend takes the provider's bus subscriptions down
- PerfSetup: the show decision refuses every window while suspended, above the master enable
- PerfSetup: resume restores from CURRENT state, not from a pre-suspend snapshot
- PerfSetup: suspend and resume are idempotent
- LifecycleSetup: the teardown resolves its modules at CALL time
- PerfSetup: the descriptor hands over the latch and keeps no teardown of its own
- PerfSetup: with LibKa0s absent the stub answers every member the addon reaches
- PerfSetup: the degraded `/mm perf` answers with the shared cause and its own consequence
- PerfSetup: a save past the ring's cap says what it dropped, in the console

### test_debuglogsetup.lua (34)

- DebugLogSetup: NS.DebugLog is the library instance and NS.Debug is its bare sink
- DebugLogSetup: the sink is gated on the flag and costs nothing when it is off
- DebugLogSetup: a SECRET reaching a log line renders as the sentinel, never as a raise
- DebugLogSetup: the flag stays the addon's — the library holds no second copy
- DebugLogSetup: the debug flag never reaches SavedVariables
- DebugLogSetup: enabling the console acknowledges in chat
- DebugLogSetup: the [Init] summary names the version, the schema and the profile
- DebugLogSetup: the [Init] summary counts the windows and names the one optional library
- DebugLogSetup: the console takes the shipped monospace font by PATH
- DebugLogSetup: the font is registered with LSM exactly once, and not from this file
- DebugLogSetup: the library is told the FOLDER name, not just the frame name
- DebugLogSetup: the frame names are seeded from the addon name
- DebugLogSetup: the console's visibility change refreshes an open settings panel
- DebugLogSetup degraded: the stub carries the WHOLE live surface
- DebugLogSetup degraded: NS.Debug is still a plain callable function
- DebugLogSetup degraded: the flag still works, and says so once
- DebugLogSetup degraded: RunDiagnostics prints the placeholder, writes nothing, answers 0
- DebugLogSetup degraded: the honest missing-console line is said ONCE
- DebugLogSetup degraded: the stub reproduces NO part of the library's line format
- DebugLogSetup degraded: the console checkbox answers a usable data contract
- DebugLogSetup degraded: the buffer introspection answers rather than erroring
- DebugSteady: an unchanged pass emits once, not once per pass
- DebugSteady: a CHANGE emits on the pass it happens, never delayed
- DebugSteady: the run's count lands on the line it describes
- DebugSteady: the (xN) line keeps EVERY field, not just the first
- DebugSteady: two windows sharing a tag do not defeat each other
- DebugSteady: an unchanged run stays silent however long it lasts (quiet steady state)
- DebugSteady: a SECRET argument is emitted at once and never replayed
- DebugSteady: it exists without the library, because the render path calls it
- DebugSteady: a reset makes the next pass speak again
- DebugSteady: toggling the flag forgets every run
- DebugSteady: two call sites under ONE tag do not defeat each other
- DebugLogSetup: a report past REPORT_SYNC_LINES fills a step a frame, and the stand-down stops it
- OptionsSetup: the font preload and the skin picker's warm wait for the idle slot

### test_mediasetup.lua (7)

- MediaSetup: NS.Icon answers the vendored path, extensionless
- MediaSetup: an icon the library does not ship answers nil
- MediaSetup: NS.MediaFont answers the vendored face
- MediaSetup: the font this addon names is the face the library registers
- MediaSetup: every icon this addon draws is declared and ships
- MediaSetup: every name the declaration lists has a file in the vendored copy
- MediaSetup: with no library there is no art, and that is not an error

### test_envsetup.lua (13)

- EnvSetup: the vendored library really did register, so the cases below mean something
- EnvSetup: NS.Meta reads this addon's TOC
- EnvSetup: the default fixture's Version is the TOC's
- EnvSetup: NS.Meta asks about THIS addon's folder, not its title or its chat tag
- EnvSetup: NS.Meta answers nil — not a placeholder — for a field the TOC does not carry
- EnvSetup: NS.Version prefers the TOC over this addon's own constant
- EnvSetup: NS.Version falls back to this addon's own constant
- EnvSetup degraded: an install with no LibKa0s still reads its own TOC
- EnvSetup: the deleted shim is gone from Compat
- EnvSetup: with the library loaded, the bare global is no rung; NS.version takes its constant
- EnvSetup degraded: with no library and no C_AddOns, the bare global is no rung either
- EnvSetup: with no reader at all, core/Namespace.lua takes its own FALLBACK_VERSION
- EnvSetup: the version was resolved at load, not deferred

### test_sim_seam.lua (10)

- Sim seam: the vendored LibKa0s-Sim-1.0 registered and NS.SimSeam is its seam
- Sim seam: Unwrapped() is EMPTY after the whole addon loads (host contract H2)
- Sim seam: Keys() is every non-PURE Compat function, and no PURE key is wrapped
- Sim seam: idle, a wrapped member reaches the client
- Sim seam: a guarded ResetAllCombatSessions never reaches the client and replies by timer
- Sim seam: a guarded ResetAllCombatSessions is inert with no simulated world
- Sim seam: a guarded ChatSender prints '[sim] RAID: x' and sends nothing
- Sim seam: a guarded OpenDeathRecap prints, answers false and never opens the client's recap
- TOC: core/SimSetup.lua loads immediately after core/Compat.lua, annotated LOAD-BEARING
- Sim seam: with LibKa0s absent, NS.SimSeam and NS.Sim are the stubs, at full parity

### test_sim_world.lua (21)

- SimWorld: the same seed gives the same members, names and totals after N ticks
- SimWorld: the local player is the real player, first, with the live role
- SimWorld: SetGroup(5) gives party tokens
- SimWorld: SetGroup(20, true) gives raid tokens with the player once and the pets resolvable
- SimWorld: Session('current') is sorted descending with maxAmount first and the true total
- SimWorld: pets deal a quarter of their owner's damage as their own row
- SimWorld: enemies appear only in EnemyDamageTaken, with a creature id and no GUID
- SimWorld: an enemy's breakdown names each member who hit it
- SimWorld: Overall equals the sum of two segments
- SimWorld: a session id the world does not hold answers nil
- SimWorld: Die gives a Deaths row and a recap with events newest first
- SimWorld: a simulated death reads under an hour ago
- SimWorld: ResetSegments empties the list
- SimWorld: every answer is a fresh table, so mutating one leaves the next alone
- SimWorld: a source breakdown is three real spells, descending, summing to the source
- SimWorld: every provider calls fallback when there is no world
- SimWorld: every wrapped key that is not guarded has a provider
- SimWorld: during a session every meter read answers from the world, never the client
- SimWorld: solo, the player's role is left to the spec read, as the client's is
- SimWorld: helpers fight as sources of their own and leave the seeded numbers alone
- SimWorld: a surge multiplies one member's damage and clearing it puts the rate back

### test_sim_drivers.lua (11)

- SimDrivers: FormGroup(5) leaves Roster.GetGroup() with 5 members, player first
- SimDrivers: Zone('magisters') reads as a dungeon and sends ENTERING_WORLD and ZONE_CHANGED
- SimDrivers: Pull puts the player in combat, and test mode cannot start
- SimDrivers: Fight books its ticks, grows the totals and ends with one session event per stat
- SimDrivers: EndFight sends the stats' session events in catalog order, after REGEN
- SimDrivers: a death booked for a tick happens on that tick
- SimDrivers: a raised death leaves its mate fighting, each at its own time of the evening
- SimDrivers: Reset empties the segments and reaches DAMAGE_METER_RESET through the dispatch
- SimDrivers: no driver reaches the mock's C_DamageMeter
- SimDrivers: with no world, every driver changes and fires nothing
- SimDrivers: the ranks scenario's surge re-ranks the group with nobody dead

### test_sim_session.lua (26)

- Sim session: stood down refuses the start with its own line and leaves no session
- Sim session: test mode refuses the start with its own line and leaves no session
- Sim session: combat refuses the start with its own line and leaves no session
- Sim session: the restriction refuses the start with its own line and leaves no session
- Sim session: an instance refuses the start with its own line and leaves no session
- Sim session: a group refuses the start with its own line and leaves no session
- Sim session: General visibility never refuses the start with its own line and leaves no session
- Sim session: a typed start prints STARTED, shows the panel and installs the filter
- Sim session: the gate holds while fight ticks are booked
- Sim session: the status verb adds segments, ticks pending and sends
- Sim session: real combat stops with `combat` and then runs the real handler
- Sim session: a restriction edge other than Inactive stops with `combat`
- Sim session: a solo roster update is consumed; a real group stops with `group`
- Sim session: a zone move outside an instance is consumed; an instance stops with `instance`
- Sim session: a world entry stops with `world`
- Sim session: a real meter update is consumed: the world owns the meter
- Sim session: an event the classifier has no rule for runs live and keeps the session
- Sim session: the stand-down stops the session first, with `standDown`
- Sim session: a profile change stops the session with `profile`
- Sim session: test mode is refused while a session runs
- Sim session: SavedVariables come back byte-identical after a session that pins and resets
- Sim session: DropStaleSegment writes nothing while a session runs
- Sim step delay: sim.stepDelay ships at 1 s and its row is the other sims' slider
- Sim step delay: the validator takes the slider's values and refuses the rest
- Sim step delay: Host.StepDelay reads the stored setting, else the default
- Sim step delay: a playing run waits the sim.stepDelay setting between steps

### test_sim_e2e.lua (22)

- Sim e2e: SimScenario lists the eight scenarios, each with labeled, tipped steps
- Sim e2e: dungeon by step
- Sim e2e: dungeon by run
- Sim e2e: raid by step
- Sim e2e: raid by run
- Sim e2e: wipe by step
- Sim e2e: wipe by run
- Sim e2e: zone by step
- Sim e2e: zone by run
- Sim e2e: ranks by step
- Sim e2e: ranks by run
- Sim e2e: contexts by step
- Sim e2e: contexts by run
- Sim e2e: delve by step
- Sim e2e: delve by run
- Sim e2e: night by step
- Sim e2e: night by run
- Sim e2e: the panel's rows are the step labels, and a step waits while the gate is closed
- Sim e2e: every zone and fight names current content, and a boss is fought in its own instance
- Sim e2e: every fight books 10 s of dense ticks, deaths rescaled to the same point (R4-MM1)
- Sim e2e: a fight step's label shows its wall duration, e.g. Pull Trash (10 s) (R4-MM1)
- Sim e2e: in every scenario's auto-run each fight step lasts 10 s with 21 ticks (R4-MM1)

### test_sim_checkbox.lua (12)

- Sim checkbox: Master controls carries a composed, session-only Sim mode row after Test mode
- Sim checkbox: the hooks are one NS pair, the launcher's own
- Sim checkbox: ticking runs /mm sim's own act, unticking stops, a no-change write does nothing
- Sim checkbox: the box reads the real session, and unticking it ends that session
- Sim checkbox: a sim started or stopped elsewhere refreshes the open page
- Sim checkbox: an open, idle sim window reads ticked, and closing it unticks (R7-SIM)
- Sim checkbox: ticking opens the sim window and stays ticked; unticking closes it (R7-SIM)
- Sim checkbox: a sim running with its window hidden reads ticked; unticking stops it (R7-SIM)
- Sim checkbox: unticking a running sim with its window open stops it and closes the window (R7-SIM)
- Sim checkbox: the sim window's own show and hide refresh an open page (R7-SIM)
- Sim checkbox: exactly one page refresh per show and per hide of the sim window
- Sim checkbox: the host hears the window through the library's onShown, ShowPanel unwrapped (LIB-ABT-13)

### test_sim_start_panel.lua (9)

- Sim start panel: a start shows the panel once, from the library's start, not the host's prepare
- Sim start panel: the bare /mm sim shows the panel and starts nothing
- Sim start panel: /mm sim start <scenario> shows the panel
- Sim start panel: the host's own NS.Sim:Start shows the panel
- Sim start panel: the panel's Start row and its picker's Start start with the panel shown
- Sim start panel: a Restart shows a panel the player closed mid-run
- Sim start panel: the Master controls Sim box and the launcher entry open the panel a start keeps
- Sim start panel: a refused start shows nothing
- Sim start panel: a running session pins the step panel; idle it closes as before

### test_sample_names.lua (6)

- Sample names: test mode's last five are the library's crowd, each a class the grid lacks
- Sample names: the simulator's mates are the library's crowd for the world's seed
- Sample names: one seed is one group, two seeds two groups
- Sample names: without the library test mode draws ten rows named by their class
- Sample names: no Sample*/Mock* name literal lives outside tests/ (D1)
- Sample names: the literal scan is falsifiable

### test_sim_sample_you.lua (2)

- Sim sample you: the sim's player wears the sample name, the real GUID and the real class
- Sim sample you: a sim run draws no real name in any row, the player's included

### test_launchersetup.lua (57)

- Launcher: Register creates ONE object and registers it against the global table
- Launcher: the object wears this addon's OWN logo, not a borrowed icon
- Launcher: the broker label is the BRAND NAME, in plain text
- Launcher: the label is NOT wired to the TOC's Title, even where the two agree
- Launcher: the TOC's IconTexture names the same file the object does
- Launcher: the icon file exists, uncompressed and 32-bit
- Launcher: Register is idempotent
- Launcher: IsRegistered and Object report what Register actually did
- Launcher: OnInitialize registers it, after the database exists
- Launcher: LEFT-click opens the settings panel, and toggles nothing
- Launcher: a LEFT-click while disabled still opens the panel, and says nothing
- Launcher: a click on a build with no window manager does not raise
- Launcher menu: right-click opens the four entries ADDONS.md records, in order
- Launcher menu: each entry calls its slash verb's own handler, once
- Launcher menu: Enabled writes the setting both ways, through /mm enable and /mm disable
- Launcher menu: Locked, Test mode and Show window act and read back through the addon
- Launcher menu: while disabled, everything but Enabled is grayed and inert
- Launcher menu: a perf capture is not the disabled state; the entries stay live
- Launcher menu: with no context-menu API, right-click opens the settings panel
- Launcher: the descriptor carries none of minor 4's retired fields
- Launcher tooltip: the full block, enabled, with nothing of the host's appended
- Launcher tooltip: the version is the TOC's, not the hardcoded fallback
- Launcher tooltip: Locked follows every window's own lock, read on every show
- Launcher tooltip: Test mode follows the session flag, read on every show
- Launcher tooltip: while disabled it still shows, with the same two hints
- Launcher: the tooltip callback never shows or clears the tooltip itself
- Launcher: the tooltip callback tolerates an object it cannot write to
- Minimap row: it is COMPOSED, stored, and named for what it shows
- Minimap row: it OPENS the fourth line and Test mode pairs beside it
- Minimap row: get INVERTS LibDBIcon's key
- Minimap row: set inverts onto `hide` and never writes a second key
- Minimap row: the write MOVES the button, not just the boolean
- Minimap row: nothing else in the schema stores the negation of what it shows
- Minimap row: `/mm reset <path>` restores it to SHOWN
- Minimap row: the schema default and the shipped tree agree, through the inversion
- Minimap store: the profile ships no `minimap` table any more
- Minimap store: switching profiles does not move the player's button
- Minimap store: Reset all settings does not un-hide a button the player hid
- Minimap store: the General page's Defaults button does not un-hide it either
- Minimap store: neither reset re-hides a button the player left shown
- Database v15: the profile's minimap table moves to the global store, position included
- Database v15: an account that already stored it globally keeps what it has
- Database v15: a profile that never placed a button leaves the shipped default
- Database v15: it is idempotent
- Binding: the Show window binding's button exists, is named MultiMetersToggleWindows, hidden, registered AnyDown, and one click toggles once
- Binding: the binding labels are the brand and the localized action
- Binding: the launcher's toggleWindow and the button run the same function
- Binding: Bindings.xml carries one CLICK MultiMetersToggleWindows:LeftButton in category BINDING_HEADER_MULTIMETERS, no header, no default, no Lua body, and the TOC does not list it
- Binding: NS.BINDINGS is the one bindings table, Show window first, with a localized tooltip
- Binding: a library-absent load still creates the button
- Degraded: Register answers false, quietly, when LibDataBroker is absent
- Degraded: with no LibDBIcon there is still a broker plugin, and no button
- Degraded: a host with NEITHER broker library loads and enables without raising
- Degraded: with LibKa0s absent the seam stubs every member the addon calls
- Degraded: with LibKa0s absent the stub still answers from the STORE
- Degraded: core/LauncherSetup.lua passes the silent flag to LibStub
- Launcher menu: Sim mode is ticked while the sim window is open, and a click closes it (R7-SIM)

### test_launcher_skin_entry.lua (2)

- launcher descriptor passes openSkinPicker, which runs the skin verb
- mode strips pass sim or onEnd, so the right-click menu has something to end (SF-F1)

### test_lifecycle.lua (40)

- Lifecycle: NS IS the AceAddon object, promoted in place
- Lifecycle: every module registers, and the enable cascade runs them all
- Lifecycle: every module is also published under its flat NS name
- Lifecycle: the AceConsole embed is reclaimed on the line after NewAddon
- Lifecycle: OnInitialize builds the database FIRST
- Lifecycle: OnInitialize runs end to end on a fresh client
- Lifecycle: with the settings layer gone, `/mm` is claimed anyway and says why
- Lifecycle: OnEnable registers exactly the events the fan-out handles
- Lifecycle: no module registers a game event of its own
- Lifecycle: both combat edges fan out as one message carrying nothing
- Lifecycle: combat starting ENDS test mode, says so once, and the box follows
- Lifecycle: combat ending, or starting with test mode off, leaves it alone and says nothing
- Lifecycle: combat ending test mode during a perf suspend re-shows no window
- Lifecycle: the combat ending lets the ladder decide, so a hide-in-combat window hides
- Lifecycle: a MANUAL turn-off still keeps the window its rules would hide
- Lifecycle: every player-state edge fans out as PLAYER_STATE_CHANGED
- Lifecycle: a client with no PLAYER_IS_GLIDING_CHANGED still enables
- Lifecycle: one unknown event name costs only itself, and is recorded
- Lifecycle: with no C_EventUtils the refused name is still isolated and recorded
- Lifecycle: a disable/enable cycle resets the rejected list rather than growing it
- Lifecycle: a clean client records no rejected events
- Lifecycle: PLAYER_ENTERING_WORLD is republished with its login/reload flags
- Lifecycle: the roster cache is dropped BEFORE ROSTER_CHANGED goes out
- Lifecycle: a meter reset wipes EVERY cache before publishing
- Lifecycle: the session event forwards its payload, which is never secret
- Lifecycle: the meter update event is a bare republication
- Lifecycle: the three meter handlers carry the meterEvent bracket
- Lifecycle: OnEnable seeds the restriction mirror from the LIVE state
- Lifecycle: the restriction event updates the mirror and forwards the RAW state
- ShouldShow: the ladder answers a reason that names the step that decided
- ShouldShow: a non-table is refused before anything else is consulted
- ShouldShow: the master enable refuses every window
- ShouldShow: General visibility set to Never refuses every window
- ShouldShow: General visibility's two combat answers follow the pull
- ShouldShow: General visibility is read BELOW test mode, so a layout can still be made
- ShouldShow: test mode overrides context, so a window can be positioned anywhere
- ShouldShow: the context rules are Visibility's, consulted rather than reimplemented
- ShouldShow: a missing Visibility module fails OPEN
- Lifecycle: the context and restriction events each leave one [Event] line while logging is on
- Lifecycle: player-state events and a quiet session leave no [Event] line

### test_dispatch.lua (11)

- Dispatch: every EVENTS row is registered with the one handler OnGameEvent
- Dispatch: HANDLER_BY_EVENT has exactly one row per registered event
- Dispatch: OnGameEvent('GROUP_ROSTER_UPDATE') sends ROSTER_CHANGED
- Dispatch: a fired game event reaches its handler through the dispatch row
- Dispatch: DeliverEvent answers 1 for a known event and 0 for an unknown one
- Dispatch: DeliverEvent answers 0 for a rejected event and calls nothing
- Dispatch: a RealEventFilter answering true consumes the event
- Dispatch: RealEventFilter is nil until the simulator sets it
- Dispatch: DeliverEvent ignores the filter
- Dispatch: the event's arguments reach the handler
- Dispatch: the real payload still reaches the bus through OnGameEvent

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_format.lua (43)

- Format: NS.Format is a callable table carrying both contracts
- Format.Number goes through the native ABBREVIATING formatter
- Format.Invalidate drops the cached formatter instance
- Format.Number('full') renders every digit and no abbreviation
- Format.Number('full') renders a rate's DIGITS, not its decimals
- Format.Number abbreviates a sub-thousand rate to its whole part
- Format.Number renders a value BELOW ONE without dumping its float
- Format.Number('full') also covers a value below one
- Format: a formatter whose ladder never took is NOT cached
- Format: the abbreviating formatter is given breakpoints, or it does nothing
- Format.Number('') for nil, which is a different fact from zero
- Format.Number accepts a secret and returns something SetText takes
- Format.Rate renders the bare number — no unit suffix
- Format.Duration refuses the clock arithmetic on an inaccessible value
- Format.Duration does the clock arithmetic on a plain number
- Format.Percent(value, total) refuses when an operand is inaccessible
- Format.Percent computes the ratio when both operands are plain
- Format.Percent refuses a pre-computed share it cannot access
- Format.Number falls back to AbbreviateNumbers when C_StringUtil is absent
- Format.Number falls back to SafeToString when neither abbreviator exists
- Format.Rate degrades to the bare number when the suffix cannot be joined
- modules/Format.lua never calls tonumber on anything
- modules/Format.lua never calls table.concat
- Format.Number and Format.Rate contain no division at all
- The three abbreviated modes are one ladder at three decimal counts
- Each abbreviated mode caches its own formatter, so two windows cannot fight
- An unknown number format renders as the shipped one rather than raising
- A ladder the client silently refuses is DETECTED, not assumed
- Format.DeathTime renders the wall clock by default
- Format.DeathTime counts backwards from now
- Format.DeathTime answers nil when there is no timestamp at all
- Format.DeathTime never inspects a secret
- Format.DeathTime: the seconds/minutes boundary and the exact strings
- Format.DeathTime clamps a death in the future to zero
- Format.DeathTime treats any unknown style as the clock
- Format.DeathTime falls back to the clock when 'now' cannot be had
- Format.DeathTime defaults 'now' to the client clock
- Format.DeathTime routes both countdown strings through the locale
- Format.DeathTime refuses a secret timestamp in either style
- A sub-thousand rate stays whole even when the client's OWN ladder is in force (#26)
- 'full' keeps a sub-thousand rate whole on a client that refuses a fractional breakpoint (#26)
- A floored rung whose floor did not take is not accepted on the K probe alone (#26)
- The client's defaults under a floor that did not take are not accepted either (#26)

### test_format_secret.lua (7)

- FormatSecret: the mock formatter refuses a secret, as the client does
- FormatSecret: a secret renders by the window's number format in every mode
- FormatSecret: a secret never reaches FormatNumber, so no error is raised per cell
- FormatSecret: the config is built once per mode and dropped by Invalidate
- FormatSecret: a config the client refuses leaves the old path
- FormatSecret: a config that renders a probe wrongly is not trusted
- FormatSecret: a secret duration takes the same route and keeps its unit

### test_provider.lua (42)

- Provider: core/Compat.lua is the only file that names C_DamageMeter
- Provider: modules/Provider.lua is the only caller of the meter shims
- Provider: the source walk uses SafeIterate, never ipairs and never `#`
- Provider.IsAvailable memoizes and InvalidateAvailability drops the memo
- Provider surfaces Blizzard's failureReason verbatim
- Provider.GetColumn names an unknown stat rather than skipping it
- Provider.GetColumn tells 'no session' apart from 'session sealed'
- Provider.GetColumn copies secret fields through without inspecting one
- Provider.GetColumn skips a source row it may not access, without raising
- Provider.GetColumn drops a source with no GUID rather than keying on nil
- Provider.GetColumn preserves the API's order verbatim
- Provider never asks for Enum.DamageMeterType.Dps or .Hps
- Provider: one DamageDone read fills both halves of the Damage column
- Provider.GetSourceDetail returns Blizzard's table, guarded but unflattened
- Provider.GetSourceDetail refuses rather than handing back a sealed table
- Provider.GetSourceDetail answers nil for an unknown stat or a missing source
- Provider accepts both the dot and the colon call shape
- Provider.GetAvailableSessions passes the client's list through untouched
- Provider.GetSessionDuration hands back the opaque handle
- Provider.Reset wipes the sessions, forgets availability and announces
- Provider.Reset answers false where the API is absent
- Provider:Suspend stops the addon ASKING, not merely drawing
- Provider:Suspend drops its bus subscriptions and Resume republishes them
- Provider: with no sessionID the read goes to the TYPE shim, as it always did
- Provider: a sessionID routes to the ID shim instead
- Provider: the colon call shape carries the sessionID too
- Provider: GetSourceDetail with a sessionID reaches the ID breakdown
- Provider: a segment's duration comes off the session LIST, not the type shim
- Provider: an unknown sessionID has no duration rather than a wrong one
- Provider.HasSession is the staleness check behind a persisted segment
- Provider: a suspended capture answers no segment questions
- Provider: reading a segment never inspects a value
- Provider.ProbeSourceByGuid names what the API did with a GUID it was handed
- Provider.ProbeSourceLookup splits the verdict by whether the GUID was secret
- Provider.ProbeSourceLookup names the local player's row as the control
- Provider.ProbeSourceLookup says whether the LOCAL row's GUID was secret too
- Provider.ProbeSourceLookup answers an empty tally rather than raising
- Provider.ProbeSourceLookup withholds a SECRET creature id from the client
- Provider.ProbeSourceLookup skips a source that carries no GUID
- Provider: an NPC source with no GUID is KEPT, on its creature ID
- Provider: a source with NEITHER identifier is still dropped
- Provider: the meter's availability is traced once per change, not once per refill

### test_provider_recap.lua (26)

- Provider: with no recap namespace the probe finds nothing, and says so
- Provider: it reports the readers the CLIENT has, not a list we wrote
- Provider: a non-function member is not a reader
- Provider: the reader list is in a stable order
- Provider: a reader that raises comes back as a refusal
- Provider: a reader that is not there comes back as a refusal too
- Provider: the value comes back unexamined
- Provider: the member dump lists EVERY member, not only recap-shaped ones
- Provider: an absent namespace is reported absent, not empty
- Provider: a reader behind a PROXY namespace is still found
- Provider: a named candidate that is not there is not called a reader
- Provider: a reader found BOTH ways is reported once
- Provider: the walk still wins the label when it can see the member
- Provider: C_DeathRecap is searched — the namespace rounds one and two missed
- Provider: GetRecapEvents is asked for BY NAME as well as walked
- Provider: GetRecapMaxHealth is searched too
- Provider.GetRecap hands back the events and the denominator together
- Provider.GetRecap is MEMOIZED — a past death never changes
- Provider.GetRecap memoizes per id, not globally
- Provider.GetRecap drops its memo when the meter is invalidated
- Provider.GetRecap answers nil when the death has no recap
- Provider.GetRecap answers nil for an id it may not use
- Provider.GetRecap never inspects an event
- Provider.GetRecap is inert while the perf harness has it suspended
- Provider.GetRecap answers a PREVIEW recap in test mode
- Provider.GetRecap in test mode does not poison the live memo

### test_provider_fields.lua (11)

- Provider describes the RAW source row, not the projection it keeps
- The probe DESCRIBES a secret field and never carries its value
- The probe answers an empty list rather than raising on no session
- The probe is callable in both the dot and the colon shape
- The probe reports a field the addon READS and the client does not have
- The projection's field list and collectSource cannot drift apart
- The probe samples several rows, not just the first
- A field present on SOME rows only is reported as such, not as absent
- The LOCAL player's row is sampled even when it sits past the window
- Distinct PLAIN values are counted, so a constant field reads as one
- A SECRET value is never compared or keyed on to count distinctness

### test_roster.lua (48)

- Roster.GetGroup is player-first, then party order
- Roster.GetGroup carries name, class and role off the unit API
- Roster de-duplicates the player, who is both `player` and `raidN`
- Roster answers a one-entry group when solo
- Roster skips a unit the API cannot see
- Roster.IsGroupMember is a plain GUID lookup, legal at any point in a pull
- Roster.Get answers the entry, and nil for a stranger
- Roster.RoleOf answers NONE rather than nil for a non-member
- Roster normalizes an unrecognized role to NONE
- Roster.OwnerOf maps a unit-frame pet to its owner
- Roster.OwnerOf answers nil for anything that is not a unit-frame pet
- Roster never keys the map on a secret GUID
- Roster does not attribute a pet to a member it skipped
- Roster builds lazily and holds the map until it is invalidated
- Roster.Refresh drops the cache without rebuilding it eagerly
- Roster shares core/State.lua's cache seam rather than owning a private one
- Entering or leaving test mode invalidates the map
- Roster subscribes to the roster message; it never sends one
- modules/Roster.lua registers no game event of its own
- A partial build is NOT trusted, so the next pass retries
- A partial build retried on every refresh logs once, and the build that completes it says so
- A complete build IS cached
- Solo is complete, not partial
- One aggregate pass over a partial roster rebuilds it once, not per lookup
- Each pass retries a partial roster once more, and a completed one stops retrying
- Every member the build learns is remembered in db.global, as a plain copy
- A pet link is remembered too, and a secret one never reaches SavedVariables
- Refresh forgets the group but not the people; Forget forgets both
- The live entry is preferred over the remembered one, never the other way round
- A member whose own GUID is unreadable is left out, pet and all
- The raid duplicate is skipped WHOLE, its pet unit included
- An empty unit API yields an empty group rather than a raise
- A partial build is still STORED, so the lookups have something to answer from
- Roster.LocalGUID reads the player's GUID off the built map
- The player's role falls back to their specialization; another unit's cannot
- The player's spec is read through NS.Compat, never the deprecated global
- An assigned role beats the specialization fallback
- Test mode replaces the pet map and writes nothing to SavedVariables
- The test-mode map is cached whole, never marked partial
- Test mode with no preview group falls back to the real unit walk
- A completed build logs one line, with the counters the loop kept
- The build line says whether this was a raid
- A short build says so, and does not also claim it built the group
- Roster.Forget traces what it forgot, in one line
- A meter reset forgets the remembered roster, through the bus
- The remembered roster is bounded at 4 x MAX_ROWS, and every live member survives
- A partial build never prunes, so a member the unit API has not reached survives
- While disabled, no game event writes to db.global.roster

### test_feign.lua (27)

- Feign: the module is published and reachable
- Feign: a Feign Death cast marks that player
- Feign: any other cast marks nobody
- Feign: a SECRET spell id is not compared
- Feign: a SECRET guid is never used as a key
- Feign: a feigner confirmed at 0 HP stops being feigned
- Feign: a feigner still down stays feigned
- Feign: somebody who left the group is forgotten
- Feign: a meter reset forgets everything
- Feign: pruning an empty set costs nothing
- Feign: a death judged fake STAYS fake after the player really dies
- Feign: standing back up ends the feign, so the next death is real
- Feign: a client with no UnitIsFeignDeath keeps the old behavior
- Feign: a reset forgets the fake deaths too
- Feign: ShouldDropDeath answers no for anything it cannot key on
- Feign: a confirmed 0 HP evicts even while the client still reads feigning
- Feign: an entry the client never confirmed is not evicted by a false reading
- Feign: a health figure that cannot be compared leaves the entry standing
- Feign: an evicted entry is traced with the state it HELD
- Feign: a surviving entry is traced with evicted=false and its raw readings
- Feign: leaving the group is traced as <not in group>
- Feign: the armed flag is read once per prune, not once per member
- Feign: a disarmed prune hands the recording nothing at all
- Feign: an absent Diagnostics file is not an error
- Feign: a group entry with no token or a secret guid counts as absent
- Feign: with no Roster at all every entry is evicted
- Feign: the set stops being walked once the last entry goes

### test_aggregator.lua (70)

- Aggregator joins columns on the GUID, which is the only legal key
- Aggregator's result table IS the row array, and cells aliases values
- Aggregator takes identity from the roster and the spec icon from the meter
- Aggregator promotes deathRecapID onto the row, off whichever column carried it
- Aggregator puts the column max on every cell in the column
- Aggregator publishes columnTotals so nothing re-reads the session
- Aggregator surfaces the first column reason it met
- Aggregator skips a stored column whose stat this build does not offer
- Aggregator falls back to the first column when sortColumn is unusable
- Aggregator.Build answers an empty result for a non-table window
- Aggregator.Build accepts both the dot and the colon call shape
- Aggregator drops a source that is not a group member
- Aggregator drops an unattributable pet rather than showing a phantom row
- Aggregator sums an attributed pet into its owner out of combat
- Aggregator adopts a pet's numbers into a column the owner has no cell in
- A pet's position never moves its owner in the provider order
- A pet ahead of its owner in a column still sums into the owner
- An owner the gate refuses after its pet shows its own figure, and the refusal is counted
- A row seen only outside the sort column is parked past every ranked row
- Aggregator computes percent out of combat
- ApplyRowLimit truncates to maxRows
- ApplyRowLimit treats 0 and an over-large cap as the hard ceiling
- alwaysShowSelf spends the last visible slot on the player
- alwaysShowSelf does nothing when the player is already visible
- SelfPinIndex answers the player's index only when they are outside the slice
- Aggregator applies the cap before dividing, not after
- A meter reset drops this module's cache
- A pet gets its OWN row by default, with its own name
- Leaving the group does NOT empty the window
- A meter reset is what forgets them
- A pet stays attributed after its owner's group is gone
- A dropped source says WHY, once per pass
- The same drop on every pass is written once, not once per pass
- A secret-GUID source that says it is the local player keeps its row
- A secret GUID that does NOT claim to be the local player is still dropped
- A SECRET isLocalPlayer flag is not truth-tested, and claims nothing
- A SECRET source GUID is dropped without raising, and is named as secret
- The Deaths column counts a GUID's rows rather than reading totalAmount
- A counted column scales its bars to the highest count, never to 0
- The NEWEST death wins the recap id
- An ALLY nobody owns gets its own row, under its own name
- The owner is still not credited for an unowned ally's damage
- An ENEMY nobody owns is still refused
- A DELVE COMPANION, filed under None with a real class, gets a row
- A None source with a class the CLIENT does not know is still refused
- An ENEMY with a real player class is refused, class or no class
- A classed NPC filed under None is refused in DamageDone (issue #56)
- A classed None NPC with no creature id is refused on its GUID's npc field
- A companion is admitted on an allowlisted creature id when its GUID names none
- A Player- GUID filed under None with a real class is still admitted
- The Valeera GUID's npc field is read through the pattern, not a guessed shape
- A source with NO display type is refused, not assumed friendly
- Every death lands in row.deaths, not just the newest
- row.deathRecapID still names the NEWEST death
- A row with no deaths carries no deaths array at all
- The count and the deaths array can never disagree
- A death the client gave no recap id still occupies a slot in the list
- A feigned player's death is not counted
- A feigned player's death is not LISTED either
- A real death after a feign is counted, and the feigns stay hidden
- A death after the hunter stands back up is counted
- The feign filter touches no column but Deaths
- A pet's DEATH lands on the row the merge put it on
- A fold the gate refuses is COUNTED, and adds nothing on the way past
- A feigned death is a SKIP, never a drop
- A counted column publishes NO column total, so its percent stays empty
- A counted column ignores the session's maxAmount, however loud
- The Deaths pass prunes the feign set itself, and no other column does
- The judge verdict is recorded per death source, after the prune
- A column that is not counted records no judgment at all

### test_aggregator_identity.lua (32)

- The player with no damage is on the mid-pull grid, from the healing column
- An ambiguous key gets no invented row, because no column could ever fill it
- A collision the LAST column reveals still blanks the FIRST column's cells
- A sort column the window does not LIST still builds mid-pull
- A correlated cell carries the RATE, or a rate column renders no text
- A correlated Deaths column keeps the recap id the death view opens on
- A pet is a ROW OF ITS OWN while restricted, not a dropped contribution
- A pet's own row survives the restriction, where a merged one would not
- Aggregator answers nil percent while restricted — never zero
- Counting a death is legal mid-pull, where summing two secrets is not
- A correlated Deaths column keeps every death too
- A collided identity key gets no deaths array, as it gets no cell
- The identity build keeps that slot too
- The feign filter cannot run mid-pull, and does not pretend to
- Identity stats count collided ROWS, not just collided keys
- Identity stats attribute every miss to one of four causes
- A collided key lands in the collided bucket, not the absent one
- The standing identity line names collided KEYS and ROWS, and every miss by cause (#22)
- The sort column is named, and is not part of the correlated rectangle
- Identity stats carry the rows-per-key histogram
- A collided key records where its sources sat in every column
- The identity stats are not built at all with the debug flag off
- The GUID build reports no identity stats, because it correlated nothing
- Aggregator keeps the last identity pass for the report to print
- Identity: the pass publishes how many ROWS wear a collided key
- Identity: an unambiguous pass publishes a count of ZERO, never nil
- A GUID pass publishes a count of zero too, because nothing was correlated
- Identity mode drops a classed None NPC with a plain, unlisted creature id
- Identity mode keeps a companion whose creature id is allowlisted
- Identity mode still admits a classed None source whose identifiers are all secret
- Identity mode does not refuse an Ally pet with an unlisted creature id
- A refused None NPC takes no identity key, so it cannot collide with a player

### test_aggregator_certain.lua (13)

- Certain: another player's secondary cell is blank mid-fight, even with a unique class
- Certain: the local player's row fills every column
- Certain: the local player absent from the sort column still gets a row with their cells
- Certain: another player absent from the sort column has no row until combat ends
- Certain: out of combat the GUID join fills every cell as before
- Certain: a member who left mid-fight cannot lend their number to a row
- Certain: a half-built roster cannot make a shared class look unique
- Certain: the Overall segment cannot join a past member onto a present one
- Certain: an ungrouped ally or an unfolded pet cannot wear a grouped player's number
- Certain: another player's deaths list and recap stay empty; the local player's are kept
- Certain: with Deaths sorted, every death is its own filled row
- Certain: another player's Deaths tooltip shows no correlated death mid-fight
- Certain: the pass counts every row whose cells wait for the end of combat

### test_aggregator_preview.lua (20)

- Test mode substitutes the DATA, and the render path stays one path
- A test row's tooltip finds a breakdown, because it goes to the provider
- Test mode reaches no meter API at all
- Test data is deterministic — a jittering grid cannot be laid out against
- Test mode produces a player with several deaths to drill into
- Preview: a breakdown spell carries a RATE, not just a total
- Preview: the breakdown's rate uses the same clock as the preview grid
- Preview: a COUNTING stat's breakdown carries a rate too, and Row hides it
- Preview: test mode's first five are LibKa0s-Sim's shared sample characters, in order
- Preview: every test-mode name follows the sample convention
- Preview: the test column draws the same people as the test group
- Preview: a breakdown spell carries the provider's fields and no others
- Preview: a test recap names its spells as the client does
- Preview: under test mode a damage dealer's Targets section lists the enemies
- Preview: a test death reads under an hour ago
- Preview: with Maximum rows 5 the local player is pinned into the last slot
- Preview: Merge pets folds the test pet into its Hunter
- Preview: a Mockrealm row reaches the grid with its realm and draws without it
- Preview: test mode's segment list is empty, so the picker offers Current and Overall only
- Preview: Overall is the same group over a longer run

### test_aggregator_sort.lua (20)

- value mode orders by the sort column's numbers, descending
- value mode breaks a tie on providerIndex, so the order is deterministic
- value mode sorts a row with no cell in the sort column last
- a missing cell counts as ZERO, so it leads an ascending sort
- two missing cells keep provider order, so the sort stays deterministic
- a value sort caches NOTHING — the freeze is retired
- while restricted the order is the ENGINE's ranking, and it is live
- while restricted a row is keyed on its POSITION, never on the secret GUID
- value mode checks comparability in a pass BEFORE table.sort is entered
- the Activating edge is no longer listened for
- provider mode never compares a value, in combat or out
- an unrecognized sort mode degrades to provider order rather than to nothing
- roster mode orders by group position, ignoring the numbers entirely
- roster mode ranks role before name within one group position
- roster mode's NAME TIEBREAK refuses to compare two secret names
- roster mode compares names when they are plain
- while restricted an ASCENDING sort reverses the engine's order
- an ascending mid-pull reverse leads with the rows the sort column never named
- the build PUBLISHES which order actually took effect
- `provider` mode honors the direction OUT of combat too

### test_window.lua (50)

- Window builds a bare anchor plus the visible frame, and names both
- The throttle coalesces N events into ONE refresh
- A clean window costs nothing when the clock comes round
- Refresh does nothing at all while the frame is hidden
- Refresh draws one row per aggregated entry, from the pool
- Rows come from a POOL: no CreateFrame on a second refresh
- HideAll returns every active row to the free list
- A row widget keeps its RANK across refreshes: the pool hands them back in order
- Render honors layout.maxRows and places rows from Row.OffsetFor
- growthDirection UP anchors from the bottom of the body
- R3: no geometry is read back off a cell that has held a secret
- An unavailable meter renders the prompt INSTEAD of rows
- The notice omits a reason it cannot safely render
- An empty session says so rather than leaving a blank grid
- A drilled-in window draws the breakdown, decided by the ROWS not the title
- Scrolling moves the window into the list, it does not shorten it
- The offset survives a refresh, or scrolling is impossible
- The offset cannot run past the end of the list
- A list that shrinks under a stationary offset re-clamps on the next draw
- Scrolling up stops at the top
- A list that fits entirely cannot be scrolled
- alwaysShowSelf pins the player into the last row the default window draws
- alwaysShowSelf pins nothing once the scroll puts the player in view
- alwaysShowSelf off leaves the last slot to its own rank
- The body takes the wheel, or the handler is never called in game
- The wheel scrolls up on a positive delta
- Entering or leaving a breakdown puts the view back at the top
- A drill-down draws its rows from the top of the body, with none hanging out
- Right-clicking empty space below the rows leaves a breakdown
- The body claims the mouse only while a breakdown is open
- Scale scales the WINDOW, not just what is inside it
- Border style None draws NO edge, whatever the library's own is
- A border style that CANNOT be fetched still falls back to the library edge
- With no border, the SKIN's inner highlight goes too
- pool: a layout change re-applies to FREE rows, not just active ones
- Master scale MULTIPLIES the window's own rather than replacing it
- Master alpha MULTIPLIES the window's own opacity
- Master scale and alpha are CLAMPED to the sliders that write them
- The window's fill and its edge each answer a color mode
- pool: every row built lands in `all`, including the batch surplus
- Two passes over the same ten entries ask the pool for nothing the second time
- A pass with fewer entries releases exactly the surplus, and keeps the rest bound
- A second pass re-anchors nothing until ApplyConfig moves the layout
- A refresh that changes nothing writes no [Aggregator] or [Render] line (quiet steady state)
- Render's empty notice is for a live grid only, and its pass line names the count
- BuildLayout reserves the test strip only in test mode
- At minimum height the strip takes the row and the bounds do not move
- The strip is born hidden, with the localized line and the info art
- Both strips are docked by the library under the title band (AD-88-MM)
- With no Widgets library the window builds and reserves nothing

### test_window_layout.lua (20)

- BuildLayout computes every coordinate from config alone
- The name column's formula is calibrated to the shipped width at a 20 cap
- A stat column never shrinks below the legible floor
- BuildLayout drops a column whose stat this build does not offer
- BuildLayout draws only the ENABLED columns, in stored order
- A layout column carries no show-bar decision
- BuildLayout derives how many rows FIT, capped by maxRows and MAX_ROWS
- The throttle is clamped to the constants, whatever the profile says
- The stored per-column width is what a NEW column is born at, never the drawn one
- The name column is excluded from the share, and is not sized by the frame
- The name column is placed first, at x 0, and carries its bar unconditionally
- Column spacing places the columns: 2 is the shipped grid, 0 and 10 move it
- Column spacing: `/mm set` holds its bounds and the open window follows
- A window with every column disabled still lays out
- The title bar always takes its height: a stored header.show = false zeroes nothing
- bodyWidth is the frame minus its padding, whatever the grid inside it costs
- growUp is a boolean off growthDirection, and nothing else
- A window too short for even one row still asks the pool for one
- A maxRows cap LARGER than the frame holds does not win
- BuildLayout survives a config with the sub-tables missing, on the shipped numbers

### test_window_static.lua (1)

- modules/Window.lua reads geometry back off the anchor and nothing else

### test_window_header.lua (65)

- The header carries a lock and a gear, and the padlock shows the state
- The padlock toggles THIS window only
- No line under the title bar, and the title row sits where it did (R4-SEP)
- The header folds its parts with `..`, and survives a secret piece
- The header line says which fight, and stays out of the way otherwise
- Show segment off leaves the header line blank again
- The segment name sits LAST, nearest the picker that changes it
- The restricted notice COUNTS the rows it could not tell apart — #22
- The restricted notice stays a bare word when NOTHING is withheld
- The header says the grid was built the restricted way
- The header names AMBIGUITY when two rows cannot be told apart
- The notice names the waiting rows in one sentence, whatever their share (R4)
- The header line carries no 'Test' while the strip shows (the strip is the marker)
- Test data never reaches the provider
- UNLOCKING A WINDOW NO LONGER TURNS TEST DATA ON
- Segment menu: a title, stored segments first, a divider, Current/Overall, then Insights
- Segment menu: without the library the client's menu keeps its title and divider
- Segment menu: an entry is labeled with its name AND its duration
- Segment menu: picking a segment pins it and marks the window dirty
- Segment menu: picking Current CLEARS the pin
- Segment menu: with no menu API the click is refused, not an error
- Segment: a pinned segment is READ, not merely stored
- Segment: the header names the pinned segment rather than lying `Current`
- Segment: a stale pin is dropped on the next refresh
- Segment: a LIVE pin survives the staleness check
- Segment: with no provider the pin is left alone rather than rewritten
- Segment: the session line takes NO mouse
- Column headers are BUTTONS carrying the full stat label, left-aligned
- Test mode: the strip is the marker; the fold's TEST MODE word only when minimized
- Test mode: the fold's word sits beside the name by alignment, and follows a rename
- A stored header.show = false draws the title bar anyway, test strip and all
- Building a window sets no text on a fontless FontString
- Header art falls back to ASCII on a client with none of the atlases
- Header art prefers an atlas where the client has one
- Column headers take their own font, not the cells'
- Column headers have their own color and background
- Per-statistic mode leaves the Player header white, not the sort column's color
- The Player header's sort arrow is white too, in per-statistic mode
- Minimize hides everything below the title bar
- Minimize actually shrinks the window
- Minimize leaves the STORED height alone, so expanding restores it
- A collapsed window does not aggregate or render
- A collapsed window keeps the notice hidden
- Minimize and the lock agree on the grip, whichever runs last
- Minimize keeps the window's anchor and top edge where they were
- Header ships GameFontNormal spelled out: 12px, flags From skin, a 1/-1 shadow
- Header shadow reaches every line of the strip
- Column header shadow is its OWN setting, not the header's
- The header's text answers its modes, and the custom one is the picker
- The header's text takes the CLASS color, keeping the configured alpha
- The header's text mode offers skin, class and custom, and NOT per-statistic
- The header color survives a sort change, having nothing to do with it
- The window NAME takes the header's color
- Column header class color is the local player's too
- A profile written before minimize existed is not collapsed
- Header buttons are created ONCE per index and re-pointed, never rebuilt
- A column that goes away HIDES its header; it does not destroy it
- Every header sits exactly over the column it labels, from the same layout
- The Player header is a Button like every other, not a label with a gap beside it
- The strip background and the per-column ones are mutually exclusive, both ways
- Test mode: strip docked under the title band, column headers and body pushed down by 18
- Minimized: the strip hides and comes back on expand
- A player edge wider than 2 px: the column headers sit flush under the strip, uncovered
- The headers and the body follow the strip's own show and hide (onOffset)
- Expanding a test-mode window through ApplyConfig lays the headers under the strip

### test_window_header_sort.lua (17)

- The sort column shows an arrow and the others do not
- The arrow flips with the direction
- The sort arrow prefers the collection's own art over the Blizzard atlas
- The sort arrow's two directions are two assets, never one flipped
- The sort arrow falls to the Blizzard atlas with no LibKa0s art
- Clicking a header sorts by it; clicking again reverses
- Clicking a header drops the frozen sort order
- A STAT header is honored in combat: the column it ranks by is a choice
- A stat header REVERSES in combat too, because reversing compares nothing
- The Player header sorts by PLAYER, ascending first
- The Player header is the ONE that still refuses while restricted
- Mid-pull the arrow sits on the column the rows are ACTUALLY ordered by
- The sort arrow moves to the Player header in name mode
- The sort arrow follows the LABEL, rather than sitting at a fixed offset
- The atlas rung flips ONE texture with SetTexCoord, and only for ascending
- With no art and no atlas the arrow is an ASCII character, and a legible one
- The refused Player-header click names its guard in the log

### test_window_placement.lua (51)

- Closing HIDES the window; it never deletes it
- Dragging moves the ANCHOR, never the frame that holds the cells
- A locked window refuses the drag entirely
- SavePosition reads GetPoint off the anchor and off nothing else
- SaveSize uses the size OnSizeChanged was handed, never a getter
- The window refuses to be dragged smaller than the grid needs
- The shipped floor counts the 30px title bar, and a lower stored height draws at it
- ShouldShow STEP 0 is THE LATCH, above even test mode
- ShouldShow's ladder reads master enable, then test mode, then context
- RefreshVisibility shows, hides, and marks dirty exactly once on the way in
- An explicit Show draws on the next tick too, not a throttle later
- Leaving test mode does not close the window
- A player-state edge re-runs the show ladder on the window itself
- A combat edge re-runs the show ladder on the window itself
- The show ladder is re-run ONLY from a message, never from the refresh tick
- Entering a vehicle hides the window on its own edge
- A vehicle event about somebody else is not republished
- A state that lags its own event is caught by the settle pass
- The settle pass is scheduled once, however many edges land together
- A glide event's boolean payload is not mistaken for a unit token
- A filtered-out unit event schedules nothing
- Changing a setting does not close a window the player asked for
- The master switch closes a window the player asked for
- A perf suspend closes a window the player asked for
- A CONTEXT rule still cannot close a window the player asked for
- A zone change is what makes an explicit show stale
- Closing cancels the request, so it does not reappear
- The resize grip is built unconditionally and follows the LOCK
- `resizeGrip` is gone from the code, not just from the panel
- Unlocking does not resurrect the grip on a collapsed window
- The grip sizes the ANCHOR from BOTTOMRIGHT, never the visible frame
- The grip is DRAWN on the visible frame, so it shares its strata, alpha and visibility
- SaveSize runs once per grip release, never on OnSizeChanged or a config apply
- A rule-driven hide then show keeps the grip on an unlocked window
- Lock and minimize both put the grip away, and unlock-and-expand brings it back
- The grip is the library's: left button only, pressed art, leveled above the frame
- A locked window's grip refuses to size even if something shows it
- A resize alone leaves the anchor's user-placed flag as it was
- The grip's library bounds are overwritten by the layout's in the same apply
- Degraded: no grip, and lock, minimize and apply raise nothing
- A window is locked exactly by its own Lock window; master.locked no longer pins it
- SaveSize writes through the seam ONCE, at resize-stop, for its own window (issue #49)
- SaveSize applies the config ONCE per resize-stop, and still applies when the seam refuses
- A resize logs one [Set] line per dimension, not a row count
- R8B-GRIP: the grip answers the window's lock through the library (isLocked)
- R8B-GRIP: Core.SyncResizeGrips(addon) hides a locked window's grip and shows it on unlock
- R8B-GRIP: a locked window refuses the press with no host canResize
- R8B-GRIP: fold then expand while locked keeps the grip hidden (the fold reads the library's lock)
- R8B-GRIP: locked while hidden, the grip stays hidden when the window shows
- R8B-GRIP: /mm lock while hidden, then show: the grip stays hidden
- R8B-GRIP: the host no longer hand-rolls the grip's lock (no gripShown, no SetShown in ApplyLock, no canResize)

### test_window_lifecycle.lua (9)

- Suspend takes the OnUpdate away and Resume puts it back
- Destroy takes the window off screen and off the bus
- Each window owns a PRIVATE bus target, so two windows cannot clobber each other
- RegisterBus subscribes exactly the thirteen messages a window answers
- Every data message marks the window dirty
- CONFIG_CHANGED for ANOTHER window leaves this one alone
- Destroy takes the window off EVERY message, not just the meter
- SetConfig re-points the window at a new config without rebuilding it
- The test-mode toggle runs ApplyTestStrip, never ApplyConfig

### test_window_segment.lua (10)

- Segment row: the pin is a hidden window row whose default is no pin
- Segment row: it takes a session id or the sentinel, and nothing else
- Segment row: a stored window with no pin backfills to the sentinel
- Segment: picking a stored segment writes the pin through the seam for ITS window
- Segment: picking Current clears the pin and sets the type as ONE change
- Segment: a stale pin is cleared through the seam
- Segment: an unpinned window is left alone by the staleness check
- Segment: the sentinel reads the session TYPE, never the ID shim
- Segment: the labels and the export read the sentinel as no pin
- Segment: Database.PinnedSegment answers nil for every spelling of no pin

### test_window_simstrip.lua (4)

- Sim strip: built hidden on every window, sim-flavored, with the localized line
- Sim strip: shown on every window while a session runs, the reserve re-anchors the chrome
- Sim strip: minimized hides it and the title bar says SIM
- Sim strip: with no Widgets library no strip, no reserve, the SIM word, and nothing raises

### test_layers.lua (9)

- LAYERS: one table names the addon's strata and level bands
- LAYERS: no strata literal and no absolute or sibling level in the addon
- Window: the art frame takes the strata setting, is toplevel, and the anchor stays MEDIUM
- Window: header controls sit at frame + CONTROLS, above the drag bar
- Window: dragging raises the whole window and re-levels its controls and grip
- Window: a header-control click raises the window it belongs to
- Row: the self edge and the hover wash live on a mouse-off overlay above the cells
- Export modal: DIALOG, toplevel, clamped, and raised on every open
- Frame strata row: its tooltip is the library's O.StrataTooltip over its own values

### test_headercontrols.lua (71)

- HeaderControls: every control this addon builds is attached
- HeaderControls: a control turned off is not placed at all
- HeaderControls: a hidden control YIELDS its slot
- HeaderControls: hiding the LAST control moves nothing
- HeaderControls: the strip is CENTERED in the title bar
- HeaderControls: the shipped bar is DPS Race's 30px, centered on its midline
- HeaderControls: the strip and the title share one center line
- HeaderControls: a box is centered on the band's geometric middle, odd sizes included
- HeaderControls: a custom header height still centers the whole row
- HeaderControls: the shipped icon fills the title's own 12px box
- HeaderControls: a control taller than its bar overflows DOWNWARD
- HeaderControls: a control at rest takes the control color
- HeaderControls: the shipped strip is DPS Race's: gray at rest, full strength
- HeaderControls: the control under the pointer takes the HOVER color
- HeaderControls: both colors come from config
- HeaderControls: each color has its OWN color mode
- HeaderControls: the hover mode classes the hover color and nothing else
- HeaderControls: both flags off is the shipped look, unchanged
- HeaderControls: control size comes from config
- HeaderControls: the width reserved equals the width occupied
- HeaderControls: a stored header.show = false still draws the strip and reserves its room
- HeaderControls: with no atlas the ASCII rung draws
- HeaderControls: an atlas beats the ASCII rung
- HeaderControls: an unlocked padlock is drawn at the same weight as its neighbors
- HeaderControls: the padlock's two states do not draw the same
- HeaderControls: minimize shows the opposite of the state it is in
- HeaderControls: a glyph is never given text before a font
- HeaderControls: reset asks before it wipes anything
- HeaderControls: the reset confirmation opens in the CENTER of the screen
- HeaderControls: minimize writes through the settings seam
- HeaderControls: the minimize control writes frame.minimized and draws the library's own art
- HeaderControls: the lock button toggles this window only
- HeaderControls: only the control under the pointer is revealed
- HeaderControls: the title bar itself reveals nothing
- HeaderControls: the reveal moves rather than accumulating
- HeaderControls: with the reveal off, hover is color alone
- HeaderControls: both ends of the reveal are settings, and default to what was hardcoded
- HeaderControls: the two opacity sliders each move their own end
- HeaderControls: with the reveal off every control sits at the HOVER opacity
- HeaderControls: an out-of-range opacity is clamped, not passed through
- HeaderControls: hover reveal off means always visible
- HeaderControls: hooking hover does not unseat the drag
- HeaderControls: a locked window can still reveal its controls
- HeaderControls: our own art is the FIRST rung
- HeaderControls: a missing TGA falls through to the atlas
- HeaderControls: a failed path is not left set under the next rung
- HeaderControls: a click writes to the window it was clicked ON
- HeaderControls: the gear points the panel at its own window
- HeaderControls: the padlock's ASCII rung differs between states
- HeaderControls: the strip fits at every size the schema allows
- HeaderControls: a degraded install still gets its close button
- HeaderControls: the close button closes the window
- HeaderControls: the art is drawn INSIDE its slot, not across it
- HeaderControls: a control keeps its reveal as the pointer arrives
- HeaderControls: the segment button opens the same menu the session line does
- HeaderControls: the export button hands Export the WINDOW
- HeaderControls: the gear opens the panel
- HeaderControls: a click with no window, or no control, does nothing
- HeaderControls: a control name the chain does not know is a silent no-op
- HeaderControls: the two toggles name the EXACT settings paths
- HeaderControls: a toggle inverts what is STORED, as a boolean
- HeaderControls: a toggle points the seam at this window BEFORE it writes
- HeaderControls: with no settings seam a toggle changes nothing and raises nothing
- HeaderControls: the gear sets the active window BEFORE it opens the panel
- HeaderControls: the gear still points the panel when there is no panel
- HeaderControls: reset PREFERS the centered dialog over the bare popup
- HeaderControls: with settings/ absent the reset falls back to the bare popup
- HeaderControls: reset with no popup API at all raises nothing
- HeaderControls: segment and export are opened ON the window, or not at all
- HeaderControls: close hides the window AS a deliberate close
- HeaderControls: only the two toggles write to the settings seam

### test_header_glyph_size.lua (2)

- Header glyphs: the export bubble is drawn the size of its neighbors in every skin and size
- Header glyphs: a house icon keeps its full texture, so only the padded art is cropped

### test_row.lua (62)

- Row.OffsetFor is a pure function of the index and the row config
- Cell:ApplyLayout places every cell from the layout table
- A column toggled off hides its cell rather than destroying it
- modules/Row.lua contains no geometry getter at all
- Cell:SetValue hands the raw handle to SetValue and SetMinMaxValues
- Cell:SetValue substitutes 0 and 1 for an ABSENT figure, not for a hidden one
- Bar fills animate natively on BOTH setters, a secret still passes raw, and it switches off (#23)
- A rate-capable column renders its RATE ALONE by default
- Smart falls to the ABSOLUTE figure on a stat that has no rate
- Combined shows BOTH figures in one slot, absolute first
- Combined falls to the absolute ALONE on a stat with no rate
- Both figures appear when the right slot is turned on
- A counting column renders the total only
- The text slots are configurable, and percent is the one that goes quiet
- A 'none' text slot renders nothing
- A cell with BOTH slots off shows NOTHING — none means none
- A counting stat set to Per second renders nothing, not its total
- A lone RIGHT-slot figure stays on the right
- Both slots take the same six values, in either position
- Cell figures are read out of EITHER row shape the addon produces
- Class color comes from classFilename, which keeps working while restricted
- Every color mode falls back to one neutral, never to a fourth palette
- Role and stat color modes read their own tables
- A custom color comes from the setting, not from the last-resort literal
- Every cell draws its bar, because the bar is not optional
- Cell text takes the ROW's class color when asked
- Class color keeps the configured ALPHA, not the class's own
- With no class to read, cell text keeps its configured color
- Text opacity fades the TEXT, and leaves the bar alone
- The bar border takes the player's thickness and color
- The bar border answers a color mode, and its class is the ROW'S player
- The bar border's shipped mode is Custom, so an upgraded window looks the same
- The bar border is drawn ABOVE the fill, not under it
- Border style None keeps the cheap flat outline and puts no backdrop on a cell
- Border style art moves to a backdrop and takes the flat outline down
- A window that sets neither keeps the border it always had
- The border setting off builds no texture at all
- Turning the border off hides all four sides and keeps the textures
- Each of the four sides is anchored to its own two corners
- A second layout pass re-places the border rather than stacking anchors
- A thickness under one pixel is clamped to one, on both paths
- The art path takes the edge FILE and the swatch's color
- The art path answers the color mode too, and it is the ROW'S class
- Switching from the flat outline to art takes ALL FOUR sides down
- Per-statistic cell text is the color of the column the cell is in
- The statistic palette is a SETTING, and every surface reads it through one seam
- A statistic the profile has never colored keeps the shipped palette
- Text opacity reaches the NAME and the numbers alike, class color or not
- Text opacity and the color's own alpha multiply, rather than one winning
- Bar opacity fades the FILL, and nothing else in the cell
- Bar opacity and text opacity are independent, in both directions
- highlightSelf honors both spellings of 'this row is you'
- The class tint is painted on the CELLS, not on the row
- A row with no class falls back to the alternating stripe
- The class tint can be switched off
- The mouseover overlay is driven from the CELLS, and honors the setting
- On the grid the mouse goes to every cell, including the name cell
- Release blanks the row without destroying a widget
- Row: a cell renders displayText in place of its number
- Row: displayText wins over BOTH slots
- Row: a cell with no displayText is completely unaffected
- Row: a death row's bar draws FULL without comparing anything

### test_row_namecell.lua (31)

- The name cell is never handed a meter value at all
- The name cell colors the NAME by class, now that no bar carries it
- An unknown class reads as white, not as a tenth palette entry
- The name cell renders a plain name and survives a secret one
- A cross-realm PLAYER name loses its realm
- An NPC keeps the hyphen in its name
- A pet keeps its hyphen too
- The name never wraps, and gets a fixed width to be truncated against
- The icon inset is the SAME for a row with no icons to draw
- A layout pass keeps the class color instead of flashing white
- A name past the cap is truncated with NO ellipsis
- Truncation counts CHARACTERS, never bytes
- A cap of 0 means no cap
- Neither the realm strip nor the cap is applied to a SECRET name
- A drill-down row keeps a hyphen, which is part of a spell name
- A nil name renders empty rather than the string 'nil'
- The single icon slot prefers the SPEC where there is one
- The slot falls back to the CLASS where no spec is known
- A ROLE icon is never drawn, whatever the row carries
- A breakdown row draws the SPELL's icon, not a unit's
- Every unit icon crops exactly the library's 0.08 of its art per side (R10)
- Turning the icon off hides it rather than destroying it
- An icon turned off STAYS off across the next refresh
- The name starts clear of the icon, with a gap you can see
- Icons on the RIGHT anchor to the right edge and give the name the left one
- The icon takes its configured size and is centered in the row
- ApplyIcons returns the inset it consumed, and never zero
- The slot list and the drawn flag are what SetPlayer reads
- A narrow name column still leaves the string a width of at least one
- A window config with no icons group at all draws a name and does not raise
- Re-laying the icons out does not stack anchors on the texture or the name

### test_row_cells.lua (1)

- Update never touches a cell the layout hid, and the live list is reused in place

### test_row_mouse.lua (17)

- Hovering a stat cell asks the tooltip the narrow question
- Clicking a stat cell routes to the drill-down; the name cell does not
- A cell with no entry does nothing under the cursor
- Hovering a breakdown ROW shows the client's spell tooltip
- A breakdown row takes the mouse, and its cells give theirs up
- Hovering a breakdown row lights its highlight, since no cell can
- Crossing a cell boundary does NOT blink the breakdown tooltip
- Leaving the row hides the breakdown tooltip
- On the GRID a cell still owns its own tooltip
- A breakdown row with no resolvable spell still says which spell it is
- A left click inside a breakdown does nothing
- A right click leaves the breakdown
- A right click on the ROW ITSELF leaves the breakdown
- A right click on the GRID is a harmless no-op
- Cells register for BOTH buttons, or the right click never arrives
- Tooltip channel: a cell rebuilt under a resting cursor speaks once per hover
- Tooltip channel: a breakdown row under a resting cursor speaks once per hover

### test_row_anim.lua (19)

- Row anim: an animation finishes inside one refresh, capped at MAX_DURATION
- Row anim: the key is the GUID out of combat, the identity key mid-pull, nothing in a breakdown
- Row anim: a duplicated key animates for neither copy, and is not new next pass
- Row anim: fates are read from SLOT NUMBERS, and the snapshot is reused in place
- Row anim: a pass is animated only against a compatible one
- Row anim: the slide starts at the old slot, both growth directions, plus the residual
- Row anim: Secrets.Changed answers no change for a secret, a nil or an equal figure
- Row anim: the first pass animates nothing
- Row anim: a re-rank slides each row from its old slot, on the widget bound to its new one
- Row anim: a slide caught mid-flight is RETARGETED from where it visibly is
- Row anim: an arrival fades in; a row that kept its place is left alone
- Row anim: a leaver fades out on a FREE row, mouse off, then goes back blank
- Row anim: a ghost the pool hands out again ends first and is drawn normally
- Row anim: mid-pull, a duplicated class and spec neither slides nor fades
- Row anim: entering combat swaps keys and animates nothing
- Row anim: each switch governs its own animation, and all off builds nothing
- Row anim: the pulse is off by default and lights only the cell whose figure changed
- Row anim: HideAll and Suspend stop every group and forget the last pass
- Schema: every row animation names the scenario that plays it

### test_targets.lua (28)

- Targets: a player's enemies are recovered from the enemy column
- Targets: one enemy's several spells are summed into one line
- Targets: another player's damage is not credited to this one
- Targets: a player who hit nothing gets nil, not an empty list
- Targets: the cap trims the list after ordering, not before
- Targets: Total adds a list up, for the share column
- Targets: an unreadable amount abandons the WHOLE build, not one enemy
- Targets: the enemy lookup drops a SECRET guid and resolves on creatureID
- Targets: a SECRET creatureID is dropped rather than handed to the API
- Targets: with neither identifier readable the section is ABANDONED, not guessed
- Targets: an unreadable caster name is skipped, and skipping it is safe
- Targets: an unreadable HOVERED name answers nil rather than raising
- Targets: no enemy column means no section, not an error
- Targets: every meter read goes through the provider
- Targets: a cross-realm caster still matches the row it belongs to
- Targets: a realm-qualified ROW name matches a bare caster
- Targets: two casters differing only by realm are still told apart by name
- Targets: one walk answers for every player, not just the hovered one
- Targets: a second hover of the same player reads nothing
- Targets: the cap is applied to a COPY, never to the cached list
- Targets: a refusal does not pin the section shut for the session
- Targets: a new session's numbers replace the old ones
- Targets: the invalidating messages are actually subscribed
- Targets: two sessions do not share a map
- Targets: a cap that is not a positive number keeps the whole list
- Targets: an empty or non-string hovered name answers nil
- Targets: a zero total is not listed, and a player with only zeros gets nil
- Targets: the walk stops at ENEMY_LIMIT (64) answered enemies

### test_tooltip.lua (16)

- modules/Tooltip.lua never applies `#` to a meter array
- The anchor setting offers two beside-the-window choices, and Beside is the default
- Every value the dropdown offers owns the tooltip at ANCHOR_NONE and places it
- Bar spacing is applied to the tooltip, and taken back off when it hides
- The configured font reaches both number slots and the spell name
- NONE is an absent outline flag, not the literal string
- Every tooltip line we restyled is put back when the tooltip hides
- maxSpells 0 lists every spell the breakdown collected
- maxSpells 0 is bounded by the collector, and says so
- A negative or non-numeric cap still falls back to the shipped default
- The font survives a UI skin that re-fonts every line on show
- The post-layout pass still restores every line it touched
- A target's name is drawn on our own carrier, not on the tooltip's line
- The gap above a section is half the text size, not a whole blank line
- The half-size gap survives the post-layout pass
- The gap is restored with every other line it was applied alongside

### test_tooltip_lines.lua (41)

- A spell line carries a real class-colored BAR, not a run of characters
- Bars are released between hovers, never stacked
- The bar is DRAWN mid-pull, because the widget does the division
- A bar spans the FULL line, so its length is comparable down the column
- A bar clears the icon rather than running underneath it
- The player's name is class-colored on every tooltip that names one
- A row with no class keeps a white name rather than an invented color
- The scale reaches the tooltip BEFORE it is placed, and is put back after
- A nonsense scale is bounded rather than handed to the client
- The bar's fill and its backdrop each take their own color and opacity
- Per-statistic mode is the HOVERED column's color, not the sort column's
- The text mode follows the hovered column too
- Class mode paints the bar with the hovered player's class
- The bar border is drawn on the BAR, where it can be seen
- The bar border answers a color mode, and its class is the HOVERED player's
- The bar border's shipped mode is Custom, so it still reads the swatch
- A bar sits UNDER the tooltip's text, not over it
- A pooled line follows GameTooltip's level when something re-levels the tooltip
- Bars come down when GameTooltip closes, whoever closed it
- A spell line carries its SHARE of the player's total beside the amount
- The percent slot GOES QUIET mid-pull rather than approximating
- The amount and the share sit in FIXED right-aligned slots
- Both number slots are white by default, not two kinds of number
- The tooltip text color is configurable, and reaches every slot
- The AMOUNT rides on the carrier, not on the bar
- The tooltip is widened for the slots, and put back afterwards
- The tooltip's own bar texture is used, not the grid's
- Tooltip text takes the HOVERED player's class color when asked
- With the class color off, the tooltip keeps its configured text color
- The spell name keeps its color after the post-Show re-font
- The post-Show re-font goes through S.HudFont, so a shared line keeps its shadow
- A spell bar takes the skin's gloss on its own companion, on the draw
- Tooltip shadow reaches the line, and survives the post-Show re-font
- The tooltip puts a SHARED line's shadow back when it lets go
- A bar border is applied when asked and cleared off the POOLED line when not
- Border size zero drops the border FILE with it
- The tooltip is widened without measuring anything inside GameTooltip
- The width follows the font size, because it is computed
- A name that cannot be read does not change the width, because none is read
- The name's room is a FIXED span, not the length of the names on screen
- The share slot fits a full 100.0%, at any configured font size

### test_tooltip_builders.lua (24)

- CellTooltip opens on the hovered cell and heads with the player and the stat
- CellTooltip honors the anchor setting and falls back to the default
- CellTooltip sorts biggest-first when comparison is legal
- CellTooltip REFUSES the sort while comparison is illegal
- CellTooltip refuses the sort when an amount is MISSING, not merely secret
- CellTooltip caps the list at maxSpells and says how many were left out
- CellTooltip renders secret amounts through the formatter, untouched
- CellTooltip says 'no data' rather than showing an empty frame
- showSpells = false keeps the header and drops the breakdown
- hideInCombat refuses the hover outright
- Show tooltips off never opens one, over a cell, a name, a breakdown spell or a death
- An unresolvable spell is shown by ID rather than dropped
- The avoidable column tags nothing per spell — no Deadly, no Overkill
- Those flags are never truth-tested anywhere — a secret boolean would raise
- The Deaths cell advertises the click that opens the recap
- A death with no recap id advertises nothing
- NameTooltip lists EVERY tracked stat, dimming the ones not on screen
- NameTooltip colors each stat by the catalog palette, whatever colorMode says
- NameTooltip colors the AMOUNT the same as its label, on both sides of the line
- NameTooltip works while restricted, adding nothing up
- showAllStatsOnName = false stops after the name
- NameTooltip says 'no data' when the meter has nothing for the player
- A tooltip resolves its window from row.windowId when it was not handed one
- Tooltip:Hide is unconditional

### test_tooltip_deaths.lua (61)

- Tooltip: hovering a death row lists its events, OLDEST first
- Tooltip: a death row never reaches the client's spell tooltip
- Tooltip: each event line shows the time before death and the attacker
- Tooltip: an event with no attacker renders without the clause
- Tooltip: the bar behind an event is HP REMAINING, handed over raw
- Tooltip: the killing blow is the LAST line, and carries no overkill
- Tooltip: a secret spell name never meets concatenation
- Tooltip: with the values secret the bar still draws and the share does not lie
- Tooltip: with the values plain the share slot carries the percentage
- Tooltip: a death whose recap has gone says so instead of drawing nothing
- Tooltip: a death with no recap id says so rather than showing a name
- Tooltip: a death tooltip has a HEADER, so no carrier ever lands on line 1
- Tooltip: the death header names the player and when they died
- Tooltip: a death with no recap keeps the header too
- Tooltip: a Deaths cell lists the DEATHS, not a spell breakdown
- Tooltip: a Deaths cell shows one line per death, newest first
- Tooltip: a Deaths cell lists 12 deaths, or Maximum deaths, where 0 is all of them
- Tooltip: the death line ships naming the KILLER and not the spell
- Tooltip: a death line names who and what landed the killing blow
- Tooltip: either half of a death line can be switched off on its own
- Tooltip: a death with nothing to name is still a numbered death
- Tooltip: a melee killing blow is named Melee rather than left blank
- Tooltip: a secret caster or spell name is left off rather than joined
- Tooltip: a Deaths cell still says a click opens the list
- Tooltip: a cell for a player who has NOT died is unchanged
- Tooltip: the death breakdown gets the same gap and caption every section has
- Tooltip: an event's time, spell and caster are three separate slots
- Tooltip: the caster slot takes the tooltip's text color
- Tooltip: each slot has a reserved width, so a long name cannot push the numbers off
- Tooltip: the amount slot carries the damage ALONE
- Tooltip: a spell line gets its slots BACK after an event line used them
- Tooltip: an event with no caster leaves that column empty, not absent
- Tooltip: the death tooltip reserves a WIDER minimum than a spell breakdown
- Tooltip: a Deaths cell's rows carry a FULL bar, not an empty one
- Tooltip: every death line in a Deaths cell carries the skull icon
- Tooltip: a death line's skull is cropped 0.08 past the art's own bevel (R10)
- Tooltip: no inline icon the tooltips write carries a hand-written crop (R10)
- Tooltip: a Deaths cell's time sits at the right edge, where a share does
- Tooltip: the caster column's CAP is narrower than the spell column's
- Tooltip: both name columns refuse to wrap, so the engine clips them
- Tooltip: a melee swing reads as Melee, not as #?
- Tooltip: a heal with no spell id reads as Heal
- Tooltip: an event with an id the client cannot name still shows the id
- Tooltip: a SECRET event type is not compared
- Tooltip: the time column is sized to the widest time in THIS recap
- Tooltip: the name columns shrink to the names actually in this recap
- Tooltip: a name column never grows past its character cap
- Tooltip: a SECRET name falls back to the fixed reservation
- Tooltip: an event with no id and no name reads as #? under the question mark
- Tooltip: a DIRECT heal with no spell id reads as Heal too
- Tooltip: an event AFTER the moment of death keeps the sign OFF
- Tooltip: a refused offset empties the time slot and reserves the column
- Tooltip: a recap whose events are not an array says so and draws nothing
- Tooltip: an EMPTY event array is a refusal, not an empty list
- Tooltip: a SECRET event array is refused whole, never indexed
- Tooltip: an entry that is not a table is skipped, and the rest still draw
- Tooltip: the collect stops at 64 events, keeping the NEWEST of them
- Tooltip: ONE unreadable caption abandons the whole measurement
- modules/Tooltip.lua never applies `#` to a recap's event array
- Tooltip: a stat key the catalog does not know heads with the key itself
- Tooltip: a Deaths cell reads deathTimeFormat off the WINDOW's text block

### test_tooltip_place.lua (13)

- Tooltip place: a cell tooltip opens beside the window, on the right when it fits
- Tooltip place: with no room on the right, it opens on the window's left
- Tooltip place: the name tooltip and a breakdown row's spell tooltip follow the same rule
- Tooltip place: "Beside, prefer left" opens on the left when both sides fit
- Tooltip place: a stored value this build does not offer opens beside, on the right
- Tooltip place: the X/Y offsets nudge the placed tooltip by exactly that much
- Tooltip place: a junk offset off an old profile is clamped, never handed to the placer
- Tooltip place: a negative X never pulls a right-side tooltip back over the window
- Tooltip place: on the left, a positive X stays off the window and a negative X moves it out
- Tooltip place: a secret tooltip size still opens beside the window, never over the rows
- Tooltip place: with a secret size, "prefer left" wins only a tie, and the nudge still applies
- Tooltip place: unreadable geometry attaches the tooltip above the row, never the cursor
- Tooltip place: no meter tooltip is ever owned at a client anchor token

### test_drilldown.lua (60)

- DrillDown.IsActive is a PLAIN BOOLEAN, in both directions
- Enter captures PLAIN identity fields, never a reference to the row
- Enter refuses a row with no GUID and a stat this build does not offer
- Enter and Exit announce on the bus, with the window id and a boolean
- Exit is a no-op when nothing is open
- Drill-down state is session-only, in the shared cache
- BuildRows returns nil, nil and a FALSE BOOLEAN when the window is not drilled in
- BuildRows emits aggregator-shaped rows, one per spell
- BuildRows does NOT sort — the API's order is kept exactly
- BuildRows builds while restricted, comparing and totaling nothing
- BuildRows skips a spell row it may not access
- BuildRows caps the breakdown at the row pool's ceiling
- BuildRows answers an empty list, not nil, when the provider refuses
- An unresolvable spell keeps its synthesized key as its name
- DrillDown.Title is text for a widget, and nil when nothing is open
- A view with no name still produces a title, without an `or` on the name
- The window branches on BuildRows' rows, never on its title
- Clicking a stat cell enters the breakdown
- Clicking the same cell again returns to the grid
- Clicking a DIFFERENT cell while drilled in switches the view
- The Deaths cell routes to the death recap via deathRecapID
- A Deaths click falls through to the breakdown when the recap API is absent
- A Deaths click with no recap id falls through too
- A Deaths click prefers the Compat shim the moment one exists
- DrillDown: under test mode a death row never opens Blizzard's recap
- A click on something that is not a row does nothing
- A meter reset leaves every drill-down
- Deleting a window leaves the drill-down that belonged to it
- Renaming a window keeps its drill-down open
- Copying settings onto a window still leaves its drill-down
- A bulk registry change sweeps views whose window is gone
- A Deaths click on a player who died enters the DEATHS view
- The deaths view lists one row per death, newest first
- A death row is numbered CHRONOLOGICALLY, so the list counts down
- A death row carries the wall-clock time as its cell caption
- A death whose recap the client has dropped still gets a row
- A Deaths click on a player with no deaths array keeps today's behavior
- With no C_DeathRecap a Deaths click does not enter an empty deaths view
- A second click on the same Deaths cell leaves the deaths view
- The deaths view never asks the provider for a spell breakdown
- A death row is flagged as a drill-down row
- The deaths view is capped like every other breakdown
- Clicking a death row opens the game's own recap window
- Clicking a death row does not leave the list
- Right-clicking a death row still leaves the list
- Clicking a SPELL row is still a no-op
- Clicking a death whose recap has gone does nothing rather than opening an empty frame
- A death with no recap id is still a row, and is not clickable
- Every death row has a distinct pool identity, id or no id
- A death row wears the death icon
- The exit toggle keys on the GUID too, not the stat alone
- A row that is not a table is refused whatever it is
- A row with no guid is refused, and the window stays on the grid
- A stat key outside the catalog is refused
- The Deaths ladder falls all the way to the ordinary breakdown
- A client with no C_DeathRecap and no id still reaches the breakdown
- The exit toggle is answered BEFORE the Deaths ladder is climbed
- Switching out of a deaths view replaces the state, it does not merge into it
- BuildRows on every refresh while drilled in logs its rows line once, not once per pass
- BuildRows' rows line names the stat and the count, and the deaths branch says so

### test_export.lua (67)

- Export is a plain table on NS, not an AceAddon module
- Export.Available says yes out of combat, with nothing to explain
- Export.Available refuses while the Combat restriction is active
- Export.Available resolves Secrets at CALL time, not at load
- Export.HeaderName turns a catalog key into snake_case
- Export.HeaderName covers every key in the catalog and invents no gaps
- Export.CsvField leaves an ordinary field alone
- Export.CsvField quotes a field carrying a comma
- Export.CsvField doubles an embedded double quote and wraps the field
- Export.CsvField quotes a field carrying a CR or an LF
- Export.CsvField leaves the two names from the issue unquoted
- Export.CsvField answers empty for nil, never the string 'nil'
- Export.CsvField answers empty for a value it may not look at
- Export.Columns carries _ps for exactly the rate stats and no others
- Export.Columns carries a total and a _pct for every stat in the catalog
- Export.Columns follows catalog order and states each fact twice
- Export.SessionConfig names every catalog stat, enabled
- Export.SessionConfig caps at the aggregator's own ceiling
- Export.SessionConfig inherits the invoking window's segment
- Export.SessionConfig takes pet merging from the PROFILE, not the window
- Export.SessionConfig falls back to the Current session with no window
- Export.SessionConfig takes a Window INSTANCE as well as a bare config
- Export.SessionConfig ranks by the requested column, then the window's
- Export.CSV leads with the identity headers, then the derived stat columns
- Export.CSV writes one row per entry and terminates with a CRLF
- Export.CSV puts the session and duration on EVERY row
- Export.CSV rounds a fractional duration to whole seconds
- Export.CSV leaves the duration blank rather than reading a secret one
- Export.CSV writes raw values and a two-decimal share
- Export.CSV writes an absent cell as blank, never as a zero or a 'nil'
- Export.CSV quotes a session name that would otherwise split the row
- Export.CSV writes a header and nothing else for an empty result
- Export.CSV reads the degenerate build's separate rows array
- Export.CSV answers nothing at all for something that is not a result
- Export.CSV is the library's export serializer over Export.Table (LibKa0s#159)
- Export.CSV without the library's export major answers empty, saying why
- modules/Export.lua carries no CSV quoter of its own (LibKa0s#159)
- Export.CSV refuses while the Combat restriction is active
- Export.ChatLines heads the dump with the addon, the metric and the segment
- Export.ChatLines omits the segment from the header when there is none
- Export.ChatLines numbers the rows and never reorders them
- Export.ChatLines abbreviates the amount and carries rate then share
- Export.ChatLines drops the rate parenthetical for a counted stat
- Export.ChatLines drops the share when the aggregator could not compute one
- Export.ChatLines names an unreadable row rather than dropping it
- Export.ChatLines prints five ranked lines by default
- Export.ChatLines clamps the cap to 1..MAX_ROWS
- Export.ChatLines falls back to the first catalog stat for an unknown key
- Export.ChatLines answers nothing rather than raising with no formatter
- Export.ChatLines refuses to the empty array while restricted
- Export.ChatLines refuses anything that is not a result table
- Export.ChatLines joins an empty segment name rather than asking whether it is empty
- Export.ChatLines omits a segment name that is not a string
- Export.ChatLines takes the duration from the result and never from the formatter
- Export.ChatLines asks the formatter for the amount, the rate and the share by name
- Export.ChatLines carries the rate alone when the aggregator computed no share
- Export.ChatLines drops a share the aggregator did not answer as a number
- Export.ChatLines prints a zero share rather than reading it as absent
- Export.ChatLines names a row that has no cell for the metric anyway
- Export.ChatLines reads the rows off result.rows when it is not the result itself
- Export.ChatLines answers a header and nothing under it for a result with no rows
- The channel catalog no longer offers AUTO
- Export.SessionLabel asks the window, never the provider
- Export.SessionLabel survives a window whose label raises
- Export.SessionLabel names what a bare config can name on its own
- Export.Build goes through the aggregator and nowhere near the meter API
- Export.Build answers nil when there is no aggregator to ask

### test_export_modal.lua (50)

- Export.Open refuses to open at all while restricted
- Export.ResolveMetric answers the pinned stat
- Export.ResolveMetric ships pinned to a real stat, never to the empty string
- Export.ResolveMetric treats the old empty-string choice as unset
- Export.ResolveMetric treats a stat this build does not offer as unset
- Export.ResolveMetric falls back to the first catalog stat
- Export.ResolveMetric is callable through the colon form
- The Metric selector offers exactly the catalog, with no sentinel entry
- Export: the modal is the library's window, under the name it always had
- Export: Metric, Lines, Channel, then the two buttons; no Data set or Format row
- Export: choosing Whisper puts the name row directly under Channel
- Export: every dropdown the window makes wears this addon's chevron
- Hiding the export modal closes an open dropdown menu (LibKa0s-Widgets-1.0)
- Hiding the export modal with no menu ever opened is a safe no-op
- Clicking a Metric row builds a real menu row and stores that metric
- Opening Channel after Metric repaints the pooled rows and stores a channel
- Export: Export to CSV puts the segment's CSV in the copy window
- Export: Export to CSV says so rather than opening an empty copy window
- Export: the copy window is a companion of the modal, its title bar the close alone
- Export: modules/Export.lua builds no EditBox and no copy window of its own
- Print to Chat re-checks the restriction at the click, not at the open
- The restriction arriving while the modal is open repaints it at once
- Print to Chat names a blank whisper recipient before it builds anything
- Print to Chat asks the game for the target at the click
- Print to Chat whispers the player currently targeted
- Print to Chat says so rather than swallowing a click with nothing to export
- Print to Chat builds with the chosen metric as the SORT COLUMN
- Print to Chat leaves the lines themselves as the confirmation on SELF
- Print to Chat confirms a send that left the client, without counting the header
- Print to Chat sends a stored Lines count the five choices do not hold
- Print to Chat warns BEFORE a Say dump the server may truncate
- Print to Chat does not warn where the stagger is available or the dump is short
- A stored channel the catalog lost (the retired AUTO) opens on Self only
- Export: under test mode a channel send prints and never calls the sender
- Export marker: neither mode draws no strip, at today's height
- Export marker: under test mode an amber strip says the rows are samples, and test mode's end takes it
- Export marker: a real simulation's start and stop give and take the sim strip on an open modal
- Export marker: neither the CSV nor the chat lines hold a marker line
- A whisper to nobody drops the rest of the dump and says so once
- A system message with no window built is a cheap no
- Export.CancelSend drops a queued tail, and the trace says why
- Export: a pick in the window lands in the profile through the settings seam
- export.metric is a hidden row beside the other three export choices
- export.metric takes a stat the catalog holds, and refuses anything else
- Opening the modal seeds the metric through the seam, and says so
- Reopening with the metric unchanged writes nothing and announces nothing
- A metric the seam refuses is not stored around it
- A refused export names its guard in the log as well as in chat
- Export.Open: seeding the metric re-applies no meter window
- Export [TIMING]: the open writes one line with logging on

### test_insights.lua (42)

- Insights: while restricted, Build reads nothing and answers 'Available after combat'
- Insights: Plain answers nil for a secret, never a guess
- Insights: an identity pass (the restriction landed after the gate) is refused whole
- Insights: the cards are the group totals over the segment's length
- Insights: players are ranked by damage, each with their rank
- Insights: Overall's cards ride along on a Current segment, and not on Overall itself
- Insights: shares sum to one, largest first, and skip a player with none
- Insights: utility vs output lists who kicked or dispelled, with their damage rank
- Insights: avoidable spells per player and for the group, ranked and named
- Insights: every death, oldest first, names its killing blow
- Insights: nothing is written to the saved variables
- Insights view: opens on the window's segment and draws the cards
- Insights view: an open window draws its bars again after a reskin, a hidden one waits for its open
- Insights view: in combat it says 'Available after combat', then fills when the restriction lifts
- Insights view: the end-of-pull burst of meter messages rebuilds the model once
- Insights view: the picker moves Insights to Overall and never the meter window
- Insights view: refused while stood down, and the stand-down hides it
- Insights view: test mode explains the placeholder group
- Insights view: test mode shows the amber strip under the title bar, and only then
- Insights view: a session shows the cyan strip
- Insights view: every section's rows are plain and drawable
- Insights cache: a refresh of an unchanged segment reads nothing and keeps the model
- Insights cache: Overall is read once, whichever target asked first
- Insights cache: a meter event drops the model, and a known recap is never read twice
- Insights cache: toggling Merge pets while idle is never answered by the old model
- Insights cache: the restriction still wins over a cached model
- Insights panels: only the recaps the deaths panel shows are read
- Insights panels: the list rows stop at the panel's first page
- Insights panels: a refresh that answers the same model redraws nothing
- Insights first open: the cards in the open frame, the sections a frame later behind the loading state
- Insights first open: a notice needs no loading state and builds no section chrome
- Insights: /mm insights opens it on the named window, and names a missing one
- Insights: the segment menu ends with an Insights entry that opens it
- Insights: the dungeon scenario ends on an Insights step
- Sim: a session's Insights step leaves Insights as it found it
- Insights: a simulated pull says 'Available after combat' and reads nothing, then fills at its end
- Insights: the raid and wipe scenarios open Insights, and the wipe's window empties at the reset
- Insights [TIMING]: the open, the first sections and a pick each write one line with logging on
- Insights cache: test mode, a session and live each answer their own model with the window open
- Insights: its scale ships at 1, reaches the open window at once and is held to 0.5 .. 2
- Insights: Master scale and Tool window scale leave it alone
- Insights: a dragged window keeps its place when its scale changes

### test_fade.lua (17)

- Fade: General > Window holds the library's three fade rows, on, 0.2 s and 0.2 s
- Window tab: Tool window scale is the fourth row, 0.5 to 2, default 1, no unit
- Window tab: a new Tool window scale reaches the open debug console at once
- Window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- Window tab: a composed row's tooltip says its default once, a re-dressed one too
- Fade: the library reads this profile's three keys, live, through NS.RegisterFade
- Fade: a meter window fades in on show, to its opacity setting
- Fade: a meter window fades out on hide; logically hidden at once, its rows released at the real hide
- Fade: a meter window shown again during its fade-out reverses it, never hiding
- Fade: /mm toggle during a fade-out reverses it (the toggle reads the logical state)
- Fade: 0 s is instant, and the fade switched off shows and hides at once
- Fade: an opacity change while shown moves the resting alpha
- Fade: the Insights window fades in on open and out on hide, its IsShown logical
- Fade: the Export modal fades in on open and out from its close mark
- Fade: test mode fades a Never-hidden window in, and combat ending it fades the window out
- Fade: leaving test mode by hand under Never keeps the window up, reversing the fade-out at once
- Fade: the contexts scenario fades a window out on its arena step and back in on the next

### test_menu_selected.lua (3)

- Menu selected: the segment menu's shown segment reads apart in every skin (D3)
- Menu selected: Azeroth's and WoW Forever's segment menus mark the shown segment in gold (FB2-MM-02)
- Menu selected: the Export modal's Metric dropdown marks the stored metric apart in every skin (D3)

### test_visibility.lua (47)

- GetContext translates Blizzard's instance token to the setting's name
- A delve reads as `delve`, not as the scenario it reports itself to be
- An instance type this build has never heard of resolves to world
- A fresh profile shows the window everywhere and hides it nowhere
- The reason token is stable and unlocalized
- hideWhenSolo hides a window whose context already said yes
- hideInVehicle hides a window whose context already said yes
- Context is decided BEFORE the two vetoes, so the reason is the real one
- The vehicle answer is read live, because nothing on the bus announces it
- Each player-state rule hides its own state, and only when switched on
- A rule switched on with its state absent leaves the window alone
- A window whose rules predate these keys is not hidden by them
- Skyriding hides on capability, before the player has left the ground
- A druid travel form counts as mounted; a combat form does not
- hideInCombat and hideOutOfCombat each own one side of the pull
- Both combat rules on is a window that never shows, and says which side
- The combat answer is read live, with no latched flag to go stale
- Not one rule ships switched on
- Context is decided before EVERY veto, however many there are
- A window with no rules at all is allowed, not hidden
- A non-table window is refused by name
- Allows() is the same implementation under the ladder's name
- Evaluate records the last answer per window and counts the changes
- Evaluate is quiet in a steady state: edges that move no answer write no line
- Refresh is Evaluate under the name a caller thinks in
- Evaluate publishes NOTHING
- Forget drops every remembered answer
- Evaluate runs no ladder on a ZONE edge while debug is off
- Evaluate runs the ladder on a ZONE edge under debug, and LastResult answers
- Evaluate copes with a database that is not up yet
- A window that should not show never reaches the provider at all
- The refusal lifts the moment the context does
- modules/Visibility.lua never touches a frame
- The combat rules use UnitAffectingCombat, never an InCombatLockdown proxy
- Visibility listens on the bus and registers no game event
- A profile change forgets the old answers and re-evaluates
- With every state live at once, the vetoes answer in one fixed order
- Every veto is decided before the combat pair, not after it
- Each context switched off hides with its own name, and only its own
- A context key is show-shaped; a veto key is hide-shaped
- Both gates read truthiness, not `== true`
- Anything that is not a table is `no window`, whatever it is
- A visibility field that is not a table reads as `no rules`, not as hide
- The master enable, test mode and perf suspend are NOT read here
- Evaluate's line names a forced show that overrules the context rule
- Evaluate's line has no override suffix when nothing overrules the rule
- Evaluate's line names no forced show when General visibility Never hides the window

### test_windowmanager.lua (54)

- WindowManager is published under the flat name every caller uses
- Init builds one live instance per stored config, and is idempotent
- All() answers in the registry's order, which is the user's
- Resolve takes an id or a name, and folds case on the way in only
- A window literally named "2" wins over the window whose id is 2
- Create appends a window with the shipped defaults and a live instance
- Ids are monotonic and never reused
- A duplicate name is disambiguated rather than refused
- A window created with no name is numbered off how many windows exist
- The default number counts windows rather than climbing with deleted ids
- The default name steps past a name the player has already taken
- Rename stores the new name and refuses an empty one
- Duplicate deep-copies the source and offsets the copy
- Delete removes the config, destroys the instance and repoints the picker
- THE LAST WINDOW IS NOT DELETABLE
- An empty registry is re-seeded with a default
- Delete answers false for a window that is not there
- Every registry mutation announces WINDOWS_CHANGED, and nothing else does
- CopyFrom with no filter copies every group, deeply
- CopyFrom with ONE group key copies only that group
- CopyFrom accepts an array of keys and a set of them
- CopyFrom drops a group key this build does not know
- CopyFrom refuses a missing source or target, and no-ops onto itself
- CopyFrom re-normalizes the target's shape afterwards
- ResetPosition and ResetPositions put windows back in the middle
- ResetPosition defaults to the window the picker is pointed at
- SetLocked flips every window and touches NOTHING else
- IsLocked is false the moment any one window is unlocked
- Lock frame unlocks every window after `/mm lock`, and ticking it locks them all again
- Lock frame reads ticked only while EVERY window is locked
- Lock frame is never written to the profile
- SetTestMode routes through core/State.lua and marks every window dirty
- Toggle with no name flips every window; with a name, one
- MarkAllDirty costs one flag each and nothing else
- BuildListLines names every window and says whether it is on screen
- Suspend stops the coalescing timers without hiding anything
- Resume restores from CURRENT state: a window made while suspended comes back
- Rename writes window.name through the seam, for the window it names
- Rename keeps the uniqueness check the row does not have
- Rename to a different case of its own name keeps that name
- CopyFrom announces CONFIG_CHANGED ONCE, for the target, however much it copies
- CopyFrom logs ONE [Set] line naming the source, the target and the rows it changed
- CopyFrom goes through each row's validate, and stores nothing on a refusal
- CopyFrom sends the sort through the seam, carries the pin, and never the position
- SetLocked writes each window through the seam, tagged with its own id
- Toggle of an unknown window names the window, not a setting
- Delete, Duplicate and CopyFrom of an unknown window name it too
- Rename to an empty name answers a sentence, not the row's label
- A test-mode start refused in combat names its guard in the log
- Login build: OnEnable builds the first window, the rest one a frame after
- Login build: a window asked for before its frame is built at once, and once
- Login build: a delete or a stand-down before the step leaves nothing to build
- Login build: a profile swap's Init builds every window at once
- Login build [TIMING]: each window build writes one line with logging on

### test_schema.lua (41)

- Schema: a `hidden` row is writable and listable but draws no control
- Schema: the sort and the session type are hidden rows the seam validates (issue #50)
- Schema: a sort written from the CLI drops the frozen order, as a click does (issue #50)
- Schema: the export choices are hidden from the panel but NOT from the seam
- The meta color mode sets every bar and header in the window at once
- The meta color mode leaves both TEXT surfaces alone
- The other three meta rows broadcast their own kind of setting
- A surface changed after the broadcast keeps its own answer
- The Frame page's Defaults button does NOT broadcast
- Schema: every page's tabs are the designed ones, in order, at the designed size
- Schema: the General page opens on Master controls, holding exactly the canonical set
- Schema: Test mode is the COMPOSED row right after Debug console, paired with the minimap row
- Schema: Lock frame is the COMPOSED row, session-only, over every window's own lock
- Schema: ticking Test mode in combat is refused, says why, and leaves the box unticked
- Schema: the master controls are ADDON-WIDE, and the per-window three are untouched
- Schema: every Master controls row wears the composer's own words, one note at most after them
- Schema: a moved setting is declared ONCE, not twice
- Schema: every color swatch has its mode beside it, on the same line
- Schema: NO color row is ever disabled, and every one says why in words
- Schema: which class a color means is DECLARED, not inferred from its path
- Schema: every row on every page carries a group, so no page renders untabbed
- Schema: a tab that mixes kinds of control names each kind between them
- Schema: a subgroup is CONTIGUOUS, or its heading prints twice
- Schema: no tab holds fewer than two controls
- Schema: a hidden row is filed under a tab that exists, and draws nothing
- Schema: every tab name and row label is a localized string, not a bare literal
- Schema: every Controls > Shown row carries its own icon in front of its words
- Schema: a control label degrades to its words when there is no art
- Schema: the active tab is session state and has no home in the schema
- Schema: the column header strip is styled on the page where columns are chosen
- Schema: the header controls are EDITED on Header and STORED under frame
- Schema: every group on every page is CONTIGUOUS, or a heading prints twice
- Schema: every LSM border setting is one this suite knows honors "None"
- Schema: every text surface offers face, outline, shadow and color
- Schema: Highlight yourself and Alternating background ship OFF
- RestoreAllDefaults resets EVERY window, not just the selected one
- RestoreAllDefaults is the equivalent of a NEW PROFILE
- RestoreAllDefaults leaves the profile LIST alone
- A profile reset rebuilds through the ONE message, not by direct calls
- RestoreAllDefaults logs ONE line in total: the profile handler's, and no bulk line
- The General page's Defaults unlock every window, through Lock frame's default

### test_schema_paths.lua (50)

- Schema: a window path resolves against the session's ACTIVE window
- Schema: a global path is unaffected by which window is active
- Schema: an unset active window falls back to the FIRST window, never to nil
- Schema: a stale active-window id falls back to the first window
- Schema: the minimap carve-out resolves the GLOBAL store and inverts the sense
- SetByPath: refuses a value the row's validate() rejects, and stores nothing
- SetByPath: refuses a path that is not a row
- SetByPath: fires the row's onChange exactly once, with the value and window id
- SetByPath: onChange runs AFTER the write, never before
- SetByPath: logs the change exactly ONCE
- SetByPath: announces CONFIG_CHANGED once, tagged with the row's page and window
- SetByPath: re-syncs open panels IN PLACE, never structurally
- SetByPath: a table value is COPIED in, never stored by reference
- ApplyDefault: restores through the same seam, deep-copying a table default
- ApplyDefault: round-trips the minimap row back to its SHIPPED stored value
- SetByPath: window.columns repairs any array into the WHOLE catalog
- SetByPath: window.columns DROPS a statistic this build does not have
- SetByPath: window.columns keeps a repeated statistic's FIRST appearance only
- SetByPath: window.columns stores the enabled ones ahead of the disabled ones
- SetByPath: window.columns REBUILDS the array rather than adopting the caller's
- SetByPath: window.columns takes the same log, message and refresh a scalar takes
- SetByPath: window.columns is readable through the generic resolver
- SetByPath: window.columns REFUSES a non-table value, with a message
- SetByPath: window.columns REFUSES an empty array, with a message
- SetByPath: window.columns REFUSES a gap or a string key, with a message
- SetByPath: window.columns REFUSES an entry that is not a table, with a message
- SetByPath: window.columns REFUSES an array with nothing enabled, with a message
- SetByPath: window.columns REFUSES an array whose every statistic this build dropped, with a message
- SetByPath: a path INTO the column array is refused by name
- Schema: NS.NormalizeColumns is published for the migration ladder
- Schema: NS.NormalizeColumns names each shape it refuses, and coerces enabled
- SetByPath: a window id addresses THAT window and leaves the picker where it was
- SetByPath: the window id reaches onChange and CONFIG_CHANGED
- SetByPath: a window id that names no window is refused, and nothing is written
- SetByPath: a global row ignores the window id
- SetByPath: window.columns takes the window id too
- SetByPaths: validates every write before storing any of them
- SetByPaths: one [Set] line PER ROW, and one CONFIG_CHANGED for the whole batch
- SetByPaths: a BULK copy or reset logs ONE flow line and no [Set] line per row
- SetByPaths: a bulk copy counts only the rows whose stored value CHANGED
- NS.Bulk: a nested bracket logs ONCE, at the outermost close, summing every level
- NS.Bulk: a level that reports a profile reset silences the whole bracket
- NS.Bulk: a raising act still closes the bracket, logs what it changed, and re-raises
- NS.Bulk: a library Defaults press that raises logs its one line, marked, and re-raises
- NS.Bulk: a ResetProfile that raises leaves the reset-all's own line, marked
- SetByPaths: every written row's onChange still fires, with the window id
- A header click writes the sort through the seam, for the window clicked (issue #50)
- Picking Current or Overall writes the session type through the seam (issue #50)
- The sort and segment batches log one [Set] line per row they write
- SetByPath: a refused write names the path and the reason in the log

### test_schema_batch.lua (13)

- SetByPaths (a): one refused entry stores NO entry, and answers false with a reason
- SetByPaths (b): a three-row batch sends exactly ONE CONFIG_CHANGED
- SetByPaths (c): a bulk act logs exactly one '[Set] <summary>: N rows' line
- SetByPaths (d): a window id writes THAT window, not the active one
- SetByPaths (e): window.columns is written whole, normalized and copied; a path into it is refused
- SetByPaths (f): the minimap row reads SHOWN and stores hide, inverted
- SetByPaths (g): every entry is stored before the first row reacts
- Minimap path (a): `/mm get global.minimap.shown` answers true while hide is false
- Minimap path (b): `/mm set global.minimap.shown false` stores hide = true and hides the button
- Minimap path (c): the old `global.minimap.hide` path is an unknown setting
- Minimap path (d): no `shown` key is ever stored, raw, after a set
- Minimap path (e): a legacy global store carries over, button hidden, position untouched
- Minimap path (f): a pre-v15 profile-scoped store, migrated, reads shown = false

### test_schema_defaults.lua (18)

- Schema defaults: the two trees the validator compares are both present
- Schema defaults: every non-session row resolves against defaults/Profile.lua
- Schema defaults: every row's default equals the shipped default, compared deeply
- Schema defaults: every color default agrees on all four channels
- Schema defaults: a table default is never the SAME table the defaults tree holds
- Schema defaults: session-only rows are exempt and carry their own storage
- ValidateSchema: reports zero failures on a healthy load
- ValidateSchema: counts a row whose default disagrees with the defaults tree
- ValidateSchema: counts a row whose path does not resolve
- ValidateSchema: compares a color CHANNEL, not just the presence of a table
- ValidateSchema: names the path when an ordinary row's default disagrees
- ValidateSchema: names the path when an ordinary row does not resolve
- ValidateSchema: the minimap row is judged through the inversion, and a match is not one
- ValidateSchema: a minimap row whose global tree lacks the key is unresolved, not agreed
- ValidateSchema: a minimap row with no global tree at all is unresolved, and does not raise
- ValidateSchema: answers 0 when there is no window template to compare against
- ValidateSchema: answers 0 when there is no profile tree to compare against
- ValidateSchema: counts every failure, in schema order, with nothing listening

### test_settings_pin.lua (2)

- Settings pin: the schema holds exactly the pinned rows, keys and defaults unchanged
- Settings pin: the row count is the pinned count

### test_settings_layout.lua (12)

- Layout: Frame's Size and position holds Size, then Position with the lock and the clamp, then Layer with the strata
- Layout: Death timestamps lives on Tooltip > Contents > Deaths, beside Maximum deaths
- Layout: the composed font blocks wear options-ui-§16's canonical labels
- Layout: the relabels of the pass
- Layout: every color mode that offers Per-statistic says where that palette is edited
- Rework: General's strip, and Behavior heads its two data rows Meter data over Simulator
- Rework: Frame's strip, Size and position under Size, Position and Layer, and Rows' companions beside their switches
- Rework: Header's strip reads Title bar, Text, Controls, and Controls ends on one Size and opacity heading
- Rework: Bars' strip, and Text > Font keeps the three skin companions together, Text opacity last
- Rework: Tooltip's strip, Contents on two headings, and Bar > Background mirroring Bars > Bar
- Rework: Columns' Column header tab heads its font block Font
- Layout: the title bar cannot be hidden, and no Header row says it needs Show title bar

### test_settings_words.lua (27)

- Words: every drawn setting says its own default once, straight after what it does
- Words: only a fixed sentence follows a default
- Words: a Quick style broadcast and the window's name say no default
- Governed: Tooltip > General's rows need Show tooltips
- Governed: the window's Border style and thickness need a color mode other than Skin
- Governed: Control opacity needs Reveal controls on hover
- Governed: a cell border's style, thickness and skin companion need Show border
- Governed: the icon's position, border and size need Show icon
- Governed: each Maximum row needs the list it caps
- Words: Windows > Frame > Size and position (D-6)
- Words: Windows > Frame > Background and border (D-7)
- Words: Windows > Frame > Rows (D-8)
- Words: Windows > Header > Title bar (D-9)
- Words: the Title bar tab is one subject, under no heading
- Words: Windows > Header > Text (D-10)
- Words: Windows > Header > Controls (D-11)
- Words: Windows > Bars > Bar (D-12)
- Words: Windows > Bars > Text (D-13)
- Words: Windows > Bars > Icons (D-14)
- Words: Windows > Tooltip > General (D-15)
- Words: Windows > Tooltip > Contents (D-16)
- Words: Windows > Tooltip > Bar (D-17)
- Words: Windows > Tooltip > Text (D-18)
- Words: Windows > Visibility > Rules (D-19)
- Words: Windows > Columns > Column header (D-20)
- Words: Minimap button says it is account-wide, in the standard's words (D-21)
- Words: General > Behavior (D-22)

### test_slash.lua (52)

- Slash: NS.COMMANDS entries are positional triples, not named fields
- Slash: no verb is declared twice
- Slash: every reserved verb is present, in the order the standard fixes
- Slash: the host verbs are declared and each carries a real handler
- Slash: `reset` takes a PATH, not a page
- Slash: every sub-verb a handler accepts is named in its own description
- Slash: `enable` and `disable` write the Master-controls Enable path
- Slash: they are the SAME write `/mm set enabled` makes
- Slash: they hold no state of their own
- Slash: the acknowledgment is slash-commands-§5's `path = value` line
- Slash: the reactor runs, so the windows follow the verb
- Slash: the dispatcher survives the disabled state, so the pair is not one-way
- Slash: NOTHING reads the raw `enabled` key any more
- Slash: an unknown verb says so and prints the help
- Slash: `options` is an alias for `config`, not a second command
- Slash: `version` reports the TOC's version rather than a hardcoded string
- Slash: a boolean that is OFF reads back as false, not nil
- Slash: `get` and `set` land on the addon's own schema seam
- Slash: `set` on a window path writes the ACTIVE window
- Slash: `reset <path>` restores exactly that one setting
- Slash: `resetall` opens the Reset all settings popup and changes nothing
- Slash: accepting the `resetall` popup resets the profile and logs ONE line
- Slash: declining the `resetall` popup does nothing
- Slash: `list` groups by the row's PAGE, the same key the panel pages use
- Slash: the column array lists and reads as how many columns are shown
- Slash: `export` opens the modal on the window the player named
- Slash: `export` with no name falls back to a window rather than to nothing
- Slash: `export` names a window it cannot find rather than opening another
- Slash: `export` refuses while the game restricts combat data
- Slash: a bare `/mm`, and a whitespace-only one, run the `config` verb with ""
- Slash: a bare `/mm` opens the settings panel, the same act as `/mm config`
- Slash: a bare `/mm` lands on the top-level category, not a sub-page
- Slash: `/mm help` prints every verb, and does not open the panel
- Slash: `lock` sets, and a bare `lock` toggles
- Slash: `test` repaints the panel on both edges, so the Test mode box follows the verb
- Slash: `test` refuses to START in combat with one line, and still stops there
- Slash: `test` sets and toggles through the registry
- Slash: `lock` moves the lock and NOTHING else
- Slash: `window new` and `window delete` act on the registry
- Slash: a bare `window delete` says nothing is selected, not a blank name
- Slash: `window list` writes one line per window to the console
- Slash: `window` with an unknown sub-verb prints the usage
- Slash: `toggle` reaches the registry and reports its refusal
- Slash: `reset-positions` moves every window and says how many
- Slash: registration goes through AceConsole, on both tokens
- Slash: both registered tokens reach the SAME dispatcher
- Slash: no raw SLASH_* global is claimed anywhere
- Slash: Register is a no-op rather than a raise when there is no AceConsole
- Slash: /mm list heads each block with the page AND the tab
- Slash: `set window.name` keeps every word of a multi-word name
- Slash: `sim` is listed, and a bare `/mm sim` prints the simulator's status
- Slash: `sim` is a feature verb, refused while disabled

### test_slash_diagnostics.lua (25)

- Slash: `perf` is declared in NS.COMMANDS and routed to NS.Perf.OnCommand
- Slash: the library did not register `perf` behind the addon's back
- Slash: `debug on` / `debug off` set the logging flag; a bare `debug` moves the window
- Slash: `debug tooltip` toggles the tooltip channel and says which way
- Slash: EVERY tooltip-channel line is behind the flag, not just some
- Slash: `debug tooltip` touches neither the logging flag nor the console
- Slash: `debug feign` with no argument prints the recording
- Slash: `debug feign of` names the rejected argument and leaves the trace alone
- Slash: `diagnostics`, `recap` and `identity` each reach their OWN report and no other
- Slash: `diag` is an ordinary unknown word now, and runs no report
- Slash: the two read verbs run with no debug console seam at all
- Slash: a report word moves neither the console window nor the logging flag
- Slash: the debug sub-verb is matched case-insensitively
- Slash: `debug feign on` arms the recording and says exactly what to do next
- Slash: `debug feign off` stops the recording and says so
- Slash: the feign argument is case-folded, and a word after it is ignored
- Slash: a refused feign argument does not fall through to the console toggle
- Slash: a word the ladder does not know toggles the console, as a bare `debug` does
- Slash: with core/Diagnostics.lua absent the debug verbs go quiet, not through
- Slash: a Diagnostics too old to arm a trace reports off rather than promising one
- Slash: `probe` is a top-level verb whose help row names its three words
- Slash: `probe <word>` and `debug <word>` reach the same report, each its own
- Slash: `probe feign on|off` arms and disarms, and bare `probe feign` prints
- Slash: a bare or unknown `probe` word prints the usage, runs nothing, moves no window
- Slash: `probe` answers while the addon is disabled, as its `debug` aliases do

### test_reports.lua (17)

- Reports: `/mm window list` lands in the console with logging off, and leaves it off
- Reports: `/mm window list` reveals the console and points at it with exactly one chat line
- Reports: without the library `/mm window list` streams to chat with no pointer
- Reports: `/mm debug recap` lands in the console with logging off, and leaves it off
- Reports: `/mm debug recap` reveals the console and points at it with exactly one chat line
- Reports: without the library `/mm debug recap` streams to chat with no pointer
- Reports: `/mm debug identity` lands in the console with logging off, and leaves it off
- Reports: `/mm debug identity` reveals the console and points at it with exactly one chat line
- Reports: without the library `/mm debug identity` streams to chat with no pointer
- Reports: `/mm debug feign` lands in the console with logging off, and leaves it off
- Reports: `/mm debug feign` reveals the console and points at it with exactly one chat line
- Reports: without the library `/mm debug feign` streams to chat with no pointer
- Reports: `/mm window list` carries one line per window
- Reports: a bare `/mm window` is the same report
- Reports: a `window` usage line stays in chat and writes no report
- Reports: a `debug feign` refusal stays in chat and writes no report
- Reports: a topic probe that raises keeps its section-failed line and still points

### test_slash_refusal.lua (11)

- Slash refusal: `set` a value the row's validate refuses prints the refusal, not the old value
- Slash refusal: `reset` on a row with no default prints NO_DEFAULT and keeps the value
- Slash locale: every feature-verb acknowledgment reads its whole-sentence key
- Slash locale: `debug tooltip` reads the key for the state it landed in
- Slash locale: reset-positions says its plural through two distinct keys
- Slash: a feature verb refuses while disabled AND does not act
- Slash: a refused verb leaves no side effect in the store
- Slash: EVERY verb off the live list refuses, so a new one is gated by default
- Slash: every verb on the live list still answers with the addon off
- Slash: enabling the addon again gives the feature verbs back
- Slash: nothing refuses on an install whose store has not been built

### test_slash_profile.lua (11)

- Slash profile: the verb follows the thirteen reserved ones, with its localized description
- Slash profile: a bare `profile` lists every profile, sorted, the current one marked
- Slash profile: `profile <name>` switches to that profile and the handler runs once
- Slash profile: surrounding quotes are stripped; case and inner spaces are kept
- Slash profile: an unknown name is refused with the list, and nothing is created
- Slash profile: naming the current profile says so and rebuilds nothing
- Slash profile: in combat the switch is refused and nothing moves
- Slash profile: with no database the verb says profiles are unavailable
- Slash profile: the verb answers and switches while the addon is disabled
- Slash profile: with no library `/mm profile` names what is missing and switches nothing
- Slash profile: the stub's ProfileSwitch answers false with the same line

### test_disabled.lua (46)

- Disabled 1: enabled, the addon registers, arms and draws something at all
- Disabled 3: every registration the addon made is actually UNREGISTERED
- Disabled 3b: standDown runs its seven steps in the documented order
- Disabled 4: no timer, ticker or OnUpdate is left armed
- Disabled 4b: the skin notice's combat retry is canceled by the stand-down
- Disabled 4b2: the combat retry arms once, and out of combat it asks again and claims
- Disabled 4b3: a stood-down ask arms nothing and records a notice another addon claimed
- Disabled 4b4: a retry that fires while stood down, never canceled, writes nothing
- Disabled 4c: a staggered chat dump's queued lines are canceled, not left to wake
- Disabled 4d: the held skin picker's next-frame start is canceled by the stand-down
- Disabled 4e: Insights' next-frame section draw is canceled, and the next open books its own
- Disabled 5: every frame that was shown is hidden
- Disabled 5b: the export window closes with the addon and stays closed
- Disabled 5c: the export window closes for a performance capture too
- Disabled 5b: the export's copy window closes with the addon and stays closed
- Disabled 5c: the export's copy window closes for a performance capture too
- Disabled 5b: an idle simulator window closes with the addon and stays closed
- Disabled 5c: an idle simulator window closes for a performance capture too
- Disabled 5d: standing down builds no export window that was never opened
- Disabled 6: every event fired anyway writes nothing, prints nothing, shows nothing
- Disabled 7: every reserved verb and the bare command answer normally
- Disabled 7: the host's `profile` verb answers while disabled, bare and with a name
- Disabled 7: both diagnostics forms reach RunDiagnostics, each once, with no refusal
- Disabled 7: every FEATURE verb refuses on exactly one line and reaches no seam
- Disabled 7: under the perf hold alone every FEATURE verb answers the one capture line
- Disabled 7: every refusal site past the dispatcher takes its line from the one helper
- Disabled 8: left-click opens the panel and writes nothing, in either state
- Disabled 8b: right-click opens the menu with only Enabled live, and writes nothing
- Disabled 8c: the key press refuses exactly as /mm toggle does
- Disabled 9: re-enabling restores the registration set it had, and nothing more
- Disabled 9: the rebuild reflects a setting changed WHILE disabled
- Disabled 10: releasing one hold does not resurrect an addon the other holds down
- Disabled 10: the perf hold is session-only and the disabled hold is stored
- Disabled 11: a bus receiver goes down with the addon and comes back with it
- Disabled 11: a receiver its owner retired stays retired across the round trip
- Disabled 11: a receiver that subscribes while disabled hears the bus once enabled
- Disabled 11: a subscription made while disabled is recorded, not made
- Disabled 11: standUp brings the bus up FIRST, before any module re-enables
- Disabled 10: unticking Test mode while disabled re-shows nothing
- Disabled 10: an explicit WindowProto:Show while stood down refuses and shows nothing
- Disabled 11: /mm toggle under a perf suspend shows nothing and says why
- Disabled 12: a window created while disabled carries no OnUpdate, and enable arms it
- Disabled 13: standing up from the disabled hold in a fight ends test mode, said once
- Disabled 13: standing up from the perf hold in a fight ends test mode, said once
- Disabled 13: standing up out of combat leaves test mode on and says nothing
- Disabled: the stand-down and the stand-up are one [Lifecycle] line each, naming the holds

### test_library_lines.lua (11)

- Library lines: the disabled gate's refusal is one [Cmd] line, and chat is unchanged
- Library lines: an unknown verb is one [Cmd] line naming it
- Library lines: a get, set or reset of a path that does not exist is one [Cmd] line each
- Library lines: a slash refusal writes nothing while logging is off
- Library lines: a perf hold's edges are the library's [Lifecycle] lines, once each
- Library lines: a hold that moves no edge writes no [Lifecycle] line
- Library lines: an open refused in combat is one [Cfg] line
- Library lines: a page shown in combat is one [Cfg] refusal line per combat
- Library lines: the launcher's registration, written at login, lands when logging turns on
- Library lines: rejected events, recorded at OnEnable, land when logging turns on
- Library lines: after a Clear, an unchanged steady-state pass speaks again

### test_trace_coverage.lua (34)

- Trace: a schema migration at login is in the log once logging is turned on, as one line
- Trace: a login with nothing to migrate writes no [Migrate] line
- Trace: the window seeded into an empty profile at login is in the log once logging is on
- Trace: a window that draws only the meter notice says so once, with the client's reason
- Trace: the meter notice speaks again when the meter goes away a second time
- Trace: a window shown by a toggle or by a rule says so, and only when it was hidden
- Trace: Insights says which segment it drew, and is quiet while nothing changes
- Trace: Insights opened in combat names the notice it showed instead
- Trace: an empty breakdown names why it is empty: no source, sealed, or no spells
- Trace: a breakdown with spells gives no reason, and entering names its kind and segment
- Trace: with logging off none of these paths reaches the sink, a gate or the segment word
- Trace: a refused export formats nothing with logging off, and reads the same with it on
- Trace: a simulation formats nothing with logging off
- Trace: a stopped simulation gives its reason and events once, and this addon's own counts beside it
- Trace: a command the addon refuses names the command and the reason, once
- Trace: a command that succeeds writes no refusal
- Trace: test mode refused by a running simulation names its guard
- Trace: a refused batch write names the path that stopped it, as a single write does
- Trace: a meter reset is named, and so are the breakdowns it closes
- Trace: the busy meter events still leave no [Event] line
- Trace: a skin picker held by combat leaves one hold line and one release line
- Trace: an error in a Windows page dropdown is logged once per distinct error
- Trace: the pass summary names the segment it read, and a changed segment is a new line
- Trace: the pass summary names the column its reason came from
- Trace: a death left out as a feign is counted on the pass summary, and only then
- Trace: Insights' two segments are each summarized once, however often it re-reads them
- Trace: a source each Insights segment drops is said once a segment, not on every update
- Trace: the diagnostics report names the segment a window reads in words
- Trace: a menu pick, the window key or Insights refused while stood down says why, once
- Trace: the window key and Insights write no refusal while the addon is up
- Trace: a Windows page action refused by the addon leaves one line with the sentence chat shows
- Trace: Copy with no source window picked says so in chat and in the log, and copies nothing
- Trace: a rename the settings writer refuses is logged by the writer alone
- Trace: a column change the addon refuses leaves one line, and none beside the writer's

### test_options_panel.lua (37)

- Options: General is the FIRST page, above Windows
- Options: the tree is General, Windows, Profiles, with no nesting mark
- Options: no row's text sends the player to a retired window page
- Options: the parent category is registered at CreateOptionsPanel time
- Options: every page's subcategory is registered eagerly, before any panel is shown
- Options: a page's ctx carries its page key
- Options: the body is NOT built until the panel's first OnShow
- Options: a second OnShow does NOT re-render an already-rendered page
- Options: a hidden page is marked dirty and re-renders on its NEXT show
- Options: the Defaults button is built on first show, not at registration
- Options: EnsureDefaultsButton runs OUTSIDE the already-rendered guard
- Options: a page that declines a Defaults button never grows one
- Options: the Columns page's Defaults button restores the SHIPPED column list
- Options: the Columns page's Defaults button ALSO restores the window.columnHeader.* schema rows
- Options: every page's Defaults press logs ONE [Set] line naming the page and the rows it changed
- Options: the Columns Defaults press is ONE [Set] line, counting the column list with the rows
- Options: the canvas footer's Defaults control reaches the same handler as the header button
- Options: opening the panel is REFUSED under combat lockdown, with a notice
- Options: a refused open is NOT deferred and replayed when combat ends
- Options: a page reached from the Blizzard sidebar mid-combat is COVERED and draws nothing
- Options: no settings page wires its own OnShow
- Options: the Profiles page is covered mid-combat, through the library's guard
- Options: a profile switch re-opens the Profiles page's AceConfigDialog
- Options: the Profiles page SHOWS the container AceConfigDialog fills, even a pooled (hidden) one
- Options: a widget's set() routes through NS.SetByPath
- Options: a checkbox's set() routes through NS.SetByPath too
- Options: applyDefault routes through the write seam, not around it
- Options: the panel and the CLI resolve a page's rows through the SAME function
- Options: skipRestoreAll vetoes the profiles page from a global reset
- Options: a global reset restores window POSITIONS, which no schema row owns
- Options: CreateOptionsPanel is idempotent
- Options: CreateOptionsPanel runs the schema validator
- Options: AceGUI is resolved once and published for the page builders
- Options: the descriptor tells the library the FOLDER name (LibKa0s#42)
- Options: the help-mark and test-strip art, info, is declared and vendored
- Options: every media row asks for a Ka0sMedia_* picker, the two broadcast rows included
- Options: AceGUI-3.0-SharedMediaWidgets is gone from the load and the disk

### test_options_tabs.lua (17)

- Panel: every tabbed page opens on its first tab and draws a strip
- Panel: Profiles draws no strip
- Panel: switching tabs re-renders without leaving the previous tab's widgets behind
- Panel: the Master controls tab draws four pairs, Test mode beside Minimap button, then Sim mode
- Panel: the Master controls tab closes with the composer's two reset buttons
- Panel: the Statistic colors tab says where its colors are actually worn
- Panel: the Statistic colors note sits a row gap under the swatches, the library's and only one (LibKa0s#127)
- Panel: every Windows entry sits under the Active window band, and General has no second picker
- Panel: choosing a window in the banner retargets every page and keeps the tab
- Panel: Reset all settings' tooltip says it is the same act as Profiles -> Reset Profile
- scheduleTimer schedules once through C_Timer.After with the given delay
- Keybindings: the General page's strip ends in a Keybindings tab, after every schema tab
- Keybindings: the tab's rows are NS.BINDINGS in order, labeled with the BINDING_NAME_ globals
- Keybindings: a key bound through the tab is the client's, and a key set elsewhere shows in the tab
- Keybindings: the tab refuses to bind a key in combat
- Keybindings: the General page's Defaults tooltip ends with the library's keys-unchanged sentence
- Defaults: the General page's tooltip names what the press does beyond the page, and the press does it

### test_skinsetup.lua (24)

- Skin seam: the owner is the folder name, and NS.Skin is its facade
- Skin seam: the read answers Ka0s Default before the profile store exists
- Skin seam: the default skin is the library's DefaultSkin, read once at file load
- Skin seam: the read before the store exists answers the client's default skin
- Skin seam: without the library the default skin is Ka0s Default
- Skin seam: every owner token is registered, namespaced mm., and keeps its pixel on Ka0s Default
- Skin seam: another skin draws each owner token from its follow token
- Skin seam: the skin keys default to Ka0s Default, the panel ignored and the picker unseen
- Skin seam: the eight skin keys are skip-render rows in the Skin tab's group
- Skin seam: the skin row's values are every registered skin, in the library's order
- Skin seam: /mm set refuses a skin that is not registered and applies one that is
- Skin seam: /mm set reaches an exception, and only its own half
- Skin seam: the write seam stores media's halves, "" for the skin's own
- Skin seam: one tab pick is one effective SetChoice, one repaint, in the profile
- Skin seam: the tab's Ignore fonts reaches the library and the profile, one repaint
- Skin seam: another addon's copy to every Ka0s addon repaints this one once
- Skin seam: a profile switch applies the new profile's skin before the rebuild
- Skin seam: OnInitialize applies the stored skin right after the store exists
- Skin seam: every library widget factory this addon calls is handed the owner
- Skin seam: the degraded facade answers every name the live facade carries
- Skin seam: the seam publishes the same NS members on both paths
- Skin seam: each host-copy skin token is the live library's Ka0s Default value
- Skin seam: degraded, the facade answers today's colors and the seam never raises
- Skin seam: the rows' own washes clear the library's row floors on Ka0s Default

### test_skin_outline.lua (9)

- Skin outline: a fresh profile stores HUD text only, the library's default, and wears it
- Skin outline: the schema row offers the library's three modes, in its order, skip-render
- Skin outline: the write seam stores media.outline, and leaves it alone when it is nil
- Skin outline: another addon's copy reaches the store through WriteChoice
- Skin outline: /mm set applies the mode live, its own half only
- Skin outline: /mm set refuses a mode the library does not know
- Skin outline: the stored mode is applied with the stored pair at load
- Skin outline: a profile switch applies the incoming profile's mode, and back
- Skin outline: without the skin engine the apply is a quiet no-op and the store still takes it

### test_skin_verb.lua (6)

- Skin verb: the row sits right after config, with the library's help words
- Skin verb: /mm skin shows the real picker on a profile that has closed it
- Skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- Skin verb: in combat every call prints the library's gray line and shows nothing
- Skin verb: refused while the addon is disabled, and O.SkinVerb is never reached
- Skin verb: without LibKa0s the verb prints the library-absent line

### test_skin_chrome.lua (8)

- Skin chrome: a Custom window keeps the player's fill and edge through the Shell
- Skin chrome: a skin switch repaints a Custom window and re-lays the player's edge over it
- Skin chrome: the TEST MODE word and the restricted notes follow the skin
- Skin chrome: the empty state and the notice take the skin's text tokens
- Skin chrome: the export modal paints through the facade, its refusal in mm.warn
- Skin chrome: the rows keep their Ka0s Default pixels through the owner tokens
- Skin chrome: a skin switch repaints the rows from the skin's tokens
- Skin chrome: the session line's escapes are cached on ApplyConfig, not read per refresh

### test_skin_hud.lua (9)

- Skin HUD: the eight companions ship on, as rows defaulted on, each governing its picker
- Skin HUD: a cell draws the skin's texture, face and border while on, the player's picks off
- Skin HUD: the title, the column labels and the tooltip resolve through the skin too
- Skin HUD: Ignore fonts gives every HUD face back to the player's pick, live, and leaves the bars
- Skin HUD: a skin switch repaints the bars, and every color stays the player's
- Skin HUD: the meta pair turns every surface's companion at once
- Skin HUD: the v20 step puts every window of every profile on the skin, keeping the picks
- Skin HUD: the v20 reset runs once, so a pick made after it is kept
- Skin HUD: the v20 step survives a junk window and leaves an absent group to the template

### test_skin_flip.lua (21)

- Skin flip: the one step's list is every companion and flag a window has, and nothing else
- Skin flip: every new companion ships on, in the template and as a row, and governs no swatch
- Skin flip: the picks' defaults are the Ka0s picks, in the template and on the rows
- Skin flip: the border groups put the thickness on the skin with the style
- Skin flip: the two scope rows and their defaults do not move
- Skin flip: under Ka0s Default every surface draws what it drew before the flip
- Skin flip: under Ka0s Default the header and the cells keep their shadow, the others none
- Skin flip: no flags means none, never From skin
- Skin flip: a skin switch redraws each flipped color, on the setter
- Skin flip: a companion off draws the stored color under every skin
- Skin flip: a class color comes first and the companion never reaches it
- Skin flip: the cell's outline takes the skin's color and thickness with the companions
- Skin flip: Show border alone decides whether a cell has an outline, in every skin (SF-MM-2)
- Skin flip: with no library a cell draws the stored border, through the stub's BarBorder
- Skin flip: a probe skin's real style and size reach the cell and the tooltip's bar
- Skin flip: a shadow reaches a font object, a skin's own and the stored one
- Skin flip: the step puts every window of every profile on the skin and keeps every pick
- Skin flip: a second run writes nothing, and a companion turned off stays off
- Skin flip: the record has no schema row, so no Defaults button walks it
- Skin flip: a new profile takes the step against a template that shows nothing new
- Skin flip: without the library the step sets the companions by hand and writes the record

### test_skin_swatches.lua (10)

- Swatches: the three companions exist as composed rows beside their swatches, governing none
- Swatches: under Custom a cell draws the skin's bar fill, the swatch with the companion off
- Swatches: a classless row's fill is mm.barNeutral, the old slate under Ka0s Default
- Swatches: under Custom the cell background takes bar.bg's color and keeps its opacity
- Swatches: degraded, a window has no fill looks, so every swatch draws as stored
- Swatches: the tooltip bar takes the skin's fill under Custom and for a classless row
- Swatches: a GameTooltip line with no class or palette reads the skin's tooltip colors
- Swatches: the three companions ship off, in the template and on the rows (owner 2026-11-23)
- Swatches: an account at v27 is never put on the skin, active or parked
- Swatches: v29 takes back what v28 wrote, in every profile it reached

### test_skin_fix.lua (37)

- Gloss: a cell draws the skin's gloss while its texture follows the skin
- Gloss: a bar with the player's own texture stays plain under Glass
- Gloss: the tooltip's spell bars take it too, on their own companion
- A1: the column header strip wears the skin's band, under Custom, with its companion
- A1: the unit icon wears the skin's icon border, with its companion
- R4-HUD: the unit icon's edge is the HUD's icon.border, black under Ka0s Default, never icon.outline
- A2: the segment picker is the shared context menu, titled, the active entry marked
- A2: a pinned segment is the marked row, and a window hidden closes the menu
- V89A-MM: every segment row is a radio, and the shown one draws the menu's tick
- U-21: under the Combat restriction the picker is the skinned menu, a secret label measured never
- L6: the column glyph takes a Ka0s mark in the skin's tint, the stock art while the panel is ignored
- L8: the sort arrow takes icon.arrow while the label follows the skin
- L8: the close control takes the close tokens under the Skin mode
- L8: the meter-unavailable notice draws the Font outline
- L8: the window's resize grip names its skin owner
- L8: the Export whisper box is a skinned input
- SF-MM-1: a new window's title is LEFT, and the skin's alignment is opt-in
- SF-MM-3: the bar background opacity is 15% and a skin does not move it
- SF-MM-5: the export button is Phosphor's chat-text
- SF-MM-4: the body clips its children so a drag never draws past the window
- SG-MM-1: the column-header strip clips its children too, it sits outside the body
- SG-MM-1: the strip's clip box is the window's width, not the columns' (anchored to both corners)
- L9: the title takes the skin's alignment while its companion is on
- L9: the Export modal's rows start under the title band
- A1: turning Show icons off takes the border down through the settings path
- A1: the companion off takes the border down with no new row drawn
- D4: Ka0s Default draws no stripe and no self edge with both settings off
- D4: a skin draws its stripe and self edge with both settings off
- D4: each companion off gives its row back to its setting, under a skin
- D4: without the library the companions draw nothing
- L8: the header strip draws the skin's title face, and the player's without the companion
- L8: the sort arrow draws its own look, not its label's
- D4: a skin's border art takes the class tint with Show border on
- D4: the tooltip's bar border thickness is the skin's real style's, the player's under None
- D4: with no library the tooltip bar's backdrop is the player's color and opacity
- L9: the Export modal's title reads the addon's name and Export
- skin gate: every allow row names a cause of the run's SKIN_CAUSES.md, or MC

### test_skin_fonts.lua (15)

- Skin fonts: every font group carries size, color with a class option, flags and shadow
- Skin fonts: every flags row leads with From skin and defaults to it, the template too
- Skin fonts: From skin draws the Font outline: OUTLINE under HUD only and All text, none under Off
- Skin fonts: a flag the player picked wins over the Font outline, and NONE draws none
- Skin fonts: the all-surfaces flags row writes From skin to every surface
- Skin fonts: the v22 step moves every stored old-default flag onto From skin, in every profile
- Skin fonts: the v22 move runs once, so a NONE picked after it is kept
- Skin fonts: the v22 step survives a junk window and a group that is not a table
- Skin fonts: a HUD size follows the skin's scale while the face does, never rewritten
- Skin fonts: the tooltip's size scales with the skin too
- Skin fonts: degraded, From skin draws OUTLINE and a size draws as stored
- Skin fonts: the column labels draw the Font outline and the HUD size scale
- Skin fonts: a capped name column sizes itself from the scaled HUD size
- Skin fonts: the empty-state notice draws the HUD size scale with the HUD face
- Skin fonts: the v25 step moves a stored Ka0s Friz Quadrata TT to Ka0s Ubuntu in every profile, Blizzard's Friz kept

### test_skin_window.lua (13)

- Skin window: the five chrome modes and the title bar companion ship on the skin
- Skin window: under Ka0s Default the window wears Ka0s Default's own chrome
- Skin window: the chrome follows each skin live, and ApplyBorder re-runs after the repaint
- Skin window: hovering a control reads no token
- Skin window: switched back to custom, every surface draws the player's color again
- Skin window: class mode still takes the local player's class on every chrome surface
- Skin window: without the library the Skin modes draw the stored colors, the pre-skin look
- Skin window: a skin that sets no title band draws a clear title bar
- Skin window: the v21 step puts every window of every profile's chrome on the skin
- Skin window: the v21 reset runs once, so a pick made after it is kept
- Skin window: a v19 account takes both resets in one walk
- Skin window: the v21 step survives a junk window and leaves an absent group to the template
- Skin window: the title has a font before the Shell paints it

### test_titlebar.lua (4)

- Title bar: every meter-window header control shows a tooltip in gtip.title, and hides it on leave
- Title bar: the two state controls say what a click does, and change their words with the state
- Title bar: meter-window controls rest in icon.tint and light in text.link; the close lights in close.hot
- Title bar: the Export modal's close says Close above it and paints icon.tint, then close.hot

### test_window_titles.lua (5)

- window titles: the short name is the brand without Ka0s
- window titles: the debug console reads the bare name
- window titles: the perf panel reads the bare name
- window titles: Insights reads the addon's name and the view
- window titles: Export and its copy window read the addon's name and the view

### test_header_buttons.lua (14)

- Header buttons: the meter window's seven marks are HeaderButtons', extras · settings · close
- Header buttons: the meter strip sits HEADER.PAD in from the band's corner, HEADER.GAP apart
- Header buttons: the meter window's settings mark opens the settings on its own window
- Header buttons: one W.Fold per window folds it from frame.minimized and turns the mark
- Header buttons: a click on the minimize mark writes frame.minimized and folds the window
- Header buttons: a Custom control color survives a skin switch on all seven marks
- Header buttons: on the ASCII rung a skin switch keeps the glyphs' header font and Custom color
- Header buttons: a fold keeps the player's Custom color on the minimize mark
- Header buttons: a config pass that does not fold or expand leaves the minimize mark alone
- Header buttons: the Export modal is a companion, its title bar reads the close alone
- Header buttons: the Export modal's close hides it, in every skin
- Header buttons: the Insights window carries the settings mark beside its close
- Header buttons: Insights' settings mark opens the settings and takes Insights off them
- Header buttons: Insights stays up when combat refuses the settings

### test_header_band.lua (12)

- Header band: flush inside the edge at Shell's inset, TitleBandHeight high, in every skin
- Header band: a 2 px flat edge puts the band 2 px in; a nine-slice edge keeps it 1 px in
- Header band: every shipped skin's own edge is 1 px, so the band sits 1 px in under each
- Header band: under the player's own edge the band sits inside that edge
- Header band: the band follows the player's header height and padding
- Header band: the drag strip covers the band
- Header band: the strip draws the skin's title gradient, and flat for a flat skin
- Header band: a custom color uses the same geometry, drawn flat, after a gradient
- Header band: the title, the session line and every control sit on the band's middle, every skin
- Header band: the header keeps its left and right offsets off the frame's edges
- Header band: a collapsed window is exactly the band plus its edges
- Header band: the Export modal's bar takes its band's rect, its title and close on the middle

### test_skin_picker.lua (22)

- Skin picker: the spec names this owner, its seams, the General page's Skin tab and the eye
- Skin picker: an unseen profile shows it; a seen one does not
- Skin picker: a login or reload books it two seconds in; a zone-in books nothing
- Skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once
- Skin picker: a held start is dropped by HideSkinPicker
- Skin picker: never while the addon is switched off
- Skin picker: a new profile and a reset profile show it again
- Skin picker: a profile event takes a shown picker down before the new skin is applied
- Skin picker: the player's close marks it seen; this addon's own hide does not
- Skin picker: a profile that has seen it takes a shown picker down, unmarked
- Skin picker: the stand-down takes a shown picker down, unmarked
- Skin picker preview: shown with every window hidden, it enters test mode
- Skin picker preview: the eye toggles test mode off and back on
- Skin picker preview: every close puts the hidden windows back, out of test mode
- Skin picker preview: the close leaves no forced show, so a later ladder re-run keeps them hidden
- Skin picker preview: shown in combat with nothing on screen, the refused enter leaves no residue
- Skin picker preview: windows the player closed with /mm toggle are closed again after it
- Skin picker preview: the eye turned off and the close leaves it off
- Skin picker preview: a window already on screen is left alone, the eye undone at the close
- Skin picker preview: test mode the player had on stays on, and the eye's exit is undone
- Skin picker preview: in combat the eye's start is refused and the close undoes nothing
- Skin picker: a new profile's picker closed with no choice wears the client's default skin

### test_skin_settings.lua (5)

- Skin settings: the Profiles page paints the tree AceConfigDialog drew, after each Open
- Skin settings: the Windows page paints its own dropdowns and the window-name box
- Skin settings: the column blocks paint their one slot, and the rule wears the skin's divider
- Skin settings: under another skin the column-block labels take its accent and disabled text
- Skin settings: degraded, PaintAce and PaintAceTree paint nothing and raise nothing

### test_skin_tools.lua (5)

- Skin tools: the debug console is painted for this owner
- Skin tools: the perf panel is painted for this owner
- Skin tools: the sim step panel is painted for this owner
- Skin tools: under Ka0s Default the tooltip lines keep their pixels
- Skin tools: under another skin the tooltip lines take its gtip tokens

### test_glyphs.lua (1)

- glyphs: display strings use only characters every shipped skin face draws

### test_columnblocks.lua (43)

- Blocks: one block per item, each carrying its index and its label
- Blocks: the glyph says enabled or disabled, and clicking it toggles
- Blocks: the glyph's tooltip says what the CLICK will do
- Blocks: the glyph's tooltip is placed beside its group, like the drag handle's, never at a corner
- Blocks: the glyph's tooltip is one line in the panel skin's gtip.value color, shown
- Blocks: leaving the glyph hides the tooltip it owns
- Blocks: leaving the glyph leaves a tooltip another frame took over
- Blocks: a repaint gives every block back before it takes any out
- Blocks: a parked list is off its AceGUI frame, not merely hidden
- Blocks: a reused block reports the index it now carries, not the one it was built with
- Blocks: a drag reports where it landed
- Blocks: the page hands LibKa0s the boundary, so a shown column stops at the rule
- Blocks: a hidden column has no handle, because its order means nothing
- Blocks: a repaint ends a drag in flight and binds the SAME list again (LibKa0s#161)
- Blocks: a drag that lands where it started reports nothing
- Blocks: an enabled block cannot be dragged past the last enabled one
- Blocks: a list with nothing disabled drags end to end
- Blocks: this file draws NO row background of its own
- Blocks: the library's box is behind every row, muted for a hidden column
- Blocks: the handle's gutter is the library's, never restated here
- Blocks: the rule is drawn once, under the last enabled block
- Blocks: a spec that is not a table is refused, and refused without touching the page
- Blocks: with AceGUI absent the page refuses rather than half-drawing
- Blocks: an empty item list still builds the list, with no rows
- Blocks: the boundary is a COUNT of enabled items, never a scan for the first disabled
- Blocks: the rule is the last enabled row's own line, in the gap under it
- Blocks: no rule is drawn when there is no divide to mark, at either end
- Blocks: the label is gold when the column is shown and gray when it is not
- Blocks: the carried copy says the same thing the row does
- Blocks: the page's own colors stand down with Ignore settings panel, and follow the skin without it
- Blocks: the carried copy wears the block's mark and tint with the Scope cleared, the art without
- Blocks: a block's glyph and label go through S.Mark and S.Text on every apply
- Blocks: every hidden row is a row of the list, so the indices the library moves are the real ones
- Blocks: the geometry handed to the library is the published pair, not a private copy
- Blocks: the handle offers the localized drag tooltip, and the cataloged icon
- Blocks: the glyph sits clear of the library's handle gutter
- Blocks: a reused block comes back at full alpha
- Blocks: an item with no label draws an empty string, not a nil
- Blocks: CancelReorder survives a page that never rendered a list
- Blocks: parking twice parks once, and the next render binds the same rows
- Blocks: the park is announced on the debug log, with the row count
- Blocks: the returned list is the caller's own, and a park does not empty it
- Blocks: the library's list lines follow the debug flag as it is NOW, not at first paint

### test_columns.lua (15)

- Columns: the page draws one block per statistic in the catalog
- Columns: the blocks are in the STORED order, ticked ones first
- Columns: unticking a column drops it to the TOP of the disabled group
- Columns: ticking a statistic adds it as the RIGHTMOST column
- Columns: the last shown column cannot be unticked, and the refusal is said
- Columns: dragging a block reorders the stored array
- Columns: a drag that goes nowhere writes nothing
- Columns: no change is applied under combat lockdown, and the reason is said
- Columns: a refused write is REPORTED and the page is not repainted
- Columns: an accepted write IS repainted
- Columns: the stored array is never the page's own working copy
- Columns: the page draws two tabs, Column list then Column header
- Columns: the Column header tab renders exactly its group's rows, Font then Background, with no group heading
- Columns: leaving the Column list tab mid-drag cancels the reorder BEFORE the scroll clear
- Columns: the block editor's explanatory line sits a row gap above the list, never flush (LibKa0s#127)

### test_windows_rail.lua (17)

- Windows rail: the seven entries register under their page keys, on both builds
- Windows rail: the band, then the rail General..Columns, 120 wide, opening on General
- Windows rail: the band carries New window beside the picker, and it creates and selects a window
- Windows rail: the draw order is PageBanner, NavRail, TabStrip
- Windows rail: General is one General tab holding the window's acts and a Copy settings from block
- Windows rail: Settings to copy names what is copied, in rail order
- Windows rail: a rail click draws that entry's own strip under the same band
- Windows rail: each entry keeps its own tab, including one chosen by the library's own strip click
- Windows rail: choosing another window in the band keeps the entry and its tab
- Windows rail: leaving Columns on the rail mid-drag cancels the reorder BEFORE the scroll clear
- Windows rail: Defaults restores the active entry's rows for the active window; General keeps the name; Columns restores both halves
- Windows rail: the page offers one Defaults button whose tooltip fits every entry
- Windows rail: a former sub-page key opens Windows on that entry, drawn on its next show
- Windows rail: SelectTab on an entry key selects the entry and its tab; the addon page stays the library's
- Windows rail: selecting an entry is refused in combat and moves nothing
- Windows rail: OpenOptionsPage in combat opens nothing and selects nothing
- Windows rail: the name box renames the window it shows, when another has the same name

### test_confirm_combat.lua (4)

- Confirm in combat: Delete window's accept is refused, and the window stays
- Confirm in combat: Reset all's accept is refused, and nothing resets
- Confirm in combat: neither press opens its popup in combat
- Confirm in combat: out of combat both accepts still act

### test_degraded.lua (39)

- Degraded: the library really is absent, so every case below is measuring a stub
- Degraded: every seam soft-optionals its major, so a missing library is not a load error
- Degraded: core/CoreSetup.lua takes its fallback and the printer still works
- Degraded: the 'not installed' line is said ONCE, on the first line the addon prints
- Degraded: the secret-safe probe survives, because this addon's values are secret
- Degraded: the window chrome degrades to NOTHING rather than to a hand-copied backdrop
- Degraded: the stored-color reader does NOT degrade to nothing
- Degraded: core/PerfSetup.lua takes its fallback and every bracket short-circuits
- Degraded: core/DebugLogSetup.lua takes its fallback and the flag still works
- Degraded: settings/Slash.lua takes its fallback
- Degraded: settings/OptionsSetup.lua takes its fallback and says the panel is unavailable
- Degraded: a bare `/mm` runs `config`, which names the unavailable panel
- Degraded: `/mm help` still prints every verb
- Degraded: every declared verb is reachable and none of them raises
- Degraded: the schema verbs NAME the missing library rather than going quiet
- Degraded: the host verbs are untouched, because they never went to the library
- Degraded: an unknown verb is named and followed by help
- Degraded: `/mm version` still answers with the packaged version
- Degraded: the options stub publishes every Helpers member the page files touch
- Degraded: LSMValues keeps its DEFERRED shape and never answers an empty list
- Degraded: reset-everything still works, and still refuses to touch the Profiles page
- Degraded: `/mm resetall` still asks, and accepting still resets the profile
- Degraded: a reset-all logs ONE line in total, the profile handler's
- Degraded: the schema row count is UNCHANGED versus a full load, bar the composed blocks
- Degraded: the schema is the same rows, path for path and page for page
- Degraded: every schema page is registered as an options page on both paths
- Degraded: the namespace publishes the same seam members with and without the library
- Degraded: every NS.Perf member the addon actually reaches exists on the stub
- Degraded: the export modal refuses to open with no dropdown widget
- Degraded: the addon still enables end to end with no library
- Degraded: a refused event name costs only itself with no library, and is recorded
- Degraded: the bus stub still hands every receiver a target, untracked
- Degraded: with only LibKa0s-Slash missing, a disabled left click opens the panel and raises nothing
- Degraded: the stub's disabled-line format is the library's, byte for byte
- Degraded: the stub's perf-hold line is the library's, byte for byte
- Degraded: /mm disable stores enabled=false and stands the addon down with no library
- Degraded: /mm enable after /mm disable restores the registrations with no library
- Degraded: with only the Options majors missing, /mm disable and /mm enable still work
- Degraded: the stub refuses a row-less path it was not told to write through

### test_surface_parity.lua (5)

- parity: the Options stub carries every public member of the live Helpers surface
- parity: NS.Compat and NS.Secrets carry every LibKa0s-Compat-1.0 member between them
- parity: the bus stub carries the LibKa0s-Bus-1.0 surface, and its record the instance's
- parity: the Schema stub carries the live runtime's surface, and a degraded batch lands
- parity: the Slash stub carries the live dispatcher's surface

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (29)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the window's fill and edge changes
- skin switch: the window's fill and edge changes with the Scope ignored
- skin switch: the window's title changes
- skin switch: the title bar's band changes
- skin switch: the session line changes
- skin switch: a column label changes
- skin switch: the column header band changes
- skin switch: the sort arrow changes
- skin switch: the unavailable notice changes
- skin switch: the unavailable notice changes with the Scope ignored
- skin switch: a header control's tint changes
- skin switch: a header control's tint changes with the Scope ignored
- skin switch: a cell's number changes
- skin switch: a cell's bar texture changes
- skin switch: a classless row's fill changes
- skin switch: a cell's outline changes
- skin switch: the row's mouseover wash changes
- skin switch: the row's mouseover wash changes with the Scope ignored
- skin switch: the row's self edge changes
- skin switch: the unit icon's border changes
- skin switch: the empty state changes
- skin switch: the empty state changes with the Scope ignored
- skin switch: the Export modal changes
- skin switch: the Export modal changes with the Scope ignored
- skin switch: a tooltip's spell line changes
- skin switch: a Custom cell fill changes
- skin switch: a Custom cell background changes

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_loadorder.lua | 10 |
| test_clients.lua | 4 |
| test_layout_cap.lua | 13 |
| test_complexity_register.lua | 4 |
| test_deviation_register.lua | 1 |
| test_texture_paths.lua | 6 |
| test_docmap.lua | 1 |
| test_doc_structure.lua | 6 |
| test_lintconfig.lua | 4 |
| test_prose.lua | 16 |
| test_constants.lua | 25 |
| test_secrets.lua | 42 |
| test_compat.lua | 45 |
| test_state.lua | 17 |
| test_locale.lua | 12 |
| test_database.lua | 28 |
| test_database_migrations.lua | 52 |
| test_migrations.lua | 17 |
| test_diagnostics.lua | 37 |
| test_diagnostics_deathrecap.lua | 31 |
| test_diagnostics_identity.lua | 23 |
| test_diagnostics_feign.lua | 19 |
| test_diagnostics_runtime.lua | 23 |
| test_defaults.lua | 24 |
| test_coresetup.lua | 33 |
| test_perfsetup.lua | 26 |
| test_debuglogsetup.lua | 34 |
| test_mediasetup.lua | 7 |
| test_envsetup.lua | 13 |
| test_sim_seam.lua | 10 |
| test_sim_world.lua | 21 |
| test_sim_drivers.lua | 11 |
| test_sim_session.lua | 26 |
| test_sim_e2e.lua | 22 |
| test_sim_checkbox.lua | 12 |
| test_sim_start_panel.lua | 9 |
| test_sample_names.lua | 6 |
| test_sim_sample_you.lua | 2 |
| test_launchersetup.lua | 57 |
| test_launcher_skin_entry.lua | 2 |
| test_lifecycle.lua | 40 |
| test_dispatch.lua | 11 |
| test_vendor_sync.lua | 3 |
| test_format.lua | 43 |
| test_format_secret.lua | 7 |
| test_provider.lua | 42 |
| test_provider_recap.lua | 26 |
| test_provider_fields.lua | 11 |
| test_roster.lua | 48 |
| test_feign.lua | 27 |
| test_aggregator.lua | 70 |
| test_aggregator_identity.lua | 32 |
| test_aggregator_certain.lua | 13 |
| test_aggregator_preview.lua | 20 |
| test_aggregator_sort.lua | 20 |
| test_window.lua | 50 |
| test_window_layout.lua | 20 |
| test_window_static.lua | 1 |
| test_window_header.lua | 65 |
| test_window_header_sort.lua | 17 |
| test_window_placement.lua | 51 |
| test_window_lifecycle.lua | 9 |
| test_window_segment.lua | 10 |
| test_window_simstrip.lua | 4 |
| test_layers.lua | 9 |
| test_headercontrols.lua | 71 |
| test_header_glyph_size.lua | 2 |
| test_row.lua | 62 |
| test_row_namecell.lua | 31 |
| test_row_cells.lua | 1 |
| test_row_mouse.lua | 17 |
| test_row_anim.lua | 19 |
| test_targets.lua | 28 |
| test_tooltip.lua | 16 |
| test_tooltip_lines.lua | 41 |
| test_tooltip_builders.lua | 24 |
| test_tooltip_deaths.lua | 61 |
| test_tooltip_place.lua | 13 |
| test_drilldown.lua | 60 |
| test_export.lua | 67 |
| test_export_modal.lua | 50 |
| test_insights.lua | 42 |
| test_fade.lua | 17 |
| test_menu_selected.lua | 3 |
| test_visibility.lua | 47 |
| test_windowmanager.lua | 54 |
| test_schema.lua | 41 |
| test_schema_paths.lua | 50 |
| test_schema_batch.lua | 13 |
| test_schema_defaults.lua | 18 |
| test_settings_pin.lua | 2 |
| test_settings_layout.lua | 12 |
| test_settings_words.lua | 27 |
| test_slash.lua | 52 |
| test_slash_diagnostics.lua | 25 |
| test_reports.lua | 17 |
| test_slash_refusal.lua | 11 |
| test_slash_profile.lua | 11 |
| test_disabled.lua | 46 |
| test_library_lines.lua | 11 |
| test_trace_coverage.lua | 34 |
| test_options_panel.lua | 37 |
| test_options_tabs.lua | 17 |
| test_skinsetup.lua | 24 |
| test_skin_outline.lua | 9 |
| test_skin_verb.lua | 6 |
| test_skin_chrome.lua | 8 |
| test_skin_hud.lua | 9 |
| test_skin_flip.lua | 21 |
| test_skin_swatches.lua | 10 |
| test_skin_fix.lua | 37 |
| test_skin_fonts.lua | 15 |
| test_skin_window.lua | 13 |
| test_titlebar.lua | 4 |
| test_window_titles.lua | 5 |
| test_header_buttons.lua | 14 |
| test_header_band.lua | 12 |
| test_skin_picker.lua | 22 |
| test_skin_settings.lua | 5 |
| test_skin_tools.lua | 5 |
| test_glyphs.lua | 1 |
| test_columnblocks.lua | 43 |
| test_columns.lua | 15 |
| test_windows_rail.lua | 17 |
| test_confirm_combat.lua | 4 |
| test_degraded.lua | 39 |
| test_surface_parity.lua | 5 |
| test_eol.lua | 2 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 29 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **2952** |
