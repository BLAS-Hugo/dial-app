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
  String get shelfTitle => 'Vos paquets';

  @override
  String get shelfNoCups =>
      'Pas encore de tasse. Touchez un paquet pour noter la première.';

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

  @override
  String get more => 'Plus';

  @override
  String get less => 'Moins';

  @override
  String moreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus ($count renseignés)',
      one: 'Plus (1 renseigné)',
    );
    return '$_temp0';
  }

  @override
  String stepOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get done => 'OK';

  @override
  String get clear => 'Effacer';

  @override
  String get notRated => 'Non noté';

  @override
  String get typeValue => 'Saisir une valeur';

  @override
  String get useSteppers => 'Utiliser les boutons';

  @override
  String decrease(String step) {
    return 'Diminuer de $step';
  }

  @override
  String increase(String step) {
    return 'Augmenter de $step';
  }

  @override
  String outOfRange(String min, String max) {
    return 'Entre $min et $max';
  }

  @override
  String get ratingInputHint => 'Faites glisser ou touchez les grains';

  @override
  String get pickDate => 'Choisir une date';

  @override
  String get emptyValue => 'Non renseigné';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get addGear => 'Ajouter du matériel';

  @override
  String get editGear => 'Modifier le matériel';

  @override
  String get noGearTitle => 'Pas encore de matériel';

  @override
  String get noGearBody =>
      'Ajoutez votre moulin, vos méthodes et votre bouilloire. Les modèles remplissent les détails.';

  @override
  String get presets => 'Modèles';

  @override
  String get blankGear => 'Partir de zéro';

  @override
  String get gearName => 'Nom';

  @override
  String get gearType => 'Type';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get temperatureControl => 'Réglage de la température';

  @override
  String get grinderAdjustment => 'Réglage';

  @override
  String get clicksPerRotation => 'Clics par tour';

  @override
  String grindPreview(int clicks, String notation) {
    return '$clicks clics s\'affichent $notation';
  }

  @override
  String builtInGrinder(int min, int max) {
    return 'Moulin intégré, réglages de $min à $max';
  }

  @override
  String get frother => 'Mousseur à lait';

  @override
  String get preinfusionControl => 'Préinfusion réglable';

  @override
  String get pressureControl => 'Pression réglable';

  @override
  String get autoTimer => 'Minuteur automatique';

  @override
  String get nameRequired => 'Donnez-lui un nom';

  @override
  String get clicksRequired => 'Combien de clics pour un tour complet ?';

  @override
  String gearRemoved(String name) {
    return '$name supprimé';
  }

  @override
  String get undo => 'Annuler';

  @override
  String clicksPerRotationValue(int count) {
    return '$count clics par tour';
  }

  @override
  String get addBean => 'Ajouter un café';

  @override
  String get editBean => 'Modifier le café';

  @override
  String get beanRoaster => 'Torréfacteur';

  @override
  String get beanName => 'Nom';

  @override
  String get pickRoaster => 'Choisir un torréfacteur';

  @override
  String createRoaster(String name) {
    return 'Ajouter « $name »';
  }

  @override
  String get roasterRequired => 'Choisissez ou ajoutez un torréfacteur';

  @override
  String get beanNameRequired => 'Nommez le café';

  @override
  String get moreDetails => 'Plus de détails';

  @override
  String get origin => 'Origine';

  @override
  String get countries => 'Pays';

  @override
  String get region => 'Région';

  @override
  String get farm => 'Ferme';

  @override
  String get varieties => 'Variétés';

  @override
  String get process => 'Process';

  @override
  String get roast => 'Torréfaction';

  @override
  String get roastIntent => 'Torréfié pour';

  @override
  String get roastStep => 'Niveau de torréfaction';

  @override
  String get agtron => 'Agtron';

  @override
  String get agtronInvalid => 'L\'Agtron va de 0 à 150';

  @override
  String get decaf => 'Déca';

  @override
  String get decafMethod => 'Méthode de décaféination';

  @override
  String get staple => 'Café habituel';

  @override
  String get stapleHint => 'Un café que vous rachetez';

  @override
  String get roasterNotes => 'Notes du torréfacteur';

  @override
  String get searchBeans => 'Chercher un café, un torréfacteur, une région';

  @override
  String get filterStaples => 'Habituels';

  @override
  String get filterDecaf => 'Déca';

  @override
  String get noBeansMatch => 'Aucun café ne correspond à ces filtres';

  @override
  String get none => 'Aucun';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get addBagTitle => 'Ajouter un sachet';

  @override
  String get bagWeight => 'Poids';

  @override
  String get roastDate => 'Date de torréfaction';

  @override
  String get bags => 'Sachets';

  @override
  String get noBagsYet => 'Pas encore de sachet de ce café';

  @override
  String get rebuy => 'Racheter';

  @override
  String get rebuyHint => 'Même café, nouveau sachet';

  @override
  String get bagSealed => 'Fermé';

  @override
  String get bagOpen => 'Ouvert';

  @override
  String get bagLow => 'Bientôt fini';

  @override
  String get bagFrozen => 'Congelé';

  @override
  String get bagFinished => 'Terminé';

  @override
  String daysOffRoast(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours après torréfaction',
      one: '1 jour après torréfaction',
      zero: 'Torréfié aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String gramsLeft(String grams, int initial) {
    return 'Reste $grams g sur $initial g';
  }

  @override
  String dosesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Environ $count doses',
      one: 'Environ 1 dose',
      zero: 'Moins d\'une dose',
    );
    return '$_temp0';
  }

  @override
  String get weighBag => 'Peser le sachet';

  @override
  String get weighBagHint => 'Pesez les grains restants et saisissez le poids';

  @override
  String get openBag => 'Ouvrir';

  @override
  String get freezeBag => 'Congeler';

  @override
  String get thawBag => 'Décongeler';

  @override
  String get finishBag => 'Terminer';

  @override
  String get edit => 'Modifier';

  @override
  String get stockLabel => 'Stock';

  @override
  String get fieldRequired => 'Obligatoire';

  @override
  String get fieldOutOfRange => 'Hors limites';

  @override
  String get noGearOfType => 'Ajoutez-en un dans Matériel';

  @override
  String grindClicks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clics',
      one: '1 clic',
    );
    return '$_temp0';
  }

  @override
  String phaseNumber(int number) {
    return 'Phase $number';
  }

  @override
  String get removePhase => 'Retirer la phase';

  @override
  String get addPhase => 'Ajouter une phase';

  @override
  String get logStepWhat => 'Qu\'est-ce que vous préparez ?';

  @override
  String get logNoBag =>
      'Aucun paquet ouvert. Les tasses maison ne changeront aucun stock.';

  @override
  String get logBag => 'Paquet';

  @override
  String get logMethod => 'Méthode';

  @override
  String get logVenue => 'Où ?';

  @override
  String get cupLogged => 'Tasse enregistrée';

  @override
  String get compareTitle => 'Vous et le torréfacteur';

  @override
  String get compareMatched => 'En commun';

  @override
  String get compareMissed => 'Pas perçu';

  @override
  String get compareExtra => 'Vous seul';

  @override
  String get moreFlavours => 'Plus de saveurs';

  @override
  String get recentFlavours => 'Vos saveurs récentes';

  @override
  String get yourFlavours => 'Vos saveurs';

  @override
  String get flavourFamilies => 'Saveurs';

  @override
  String get logStepTaste => 'Alors, c\'était comment ?';

  @override
  String get next => 'Suivant';

  @override
  String get tasteFlags => 'Un défaut ?';

  @override
  String get cupNotes => 'Notes';

  @override
  String get logSameAgain => 'Refaire la même';

  @override
  String get excludeCup => 'Exclure des suggestions';

  @override
  String get includeCup => 'Réintégrer aux suggestions';

  @override
  String get excludedBadge => 'Exclue';

  @override
  String get deleteCupTitle => 'Supprimer cette tasse ?';

  @override
  String get deleteCupBody => 'Sa dose retourne dans le paquet.';

  @override
  String get cancel => 'Annuler';

  @override
  String get cupDeleted => 'Tasse supprimée';

  @override
  String get cupRecipe => 'Recette';

  @override
  String get cupTasting => 'Dégustation';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String phaseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phases',
      one: '1 phase',
    );
    return '$_temp0';
  }

  @override
  String get settingsData => 'Données';

  @override
  String get backupNow => 'Sauvegarder';

  @override
  String get backupNowHint => 'Tout, dans un fichier JSON à restaurer';

  @override
  String get exportCsv => 'Exporter les tasses';

  @override
  String get exportCsvHint => 'Un CSV pour tableur';

  @override
  String get restoreBackup => 'Restaurer une sauvegarde';

  @override
  String get restoreBackupHint =>
      'Dans un journal vide, par exemple sur un nouveau téléphone';

  @override
  String get restoreTitle => 'Restaurer cette sauvegarde ?';

  @override
  String restoreBody(int cups, int beans, int gear) {
    String _temp0 = intl.Intl.pluralLogic(
      cups,
      locale: localeName,
      other: '$cups tasses',
      one: '1 tasse',
    );
    String _temp1 = intl.Intl.pluralLogic(
      beans,
      locale: localeName,
      other: '$beans cafés',
      one: '1 café',
    );
    String _temp2 = intl.Intl.pluralLogic(
      gear,
      locale: localeName,
      other: '$gear éléments de matériel',
      one: '1 élément de matériel',
    );
    return '$_temp0, $_temp1 et $_temp2.';
  }

  @override
  String get restore => 'Restaurer';

  @override
  String get restoreDone => 'Sauvegarde restaurée';

  @override
  String get restoreNotEmpty =>
      'La restauration ne fonctionne que dans un journal vide.';

  @override
  String get restoreNotABackup => 'Ce fichier n\'est pas une sauvegarde Dial.';

  @override
  String get restoreTooNew =>
      'Cette sauvegarde vient d\'une version plus récente de Dial. Mettez l\'application à jour.';

  @override
  String get suggestNext => 'Essayez un seul changement la prochaine fois';

  @override
  String get suggestChosen => 'La prochaine tasse de ce sachet part d\'ici';

  @override
  String suggestGrindFiner(String value) {
    return 'Moudre plus fin, à $value';
  }

  @override
  String suggestGrindCoarser(String value) {
    return 'Moudre plus gros, à $value';
  }

  @override
  String suggestRatioTighter(String ratio, String water) {
    return 'Ratio plus serré, 1:$ratio ($water g)';
  }

  @override
  String suggestRatioWider(String ratio, String water) {
    return 'Ratio plus large, 1:$ratio ($water g)';
  }

  @override
  String suggestDoseLower(String grams) {
    return 'Dose plus faible, $grams g';
  }

  @override
  String suggestDoseHigher(String grams) {
    return 'Dose plus forte, $grams g';
  }

  @override
  String suggestYieldLonger(String grams) {
    return 'Extraction plus longue, $grams g';
  }

  @override
  String suggestYieldShorter(String grams) {
    return 'Extraction plus courte, $grams g';
  }

  @override
  String suggestTempHotter(String value) {
    return 'Plus chaud, $value';
  }

  @override
  String suggestTempCooler(String value) {
    return 'Moins chaud, $value';
  }

  @override
  String suggestAgitationLess(String value) {
    return 'Moins d\'agitation : $value';
  }

  @override
  String get suggestRest => 'Laissez reposer le sachet quelques jours';

  @override
  String get suggestBackToBest =>
      'Revenir à votre meilleure tasse de ce sachet';

  @override
  String get suggestKeep => 'Gardez cette recette';

  @override
  String reasonCups(int count, String signal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dernières tasses',
      one: 'Dernière tasse',
    );
    return '$_temp0 : $signal';
  }

  @override
  String reasonKeep(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bonnes tasses d\'affilée',
      one: 'Aucun défaut et une bonne note',
    );
    return '$_temp0';
  }

  @override
  String reasonRest(int days) {
    return '$days jours après torréfaction : un café très frais peut sembler acide ou plat';
  }

  @override
  String reasonStale(int days) {
    return '$days jours après torréfaction : un café plus vieux demande une mouture plus fine';
  }

  @override
  String get reasonBackToBest => 'Aller dans ce sens a déjà dégradé ce sachet';

  @override
  String get reasonMultiChange =>
      'La dernière tasse a changé plusieurs choses à la fois';

  @override
  String get tasteBalanced => 'Équilibré';

  @override
  String get confidenceTentative => 'Provisoire';

  @override
  String get confidenceLikely => 'Probable';

  @override
  String get confidenceConsistent => 'Tendance nette';

  @override
  String get recipesTitle => 'Recettes';

  @override
  String get recipesHint => 'Guides de versement pour chaque méthode';

  @override
  String get recipesEmpty => 'Pas encore de recette pour cette méthode.';

  @override
  String get guideRatio => 'Ratio';

  @override
  String get guideTotal => 'Eau totale';

  @override
  String get guideDose => 'Dose';

  @override
  String guideDoseIs(String dose) {
    return '$dose g de café';
  }

  @override
  String guideYieldIs(String grams) {
    return '$grams g en tasse';
  }

  @override
  String guideShotTime(String min, String max) {
    return 'Extraction de $min à $max';
  }

  @override
  String get brewWithRecipe => 'Préparer avec cette recette';

  @override
  String pourTo(String grams) {
    return 'jusqu\'à $grams g';
  }

  @override
  String get valveOpen => 'Valve ouverte';

  @override
  String get valveClosed => 'Valve fermée';

  @override
  String get actionOpenValve => 'Ouvrir la valve';

  @override
  String get actionCloseValve => 'Fermer la valve';

  @override
  String get actionSwirl => 'Faire tourner';

  @override
  String get actionStir => 'Remuer';

  @override
  String pourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versements',
      one: '1 versement',
    );
    return '$_temp0';
  }

  @override
  String get startBest => 'Meilleure';

  @override
  String get startLast => 'Dernière';

  @override
  String get startRecipe => 'Recette';

  @override
  String get startSuggestion => 'Suggestion';

  @override
  String get startBlank => 'Vierge';

  @override
  String startBestHint(String grade, int count) {
    return 'Meilleure de ce sachet : $grade en moyenne sur $count tasses';
  }

  @override
  String get startLastHint => 'Comme votre dernière tasse de ce sachet';

  @override
  String get startBlankHint => 'Valeurs par défaut de la méthode';

  @override
  String get chooseRecipe => 'Choisir une recette';

  @override
  String multiChange(int count) {
    return '$count changements depuis le départ : la prochaine suggestion sera moins sûre.';
  }

  @override
  String get changedValue => 'modifié';

  @override
  String get bestRecipe => 'Meilleure recette';

  @override
  String bestRecipeLine(String method, String grade, int count) {
    return '$method · $grade sur $count tasses';
  }

  @override
  String get brewBest => 'La refaire';

  @override
  String lastDosesTitle(String method) {
    return 'Finir le sachet en $method';
  }

  @override
  String lastDoseSplit(int cups, String grams) {
    return '$cups × $grams g';
  }

  @override
  String lastDoseWater(String grams) {
    return '$grams g d\'eau';
  }

  @override
  String lastDoseYield(String grams) {
    return '$grams g en tasse';
  }

  @override
  String lastDoseUsual(int cups, String grams, String left) {
    return 'Comme d\'habitude : $cups × $grams g, il reste $left g';
  }

  @override
  String lastDoseShots(int cups, String left) {
    String _temp0 = intl.Intl.pluralLogic(
      cups,
      locale: localeName,
      other: '$cups extractions restantes',
      one: '1 extraction restante',
    );
    return '$_temp0, $left g en trop';
  }

  @override
  String get grindHintCoarser => 'un peu plus gros';

  @override
  String get grindHintFiner => 'un peu plus fin';

  @override
  String get splitBag => 'Diviser';

  @override
  String get splitBagTitle => 'Séparer une partie du sachet';

  @override
  String get splitBagHint =>
      'Le nouveau sachet garde la date de torréfaction et le temps au congélateur de celui-ci.';

  @override
  String get splitGrams => 'Grammes à séparer';

  @override
  String get splitFreeze => 'Congeler le nouveau sachet';

  @override
  String get splitConfirm => 'Séparer';

  @override
  String get bagSplitOff => 'Séparé d\'un autre sachet';

  @override
  String frozenDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours au congélateur',
      one: '1 jour au congélateur',
      zero: 'moins d\'un jour au congélateur',
    );
    return '$_temp0';
  }

  @override
  String get adviseMilkDrinks => 'Conseils sur les boissons lactées';

  @override
  String get adviseMilkDrinksHint =>
      'Prendre en compte les boissons lactées sans défaut signalé pour suggérer le prochain shot';

  @override
  String get statCups => 'Tasses';

  @override
  String statCupsSplit(int home, int cafe) {
    return '$home à la maison, $cafe au café';
  }

  @override
  String get statGrams => 'Café utilisé';

  @override
  String get statBeans => 'Cafés goûtés';

  @override
  String statRoasters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'chez $count torréfacteurs',
      one: 'chez 1 torréfacteur',
      zero: 'aucun torréfacteur',
    );
    return '$_temp0';
  }

  @override
  String get statGrade => 'Note moyenne';

  @override
  String statGradeCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sur $count tasses notées',
      one: 'sur 1 tasse notée',
      zero: 'aucune tasse notée',
    );
    return '$_temp0';
  }

  @override
  String get rankingsTitle => 'Ce que vous préférez';

  @override
  String get rankRoaster => 'Torréfacteur';

  @override
  String get rankProcess => 'Process';

  @override
  String get rankVariety => 'Variété';

  @override
  String get rankCountry => 'Pays';

  @override
  String get rankRoastStep => 'Torréfaction';

  @override
  String rankCups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasses',
      one: '1 tasse',
    );
    return '$_temp0';
  }

  @override
  String rankEmpty(int count) {
    return 'Notez au moins $count tasses d\'un même groupe pour le classer.';
  }

  @override
  String get remakeTitle => 'Recettes à refaire';

  @override
  String get monthsTitle => '12 derniers mois';

  @override
  String monthLine(int count, String grams) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasses',
      one: '1 tasse',
      zero: 'Aucune tasse',
    );
    return '$_temp0 · $grams';
  }

  @override
  String get startSimilar => 'Cafés proches';

  @override
  String startSimilarHint(String beans) {
    return 'Nouveau sachet : part de ce qui a marché pour $beans';
  }

  @override
  String hitRateLine(int better, int followed) {
    return 'a marché $better fois sur $followed pour vous';
  }

  @override
  String get methodsTitle => 'Méthodes';

  @override
  String get methodsHint => 'Ajoutez vos champs, ou un nouvel appareil';

  @override
  String get newMethod => 'Nouvelle méthode';

  @override
  String get editMethod => 'Modifier la méthode';

  @override
  String get methodName => 'Nom';

  @override
  String get methodBase => 'Part de';

  @override
  String get baseFilter => 'Filtre';

  @override
  String get baseEspresso => 'Espresso';

  @override
  String get builtInFields => 'Champs intégrés';

  @override
  String get yourFields => 'Vos champs';

  @override
  String get noCustomFields => 'Aucun pour l\'instant';

  @override
  String get addField => 'Ajouter un champ';

  @override
  String get editField => 'Modifier le champ';

  @override
  String get removeField => 'Retirer';

  @override
  String get fieldLabel => 'Libellé';

  @override
  String get fieldTypeNumber => 'Nombre';

  @override
  String get fieldTypeChoice => 'Choix';

  @override
  String get fieldTypeYesNo => 'Oui / non';

  @override
  String get fieldUnit => 'Unité (facultatif)';

  @override
  String get fieldMin => 'Min (facultatif)';

  @override
  String get fieldMax => 'Max (facultatif)';

  @override
  String get fieldStep => 'Précision';

  @override
  String get fieldOptions => 'Options';

  @override
  String get addOption => 'Ajouter une option';

  @override
  String optionN(int n) {
    return 'Option $n';
  }

  @override
  String get labelTaken => 'Un autre champ porte ce nom';

  @override
  String get rangeInvalid => 'Le min doit être inférieur au max';

  @override
  String get optionsFew => 'Au moins 2 options';

  @override
  String get optionsDuplicate => 'Deux options ont le même nom';

  @override
  String get migrateTitle => 'Effacer des valeurs enregistrées ?';

  @override
  String migrateBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tasses ont des valeurs que vous avez retirées. Elles seront effacées.',
      one: '1 tasse a une valeur que vous avez retirée. Elle sera effacée.',
    );
    return '$_temp0';
  }

  @override
  String get migrateConfirm => 'Effacer et enregistrer';

  @override
  String yourFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count champs à vous',
      one: '1 champ à vous',
      zero: 'Champs intégrés seulement',
    );
    return '$_temp0';
  }

  @override
  String quickLogBag(String bean) {
    return 'Noter $bean';
  }

  @override
  String get logStepResult => 'Qu\'avez-vous obtenu ?';

  @override
  String get logResultHint =>
      'Part des valeurs visées par la recette : changez ce qui a différé.';

  @override
  String get targetYield => 'Rendement visé';

  @override
  String get targetTime => 'Temps visé';

  @override
  String get actualYield => 'Rendement obtenu';

  @override
  String get actualTime => 'Temps obtenu';

  @override
  String get actualRatio => 'Ratio obtenu';

  @override
  String targetNote(String value) {
    return 'Visé : $value';
  }

  @override
  String get resultOnTarget => 'Dans la cible';

  @override
  String resultYieldOver(String grams, String ratio, String target) {
    return '$grams g au-delà de la cible : ratio 1:$ratio au lieu de 1:$target';
  }

  @override
  String resultYieldUnder(String grams, String ratio, String target) {
    return '$grams g sous la cible : ratio 1:$ratio au lieu de 1:$target';
  }

  @override
  String resultSlow(String actual, String expected) {
    return 'Lent : $actual pour environ $expected attendu à ce rendement';
  }

  @override
  String resultFast(String actual, String expected) {
    return 'Rapide : $actual pour environ $expected attendu à ce rendement';
  }

  @override
  String get cupResult => 'Résultat';

  @override
  String suggestYieldTarget(String grams) {
    return 'Arrêter aux $grams g de la recette';
  }

  @override
  String reasonYieldOff(String actual, String target) {
    return '$actual g obtenus pour $target g visés';
  }

  @override
  String reasonFlowOff(String actual, String expected) {
    return '$actual pour environ $expected attendu à ce rendement';
  }

  @override
  String reasonTasteAgrees(String signal) {
    return 'Le goût confirme ($signal)';
  }

  @override
  String get logStepBrew => 'Infusion';

  @override
  String brewFinishBy(String time) {
    return 'Visez une fin à $time';
  }

  @override
  String get brewStepBloom => 'Bloom';

  @override
  String brewStepPour(String n) {
    return 'Versement $n';
  }

  @override
  String get brewOpenValve => 'Ouvrir la valve';

  @override
  String get brewCloseValve => 'Fermer la valve';

  @override
  String get brewStir => 'Remuer';

  @override
  String get brewSwirl => 'Faire tourner';

  @override
  String get brewSwirlAndStir => 'Faire tourner et remuer';

  @override
  String get brewValveOpen => 'Valve ouverte';

  @override
  String get brewValveClosed => 'Valve fermée';

  @override
  String brewPourTo(String add, String to) {
    return '+$add g → $to g';
  }

  @override
  String recipeBy(String author) {
    return 'Par $author';
  }

  @override
  String recipeAsPublished(String dose, String water, String temp) {
    return 'Recette d’origine : $dose g de café, $water g d’eau à $temp';
  }

  @override
  String recipeGrind(String grind) {
    return 'Mouture : $grind';
  }

  @override
  String get recipeNeedsTempControl =>
      'Change la température de l’eau en cours d’infusion : demande une bouilloire à température réglable.';

  @override
  String get recipeSource => 'Source';

  @override
  String get recipeTranscribedFrom => 'Étapes tirées de';
}
