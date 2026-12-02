# Dial design foundations

Approved direction: [`ui-direction.html`](ui-direction.html) (open it in a browser; the second phone is clickable).

## Principles

1. **Fewest taps.** Every flow has a minimal path. Depth (paper, water, pours, the 8 tasting attributes, the full flavour wheel) is opt-in behind "More" expanders.
2. **No prefill from the last cup.** Values come from a saved recipe or the method default. "Brew this again" on a past cup is the only explicit copy.
3. **One branded UI, platform behaviours.** Same layout, colours and components on iOS and Android. Only what users feel follows the OS (see table below).
4. **Untappd-level fun, café calm.** Visual cards, ratings as beans, fun stats; subtle motion, no bounce.

## Colour

Hand-written `ColorScheme`s in `lib/theme/dial_palette.dart` (not `fromSeed`, which turns terracotta into salmon). Extra roles live in the `DialTokens` theme extension.

| Role | Light | Dark | Use |
|---|---|---|---|
| `surface` | `#F5EDE1` cream | `#17110D` roasted | Scaffold |
| `surfaceContainerLow` | `#FFF9F1` paper | `#221913` | Cards, sheets, bottom bar |
| `surfaceContainerHigh` | `#EFE3D2` | `#2D221B` | Tonal buttons, keys |
| `onSurface` | `#2A1A12` espresso | `#F3E7D8` | Text |
| `onSurfaceVariant` | `#6B5647` | `#B9A593` | Secondary text, labels |
| `outlineVariant` | `#E2D3BF` | `#3A2D24` | Card borders, dividers |
| `primary` | `#B0452A` terracotta | `#E5825D` ember | Main actions, selected chips |
| `secondary` | `#4F6E4B` sage | `#94B68F` | Positive / suggestions |
| `tertiary` | `#B57A12` crema | `#E3B04B` | Ratings |
| `DialTokens.flag` | `#F6D9CC` | `#4A2619` | Taste flags (sour, bitter, light, heavy) |
| `DialTokens.flavour[family]` | muted hue per family | lighter hue | Flavour chips and wheel |
| `DialTokens.roast[value - 1]` | 6-step tan to dark brown | lifted for dark ground | Roast step swatches (seed `roast_levels` values 1 to 6) |

Rules: colours never live in data (seed files reference `FlavourFamily.id`, the theme maps it to a colour). Text roles are tested at WCAG AA 4.5:1 in `test/theme/tokens_test.dart`.

## Type

Bundled (works offline, identical on both OSes): **Fraunces** 500/600/700 for screen titles and bean names, **Inter** 400 to 700 for UI. Brew values use tabular figures (`style.tabular`, `DialTextStyles.value`).

| Style | Font | Size |
|---|---|---|
| displaySmall | Fraunces 600 | 32 |
| headlineMedium / Small | Fraunces 600 | 28 / 24 |
| titleLarge | Fraunces 600 | 22 |
| titleMedium | Inter 600 | 16 |
| bodyLarge / Medium | Inter 400 | 16 / 14 |
| labelMedium | Inter 600 | 13 |

## Shape, space, motion

- Radius: 12 chips and keys, 16 buttons, 18 cards and tiles, 24 sheets (`DialRadius`).
- Spacing: 4 pt grid, 4/8/12/16/24/32 (`DialSpace`).
- Touch targets: 44 minimum (`kDialMinTarget`).
- Elevation: none. Borders and tonal surfaces instead of shadows.
- Motion: ~220 ms ease. Haptic selection tick on each step/click change (`DialHaptics.tick`), light impact on save.

## Navigation

Custom bottom bar on both OSes: Journal, Beans, **[+ log a cup]**, Insights, Gear. The centre button opens the log flow as a full-height sheet.

## Log-a-cup flow (minimal path: 4 taps)

