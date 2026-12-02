import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/di.dart';
import '../../../data/repositories/beans_repository.dart';
import '../../../data/repositories/roasters_repository.dart';
import '../../../domain/beans/bean_draft.dart';
import '../../../domain/catalog/catalog_item.dart';
import '../../../domain/catalog/seed_catalog.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../theme/adaptive.dart';
import '../../../theme/dial_tokens.dart';
import '../../components/catalog_picker.dart';
import '../../components/inputs/more_section.dart';
import 'roaster_picker.dart';

/// Opens the bean form, empty or for [beanId].
Future<void> openBeanForm(BuildContext context, {String? beanId}) async {
  var draft = const BeanDraft();
  if (beanId != null) {
    final beans = getIt<BeansRepository>();
    final bean = await beans.byId(beanId);
    if (bean == null) return;
    final roaster = await getIt<RoastersRepository>().byId(bean.roasterId);
    draft = BeanDraft.fromRow(
      bean,
      roaster: roaster!,
      countries: await beans.countries(beanId),
      varieties: await beans.varieties(beanId),
      roasterNotes: await beans.roasterNotes(beanId),
    );
  }
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BeanFormScreen(draft: draft, beanId: beanId),
    ),
  );
}

/// Roaster + name up front; everything else behind "More details".
class BeanFormScreen extends StatefulWidget {
  const BeanFormScreen({super.key, required this.draft, this.beanId});

  final BeanDraft draft;
  final String? beanId;

  @override
  State<BeanFormScreen> createState() => _BeanFormScreenState();
}

class _BeanFormScreenState extends State<BeanFormScreen> {
  late BeanDraft _d = widget.draft;
  late final _name = TextEditingController(text: widget.draft.name);
  late final _agtron = TextEditingController(
    text: widget.draft.agtron?.toString() ?? '',
  );
  List<BeanField> _errors = const [];
  bool _stepByHand = false;
  List<String> _learnedRegions = const [];
  List<String> _learnedFarms = const [];

  SeedCatalog get _catalog => getIt<SeedCatalog>();

  @override
  void initState() {
    super.initState();
    _loadLearned();
  }

