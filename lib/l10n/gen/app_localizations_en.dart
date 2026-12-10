// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dial';

  @override
  String get navJournal => 'Journal';

  @override
  String get navBeans => 'Beans';

  @override
  String get navInsights => 'Insights';

  @override
  String get navGear => 'Gear';

  @override
  String get logCup => 'Log a cup';

  @override
  String get emptyJournalTitle => 'Your first cup starts with a bag';

  @override
  String get emptyJournalBody =>
      'Add the beans you have open. Roaster, name and roast date are enough, the rest can wait.';

  @override
  String get shelfTitle => 'Your bags';

  @override
  String get shelfNoCups => 'No cups yet. Tap a bag to log your first.';

  @override
  String get addBag => 'Add a bag';

  @override
  String get logCafeCup => 'Log a café cup';

  @override
  String get importBackup => 'Import a backup';

  @override
  String get emptyBeansTitle => 'No beans yet';

  @override
  String get emptyBeansBody =>
      'Bags you add show up here with what is left in each.';

  @override
  String get emptyInsightsTitle => 'Nothing to learn from yet';

  @override
  String get emptyInsightsBody =>
      'Log a few cups and Dial starts spotting what works for each bag.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String ratingLabel(String value) {
    return 'Rated $value out of 5';
  }

  @override
  String get search => 'Search';

  @override
  String noMatches(String query) {
    return 'Nothing matches “$query”';
  }

  @override
  String get settingsTasting => 'Tasting';

  @override
  String get guidedTasting => 'Guided tasting';

  @override
  String get guidedTastingHint => 'Score all 8 attributes after each cup';

  @override
  String get more => 'More';

  @override
  String get less => 'Less';

  @override
  String moreCount(int count) {
    return 'More ($count set)';
  }

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get done => 'Done';

  @override
  String get clear => 'Clear';

  @override
  String get notRated => 'Not rated';

  @override
  String get typeValue => 'Type a value';

  @override
  String get useSteppers => 'Use steppers';

  @override
  String decrease(String step) {
    return 'Decrease by $step';
  }

  @override
  String increase(String step) {
    return 'Increase by $step';
  }

  @override
  String outOfRange(String min, String max) {
    return 'Between $min and $max';
  }

  @override
  String get ratingInputHint => 'Drag or tap the beans';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get emptyValue => 'Not set';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get addGear => 'Add gear';

  @override
  String get editGear => 'Edit gear';

  @override
  String get noGearTitle => 'No gear yet';

  @override
  String get noGearBody =>
      'Add your grinder, brewers and kettle. Presets fill in the details.';

  @override
  String get presets => 'Presets';

  @override
  String get blankGear => 'Start from scratch';

  @override
  String get gearName => 'Name';

  @override
  String get gearType => 'Type';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get temperatureControl => 'Temperature control';

  @override
  String get grinderAdjustment => 'Adjustment';

  @override
  String get clicksPerRotation => 'Clicks per rotation';

  @override
  String grindPreview(int clicks, String notation) {
    return '$clicks clicks reads as $notation';
  }

  @override
  String builtInGrinder(int min, int max) {
    return 'Built-in grinder, settings $min to $max';
  }

  @override
  String get frother => 'Milk frother';

  @override
  String get preinfusionControl => 'Adjustable preinfusion';

  @override
  String get pressureControl => 'Adjustable pressure';

  @override
  String get autoTimer => 'Auto-timer';

  @override
  String get nameRequired => 'Give it a name';

  @override
  String get clicksRequired => 'How many clicks make one full turn?';

  @override
  String gearRemoved(String name) {
    return '$name removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String clicksPerRotationValue(int count) {
    return '$count clicks per rotation';
  }

  @override
  String get addBean => 'Add a bean';

  @override
  String get editBean => 'Edit bean';

  @override
  String get beanRoaster => 'Roaster';

  @override
  String get beanName => 'Name';

  @override
  String get pickRoaster => 'Pick a roaster';

  @override
  String createRoaster(String name) {
    return 'Add “$name”';
  }

  @override
  String get roasterRequired => 'Pick or add a roaster';

  @override
  String get beanNameRequired => 'Name the bean';

  @override
  String get moreDetails => 'More details';

  @override
  String get origin => 'Origin';

  @override
  String get countries => 'Countries';

  @override
  String get region => 'Region';

  @override
  String get farm => 'Farm';

  @override
  String get varieties => 'Varieties';

  @override
  String get process => 'Process';

  @override
  String get roast => 'Roast';

  @override
  String get roastIntent => 'Roasted for';

  @override
  String get roastStep => 'Roast level';

  @override
  String get agtron => 'Agtron';

  @override
  String get agtronInvalid => 'Agtron goes from 0 to 150';

  @override
  String get decaf => 'Decaf';

  @override
  String get decafMethod => 'Decaf method';

  @override
  String get staple => 'Staple';

  @override
  String get stapleHint => 'A regular you rebuy';

  @override
  String get roasterNotes => 'Roaster\'s notes';

  @override
  String get searchBeans => 'Search beans, roasters, regions';

  @override
  String get filterStaples => 'Staples';

  @override
  String get filterDecaf => 'Decaf';

  @override
  String get noBeansMatch => 'No bean matches these filters';

  @override
  String get none => 'None';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get addBagTitle => 'Add a bag';

  @override
  String get bagWeight => 'Weight';

  @override
  String get roastDate => 'Roast date';

  @override
  String get bags => 'Bags';

  @override
  String get noBagsYet => 'No bags of this bean yet';

  @override
  String get rebuy => 'Rebuy';

  @override
  String get rebuyHint => 'Same bean, new bag';

  @override
  String get bagSealed => 'Sealed';

  @override
  String get bagOpen => 'Open';

  @override
  String get bagLow => 'Running low';

  @override
  String get bagFrozen => 'Frozen';

  @override
  String get bagFinished => 'Finished';

  @override
  String daysOffRoast(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days off roast',
      one: '1 day off roast',
      zero: 'Roasted today',
    );
    return '$_temp0';
  }

  @override
  String gramsLeft(String grams, int initial) {
    return '$grams g left of $initial g';
  }

  @override
  String dosesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count doses',
      one: 'About 1 dose',
      zero: 'Less than a dose',
    );
    return '$_temp0';
  }

  @override
  String get weighBag => 'Weigh bag';

  @override
  String get weighBagHint => 'Weigh the beans left and enter the reading';

  @override
  String get openBag => 'Open';

  @override
  String get freezeBag => 'Freeze';

  @override
  String get thawBag => 'Thaw';

  @override
  String get finishBag => 'Finish';

  @override
  String get edit => 'Edit';

  @override
  String get stockLabel => 'Stock';

  @override
  String get fieldRequired => 'Required';

  @override
  String get fieldOutOfRange => 'Out of range';

  @override
  String get noGearOfType => 'Add one in Gear';

  @override
  String grindClicks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clicks',
      one: '1 click',
    );
    return '$_temp0';
  }

  @override
  String phaseNumber(int number) {
    return 'Phase $number';
  }

  @override
  String get removePhase => 'Remove phase';

  @override
  String get addPhase => 'Add phase';

  @override
  String get logStepWhat => 'What are you brewing?';

  @override
  String get logNoBag => 'No open bag. Home cups won\'t change any stock.';

  @override
  String get logBag => 'Bag';

  @override
  String get logMethod => 'Method';

  @override
  String get logVenue => 'Where?';

  @override
  String get cupLogged => 'Cup logged';

  @override
  String get compareTitle => 'You vs the roaster';

  @override
  String get compareMatched => 'Both';

  @override
  String get compareMissed => 'Not tasted';

  @override
  String get compareExtra => 'Only you';

  @override
  String get moreFlavours => 'More flavours';

  @override
  String get recentFlavours => 'Your recent flavours';

  @override
  String get yourFlavours => 'Your flavours';

  @override
  String get flavourFamilies => 'Flavours';

  @override
  String get logStepTaste => 'How was it?';

  @override
  String get next => 'Next';

  @override
  String get tasteFlags => 'Anything off?';

  @override
  String get cupNotes => 'Notes';

  @override
  String get logSameAgain => 'Log the same again';

  @override
  String get excludeCup => 'Leave out of suggestions';

  @override
  String get includeCup => 'Use in suggestions again';

  @override
  String get excludedBadge => 'Left out';

  @override
  String get deleteCupTitle => 'Delete this cup?';

  @override
  String get deleteCupBody => 'Its dose goes back into the bag.';

  @override
  String get cancel => 'Cancel';

  @override
  String get cupDeleted => 'Cup deleted';

  @override
  String get cupRecipe => 'Recipe';

  @override
  String get cupTasting => 'Tasting';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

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
  String get settingsData => 'Data';

  @override
  String get backupNow => 'Back up';

  @override
  String get backupNowHint => 'Everything, as a JSON file you can restore';

  @override
  String get exportCsv => 'Export cups';

  @override
  String get exportCsvHint => 'A CSV for spreadsheets';

  @override
  String get restoreBackup => 'Restore a backup';

  @override
  String get restoreBackupHint => 'Into an empty journal, e.g. on a new phone';

  @override
  String get restoreTitle => 'Restore this backup?';

  @override
  String restoreBody(int cups, int beans, int gear) {
    String _temp0 = intl.Intl.pluralLogic(
      cups,
      locale: localeName,
      other: '$cups cups',
      one: '1 cup',
    );
    String _temp1 = intl.Intl.pluralLogic(
      beans,
      locale: localeName,
      other: '$beans beans',
      one: '1 bean',
    );
    String _temp2 = intl.Intl.pluralLogic(
      gear,
      locale: localeName,
      other: '$gear pieces of gear',
      one: '1 piece of gear',
    );
    return '$_temp0, $_temp1 and $_temp2.';
  }

  @override
  String get restore => 'Restore';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreNotEmpty => 'Restore only works into an empty journal.';

  @override
  String get restoreNotABackup => 'That file isn\'t a Dial backup.';

  @override
  String get restoreTooNew =>
      'That backup comes from a newer Dial. Update the app first.';

  @override
  String get suggestNext => 'Try one change next time';

  @override
  String get suggestChosen => 'Your next cup of this bag starts here';

  @override
  String suggestGrindFiner(String value) {
    return 'Grind finer, to $value';
  }

  @override
  String suggestGrindCoarser(String value) {
    return 'Grind coarser, to $value';
  }

  @override
  String suggestRatioTighter(String ratio, String water) {
    return 'Tighter ratio, 1:$ratio ($water g)';
  }

  @override
  String suggestRatioWider(String ratio, String water) {
    return 'Wider ratio, 1:$ratio ($water g)';
  }

  @override
  String suggestDoseLower(String grams) {
    return 'Lower dose, $grams g';
  }

  @override
  String suggestDoseHigher(String grams) {
    return 'Higher dose, $grams g';
  }

  @override
  String suggestYieldLonger(String grams) {
    return 'Longer shot, $grams g';
  }

  @override
  String suggestYieldShorter(String grams) {
    return 'Shorter shot, $grams g';
  }

  @override
  String suggestTempHotter(String value) {
    return 'Hotter, $value';
  }

  @override
  String suggestTempCooler(String value) {
    return 'Cooler, $value';
  }

  @override
  String suggestAgitationLess(String value) {
    return 'Less agitation: $value';
  }

  @override
  String get suggestRest => 'Let the bag rest a few days';

  @override
  String get suggestBackToBest => 'Back to your best cup of this bag';

  @override
  String get suggestKeep => 'Keep this recipe';

  @override
  String reasonCups(int count, String signal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count cups',
      one: 'Last cup',
    );
    return '$_temp0: $signal';
  }

  @override
  String reasonKeep(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count good cups in a row',
      one: 'No flags and a good grade',
    );
    return '$_temp0';
  }

  @override
  String reasonRest(int days) {
    return '$days days off roast: very fresh coffee can taste sour or flat';
  }

  @override
  String reasonStale(int days) {
    return '$days days off roast: older coffee needs a finer grind';
  }

  @override
  String get reasonBackToBest => 'Going that way made this bag worse before';

  @override
  String get reasonMultiChange => 'The last cup changed several things at once';

  @override
  String get tasteBalanced => 'Balanced';

  @override
  String get confidenceTentative => 'Tentative';

  @override
  String get confidenceLikely => 'Likely';

  @override
  String get confidenceConsistent => 'Consistent pattern';

  @override
  String get recipesTitle => 'Recipes';

  @override
  String get recipesHint => 'Pour guides for every method';

  @override
  String get recipesEmpty => 'No recipe for this method yet.';

  @override
  String get guideRatio => 'Ratio';

  @override
  String get guideTotal => 'Total water';

  @override
  String get guideDose => 'Dose';

  @override
  String guideDoseIs(String dose) {
    return '$dose g of coffee';
  }

  @override
  String guideYieldIs(String grams) {
    return '$grams g in the cup';
  }

  @override
  String guideShotTime(String min, String max) {
    return 'Shot time $min to $max';
  }

  @override
  String get brewWithRecipe => 'Brew with this recipe';

  @override
  String pourTo(String grams) {
    return 'to $grams g';
  }

  @override
  String get valveOpen => 'Valve open';

  @override
  String get valveClosed => 'Valve closed';

  @override
  String get actionOpenValve => 'Open the valve';

  @override
  String get actionCloseValve => 'Close the valve';

  @override
  String get actionSwirl => 'Swirl';

  @override
  String get actionStir => 'Stir';

  @override
  String pourCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pours',
      one: '1 pour',
    );
    return '$_temp0';
  }

  @override
  String get startBest => 'Best';

  @override
  String get startLast => 'Last cup';

  @override
  String get startRecipe => 'Recipe';

  @override
  String get startSuggestion => 'Suggestion';

  @override
  String get startBlank => 'Blank';

  @override
  String startBestHint(String grade, int count) {
    return 'Best of this bag: $grade on average over $count cups';
  }

  @override
  String get startLastHint => 'Same as your last cup of this bag';

  @override
  String get startBlankHint => 'Method defaults';

  @override
  String get chooseRecipe => 'Choose a recipe';

  @override
  String multiChange(int count) {
    return '$count things changed from the start: the next suggestion will be less sure.';
  }

  @override
  String get changedValue => 'changed';

  @override
  String get bestRecipe => 'Best recipe';

  @override
  String bestRecipeLine(String method, String grade, int count) {
    return '$method · $grade over $count cups';
  }

  @override
  String get brewBest => 'Brew it';

  @override
  String lastDosesTitle(String method) {
    return 'Finish the bag on $method';
  }

  @override
  String lastDoseSplit(int cups, String grams) {
    return '$cups × $grams g';
  }

  @override
  String lastDoseWater(String grams) {
    return '$grams g water';
  }

  @override
  String lastDoseYield(String grams) {
    return '$grams g out';
  }

  @override
  String lastDoseUsual(int cups, String grams, String left) {
    return 'As usual: $cups × $grams g, $left g left';
  }

  @override
  String lastDoseShots(int cups, String left) {
    String _temp0 = intl.Intl.pluralLogic(
      cups,
      locale: localeName,
      other: '$cups shots left',
      one: '1 shot left',
    );
    return '$_temp0, $left g spare';
  }

  @override
  String get grindHintCoarser => 'a touch coarser';

  @override
  String get grindHintFiner => 'a touch finer';

  @override
  String get splitBag => 'Split';

  @override
  String get splitBagTitle => 'Split off part of this bag';

  @override
  String get splitBagHint =>
      'The new bag keeps this one\'s roast date and freezer time.';

  @override
  String get splitGrams => 'Grams to move';

  @override
  String get splitFreeze => 'Freeze the new bag';

  @override
  String get splitConfirm => 'Split';

  @override
  String get bagSplitOff => 'Split from another bag';

  @override
  String frozenDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days frozen',
      one: '1 day frozen',
      zero: 'less than a day frozen',
    );
    return '$_temp0';
  }

  @override
  String get adviseMilkDrinks => 'Advice on milk drinks';

  @override
  String get adviseMilkDrinksHint =>
      'Read milk drinks without flags when suggesting the next shot';

  @override
  String get statCups => 'Cups';

  @override
  String statCupsSplit(int home, int cafe) {
    return '$home at home, $cafe café';
  }

  @override
  String get statGrams => 'Coffee brewed';

  @override
  String get statBeans => 'Beans tried';

  @override
  String statRoasters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'from $count roasters',
      one: 'from 1 roaster',
      zero: 'no roaster yet',
    );
    return '$_temp0';
  }

  @override
  String get statGrade => 'Average rating';

  @override
  String statGradeCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'over $count rated cups',
      one: 'over 1 rated cup',
      zero: 'no rated cup yet',
    );
    return '$_temp0';
  }

  @override
  String get rankingsTitle => 'What you like best';

  @override
  String get rankRoaster => 'Roaster';

  @override
  String get rankProcess => 'Process';

  @override
  String get rankVariety => 'Variety';

  @override
  String get rankCountry => 'Country';

  @override
  String get rankRoastStep => 'Roast';

  @override
  String rankCups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cups',
      one: '1 cup',
    );
    return '$_temp0';
  }

  @override
  String rankEmpty(int count) {
    return 'Rate at least $count cups in a group to rank it.';
  }

  @override
  String get remakeTitle => 'Recipes to brew again';

  @override
  String get monthsTitle => 'Last 12 months';

  @override
  String monthLine(int count, String grams) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cups',
      one: '1 cup',
      zero: 'No cup',
    );
    return '$_temp0 · $grams';
  }

  @override
  String get startSimilar => 'Similar beans';

  @override
  String startSimilarHint(String beans) {
    return 'New bag: starts from what worked for $beans';
  }

  @override
  String hitRateLine(int better, int followed) {
    return 'worked $better of $followed times for you';
  }

  @override
  String get methodsTitle => 'Methods';

  @override
  String get methodsHint => 'Add your own fields, or a new brewer';

  @override
  String get newMethod => 'New method';

  @override
  String get editMethod => 'Edit method';

  @override
  String get methodName => 'Name';

  @override
  String get methodBase => 'Starts from';

  @override
  String get baseFilter => 'Filter';

  @override
  String get baseEspresso => 'Espresso';

  @override
  String get builtInFields => 'Built-in fields';

  @override
  String get yourFields => 'Your fields';

  @override
  String get noCustomFields => 'None yet';

  @override
  String get addField => 'Add a field';

  @override
  String get editField => 'Edit field';

  @override
  String get removeField => 'Remove';

  @override
  String get fieldLabel => 'Label';

  @override
  String get fieldTypeNumber => 'Number';

  @override
  String get fieldTypeChoice => 'Choice';

  @override
  String get fieldTypeYesNo => 'Yes / no';

  @override
  String get fieldUnit => 'Unit (optional)';

  @override
  String get fieldMin => 'Min (optional)';

  @override
  String get fieldMax => 'Max (optional)';

  @override
  String get fieldStep => 'Precision';

  @override
  String get fieldOptions => 'Options';

  @override
  String get addOption => 'Add an option';

  @override
  String optionN(int n) {
    return 'Option $n';
  }

  @override
  String get labelTaken => 'Another field has this name';

  @override
  String get rangeInvalid => 'Min must be below max';

  @override
  String get optionsFew => 'At least 2 options';

  @override
  String get optionsDuplicate => 'Two options have the same name';

  @override
  String get migrateTitle => 'Remove logged values?';

  @override
  String migrateBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cups have values you removed. They will be cleared.',
      one: '1 cup has a value you removed. It will be cleared.',
    );
    return '$_temp0';
  }

  @override
  String get migrateConfirm => 'Clear and save';

  @override
  String yourFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields of yours',
      one: '1 field of yours',
      zero: 'Built-in fields only',
    );
    return '$_temp0';
  }

  @override
  String quickLogBag(String bean) {
    return 'Log $bean';
  }

  @override
  String get logStepResult => 'What did you get?';

  @override
  String get logResultHint =>
      'Starts on the recipe\'s targets: change what came out different.';

  @override
  String get targetYield => 'Target yield';

  @override
  String get targetTime => 'Target time';

  @override
  String get actualYield => 'Actual yield';

  @override
  String get actualTime => 'Actual time';

  @override
  String get actualRatio => 'Actual ratio';

  @override
  String targetNote(String value) {
    return 'Target $value';
  }

  @override
  String get resultOnTarget => 'On target';

  @override
  String resultYieldOver(String grams, String ratio, String target) {
    return '$grams g past the target: ratio 1:$ratio instead of 1:$target';
  }

  @override
  String resultYieldUnder(String grams, String ratio, String target) {
    return '$grams g short of the target: ratio 1:$ratio instead of 1:$target';
  }

  @override
  String resultSlow(String actual, String expected) {
    return 'Ran slow: $actual where about $expected was expected for this yield';
  }

  @override
  String resultFast(String actual, String expected) {
    return 'Ran fast: $actual where about $expected was expected for this yield';
  }

  @override
  String get cupResult => 'Result';

  @override
  String suggestYieldTarget(String grams) {
    return 'Stop at the recipe\'s $grams g';
  }

  @override
  String reasonYieldOff(String actual, String target) {
    return '$actual g pulled for a $target g target';
  }

  @override
  String reasonFlowOff(String actual, String expected) {
    return '$actual where about $expected was expected for that yield';
  }

  @override
  String reasonTasteAgrees(String signal) {
    return 'The taste agrees ($signal)';
  }

  @override
  String get logStepBrew => 'Brew';

  @override
  String brewFinishBy(String time) {
    return 'Aim to finish by $time';
  }

  @override
  String get brewStepBloom => 'Bloom';

  @override
  String brewStepPour(String n) {
    return 'Pour $n';
  }

  @override
  String get brewOpenValve => 'Open the valve';

  @override
  String get brewCloseValve => 'Close the valve';

  @override
  String get brewStir => 'Stir';

  @override
  String get brewSwirl => 'Swirl';

  @override
  String get brewSwirlAndStir => 'Swirl and stir';

  @override
  String get brewValveOpen => 'Valve open';

  @override
  String get brewValveClosed => 'Valve closed';

  @override
  String brewPourTo(String add, String to) {
    return '+$add g → $to g';
  }

  @override
  String recipeBy(String author) {
    return 'By $author';
  }

  @override
  String recipeAsPublished(String dose, String water, String temp) {
    return 'As published: $dose g of coffee, $water g of water at $temp';
  }

  @override
  String recipeGrind(String grind) {
    return 'Grind: $grind';
  }

  @override
  String get recipeNeedsTempControl =>
      'Changes the water temperature mid-brew: needs a temperature-controlled kettle.';

  @override
  String get recipeSource => 'Source';

  @override
  String get recipeTranscribedFrom => 'Steps from';
}
