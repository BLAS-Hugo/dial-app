# Seed data

Reference lists bundled as JSON assets in `assets/seed/` and meant to be loaded into drift on first run and on upgrades. No loader exists yet; this only adds the data and its tests.

Every value has a stable `code`. Labels are `{ en, fr }`. Proper nouns (varieties, regions, gear names) are not translated. Colours never live in seed data: flavour families map to `DialTokens.flavour` through `FlavourFamily` ids, and roast steps map to `DialTokens.roast` by `value - 1`.

| File | Contents | Count |
| --- | --- | --- |
| `countries.json` | Producing countries (ISO alpha-2) by continent, with seeded regions for the learned region picklist | 59 countries, 174 regions |
| `varieties.json` | Varieties in 10 browsing groups, with `popular` flags and search aliases | 100 |
| `processing_and_roast.json` | Processes (5 families), decaf methods, roast intents, 6 roast steps with approximate Agtron ranges | 24 processes |
| `flavours.json` | Own flavour taxonomy: family > group > note. Family codes = `FlavourFamily` ids | 9 families, 124 notes |
| `tasting.json` | Grade scale, 8 attributes with 1/3/5 anchors, 6 quick flags with fixed bit positions | |
| `gear.json` | Gear types, capability flags, presets (KINGrinder K6, Ninja Luxe Café, V60, Switch, kettles, scale, papers, water) | |
| `drinks.json` | Drink types, milk types, frother settings | |
| `methods.json` | V60, Switch, espresso and café definitions in the VariableDef format | 4 methods |
| `recipes.json` | Pour-guide templates with relative phases | 7 filter, 3 espresso |

## Rules

- Codes are snake_case, except countries (ISO alpha-2) and flavour note paths (`fruity.berry.blueberry`).
- Codes, quick-flag `bit` positions and method variable `key`s end up in user data. Never rename, reuse or renumber them; add new ones instead.
- Each file carries a `version`. The loader should upsert by code and never delete a code that user data references.
- `test/seed/seed_data_test.dart` checks that every file parses, labels are bilingual, codes are unique, flavour families match `FlavourFamily`, and recipe phases are ordered.

## Open review points

1. Variety groups: Sidra, Typica Mejorado, Pink Bourbon and Chiroso are filed as Ethiopian landraces (genetic testing points there); Mokka, Bernardina, Ombligón, Papayo and Bourbon Aruzi are under "other / uncertain".
2. Processes: `co_fermented` and `infused` carry `addedFlavour: true` so stats can filter them. Keep both or merge?
3. Roast steps: Agtron ranges are approximate and only used to auto-select a step.
4. Tasting anchors: reword any 1/3/5 description that doesn't match how you taste.
5. Ninja Luxe Café preset: confirm which direction is finer on the built-in grinder, and whether preinfusion or pressure can be changed (both `false` for now).
