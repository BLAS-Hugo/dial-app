import 'package:signals/signals.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../core/settings/settings_store.dart';
import '../../../data/repositories/bags_repository.dart';
import '../../../data/repositories/catalog_repositories.dart';
import '../../../data/repositories/cups_repository.dart';
import '../../../data/services/cup_log_service.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../domain/cups/prefill.dart';
import '../../../domain/methods/method_form.dart';

/// A bag offered in the "what" step.
class BagChoice {
  const BagChoice(this.bag, this.bean, this.roaster);
  final Bag bag;
  final Bean bean;
  final Roaster roaster;
}

/// State of the log-a-cup flow. Step 1 picks the bag and method, step 2
/// edits the brew (or the café details) and saves.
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
  final values = signal<Map<String, Object?>>(const {});
  final errors = signal<Map<String, String>>(const {});
  final venueName = signal<String>('');
  final venues = signal<List<Venue>>(const []);
  final saving = signal<bool>(false);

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

  Future<void> load() async {
    final choices = [
      for (final (bag, bean, roaster)
          in await getIt<BagsRepository>().forLogging())
        BagChoice(bag, bean, roaster),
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
      loading.value = false;
    });
  }

  MethodDefinition? get cafeMethod => _cafe;

  /// Picks a method, prefills the brew and moves to step 2.
  Future<void> pickMethod(MethodDefinition m) async {
    final f = MethodForm.fromDefinition(
      m,
      catalog: getIt<SeedCatalog>(),
      gear: _gear,
    );
    final cups = getIt<CupsRepository>();
    final settings = getIt<SettingsStore>();
    final bag = bagId.value;
    final p = m.kind == MethodKind.cafe
        ? Prefill(f.defaults(), StartKind.blank)
        : prefill(
            form: f,
            kind: m.kind,
            lastSameBag: bag == null
                ? null
                : await cups.lastFor(bagId: bag, methodId: m.id),
            lastSameMethod: await cups.lastForMethod(m.id),
            recipe: await getIt<RecipesRepository>().defaultFor(
              m.id,
              seedOrder: [for (final r in getIt<SeedCatalog>().recipes) r.code],
            ),
            lastPaperId: settings.lastPaperId.value,
            lastWaterId: settings.lastWaterId.value,
          );
    _prefill = p;
    batch(() {
      method.value = m;
      form.value = f;
      values.value = p.values;
      errors.value = const {};
      step.value = 2;
    });
  }

  void setValue(String key, Object? value) {
    values.value = {...values.value, key: value};
    if (errors.value.containsKey(key)) {
      errors.value = {...errors.value}..remove(key);
    }
  }

  void back() => step.value = 1;

  /// Validates and saves. Returns null and sets [errors] when invalid.
  Future<Cup?> save() async {
    final f = form.value;
    final m = method.value;
    if (f == null || m == null || saving.value) return null;
    final problems = f.validate(values.value);
    final cafe = m.kind == MethodKind.cafe;
    if (problems.isNotEmpty) {
      errors.value = problems;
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
      final cup = await getIt<CupLogService>().log(
        CupDraft(
          kind: cafe ? CupKind.cafe : CupKind.home,
          bagId: cafe ? null : bag?.bag.id,
          venueId: venue?.id,
          methodId: m.id,
          brewedAt: _clock(),
          startKind: _prefill?.start,
          startRefId: _prefill?.startRefId,
          values: kept,
          variables: f.variables,
        ),
      );
      final settings = getIt<SettingsStore>();
      if (cup.paperId != null) settings.lastPaperId.value = cup.paperId;
      if (cup.waterId != null) settings.lastWaterId.value = cup.waterId;
      return cup;
    } finally {
      saving.value = false;
    }
  }

  void dispose() {
    for (final s in [
      loading,
      step,
      bags,
      bagId,
      methods,
      method,
      form,
      values,
      errors,
      venueName,
      venues,
      saving,
    ]) {
      s.dispose();
    }
    isCafe.dispose();
  }
}