1. **What**: most recent open bag preselected; tap a method chip (V60, Switch, Espresso, Café) and the flow moves on by itself. Café skips step 2.
2. **Brew**: 2x2 value tiles (grind, dose, water/yield, total time) prefilled from recipe or method default. Tap a tile: `QuickNumberSheet` with ± steppers (1 click, 0.1 g, 1 g, 5 s; long-press repeats) and a numpad for exact values. "More" expander for paper, water, pours/phases, espresso preinfusion and pressure.
3. **Taste**: overall rating in beans (0.25 steps, drag), quick flags, roaster notes as dashed suggestion chips (one tap to confirm), other flavours via family chips that drill down; full wheel behind "More flavours". "Guided tasting" (8 attributes, 1 to 5 in 0.5 steps) is a setting and an inline expander.
4. **Save**: confirmation with at most one suggestion and its reason.

Grind is always shown as `rotation.click` (`GrindNotation`, K6 = 60 clicks/rotation, so 80 clicks is `1.20`), with the raw click count as helper text.

## Empty states

One illustration style (`EmptyState`), one primary action, a no-setup way out (e.g. "Log a café cup"), optional import link.

## Component inventory

Done in this PR: `DialTheme`, `DialTokens`, `DialBottomBar`, `EmptyState`, `BeanRating` (display), `GrindNotation`, `showDialSheet`, `DialHaptics`.

Inputs (A4, `lib/ui/components/inputs/`): `ValueTile`, `QuickNumberSheet` (+ `RepeatButton`, `StepRange` maths), `MethodChip`, `FlagChip`, `BeanRatingInput`, `AttributeScale`, `StepHeader`, `MoreSection`, `showAdaptiveDatePicker` / `AdaptiveDateField`. Also `CatalogPicker` (A2).

Bags (A7): `BagCard`, `StockBar`.

Method form (A8, `lib/ui/components/method_form/`): `MethodFormView` renders any method from its `methods.json` variables (core tiles in a 2x2 grid, computed ratio, temperature by heat source, milk section, the rest behind `MoreSection`), `VariableField` per type, `PhaseEditor` for the Switch. Logic in `lib/domain/methods/` (`VariableDef`, `ShowIf`, `MethodForm`).

Log flow (A9, `lib/ui/screens/log/`): `LogCupSheet` with a signals `LogCupController`. Step 1 preselects the most recently opened bag and moves on when a method chip is tapped; step 2 is the `MethodFormView`, prefilled from the last cup of that bag and method, else the method's first recipe, the last grinder and remembered gear, and the grinder's seeded setting. Café cups take a venue and a drink and never touch stock. Step 3 (A10) is the taste step.

Tasting (A10, `lib/ui/components/tasting/`): `FlavourPicker` (roaster notes as dashed suggestion chips, your recent flavours, family → group → note with a family or group taggable alone, "More flavours" searches every level), `FlavourChip` (family colour dot, dashed when suggested), `ComparePanel` (both, not tasted, only you). Flavours are stored by their bare code, unique across the three levels; `FlavourTaxonomy.pathOf` gives the path.

Journal (A11): `CupCard` (bean or café, roaster and method, time, rating, flags, flavour dots, "left out" badge), swipe right to log the same again, swipe left to delete after a confirm. `CupDetailScreen` shows the tasting, the compare panel and the recipe read-only (`displayVariable`), with edit, log the same again, leave out of suggestions and delete.

Home before the first cup: when there are bags (open or sealed) but no cup, the journal tab lists them as `ShelfBagTile`s (bean, roaster, state, stock) under "No cups yet"; a tap opens the log sheet on that bag. The empty state ("Your first cup starts with a bag") only shows with no bag at all. Home and the app icon quick actions read `BagsRepository.watchShelf()`, a live drift query, so a bag added anywhere shows up at once.

Data (A12, Gear tab, under Settings): "Back up now" shares a versioned JSON file (`dial-backup`, every table, soft-deleted rows included) through the share sheet, "Export cups (CSV)" shares one row per cup with readable names, "Restore a backup" picks a JSON file, shows what it holds and asks before writing. Restore only runs into an empty journal, so it never merges or overwrites; the empty journal also offers it.