  Future<void> _loadLearned() async {
    final beans = getIt<BeansRepository>();
    final regions = await beans.learnedRegions();
    final farms = await beans.learnedFarms();
    if (mounted) {
      setState(() {
        _learnedRegions = regions;
        _learnedFarms = farms;
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _agtron.dispose();
    super.dispose();
  }

  void _set(BeanDraft d) => setState(() => _d = d);

  Future<void> _save() async {
    final draft = _d.copyWith(name: _name.text);
    final errors = draft.validate();
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    await getIt<BeansRepository>().save(
      draft,
      roasters: getIt<RoastersRepository>(),
      beanId: widget.beanId,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await getIt<BeansRepository>().softDelete(widget.beanId!);
    if (mounted) Navigator.of(context).pop();
  }

  /// Seed regions of the picked countries first, then learned ones.
  List<String> _regionOptions() {
    final seeded = [
      for (final c in _catalog.countries)
        if (_d.countries.contains(c.code)) ...c.regions,
    ];
    return {..._learnedRegions, ...seeded}.toList();
  }

  String _labels(List<CatalogItem> items, Set<String> codes, Locale locale) {
    final labels = [
      for (final i in items)
        if (codes.contains(i.code)) i.label.of(locale),
    ];
    return labels.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final tokens = DialTokens.of(context);
    final catalog = _catalog;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: DialSpace.l, bottom: DialSpace.xs),
      child: Text(text, style: theme.textTheme.labelMedium),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.beanId == null ? l10n.addBean : l10n.editBean),
        actions: [
          if (widget.beanId != null)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: pagePadding(context),
        children: [
          _PickTile(
            key: const ValueKey('bean-roaster'),
            label: l10n.beanRoaster,
            value: _d.roaster?.name,
            placeholder: l10n.pickRoaster,
            error: _errors.contains(BeanField.roaster)
                ? l10n.roasterRequired
                : null,
            onTap: () async {
              final r = await showRoasterPicker(context);
              if (r != null) {
                setState(() {
                  _d = _d.copyWith(roaster: r);
                  _errors = [..._errors]..remove(BeanField.roaster);
                });
              }
            },
          ),
          const SizedBox(height: DialSpace.m),
          TextField(
            key: const ValueKey('bean-name'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.beanName,
              errorText: _errors.contains(BeanField.name)
                  ? l10n.beanNameRequired
                  : null,
            ),
          ),
          const SizedBox(height: DialSpace.l),
          MoreSection(
            title: _d.detailCount > 0
                ? '${l10n.moreDetails} (${_d.detailCount})'
                : l10n.moreDetails,
            initiallyExpanded: _d.detailCount > 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading(l10n.origin),
                _PickTile(
                  label: l10n.countries,
                  value: _d.countries.isEmpty
                      ? null
                      : _labels(catalog.countries, _d.countries, locale),
                  onTap: () async {
                    final picked = await showCatalogPicker(
                      context,
                      title: l10n.countries,
                      items: catalog.countries,
                      selected: _d.countries,
                      multi: true,
                    );
                    if (picked != null) _set(_d.copyWith(countries: picked));
                  },
                ),
                const SizedBox(height: DialSpace.m),
                _LearnedField(
                  key: const ValueKey('bean-region'),
                  label: l10n.region,
                  initial: _d.region,
                  options: _regionOptions(),
                  onChanged: (v) => _d = _d.copyWith(region: Value(v)),
                ),
                const SizedBox(height: DialSpace.m),
                _LearnedField(
                  key: const ValueKey('bean-farm'),
                  label: l10n.farm,
                  initial: _d.farm,
                  options: _learnedFarms,
                  onChanged: (v) => _d = _d.copyWith(farm: Value(v)),
                ),
                heading(l10n.varieties),
                _PickTile(
                  label: l10n.varieties,
                  value: _d.varieties.isEmpty
                      ? null
                      : _labels(catalog.varieties, _d.varieties, locale),
                  onTap: () async {
                    final picked = await showCatalogPicker(
                      context,
                      title: l10n.varieties,
                      items: catalog.varieties,
                      selected: _d.varieties,
                      multi: true,
                    );
                    if (picked != null) _set(_d.copyWith(varieties: picked));
                  },
                ),
                const SizedBox(height: DialSpace.m),
                _PickTile(
                  label: l10n.process,
                  value: _d.process == null
                      ? null
                      : SeedCatalog.labelIn(
                          catalog.processes,
                          _d.process!,
                        )?.of(locale),
                  onClear: _d.process == null
                      ? null
                      : () => _set(_d.copyWith(process: const Value(null))),
                  onTap: () async {
                    final picked = await showCatalogPicker(
                      context,
                      title: l10n.process,
                      items: catalog.processes,
                      selected: {?_d.process},
                    );
                    if (picked != null) {
                      _set(_d.copyWith(process: Value(picked.first)));
                    }
                  },
                ),
                heading(l10n.roast),
                Text(l10n.roastIntent, style: theme.textTheme.bodySmall),
                const SizedBox(height: DialSpace.xs),
                Wrap(
                  spacing: DialSpace.s,
                  runSpacing: DialSpace.s,
                  children: [
                    for (final intent in RoastIntent.values)
                      ChoiceChip(
                        label: Text(
                          SeedCatalog.labelIn(
                                catalog.roastIntents,
                                intent.code,
                              )?.of(locale) ??
                              intent.code,
                        ),
                        selected: _d.roastIntent == intent,
                        onSelected: (on) => _set(
                          _d.copyWith(roastIntent: Value(on ? intent : null)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: DialSpace.m),
                Text(l10n.roastStep, style: theme.textTheme.bodySmall),
                const SizedBox(height: DialSpace.xs),
                Wrap(
                  spacing: DialSpace.s,
                  runSpacing: DialSpace.s,
                  children: [
                    for (final step in catalog.roastSteps)
                      ChoiceChip(
                        key: ValueKey('roast-step-${step.value}'),
                        avatar: CircleAvatar(
                          backgroundColor: tokens.roast[step.value - 1],
                        ),
                        label: Text(step.label.of(locale)),
                        selected: _d.roastStep == step.value,
                        onSelected: (on) {
                          _stepByHand = on;
                          _set(
                            _d.copyWith(
                              roastStep: Value(on ? step.value : null),
                            ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: DialSpace.l),
                TextField(
                  key: const ValueKey('bean-agtron'),
                  controller: _agtron,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.agtron,
                    errorText: _errors.contains(BeanField.agtron)
                        ? l10n.agtronInvalid
                        : null,
                  ),
                  onChanged: (v) => _set(
                    _d.withAgtron(
                      int.tryParse(v),
                      catalog,
                      keepStep: _stepByHand,
                    ),
                  ),
                ),
                const SizedBox(height: DialSpace.s),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.decaf),
                  value: _d.decaf,
                  onChanged: (v) => _set(_d.copyWith(decaf: v)),
                ),
                if (_d.decaf)
                  Wrap(
                    spacing: DialSpace.s,
                    runSpacing: DialSpace.s,
                    children: [
                      for (final m in catalog.decafMethods)
                        ChoiceChip(
                          label: Text(m.label.of(locale)),
                          selected: _d.decafMethod == m.code,
                          onSelected: (on) => _set(
                            _d.copyWith(decafMethod: Value(on ? m.code : null)),
                          ),
                        ),
                    ],
                  ),
                if (_d.decaf) const SizedBox(height: DialSpace.s),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.staple),
                  subtitle: Text(l10n.stapleHint),
                  value: _d.staple,
                  onChanged: (v) => _set(_d.copyWith(staple: v)),
                ),
                const SizedBox(height: DialSpace.m),
                _PickTile(
                  label: l10n.roasterNotes,
                  value: _d.roasterNotes.isEmpty
                      ? null
                      : _labels(
                          catalog.flavours.notes,
                          _d.roasterNotes,
                          locale,
                        ),
                  onTap: () async {
                    final picked = await showCatalogPicker(
                      context,
                      title: l10n.roasterNotes,
                      items: catalog.flavours.notes,
                      selected: _d.roasterNotes,
                      multi: true,
                    );
                    if (picked != null) {
                      _set(_d.copyWith(roasterNotes: picked));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: DialSpace.xl),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}

/// A row that opens a picker: label, current value or placeholder.
class _PickTile extends StatelessWidget {
  const _PickTile({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.error,
    this.onClear,
  });

  final String label;
  final String? value;
  final String? placeholder;
  final String? error;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          hintText: placeholder,
          errorText: error,
          suffixIcon: onClear == null
              ? const Icon(Icons.chevron_right)
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: MaterialLocalizations.of(context)
                      .deleteButtonTooltip,
                  onPressed: onClear,
                ),
        ),
        child: value == null
            ? null
            : Text(
                value!,
                style: theme.textTheme.bodyLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
      ),
    );
  }
}

/// Free text with suggestions from what you typed before ("learned
/// picklist").
class _LearnedField extends StatelessWidget {
  const _LearnedField({
    super.key,
    required this.label,
    required this.initial,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String? initial;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: initial ?? ''),
      optionsBuilder: (value) {
        final q = foldForSearch(value.text);
        if (q.isEmpty) return options.take(8);
        return options.where((o) => foldForSearch(o).contains(q)).take(8);
      },
      onSelected: onChanged,
      fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
        controller: controller,
        focusNode: focus,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: label),
        onChanged: (v) => onChanged(v.trim().isEmpty ? null : v.trim()),
        onSubmitted: (_) => onSubmit(),
      ),
    );
  }
}
