import 'dart:convert';

import 'package:coffee_engine/coffee_engine.dart';
import 'package:signals/signals.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../core/settings/settings_store.dart';
import '../../../data/services/prior_service.dart';
import '../../../data/repositories/bags_repository.dart';
import '../../../data/repositories/beans_repository.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../data/repositories/roasters_repository.dart';
import '../../../data/repositories/cups_repository.dart';
import '../../../data/services/cup_log_service.dart';
import '../../../data/services/suggestion_service.dart';
import '../../../domain/bags/bag_stock.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/cups/cup_values.dart';
import '../../../domain/cups/prefill.dart';
import '../../../domain/cups/start_points.dart';
import '../../../domain/methods/method_form.dart';
import '../../../domain/methods/variable_def.dart';
import '../../../domain/recipes/brew_plan.dart';
import '../../../domain/recipes/pour_guide.dart';
import '../../../domain/tasting/tasting.dart';

/// A start point of the brew step.
class StartOption {
  const StartOption(
    this.kind,
    this.values, {
    this.refId,
    this.recipe,
    this.best,
    this.payload,
    this.similarTo = const [],
  });

  final StartKind kind;
  final Map<String, Object?> values;

  /// Cup, recipe or suggestion id, stored as the cup's `startRefId`.
  final String? refId;
  final Recipe? recipe;
  final BestRecipe? best;

  /// The suggestion's stored option.
  final Map<String, dynamic>? payload;

  /// Names of the beans a [StartKind.similar] start came from, most
  /// similar first.
  final List<String> similarTo;
}

/// A bag offered in the "what" step.
class BagChoice {
  const BagChoice(this.bag, this.bean, this.roaster, {this.freezes = const []});
  final Bag bag;
  final Bean bean;
  final Roaster roaster;

  /// Its freezer history, for the effective age.
  final List<FreezePeriod> freezes;

  /// Days off roast at [now], without freezer time.
  int ageDays(DateTime now) =>
      daysOffRoast(bag.roastDate, now, freezes: freezes);
}