Recipes (B1, `lib/ui/screens/recipes/`): Gear tab → Recipes lists each method's recipes. `PourGuideScreen` has ratio and total pickers (dose for fixed-dose espresso recipes), a `PourChart` (`CustomPainter`: solid pours, dashed waits, valve markers for the Switch) and the phase list. "Brew with this recipe" opens the log at the brew step with the resolved dose, water, time, bloom and phases; the cup starts from `recipe`. Logic in `lib/domain/recipes/pour_guide.dart` (`PourGuide.resolve`).

Engine (B2, `packages/coffee_engine`, pure Dart): reads the latest cups of a bag on a method and offers 1 to 3 options, each changing one variable with its reason and confidence. Rules live in `defaultEngineConfig`; options only cover what the gear can change (no temperature on a basic kettle), never repeat a direction that made the bag worse ("back to best" instead), rest very fresh bags first and grind finer first when stale. Milk drinks count only with a flag.

Recipe first: the log flow is what → recipe (targets: dose, target yield, target time) → result (actual yield and time, prefilled with the targets) → taste. Targets live in `cups.target_out_g` / `target_time_s`, actuals in `water_or_yield_g` / `total_time_s` (filter water is the recipe, so it has no target). The engine diagnoses a missed recipe before the tasting: yield more than 10 % off target → "back to the target yield"; time more than 15 % off the target time scaled to the yield reached → grind coarser (slow) or finer (fast). The tasting then refines it, never pushing further in the direction the brew already overshot, and raises the fix to "consistent" when it agrees. Flags and guided attributes are read together: a taste flag wins over the attributes, a strength flag over the body score. `SuggestionService` maps rows in. After saving, the log sheet shows the options as `SuggestionCard`s; tapping one records it in `suggestions` as the next start. Cups with nothing to fix close the sheet as before.

