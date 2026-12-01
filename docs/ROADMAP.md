# Dial implementation roadmap

Each step is one PR to `develop`. It follows [CONTRIBUTING.md](../CONTRIBUTING.md): unit, widget and integration tests in the same PR, generated files committed, FR and EN strings, and green CI. "Done when" is what has to be true in the app before merging, on top of that.

**Already merged:** scaffold and design system (#1), seed data in `assets/seed/` (#2), CI with Android and iOS integration jobs (#3).

Test columns: **U** unit, **W** widget, **I** integration (`integration_test/`, on-device database).

## MVP-a: log loop

Goal: every real cup can be logged from the phone, with beans, bags, stock and gear. **Gate:** you log every cup for 2 weeks without falling back to notes.

| # | PR | Scope | Tests | Needs | Done when |
| --- | --- | --- | --- | --- | --- |
| A1 | Domain schema v2 | Drift tables from the plan (roasters, beans + join tables, bags, freeze periods, stock movements, gear, method definitions, recipes, venues, cups, cup flavours, suggestions, settings). `Syncable` columns, UUID v7 ids, soft delete. Migration 1 → 2 with drift schema dumps. Repositories with basic CRUD | U: migration via schema verifier, CRUD per repository, stock ledger sum. W: app boots on v2. I: on-device DB reports `user_version` 2 | none | Schema dumps committed, migration test green, no UI change |
| A2 | Seed loader and catalog | Parse `assets/seed/*.json` into a typed in-memory catalog (code → localised label). Upsert method definitions, recipe templates and gear presets into drift on first run and on seed `version` bump, never deleting referenced codes | U: one parser test per file, idempotent upsert, version bump. W: a picker shows FR and EN labels. I: first launch seeds the device DB | A1 | Fresh install has methods, recipes and presets; relaunch adds nothing twice |
| A3 | Persisted settings | `SettingsStore` backed by the settings table: theme, locale, guided tasting, last-used paper and water | U: read/write round trip. W: switch survives a rebuild. I: survives an app restart | A1 | Settings persist across launches |
| A4 | Input components | `ValueTile`, `QuickNumberSheet` (steppers, long-press repeat, numpad), `MethodChip`, `FlagChip`, `BeanRatingInput`, `AttributeScale`, `StepHeader`, `MoreSection`, `AdaptiveDatePicker` | U: value clamping and step maths. W: one test per component (input, l10n, both brightnesses). I: `QuickNumberSheet` long-press on device | none | Components match DESIGN.md, used nowhere yet |
| A5 | Gear | Gear tab: list, add from preset or blank, capability flags, grinder calibration (clicks per rotation, `GrindNotation`), kettle temperature control, Ninja preset with built-in grinder | U: capability rules, grinder defaults. W: add K6 from preset, calibration preview. I: add K6 + basic kettle, both persist | A1, A2, A4 | Your K6, V60, Switch, Ninja, kettle and scale can be entered in under 2 minutes |
| A6 | Roasters and beans | Beans tab: list, search, filters. Bean form: roaster picker with inline create, countries, learned region and farm picklists, varieties, process, roast intent + step + Agtron, decaf, staple, roaster flavour notes | U: validation, learned picklist query, Agtron → step. W: create a bean with only roaster + name, then with all fields. I: create roaster + bean, still there after restart | A2, A4 | A bean from a known roaster takes 2 fields |
| A7 | Bags and stock | Add bag (weight, roast date), statuses, opened on first cup, stock ledger, "weigh bag" correction, low-stock threshold, `BagCard`, `StockBar`, bean detail with its bags, staple "rebuy" | U: ledger maths, low-stock rule, days off roast. W: bag card states (sealed, open, low, finished). I: add bag, correct weight, see stock update | A6 | Stock always equals initial weight minus logged doses plus corrections |
| A8 | Method form renderer | `VariableDef` model, `showIf` evaluated against selected gear, computed ratio, renderer producing value tiles, choice chips and the Switch phase editor | U: `showIf` rules (basic kettle hides temperature, Ninja shows levels), validation, ratio. W: V60, Switch and espresso forms render the right fields | A2, A4, A5 | Adding a variable to `methods.json` shows it in the form without Dart changes |
| A9 | Log a cup: what + brew | Centre button sheet: bag preselected, method chip, brew tiles prefilled from method default or last cup of that bag + method, "More" section. Saving writes the cup and deducts the dose. Café chip with venue, no recipe and no stock change | U: save deducts stock, edit and delete restore it, café cups don't touch stock. W: the 4-tap minimal path. I: log a V60 cup and a café cup end to end | A7, A8 | A V60 cup can be logged in 4 taps; stock goes down by the dose |
| A10 | Tasting | Overall rating, quick flags, roaster notes as suggestion chips, `FlavourPicker` (family → group → note, recent), full wheel behind "More flavours", guided 8-attribute mode (setting + inline), compare panel | U: flags bitmask, flavour path storage, unset vs 3. W: quick path, guided path, FR labels. I: log a cup with flags and 3 flavours, reopen it | A9 | The quick tasting takes about 5 s, the guided one under 45 s |
| A11 | Journal and cup detail | Journal tab with `CupCard` list, cup detail, edit, duplicate ("log the same again"), delete, exclude from suggestions | U: duplicate copies the recipe but not the tasting. W: list, detail, swipe actions. I: duplicate then delete a cup, stock stays right | A10 | Every logged cup can be found, edited and repeated |
| A12 | Backup and export | JSON backup (versioned format), CSV of cups, share sheet, JSON restore into an empty database | U: export → import round trip, CSV columns. W: settings actions and confirmation. I: export, wipe, restore on device | A11 | A restore reproduces the same journal, stock and gear |

## MVP-b: dial-in

Goal: the app tells you what to change next. **Gate:** across at least 20 followed suggestions, more than half lead to a better grade on the next cup (read from the `suggestions` table).

| # | PR | Scope | Tests | Needs | Done when |
| --- | --- | --- | --- | --- | --- |
| B1 | Recipes and pour guide | Recipe model resolving relative phases, recipe list per method, pour guide screen (ratio and total pickers, `CustomPainter` chart, phase list), "Brew with this recipe" into the log flow | U: 500 g at 1:16.7 resolves to 60/120/500 g, Switch valve phases. W: chart and pickers react. I: open the guide, brew, the cup carries the recipe values | A9 | Your double-bloom 500 g example works end to end |
| B2 | Engine and suggestion on save | `packages/coffee_engine` (pure Dart): rules from config, gear capabilities, effective age, history check. `SuggestionCard` on the save step with its reason and confidence | U: fixture histories per rule (sour + light → finer, no temperature advice on a basic kettle, never repeats a direction that made it worse). W: card shows 1–3 options. I: two sour cups lead to a "grind finer" suggestion | A10 | Every suggestion changes one variable and says why |
| B3 | Start points and best recipe | Start chips on the brew step (best, last, recipe, suggestion, blank), "what changed" highlights, multi-variable warning, best recipe pinned on bag and bean detail, suggestion outcome tracking | U: best-cup rule (2 cups minimum), change detection, outcome derivation. W: chips and highlights. I: follow a suggestion, log, outcome recorded | B1, B2 | The gate metric can be computed |
| B4 | Last-dose optimiser | Engine split of remaining grams within the method's dose range, banner on `BagCard`, option chips that prefill the log | U: 38 g at 15 g 1:16 gives the 3 documented options, espresso basket case. W: banner and options. I: pick an option, the bag ends at 0 g | A7, B2 | A bag can be finished with no leftover |
| B5 | Freezing and splits | Freeze and thaw, split a bag into a sibling, effective age everywhere (cards, engine, stats) | U: effective age with several frozen periods, split ledger. W: freeze and split actions. I: split, freeze, thaw, ages are right | A7 | Frozen days never count toward age |
| B6 | Milk drinks | Drink type, milk type and amount, frother setting on espresso cups; engine ignores milk drinks unless a flag is set | U: engine exclusion rule. W: milk fields appear only for milk drinks. I: log a flat white | A9, B2 | Milk drinks log in the same 4-tap path plus the milk fields |

## Phase 2: learn

Goal: the history starts paying off across bags. **Gate:** decide whether to publish.

| # | PR | Scope | Tests | Needs | Done when |
| --- | --- | --- | --- | --- | --- |
| C1 | Insights | Insights tab: totals, rankings by roaster, process, variety, country and roast step (3 cups minimum), best recipes to remake, monthly cups and grams. `StatTile` | U: every aggregate query. W: empty and filled states. I: stats after a seeded journal | A11 | The numbers match a hand count on fixture data |
| C2 | New-bag priors | Similarity between beans, starting recipe for a new bag from the 3 most similar past beans, fallback to method default | U: similarity scoring, shrinkage to default. W: "suggested start" chip on a new bag. I: new bag of a similar bean starts from the right recipe | B3 | A new bag's first cup starts from a sensible recipe |
| C3 | Rule hit rates | Per-rule success rate from outcomes, ranking options by it | U: rate maths, ranking. W: confidence label changes. I: covered by B3's flow with seeded outcomes | B3 | Rules that fail for you sink |
| C4 | Custom methods and variables | Method editor: add variables (number with unit, choice, yes/no) to a method, or create a new method | U: validation, migration of `valuesJson`. W: editor. I: add a variable, log a cup with it | A8 | A new brewer needs no code change |
| C5 | Quick action | `/log/:bagId` route, app icon quick action, optional home-screen widget | U: route parsing. W: deep link opens the sheet. I: launch with the quick action | A9 | Logging starts in one tap from the home screen |

## Phase 3: share (only if publishing)

| # | PR | Scope | Done when |
| --- | --- | --- | --- |
| D1 | Accounts and sync | Supabase auth, PowerSync (or last-write-wins on `updatedAt`) over the existing `Syncable` columns | Two devices converge after offline edits |
| D2 | LLM summaries | End-of-bag summary and plain-language suggestion text from engine facts, through a server-side function | The app works fully without it |
| D3 | Import from other apps | Beanconqueror import | A real export imports without manual fixes |
| D4 | Store release | Privacy policy, store listings, screenshots, release automation | Approved on both stores |

D-steps follow the same three-layer test rule; their test plans get written when the phase starts.

## Open decisions

- **Overall rating step:** DESIGN.md uses 0.25 steps (beans, Untappd style), `tasting.json` uses 0.5. Pick one before A10.
- **Start points:** A9 prefills from the method default or the last cup, as DESIGN.md does. The full start chips (best, recipe, suggestion) arrive in B3 once those exist.
- **Seed review points** in [seed-data.md](seed-data.md), mainly the Ninja grinder direction, before A5.
