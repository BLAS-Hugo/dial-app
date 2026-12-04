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
| `recipes.json` | Pour-guide templates with relative phases | 12 filter (6 named), 3 espresso |

## Rules

- Codes are snake_case, except countries (ISO alpha-2) and flavour note paths (`fruity.berry.blueberry`).
- Codes, quick-flag `bit` positions and method variable `key`s end up in user data. Never rename, reuse or renumber them; add new ones instead.
- Each file carries a `version`. The loader should upsert by code and never delete a code that user data references.
- `test/seed/seed_data_test.dart` checks that every file parses, labels are bilingual, codes are unique, flavour families match `FlavourFamily`, and recipe phases are ordered.

## Named recipes

Recipes published by a known brewer carry a `source` (author, title, the original URL, and `via` when the steps were transcribed from another page) and an `original` (dose, water, temperatures in pour order, grind). The pour guide credits them, opens at the published water and warns when `tempC` lists more than one temperature, since a basic kettle can't change temperature mid-brew. Only add a named recipe when its steps can be checked against a public source.

| Code | Recipe | Source | Published | Temperature |
| --- | --- | --- | --- | --- |
| `v60_4_6` | Tetsu Kasuya's 4:6 (World Brewers Cup 2016) | [Hario UK interview, 2022](https://www.hario.co.uk/blogs/hario-ambassadors/hario-v60-recipe-interview-with-hario-ambassador-tetsu-kasuya) | 20 g / 300 g, coarse | 92 °C |
| `v60_hoffmann_ultimate` | James Hoffmann, The Ultimate V60 Technique | [YouTube](https://www.youtube.com/watch?v=AI4ynXzkSQo), steps via [Hario USA](https://www.hario-usa.com/blogs/recipes-and-more-from-friends/james-hoffmann-uitimate-v60-technique) | 30 g / 500 g | 100 °C |
| `v60_hoffmann_1cup` | James Hoffmann, A Better 1 Cup V60 Technique | [YouTube](https://www.youtube.com/watch?v=1oB1oDrDkHM), steps via [AeroPrecipe](https://aeroprecipe.com/recipes/james-hoffmann-better-1-cup-v60-technique) | 15 g / 250 g | 100 °C |
| `v60_hedrick_one_and_done` | Lance Hedrick, One and Done | [YouTube](https://www.youtube.com/watch?v=PNFVCmxBjQQ), steps via [Gota](https://gota.cafe/en/recipes/v60-02/hedrick-one-and-done) | 15 g / 225 g | 93 °C |
| `switch_fukahori` | Emi Fukahori's Switch (World Brewers Cup 2018 champion) | [European Coffee Trip](https://europeancoffeetrip.com/easy-hario-switch-recipe-emi-fukahor/) | 14 g / 200 g | 93 °C |
| `switch_hedrick_gong_fu` | Lance Hedrick, Hario Switch: The Gong Fu Recipe | [YouTube](https://www.youtube.com/watch?v=blQsogeBG7M), steps via [Gota](https://gota.cafe/en/recipes/hario-switch-02/hedrick-gong-fu) | 15 g / 250 g | 75 → 90 °C (needs temp control) |

Timing notes: Hoffmann's stir-and-swirl and Hedrick's Gong Fu digs are single action phases at the times the sources give (the "let it drain a little, then swirl" wait has no published time). Fukahori's opening and continuous pour are one phase at 0:30.

## Open review points

1. Variety groups: Sidra, Typica Mejorado, Pink Bourbon and Chiroso are filed as Ethiopian landraces (genetic testing points there); Mokka, Bernardina, Ombligón, Papayo and Bourbon Aruzi are under "other / uncertain".
2. Processes: `co_fermented` and `infused` carry `addedFlavour: true` so stats can filter them. Keep both or merge?
3. Roast steps: Agtron ranges are approximate and only used to auto-select a step.
4. Tasting anchors: reword any 1/3/5 description that doesn't match how you taste.
5. Ninja Luxe Café preset: confirm which direction is finer on the built-in grinder, and whether preinfusion or pressure can be changed (both `false` for now).
