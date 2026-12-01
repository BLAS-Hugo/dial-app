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
  String get comingSoon => 'Coming in the next PR.';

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
}