/// State of the log-a-cup flow. Step 1 picks the bag and method, step 2
/// sets the recipe (or the café details) with its targets, step 3 guides
/// the pours (bloom, pours, valve) with a clock, step 4 records what the
/// brew actually did (yield, time), step 5 the tasting. Methods without
/// pours to guide skip step 3, and so does editing a cup; methods without
/// result variables, and café cups, skip step 4.
class LogCupController {
  LogCupController({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  final loading = signal<bool>(true);
  final step = signal<int>(1);
  final bags = signal<List<BagChoice>>(const []);
  final bagId = signal<String?>(null);
  final methods = signal<List<MethodDefinition>>(const []);
  final method = signal<MethodDefinition?>(null);
  final form = signal<MethodForm?>(null);

  /// The recipe: every variable, with targets for the result ones.
  final values = signal<Map<String, Object?>>(const {});
  final errors = signal<Map<String, String>>(const {});

  /// Step 3: what the brew actually did, as you entered it, by result
  /// variable key. Never written back into [values]: a 45 g shot does not
  /// make a 1:2 recipe a 1:2.5 one. What you leave alone is the target
  /// ([measured]).
  final actuals = signal<Map<String, Object?>>(const {});
  final actualErrors = signal<Map<String, String>>(const {});
  final venueName = signal<String>('');
  final venues = signal<List<Venue>>(const []);
  final saving = signal<bool>(false);

  /// Step 4.
  final tasting = signal<Tasting>(const Tasting());
  final roasterNotes = signal<Set<String>>(const {});
  final recentFlavours = signal<List<String>>(const []);

  /// After saving: the saved cup, the engine's options for the next one
  /// and the option you picked (step 5, shown only when there are options).
  final saved = signal<Cup?>(null);
  final options = signal<List<EngineOption>>(const []);
  final chosen = signal<int?>(null);

  static const whatStep = 1;
  static const recipeStep = 2;
  static const guideStep = 3;
  static const resultStep = 4;
  static const tasteStep = 5;
  static const savedStep = 6;

  /// The result variables of the method on screen ([isResult]): espresso
  /// yield and time, filter time.
  late final results = computed(() {
    final f = form.value;
    if (f == null || isCafe.value) return const <VariableDef>[];
    return [
      for (final v in f.visible(values.value))
        if (isResult(v)) v,
    ];
  });

  /// The result as saved: what you entered, else the target.
  late final measured = computed(
    () => {
      for (final v in results.value)
        v.key: actuals.value[v.key] ?? values.value[v.key],
    },
  );

  /// Café cups and methods without results have no result step.
  late final hasResultStep = computed(() => results.value.isNotEmpty);

  /// The guided pours of the recipe on screen; null for methods without
  /// pours to guide, café cups and when editing a logged cup.
  late final brewPlan = computed(() {
    final f = form.value;
    if (f == null || isCafe.value || _editing.value) return null;
    return brewPlanFor(
      variables: f.visible(values.value),
      values: values.value,
      recipe: start.value?.recipe,
    );
  });

  late final hasGuideStep = computed(() => brewPlan.value != null);

  /// The steps of this flow, in order (the saved step is not counted).
  late final _flow = computed(
    () => [
      whatStep,
      recipeStep,
      if (hasGuideStep.value) guideStep,
      if (hasResultStep.value) resultStep,
      tasteStep,
    ],
  );

  /// Steps shown in the header.
  late final totalSteps = computed(() => _flow.value.length);

  /// Position of the current step in the header.
  late final stepNumber = computed(() {
    final i = _flow.value.indexOf(step.value);
    return i < 0 ? step.value : i + 1;
  });

  /// Step 2: where the brew can start from, the one in use, and what the
  /// brew changed since.
  final starts = signal<List<StartOption>>(const []);
  final start = signal<StartOption?>(null);
  late final changed = computed(() {
    final f = form.value;
    final s = start.value;
    if (f == null || s == null || isCafe.value) return const <String>{};
    final visible = f.visible(values.value);
    return changedKeys(s.values, values.value, visible);
  });

  /// Recipe changes since the start; more than one can't be attributed.
  late final changeCount = computed(
    () => form.value == null
        ? 0
        : recipeChanges(changed.value, form.value!.variables),
  );

  late final isCafe = computed(() => method.value?.kind == MethodKind.cafe);

  BagChoice? get selectedBag {
    for (final b in bags.value) {
      if (b.bag.id == bagId.value) return b;
    }
    return null;
  }

  Prefill? _prefill;
  List<GearItem> _gear = const [];
  MethodDefinition? _cafe;

  /// The cup being edited; null when logging a new one.
  Cup? get editing => _editingCup;
  set editing(Cup? cup) {
    _editingCup = cup;
    _editing.value = cup != null;
  }

  Cup? _editingCup;
  final _editing = signal<bool>(false);

  /// "Brew with this recipe": the recipe and its resolved guide. Kept
  /// while the flow is open, so picking another bag keeps the recipe.
  ({Recipe recipe, PourGuide guide})? _brew;

  Future<void> load({bool done = true}) async {
    final bagsRepo = getIt<BagsRepository>();
    final choices = [
      for (final (bag, bean, roaster) in await bagsRepo.forLogging())
        BagChoice(
          bag,
          bean,
          roaster,
          freezes: await bagsRepo.freezePeriods(bag.id),
        ),
    ];
    final methodsRepo = getIt<MethodsRepository>();
    _gear = await getIt<GearRepository>().all();
    _cafe = await methodsRepo.byCode('cafe');
    final catalog = getIt<SeedCatalog>();
    final list = await methodsRepo.forLogging(
      seedOrder: [for (final m in catalog.methods) m.code],
    );
    final venueList = await getIt<VenuesRepository>().byName();
    batch(() {
      bags.value = choices;
      bagId.value = choices.isEmpty ? null : choices.first.bag.id;
      methods.value = list;
      venues.value = venueList;
      loading.value = !done;
    });
  }

  /// Opens the brew step from an existing cup. With [edit] the cup keeps
  /// its tasting and date and Save writes over it; otherwise it is a
  /// duplicate ("log the same again"): same recipe, fresh tasting, now.
  /// A duplicate starts as [as]: `last`, or `best` from a best recipe.
  Future<void> startFrom(
    Cup cup, {
    required bool edit,
    StartKind as = StartKind.last,
  }) async {
    await load(done: false);
    if (cup.bagId case final id? when bags.value.every((b) => b.bag.id != id)) {
      // A finished bag is not offered for new cups but its cups stay
      // editable.
      final bag = await getIt<BagsRepository>().byId(id);
      final bean = bag == null
          ? null
          : await getIt<BeansRepository>().byId(bag.beanId);
      final roaster = bean == null
          ? null
          : await getIt<RoastersRepository>().byId(bean.roasterId);
      if (bag != null && bean != null && roaster != null) {
        bags.value = [
          ...bags.value,
          BagChoice(
            bag,
            bean,
            roaster,
            freezes: await getIt<BagsRepository>().freezePeriods(bag.id),
          ),
        ];
      }
    }
    final m = cup.methodId == null
        ? null
        : await getIt<MethodsRepository>().byId(cup.methodId!);
    if (m == null) {
      loading.value = false;
      return;
    }
    final f = MethodForm.fromDefinition(
      m,
      catalog: getIt<SeedCatalog>(),
      gear: _gear,
    );
    final venue = cup.venueId == null
        ? null
        : await getIt<VenuesRepository>().byId(cup.venueId!);
    final taste = edit
        ? Tasting.fromCup(
            cup,
            flavours: await getIt<CupsRepository>().flavours(cup.id),
          )
        : const Tasting();
    final start = {...f.defaults(), ...valuesFromCup(cup, f.variables)};
    final measured = edit
        ? actualsFromCup(cup, f.variables)
        : const <String, Object?>{};
    _prefill = edit
        ? Prefill(
            start,
            cup.startKind ?? StartKind.blank,
            startRefId: cup.startRefId,
          )
        : Prefill(start, as, startRefId: cup.id);
    editing = edit ? cup : null;
    batch(() {
      bagId.value = cup.bagId ?? bagId.value;
      method.value = m;
      form.value = f;
      values.value = start;
      actuals.value = measured;
      this.start.value = StartOption(
        _prefill!.start,
        start,
        refId: _prefill!.startRefId,
      );
      venueName.value = venue?.name ?? '';
      tasting.value = taste;
      step.value = recipeStep;
      loading.value = false;
    });
  }

  MethodDefinition? get cafeMethod => _cafe;

  /// Opens the brew step with [recipe] resolved through [guide], on the
  /// preselected bag.
  Future<void> startFromGuide(Recipe recipe, PourGuide guide) async {
    await load(done: false);
    _brew = (recipe: recipe, guide: guide);
    final m = await getIt<MethodsRepository>().byId(recipe.methodId);
    if (m != null) await pickMethod(m);
    loading.value = false;
  }

  /// Opens the sheet on [bagId] (from a link or a quick action) and, when
  /// the bag has cups, straight on its last method: logging the usual cup
  /// is one tap away. An unknown or finished bag opens the sheet as usual.
  Future<void> startForBag(String bagId) async {
    await load(done: false);
    if (bags.value.any((b) => b.bag.id == bagId)) {
      this.bagId.value = bagId;
      final last = [
        for (final c in await getIt<CupsRepository>().byBag(bagId))
          if (c.kind == CupKind.home && c.methodId != null) c,
      ].firstOrNull;
      final m = last == null
          ? null
          : methods.value.where((m) => m.id == last.methodId).firstOrNull;
      if (m != null) await pickMethod(m);
    }
    loading.value = false;
  }

  /// Opens the brew step on [bagId] and [methodId] with a last-dose split:
  /// the start's values with [doseG] and [outG] in place.
  Future<void> startLastDose({
    required String bagId,
    required String methodId,
    required double doseG,
    required double outG,
  }) async {
    await load(done: false);
    if (bags.value.any((b) => b.bag.id == bagId)) this.bagId.value = bagId;
    final m = await getIt<MethodsRepository>().byId(methodId);
    if (m != null) {
      await pickMethod(m);
      final f = form.value!;
      final dose = byRole(f.variables, 'dose');
      final out = byRole(f.variables, 'water') ?? byRole(f.variables, 'yield');
      final split = {
        ...values.value,
        if (dose != null) dose.key: doseG,
        if (out != null) out.key: outG,
      };
      final s = start.value!;
      useStart(
        StartOption(
          s.kind,
          split,
          refId: s.refId,
          recipe: s.recipe,
          best: s.best,
          payload: s.payload,
        ),
      );
    }
    loading.value = false;
  }

  /// Picks a method, offers its start points, applies the default one and
  /// moves to step 2.
  Future<void> pickMethod(MethodDefinition m) async {
    final f = MethodForm.fromDefinition(
      m,
      catalog: getIt<SeedCatalog>(),
      gear: _gear,
    );
    final list = m.kind == MethodKind.cafe
        ? [StartOption(StartKind.blank, f.defaults())]
        : await _startsFor(m, f);
    final brew = _brew?.recipe.methodId == m.id;
    StartOption? pick(StartKind k) =>
        list.where((s) => s.kind == k).firstOrNull;
    final first = brew
        ? pick(StartKind.recipe)!
        : pick(StartKind.suggestion) ??
              pick(StartKind.last) ??
              pick(StartKind.similar) ??
              pick(StartKind.recipe) ??
              list.last;
    _prefill = Prefill(first.values, first.kind, startRefId: first.refId);
    batch(() {
      method.value = m;
      form.value = f;
      starts.value = list;
      start.value = first;
      values.value = first.values;
      errors.value = const {};
      actuals.value = const {};
      actualErrors.value = const {};
      step.value = recipeStep;
    });
  }

  /// Best, last, recipe, suggestion and blank, when they exist.
  Future<List<StartOption>> _startsFor(
    MethodDefinition m,
    MethodForm f, {
    Recipe? recipe,
  }) async {
    final cups = getIt<CupsRepository>();
    final settings = getIt<SettingsStore>();
    final bag = bagId.value;
    final brew = _brew?.recipe.methodId == m.id ? _brew : null;
    final lastSameMethod = await cups.lastForMethod(m.id);
    final theRecipe =
        recipe ??
        brew?.recipe ??
        await getIt<RecipesRepository>().defaultFor(
          m.id,
          seedOrder: [for (final r in getIt<SeedCatalog>().recipes) r.code],
        );
    Prefill base({Recipe? recipe, PourGuide? guide}) => prefill(
      form: f,
      kind: m.kind,
      lastSameMethod: lastSameMethod,
      recipe: recipe,
      guide: guide,
      lastPaperId: settings.lastPaperId.value,
      lastWaterId: settings.lastWaterId.value,
    );
    Map<String, Object?> fromCup(Cup c) => {
      ...f.defaults(),
      ...valuesFromCup(c, f.variables),
    };

    final bagCups = bag == null
        ? const <Cup>[]
        : await cups.forBagAndMethod(bagId: bag, methodId: m.id);
    final last = bagCups.lastOrNull;
    final best = bestRecipe(bagCups);
    final pending = last == null
        ? null
        : await getIt<SuggestionsRepository>().pendingAfter(
            bagId: bag!,
            methodId: m.id,
            afterCupId: last.id,
          );

    StartOption? suggestion;
    if (pending != null && last != null) {
      final payload = jsonDecode(pending.payloadJson) as Map<String, dynamic>;
      final back = payload['variable'] == 'backToBest'
          ? bagCups.where((c) => c.id == payload['cupId']).firstOrNull
          : null;
      suggestion = StartOption(
        StartKind.suggestion,
        back != null
            ? fromCup(back)
            : applySuggestion(fromCup(last), payload, f.variables),
        refId: pending.id,
        payload: payload,
      );
    }
    final fromRecipe = theRecipe == null
        ? null
        : base(
            recipe: theRecipe,
            guide: brew?.recipe.id == theRecipe.id ? brew?.guide : null,
          );
    final similar = bag == null || bagCups.isNotEmpty
        ? null
        : await _similarStart(bag, m, f, (fromRecipe ?? base()).values);
    return [
      if (best != null)
        StartOption(
          StartKind.best,
          fromCup(best.cup),
          refId: best.cup.id,
          best: best,
        ),
      if (last != null)
        StartOption(StartKind.last, fromCup(last), refId: last.id),
      if (fromRecipe != null)
        StartOption(
          StartKind.recipe,
          fromRecipe.values,
          refId: theRecipe!.id,
          recipe: theRecipe,
        ),
      ?suggestion,
      ?similar,
      StartOption(StartKind.blank, base().values),
    ];
  }

  /// A new bag's start: [base] (the recipe, else blank) moved towards
  /// what worked for the most similar past beans on [m].
  Future<StartOption?> _similarStart(
    String bagId,
    MethodDefinition m,
    MethodForm f,
    Map<String, Object?> base,
  ) async {
    final bag = bags.value.where((b) => b.bag.id == bagId).firstOrNull?.bag;
    if (bag == null) return null;
    final dose = byRole(f.variables, 'dose');
    final out = byRole(f.variables, 'yield') ?? byRole(f.variables, 'water');
    final grind = byRole(f.variables, 'grind');
    VariableDef? byKey(String key) =>
        f.variables.where((v) => v.key == key).firstOrNull;
    final grinder = byKey('grinder');
    final temp = byKey('temp_c');
    double? numOf(VariableDef? v) => (base[v?.key] as num?)?.toDouble();
    final prior = await getIt<PriorService>().startFor(
      bag,
      m.id,
      defaultDoseG: numOf(dose),
      defaultOutG: numOf(out),
      defaultGrind: numOf(grind)?.round(),
      defaultTempC: numOf(temp),
      grinderId: base[grinder?.key] as String?,
    );
    if (prior == null) return null;
    final names = [
      for (final r in prior.refs)
        (await getIt<BeansRepository>().byId(r.beanId))?.name ?? '',
    ];
    return StartOption(
      StartKind.similar,
      {
        ...base,
        if (dose != null && prior.doseG != null) dose.key: prior.doseG,
        if (out != null && prior.outG != null) out.key: prior.outG,
        if (grind != null && prior.grind != null) grind.key: prior.grind,
        if (temp != null && prior.tempC != null) temp.key: prior.tempC,
      },
      refId: prior.refs.first.cupId,
      similarTo: names,
    );
  }

  /// Starts the brew over from [option]: its values, and the baseline the
  /// "what changed" highlights compare against.
  void useStart(StartOption option) {
    _prefill = Prefill(option.values, option.kind, startRefId: option.refId);
    batch(() {
      start.value = option;
      values.value = option.values;
      errors.value = const {};
    });
  }

  /// Recipes of the current method, for the recipe start.
  Future<List<Recipe>> recipes() async {
    final m = method.value;
    if (m == null) return const [];
    return getIt<RecipesRepository>().byMethod(m.id);
  }

  /// Switches the recipe start to [recipe] and uses it.
  Future<void> useRecipe(Recipe recipe) async {
    final m = method.value;
    final f = form.value;
    if (m == null || f == null) return;
    final list = await _startsFor(m, f, recipe: recipe);
    final option = list.firstWhere((s) => s.kind == StartKind.recipe);
    starts.value = list;
    useStart(option);
  }

  void setValue(String key, Object? value) {
    values.value = {...values.value, key: value};
    if (errors.value.containsKey(key)) {
      errors.value = {...errors.value}..remove(key);
    }
  }

  /// Records what the brew did for result variable [key].
  void setActual(String key, Object? value) {
    actuals.value = {...actuals.value, key: value};
    if (actualErrors.value.containsKey(key)) {
      actualErrors.value = {...actualErrors.value}..remove(key);
    }
  }

  void back() {
    final flow = _flow.value;
    final i = flow.indexOf(step.value);
    if (i > 0) step.value = flow[i - 1];
  }

  /// Problems with the results as they will be saved: within range.
  Map<String, String> _validateActuals() {
    final f = form.value;
    if (f == null) return const {};
    final ranges = f.validate({...values.value, ...measured.value});
    return {for (final v in results.value) v.key: ?ranges[v.key]};
  }

  /// Validates the current step and moves on: recipe → guide → result →
  /// taste.
  /// False when invalid.
  Future<bool> next() async {
    final f = form.value;
    if (f == null) return false;
    if (step.value == guideStep) {
      if (hasResultStep.value) {
        step.value = resultStep;
        return true;
      }
      return _toTaste();
    }
    if (step.value == resultStep) {
      final problems = _validateActuals();
      if (problems.isNotEmpty) {
        actualErrors.value = problems;
        return false;
      }
      return _toTaste();
    }
    final problems = f.validate(values.value);
    if (problems.isNotEmpty) {
      errors.value = problems;
      return false;
    }
    if (hasGuideStep.value) {
      step.value = guideStep;
      return true;
    }
    if (hasResultStep.value) {
      step.value = resultStep;
      return true;
    }
    return _toTaste();
  }

  Future<bool> _toTaste() async {
    final bag = method.value?.kind == MethodKind.cafe ? null : selectedBag;
    final notes = bag == null
        ? const <String>{}
        : await getIt<BeansRepository>().roasterNotes(bag.bean.id);
    final recent = await getIt<CupsRepository>().recentFlavours();
    batch(() {
      roasterNotes.value = notes;
      recentFlavours.value = recent;
      step.value = tasteStep;
    });
    return true;
  }

  void setTasting(Tasting t) => tasting.value = t;

  /// Saves the cup with its tasting. Returns null when the brew is invalid
  /// (and sends you back to it).
  Future<Cup?> save() async {
    final f = form.value;
    final m = method.value;
    if (f == null || m == null || saving.value) return null;
    final problems = f.validate(values.value);
    final cafe = m.kind == MethodKind.cafe;
    if (problems.isNotEmpty) {
      batch(() {
        errors.value = problems;
        step.value = recipeStep;
      });
      return null;
    }
    final missing = cafe ? const <String, String>{} : _validateActuals();
    if (missing.isNotEmpty) {
      batch(() {
        actualErrors.value = missing;
        step.value = resultStep;
      });
      return null;
    }
    saving.value = true;
    try {
      final visible = {for (final v in f.visible(values.value)) v.key};
      final kept = {
        for (final e in values.value.entries)
          if (visible.contains(e.key)) e.key: e.value,
      };
      final venue = cafe && venueName.value.trim().isNotEmpty
          ? await getIt<VenuesRepository>().findOrCreate(venueName.value)
          : null;
      final bag = selectedBag;
      final service = getIt<CupLogService>();
      final original = editing;
      final draft = CupDraft(
        kind: cafe ? CupKind.cafe : CupKind.home,
        bagId: cafe ? null : bag?.bag.id,
        venueId: venue?.id,
        methodId: m.id,
        brewedAt: original?.brewedAt ?? _clock(),
        startKind: _prefill?.start,
        startRefId: _prefill?.startRefId,
        values: kept,
        actuals: cafe ? const {} : measured.value,
        variables: f.variables,
        tasting: tasting.value,
      );
      final cup = original == null
          ? await service.log(draft)
          : await service.edit(original.id, draft);
      final settings = getIt<SettingsStore>();
      if (cup.paperId != null) settings.lastPaperId.value = cup.paperId;
      if (cup.waterId != null) settings.lastWaterId.value = cup.waterId;
      if (original == null) {
        final next = await getIt<SuggestionService>().forCup(
          cup,
          changedVariables: changeCount.value,
        );
        if (next.isNotEmpty) {
          batch(() {
            saved.value = cup;
            options.value = next;
            step.value = savedStep;
          });
        }
      }
      return cup;
    } finally {
      saving.value = false;
    }
  }

  /// Makes option [index] the start of the next cup of this bag.
  Future<void> choose(int index) async {
    final cup = saved.value;
    if (cup == null || index >= options.value.length) return;
    await getIt<SuggestionService>().choose(cup, options.value[index]);
    chosen.value = index;
  }

  void dispose() {
    for (final s in [
      saved,
      options,
      chosen,
      loading,
      step,
      bags,
      bagId,
      methods,
      method,
      form,
      values,
      errors,
      actuals,
      actualErrors,
      venueName,
      venues,
      saving,
      tasting,
      roasterNotes,
      recentFlavours,
    ]) {
      s.dispose();
    }
    changeCount.dispose();
    stepNumber.dispose();
    _flow.dispose();
    hasGuideStep.dispose();
    brewPlan.dispose();
    _editing.dispose();
    measured.dispose();
    totalSteps.dispose();
    hasResultStep.dispose();
    results.dispose();
    changed.dispose();
    starts.dispose();
    start.dispose();
    isCafe.dispose();
  }
}
