// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Dial';

  @override
  String get navJournal => 'Journal';

  @override
  String get navBeans => 'Cafés';

  @override
  String get navInsights => 'Analyses';

  @override
  String get navGear => 'Matériel';

  @override
  String get logCup => 'Noter une tasse';

  @override
  String get emptyJournalTitle => 'Votre première tasse commence par un paquet';

  @override
  String get emptyJournalBody =>
      'Ajoutez les cafés que vous avez ouverts. Torréfacteur, nom et date de torréfaction suffisent, le reste peut attendre.';

  @override
  String get addBag => 'Ajouter un paquet';

  @override
  String get logCafeCup => 'Noter une tasse au café';

  @override
  String get importBackup => 'Importer une sauvegarde';

  @override
  String get emptyBeansTitle => 'Pas encore de café';

  @override
  String get emptyBeansBody =>
      'Les paquets ajoutés apparaissent ici avec ce qu\'il reste dans chacun.';

  @override
  String get emptyInsightsTitle => 'Rien à analyser pour l\'instant';

  @override
  String get emptyInsightsBody =>
      'Notez quelques tasses et Dial repérera ce qui marche pour chaque paquet.';

  @override
  String get comingSoon => 'Arrive dans la prochaine PR.';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystem => 'Système';

  @override
  String ratingLabel(String value) {
    return 'Noté $value sur 5';
  }

  @override
  String get search => 'Rechercher';

  @override
  String noMatches(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get settingsTasting => 'Dégustation';

  @override
  String get guidedTasting => 'Dégustation guidée';

  @override
  String get guidedTastingHint => 'Noter les 8 attributs après chaque tasse';
}