Start points (B3): the brew step opens with start chips (best, last, recipe, suggestion, blank; only those that exist). A picked suggestion is the default, then the last cup, then the method's recipe; "Choose a recipe" switches recipe. Tiles changed from the start are highlighted, and more than one recipe change shows a warning and lowers the next suggestion's confidence (outcomes such as total time don't count). The best recipe (best mean grade over at least 2 cups at the same recipe) is pinned on the bean and on each bag, with "Brew it". A cup that starts from a suggestion marks it followed with an outcome (better, same, worse) against the cup it followed; `SuggestionsRepository.gate()` gives the MVP-b gate metric. Logic in `lib/domain/cups/start_points.dart`.

Rule hit rates (C3): `SuggestionsRepository.hitRates()` counts followed suggestions with an outcome by option kind (rule, variable, direction, e.g. `sour+light/grind/finer`), across all bags. The engine's `applyHitRates` scores each kind with a Laplace rate, (better + 1) / (followed + 2). From 3 outcomes on, a rate of 0.6 or more raises the confidence one level and 0.35 or less lowers it one level, and the options are ranked by rate (unknown kinds sit at 0.5; ties keep the rule order). A rest for a fresh bag stays first and "back to best" stays last. The card then reads e.g. "Likely · worked 3 of 3 times for you".

Custom methods and variables (C4): Gear → Methods lists every method; tap one to add your own fields, or add a new brewer. A field is a number (unit, optional min and max, precision 1, 0.5 or 0.1), a choice (2 or more options) or a yes/no. It is stored in the method's `variablesJson` in the `methods.json` format, with a `my_` key and `"custom": true`, so the form renders it under "More" with no code change and a seed update of a built-in keeps it (`mergeSeedVariables`). Keys and option codes are fixed once saved, so renaming keeps the logged values, and the type is fixed too. A new method starts from the V60 basics (dose, water, ratio, grinder, grind, temperature, agitation, time, paper, water; kind `custom`, read as filter) or from the espresso fields (kind `espresso`). Saving migrates the method's cups (`migrateValues`): values of removed fields, of removed choice options, or that no longer fit their type are cleared, after a confirmation that says how many cups lose a value. Built-in values are never touched. Logic in `lib/domain/methods/custom_variables.dart` and `MethodEditorService`.

Quick log (C5): `/log` and `/log/:bagId` are app routes (`dialRoute` in `lib/app.dart`) that open the log sheet. With a bag, the sheet opens on it and, if the bag has cups, goes straight to the brew step of its last method, so the usual cup is one tap from saving. An unknown or finished bag opens the plain sheet. Outside the app, `dial://app/log/<bagId>` is the link: Android intent filter and iOS URL type, with Flutter deep linking on. A launch passes the whole link as the initial route (the shell, then the sheet on top), and a running app receives its path. `LogLink` parses both. The app icon's quick actions (`quick_actions`, behind `QuickActionsGateway`) are "Log a cup" plus one per open bag (the newest two), refreshed after each log and on a language change. Each one pushes the same route. No home-screen widget yet: it needs native code on each platform (Android `AppWidgetProvider` and an iOS WidgetKit extension), and the quick actions already give one tap from the home screen.

Last doses (B4): when an open bag has fewer than 3 usual doses left, its card shows a "Finish the bag" banner for the method of its last home cup: up to 3 ways to use every gram (`N × D g`, with the water or espresso yield at the last cup's ratio and a grind hint when the dose moves by 1 g or more), then the usual dose and what it leaves. Picking one opens the log on that method with the dose and water prefilled. Doses stay inside the method's dose range. Logic in `packages/coffee_engine/lib/src/last_doses.dart` and `LastDoseService`.

Freezing and splits (B5): a bag's menu has Freeze / Thaw and Split. Split moves whole grams (half by default) into a sibling bag of the same bean and roast date, frozen by default; both sides are `split` ledger entries, and the sibling keeps the parent's status, opening date and freezer history. Ages are effective everywhere (bag card, log sheet, engine): days off roast minus freezer time, overlapping periods counted once. The card's date line adds the days frozen and "Split from another bag".

Milk drinks (B6): espresso cups have a Drink field (espresso by default); Milk, Milk amount and, with a frother, Frother appear only once the drink has milk. The journal line adds the drink when it isn't a plain shot (`Flat white, oat 150 g`). The engine skips milk drinks without a flag; "Advice on milk drinks" in Gear makes it read them too.

Insights (C1, Insights tab): `StatTile`s for cups (home and café), coffee brewed (doses of home cups), beans tried (and roasters) and the average rating; "What you like best" ranks roasters, processes, varieties, countries and roast steps by mean rating once a group has 3 rated cups (a blend counts for each of its countries); "Recipes to brew again" lists the best recipe of each bean on each method with "Brew it"; the last 12 months as bars with this month's cups and grams. Left-out and deleted cups count nowhere. Logic in `lib/domain/insights/insights.dart`, read by `InsightsService`.

New-bag priors (C2): a bag's first cup on a method offers a "Similar beans" start (the default when there is no suggestion or last cup). Beans compare on roast step, process (same family scores 0.6), countries and varieties (Jaccard) and roaster, weighted 0.3 / 0.25 / 0.2 / 0.1 / 0.15 and scaled by how much is known; decaf against caf halves it. The 3 most similar past beans from 0.4 up give their reference cup on that method (best recipe, else best cup from 3.5), and the recipe start moves towards their similarity-weighted mean by Σs / (Σs + 1). Grind only reads cups from the same grinder. The hint names the beans. Logic in `lib/domain/beans/similarity.dart`, read by `PriorService`.

Next: `FlavourWheel` (radial).

## Platform behaviours

| Element | iOS | Android |
|---|---|---|
| Page transition / back | Cupertino slide, edge swipe | M3 predictive back |
| Bottom bar | Same widget, no ink splash | Same widget, ripple |
| Dialogs | `showAdaptiveDialog` (Cupertino alert) | M3 `AlertDialog` |
| Date and time | `CupertinoDatePicker` in a sheet | M3 date picker |
| Switches, sliders, spinners | `.adaptive` constructors | `.adaptive` constructors |
| Scroll | Bouncing | Clamping + stretch |
| Fonts | Bundled Fraunces + Inter | Same |
