import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Dial'**
  String get appTitle;

  /// No description provided for @navJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get navJournal;

  /// No description provided for @navBeans.
  ///
  /// In en, this message translates to:
  /// **'Beans'**
  String get navBeans;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get navGear;

  /// No description provided for @logCup.
  ///
  /// In en, this message translates to:
  /// **'Log a cup'**
  String get logCup;

  /// No description provided for @emptyJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Your first cup starts with a bag'**
  String get emptyJournalTitle;

  /// No description provided for @emptyJournalBody.
  ///
  /// In en, this message translates to:
  /// **'Add the beans you have open. Roaster, name and roast date are enough, the rest can wait.'**
  String get emptyJournalBody;

  /// No description provided for @shelfTitle.
  ///
  /// In en, this message translates to:
  /// **'Your bags'**
  String get shelfTitle;

  /// No description provided for @shelfNoCups.
  ///
  /// In en, this message translates to:
  /// **'No cups yet. Tap a bag to log your first.'**
  String get shelfNoCups;

  /// No description provided for @addBag.
  ///
  /// In en, this message translates to:
  /// **'Add a bag'**
  String get addBag;

  /// No description provided for @logCafeCup.
  ///
  /// In en, this message translates to:
  /// **'Log a café cup'**
  String get logCafeCup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import a backup'**
  String get importBackup;

  /// No description provided for @emptyBeansTitle.
  ///
  /// In en, this message translates to:
  /// **'No beans yet'**
  String get emptyBeansTitle;

  /// No description provided for @emptyBeansBody.
  ///
  /// In en, this message translates to:
  /// **'Bags you add show up here with what is left in each.'**
  String get emptyBeansBody;

  /// No description provided for @emptyInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to learn from yet'**
  String get emptyInsightsTitle;

  /// No description provided for @emptyInsightsBody.
  ///
  /// In en, this message translates to:
  /// **'Log a few cups and Dial starts spotting what works for each bag.'**
  String get emptyInsightsBody;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rated {value} out of 5'**
  String ratingLabel(String value);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”'**
  String noMatches(String query);

  /// No description provided for @settingsTasting.
  ///
  /// In en, this message translates to:
  /// **'Tasting'**
  String get settingsTasting;

  /// No description provided for @guidedTasting.
  ///
  /// In en, this message translates to:
  /// **'Guided tasting'**
  String get guidedTasting;

  /// No description provided for @guidedTastingHint.
  ///
  /// In en, this message translates to:
  /// **'Score all 8 attributes after each cup'**
  String get guidedTastingHint;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @moreCount.
  ///
  /// In en, this message translates to:
  /// **'More ({count} set)'**
  String moreCount(int count);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @notRated.
  ///
  /// In en, this message translates to:
  /// **'Not rated'**
  String get notRated;

  /// No description provided for @typeValue.
  ///
  /// In en, this message translates to:
  /// **'Type a value'**
  String get typeValue;

  /// No description provided for @useSteppers.
  ///
  /// In en, this message translates to:
  /// **'Use steppers'**
  String get useSteppers;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease by {step}'**
  String decrease(String step);

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase by {step}'**
  String increase(String step);

  /// No description provided for @outOfRange.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String outOfRange(String min, String max);

  /// No description provided for @ratingInputHint.
  ///
  /// In en, this message translates to:
  /// **'Drag or tap the beans'**
  String get ratingInputHint;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @emptyValue.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get emptyValue;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @addGear.
  ///
  /// In en, this message translates to:
  /// **'Add gear'**
  String get addGear;

  /// No description provided for @editGear.
  ///
  /// In en, this message translates to:
  /// **'Edit gear'**
  String get editGear;

  /// No description provided for @noGearTitle.
  ///
  /// In en, this message translates to:
  /// **'No gear yet'**
  String get noGearTitle;

  /// No description provided for @noGearBody.
  ///
  /// In en, this message translates to:
  /// **'Add your grinder, brewers and kettle. Presets fill in the details.'**
  String get noGearBody;

  /// No description provided for @presets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presets;

  /// No description provided for @blankGear.
  ///
  /// In en, this message translates to:
  /// **'Start from scratch'**
  String get blankGear;

  /// No description provided for @gearName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get gearName;

  /// No description provided for @gearType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get gearType;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @temperatureControl.
  ///
  /// In en, this message translates to:
  /// **'Temperature control'**
  String get temperatureControl;

  /// No description provided for @grinderAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get grinderAdjustment;

  /// No description provided for @clicksPerRotation.
  ///
  /// In en, this message translates to:
  /// **'Clicks per rotation'**
  String get clicksPerRotation;

  /// No description provided for @grindPreview.
  ///
  /// In en, this message translates to:
  /// **'{clicks} clicks reads as {notation}'**
  String grindPreview(int clicks, String notation);

  /// No description provided for @builtInGrinder.
  ///
  /// In en, this message translates to:
  /// **'Built-in grinder, settings {min} to {max}'**
  String builtInGrinder(int min, int max);

  /// No description provided for @frother.
  ///
  /// In en, this message translates to:
  /// **'Milk frother'**
  String get frother;

  /// No description provided for @preinfusionControl.
  ///
  /// In en, this message translates to:
  /// **'Adjustable preinfusion'**
  String get preinfusionControl;

  /// No description provided for @pressureControl.
  ///
  /// In en, this message translates to:
  /// **'Adjustable pressure'**
  String get pressureControl;

  /// No description provided for @autoTimer.
  ///
  /// In en, this message translates to:
  /// **'Auto-timer'**
  String get autoTimer;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get nameRequired;

  /// No description provided for @clicksRequired.
  ///
  /// In en, this message translates to:
  /// **'How many clicks make one full turn?'**
  String get clicksRequired;

  /// No description provided for @gearRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String gearRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @clicksPerRotationValue.
  ///
  /// In en, this message translates to:
  /// **'{count} clicks per rotation'**
  String clicksPerRotationValue(int count);

  /// No description provided for @addBean.
  ///
  /// In en, this message translates to:
  /// **'Add a bean'**
  String get addBean;

  /// No description provided for @editBean.
  ///
  /// In en, this message translates to:
  /// **'Edit bean'**
  String get editBean;

  /// No description provided for @beanRoaster.
  ///
  /// In en, this message translates to:
  /// **'Roaster'**
  String get beanRoaster;

  /// No description provided for @beanName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get beanName;

  /// No description provided for @pickRoaster.
  ///
  /// In en, this message translates to:
  /// **'Pick a roaster'**
  String get pickRoaster;

  /// No description provided for @createRoaster.
  ///
  /// In en, this message translates to:
  /// **'Add “{name}”'**
  String createRoaster(String name);

  /// No description provided for @roasterRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick or add a roaster'**
  String get roasterRequired;

  /// No description provided for @beanNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name the bean'**
  String get beanNameRequired;

  /// No description provided for @moreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get moreDetails;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get origin;

  /// No description provided for @countries.
  ///
  /// In en, this message translates to:
  /// **'Countries'**
  String get countries;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @farm.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get farm;

  /// No description provided for @varieties.
  ///
  /// In en, this message translates to:
  /// **'Varieties'**
  String get varieties;

  /// No description provided for @process.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get process;

  /// No description provided for @roast.
  ///
  /// In en, this message translates to:
  /// **'Roast'**
  String get roast;

  /// No description provided for @roastIntent.
  ///
  /// In en, this message translates to:
  /// **'Roasted for'**
  String get roastIntent;

  /// No description provided for @roastStep.
  ///
  /// In en, this message translates to:
  /// **'Roast level'**
  String get roastStep;

  /// No description provided for @agtron.
  ///
  /// In en, this message translates to:
  /// **'Agtron'**
  String get agtron;

  /// No description provided for @agtronInvalid.
  ///
  /// In en, this message translates to:
  /// **'Agtron goes from 0 to 150'**
  String get agtronInvalid;

  /// No description provided for @decaf.
  ///
  /// In en, this message translates to:
  /// **'Decaf'**
  String get decaf;

  /// No description provided for @decafMethod.
  ///
  /// In en, this message translates to:
  /// **'Decaf method'**
  String get decafMethod;

  /// No description provided for @staple.
  ///
  /// In en, this message translates to:
  /// **'Staple'**
  String get staple;

  /// No description provided for @stapleHint.
  ///
  /// In en, this message translates to:
  /// **'A regular you rebuy'**
  String get stapleHint;

  /// No description provided for @roasterNotes.
  ///
  /// In en, this message translates to:
  /// **'Roaster\'s notes'**
  String get roasterNotes;

  /// No description provided for @searchBeans.
  ///
  /// In en, this message translates to:
  /// **'Search beans, roasters, regions'**
  String get searchBeans;

  /// No description provided for @filterStaples.
  ///
  /// In en, this message translates to:
  /// **'Staples'**
  String get filterStaples;

  /// No description provided for @filterDecaf.
  ///
  /// In en, this message translates to:
  /// **'Decaf'**
  String get filterDecaf;

  /// No description provided for @noBeansMatch.
  ///
  /// In en, this message translates to:
  /// **'No bean matches these filters'**
  String get noBeansMatch;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @addBagTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a bag'**
  String get addBagTitle;

  /// No description provided for @bagWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get bagWeight;

  /// No description provided for @roastDate.
  ///
  /// In en, this message translates to:
  /// **'Roast date'**
  String get roastDate;

  /// No description provided for @bags.
  ///
  /// In en, this message translates to:
  /// **'Bags'**
  String get bags;

  /// No description provided for @noBagsYet.
  ///
  /// In en, this message translates to:
  /// **'No bags of this bean yet'**
  String get noBagsYet;

  /// No description provided for @rebuy.
  ///
  /// In en, this message translates to:
  /// **'Rebuy'**
  String get rebuy;

  /// No description provided for @rebuyHint.
  ///
  /// In en, this message translates to:
  /// **'Same bean, new bag'**
  String get rebuyHint;

  /// No description provided for @bagSealed.
  ///
  /// In en, this message translates to:
  /// **'Sealed'**
  String get bagSealed;

  /// No description provided for @bagOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get bagOpen;

  /// No description provided for @bagLow.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get bagLow;

  /// No description provided for @bagFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get bagFrozen;

  /// No description provided for @bagFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get bagFinished;

  /// No description provided for @daysOffRoast.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Roasted today} =1{1 day off roast} other{{days} days off roast}}'**
  String daysOffRoast(int days);

  /// No description provided for @gramsLeft.
  ///
  /// In en, this message translates to:
  /// **'{grams} g left of {initial} g'**
  String gramsLeft(String grams, int initial);

  /// No description provided for @dosesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Less than a dose} =1{About 1 dose} other{About {count} doses}}'**
  String dosesLeft(int count);

  /// No description provided for @weighBag.
  ///
  /// In en, this message translates to:
  /// **'Weigh bag'**
  String get weighBag;

  /// No description provided for @weighBagHint.
  ///
  /// In en, this message translates to:
  /// **'Weigh the beans left and enter the reading'**
  String get weighBagHint;

  /// No description provided for @openBag.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openBag;

  /// No description provided for @freezeBag.
  ///
  /// In en, this message translates to:
  /// **'Freeze'**
  String get freezeBag;

  /// No description provided for @thawBag.
  ///
  /// In en, this message translates to:
  /// **'Thaw'**
  String get thawBag;

  /// No description provided for @finishBag.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishBag;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @stockLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockLabel;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @fieldOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Out of range'**
  String get fieldOutOfRange;

  /// No description provided for @noGearOfType.
  ///
  /// In en, this message translates to:
  /// **'Add one in Gear'**
  String get noGearOfType;

  /// No description provided for @grindClicks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 click} other{{count} clicks}}'**
  String grindClicks(int count);

  /// No description provided for @phaseNumber.
  ///
  /// In en, this message translates to:
  /// **'Phase {number}'**
  String phaseNumber(int number);

  /// No description provided for @removePhase.
  ///
  /// In en, this message translates to:
  /// **'Remove phase'**
  String get removePhase;

  /// No description provided for @addPhase.
  ///
  /// In en, this message translates to:
  /// **'Add phase'**
  String get addPhase;

  /// No description provided for @logStepWhat.
  ///
  /// In en, this message translates to:
  /// **'What are you brewing?'**
  String get logStepWhat;

  /// No description provided for @logNoBag.
  ///
  /// In en, this message translates to:
  /// **'No open bag. Home cups won\'t change any stock.'**
  String get logNoBag;

  /// No description provided for @logBag.
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get logBag;

  /// No description provided for @logMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get logMethod;

  /// No description provided for @logVenue.
  ///
  /// In en, this message translates to:
  /// **'Where?'**
  String get logVenue;

  /// No description provided for @cupLogged.
  ///
  /// In en, this message translates to:
  /// **'Cup logged'**
  String get cupLogged;

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'You vs the roaster'**
  String get compareTitle;

  /// No description provided for @compareMatched.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get compareMatched;

  /// No description provided for @compareMissed.
  ///
  /// In en, this message translates to:
  /// **'Not tasted'**
  String get compareMissed;

  /// No description provided for @compareExtra.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get compareExtra;

  /// No description provided for @moreFlavours.
  ///
  /// In en, this message translates to:
  /// **'More flavours'**
  String get moreFlavours;

  /// No description provided for @recentFlavours.
  ///
  /// In en, this message translates to:
  /// **'Your recent flavours'**
  String get recentFlavours;

  /// No description provided for @yourFlavours.
  ///
  /// In en, this message translates to:
  /// **'Your flavours'**
  String get yourFlavours;

  /// No description provided for @flavourFamilies.
  ///
  /// In en, this message translates to:
  /// **'Flavours'**
  String get flavourFamilies;

  /// No description provided for @logStepTaste.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get logStepTaste;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @tasteFlags.
  ///
  /// In en, this message translates to:
  /// **'Anything off?'**
  String get tasteFlags;

  /// No description provided for @cupNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get cupNotes;

  /// No description provided for @logSameAgain.
  ///
  /// In en, this message translates to:
  /// **'Log the same again'**
  String get logSameAgain;

  /// No description provided for @excludeCup.
  ///
  /// In en, this message translates to:
  /// **'Leave out of suggestions'**
  String get excludeCup;

  /// No description provided for @includeCup.
  ///
  /// In en, this message translates to:
  /// **'Use in suggestions again'**
  String get includeCup;

  /// No description provided for @excludedBadge.
  ///
  /// In en, this message translates to:
  /// **'Left out'**
  String get excludedBadge;

  /// No description provided for @deleteCupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this cup?'**
  String get deleteCupTitle;

  /// No description provided for @deleteCupBody.
  ///
  /// In en, this message translates to:
  /// **'Its dose goes back into the bag.'**
  String get deleteCupBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cupDeleted.
  ///
  /// In en, this message translates to:
  /// **'Cup deleted'**
  String get cupDeleted;

  /// No description provided for @cupRecipe.
  ///
  /// In en, this message translates to:
  /// **'Recipe'**
  String get cupRecipe;

  /// No description provided for @cupTasting.
  ///
  /// In en, this message translates to:
  /// **'Tasting'**
  String get cupTasting;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @phaseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 phase} other{{count} phases}}'**
  String phaseCount(int count);

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupNow;

  /// No description provided for @backupNowHint.
  ///
  /// In en, this message translates to:
  /// **'Everything, as a JSON file you can restore'**
  String get backupNowHint;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export cups'**
  String get exportCsv;

  /// No description provided for @exportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'A CSV for spreadsheets'**
  String get exportCsvHint;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Into an empty journal, e.g. on a new phone'**
  String get restoreBackupHint;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'{cups, plural, =1{1 cup} other{{cups} cups}}, {beans, plural, =1{1 bean} other{{beans} beans}} and {gear, plural, =1{1 piece of gear} other{{gear} pieces of gear}}.'**
  String restoreBody(int cups, int beans, int gear);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Restore only works into an empty journal.'**
  String get restoreNotEmpty;

  /// No description provided for @restoreNotABackup.
  ///
  /// In en, this message translates to:
  /// **'That file isn\'t a Dial backup.'**
  String get restoreNotABackup;

  /// No description provided for @restoreTooNew.
  ///
  /// In en, this message translates to:
  /// **'That backup comes from a newer Dial. Update the app first.'**
  String get restoreTooNew;

  /// No description provided for @suggestNext.
  ///
  /// In en, this message translates to:
  /// **'Try one change next time'**
  String get suggestNext;

  /// No description provided for @suggestChosen.
  ///
  /// In en, this message translates to:
  /// **'Your next cup of this bag starts here'**
  String get suggestChosen;

  /// No description provided for @suggestGrindFiner.
  ///
  /// In en, this message translates to:
  /// **'Grind finer, to {value}'**
  String suggestGrindFiner(String value);

  /// No description provided for @suggestGrindCoarser.
  ///
  /// In en, this message translates to:
  /// **'Grind coarser, to {value}'**
  String suggestGrindCoarser(String value);

  /// No description provided for @suggestRatioTighter.
  ///
  /// In en, this message translates to:
  /// **'Tighter ratio, 1:{ratio} ({water} g)'**
  String suggestRatioTighter(String ratio, String water);

  /// No description provided for @suggestRatioWider.
  ///
  /// In en, this message translates to:
  /// **'Wider ratio, 1:{ratio} ({water} g)'**
  String suggestRatioWider(String ratio, String water);

  /// No description provided for @suggestDoseLower.
  ///
  /// In en, this message translates to:
  /// **'Lower dose, {grams} g'**
  String suggestDoseLower(String grams);

  /// No description provided for @suggestDoseHigher.
  ///
  /// In en, this message translates to:
  /// **'Higher dose, {grams} g'**
  String suggestDoseHigher(String grams);

  /// No description provided for @suggestYieldLonger.
  ///
  /// In en, this message translates to:
  /// **'Longer shot, {grams} g'**
  String suggestYieldLonger(String grams);

  /// No description provided for @suggestYieldShorter.
  ///
  /// In en, this message translates to:
  /// **'Shorter shot, {grams} g'**
  String suggestYieldShorter(String grams);

  /// No description provided for @suggestTempHotter.
  ///
  /// In en, this message translates to:
  /// **'Hotter, {value}'**
  String suggestTempHotter(String value);

  /// No description provided for @suggestTempCooler.
  ///
  /// In en, this message translates to:
  /// **'Cooler, {value}'**
  String suggestTempCooler(String value);

  /// No description provided for @suggestAgitationLess.
  ///
  /// In en, this message translates to:
  /// **'Less agitation: {value}'**
  String suggestAgitationLess(String value);

  /// No description provided for @suggestRest.
  ///
  /// In en, this message translates to:
  /// **'Let the bag rest a few days'**
  String get suggestRest;

  /// No description provided for @suggestBackToBest.
  ///
  /// In en, this message translates to:
  /// **'Back to your best cup of this bag'**
  String get suggestBackToBest;

  /// No description provided for @suggestKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this recipe'**
  String get suggestKeep;

  /// No description provided for @reasonCups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last cup} other{Last {count} cups}}: {signal}'**
  String reasonCups(int count, String signal);

  /// No description provided for @reasonKeep.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{No flags and a good grade} other{{count} good cups in a row}}'**
  String reasonKeep(int count);

  /// No description provided for @reasonRest.
  ///
  /// In en, this message translates to:
  /// **'{days} days off roast: very fresh coffee can taste sour or flat'**
  String reasonRest(int days);

  /// No description provided for @reasonStale.
  ///
  /// In en, this message translates to:
  /// **'{days} days off roast: older coffee needs a finer grind'**
  String reasonStale(int days);

  /// No description provided for @reasonBackToBest.
  ///
  /// In en, this message translates to:
  /// **'Going that way made this bag worse before'**
  String get reasonBackToBest;

  /// No description provided for @reasonMultiChange.
  ///
  /// In en, this message translates to:
  /// **'The last cup changed several things at once'**
  String get reasonMultiChange;

  /// No description provided for @tasteBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get tasteBalanced;

  /// No description provided for @confidenceTentative.
  ///
  /// In en, this message translates to:
  /// **'Tentative'**
  String get confidenceTentative;

  /// No description provided for @confidenceLikely.
  ///
  /// In en, this message translates to:
  /// **'Likely'**
  String get confidenceLikely;

  /// No description provided for @confidenceConsistent.
  ///
  /// In en, this message translates to:
  /// **'Consistent pattern'**
  String get confidenceConsistent;

  /// No description provided for @recipesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get recipesTitle;

  /// No description provided for @recipesHint.
  ///
  /// In en, this message translates to:
  /// **'Pour guides for every method'**
  String get recipesHint;

  /// No description provided for @recipesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recipe for this method yet.'**
  String get recipesEmpty;

  /// No description provided for @guideRatio.
  ///
  /// In en, this message translates to:
  /// **'Ratio'**
  String get guideRatio;

  /// No description provided for @guideTotal.
  ///
  /// In en, this message translates to:
  /// **'Total water'**
  String get guideTotal;

  /// No description provided for @guideDose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get guideDose;

  /// No description provided for @guideDoseIs.
  ///
  /// In en, this message translates to:
  /// **'{dose} g of coffee'**
  String guideDoseIs(String dose);

  /// No description provided for @guideYieldIs.
  ///
  /// In en, this message translates to:
  /// **'{grams} g in the cup'**
  String guideYieldIs(String grams);

  /// No description provided for @guideShotTime.
  ///
  /// In en, this message translates to:
  /// **'Shot time {min} to {max}'**
  String guideShotTime(String min, String max);

  /// No description provided for @brewWithRecipe.
  ///
  /// In en, this message translates to:
  /// **'Brew with this recipe'**
  String get brewWithRecipe;

  /// No description provided for @pourTo.
  ///
  /// In en, this message translates to:
  /// **'to {grams} g'**
  String pourTo(String grams);

  /// No description provided for @valveOpen.
  ///
  /// In en, this message translates to:
  /// **'Valve open'**
  String get valveOpen;

  /// No description provided for @valveClosed.
  ///
  /// In en, this message translates to:
  /// **'Valve closed'**
  String get valveClosed;

  /// No description provided for @actionOpenValve.
  ///
  /// In en, this message translates to:
  /// **'Open the valve'**
  String get actionOpenValve;

  /// No description provided for @actionCloseValve.
  ///
  /// In en, this message translates to:
  /// **'Close the valve'**
  String get actionCloseValve;

  /// No description provided for @actionSwirl.
  ///
  /// In en, this message translates to:
  /// **'Swirl'**
  String get actionSwirl;

  /// No description provided for @actionStir.
  ///
  /// In en, this message translates to:
  /// **'Stir'**
  String get actionStir;

  /// No description provided for @pourCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pour} other{{count} pours}}'**
  String pourCount(int count);

  /// No description provided for @startBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get startBest;

  /// No description provided for @startLast.
  ///
  /// In en, this message translates to:
  /// **'Last cup'**
  String get startLast;

  /// No description provided for @startRecipe.
  ///
  /// In en, this message translates to:
  /// **'Recipe'**
  String get startRecipe;

  /// No description provided for @startSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get startSuggestion;

  /// No description provided for @startBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get startBlank;

  /// No description provided for @startBestHint.
  ///
  /// In en, this message translates to:
  /// **'Best of this bag: {grade} on average over {count} cups'**
  String startBestHint(String grade, int count);

  /// No description provided for @startLastHint.
  ///
  /// In en, this message translates to:
  /// **'Same as your last cup of this bag'**
  String get startLastHint;

  /// No description provided for @startBlankHint.
  ///
  /// In en, this message translates to:
  /// **'Method defaults'**
  String get startBlankHint;

  /// No description provided for @chooseRecipe.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipe'**
  String get chooseRecipe;

  /// No description provided for @multiChange.
  ///
  /// In en, this message translates to:
  /// **'{count} things changed from the start: the next suggestion will be less sure.'**
  String multiChange(int count);

  /// No description provided for @changedValue.
  ///
  /// In en, this message translates to:
  /// **'changed'**
  String get changedValue;

  /// No description provided for @bestRecipe.
  ///
  /// In en, this message translates to:
  /// **'Best recipe'**
  String get bestRecipe;

  /// No description provided for @bestRecipeLine.
  ///
  /// In en, this message translates to:
  /// **'{method} · {grade} over {count} cups'**
  String bestRecipeLine(String method, String grade, int count);

  /// No description provided for @brewBest.
  ///
  /// In en, this message translates to:
  /// **'Brew it'**
  String get brewBest;

  /// No description provided for @lastDosesTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish the bag on {method}'**
  String lastDosesTitle(String method);

  /// No description provided for @lastDoseSplit.
  ///
  /// In en, this message translates to:
  /// **'{cups} × {grams} g'**
  String lastDoseSplit(int cups, String grams);

  /// No description provided for @lastDoseWater.
  ///
  /// In en, this message translates to:
  /// **'{grams} g water'**
  String lastDoseWater(String grams);

  /// No description provided for @lastDoseYield.
  ///
  /// In en, this message translates to:
  /// **'{grams} g out'**
  String lastDoseYield(String grams);

  /// No description provided for @lastDoseUsual.
  ///
  /// In en, this message translates to:
  /// **'As usual: {cups} × {grams} g, {left} g left'**
  String lastDoseUsual(int cups, String grams, String left);

  /// No description provided for @lastDoseShots.
  ///
  /// In en, this message translates to:
  /// **'{cups, plural, =1{1 shot left} other{{cups} shots left}}, {left} g spare'**
  String lastDoseShots(int cups, String left);

  /// No description provided for @grindHintCoarser.
  ///
  /// In en, this message translates to:
  /// **'a touch coarser'**
  String get grindHintCoarser;

  /// No description provided for @grindHintFiner.
  ///
  /// In en, this message translates to:
  /// **'a touch finer'**
  String get grindHintFiner;

  /// No description provided for @splitBag.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get splitBag;

  /// No description provided for @splitBagTitle.
  ///
  /// In en, this message translates to:
  /// **'Split off part of this bag'**
  String get splitBagTitle;

  /// No description provided for @splitBagHint.
  ///
  /// In en, this message translates to:
  /// **'The new bag keeps this one\'s roast date and freezer time.'**
  String get splitBagHint;

  /// No description provided for @splitGrams.
  ///
  /// In en, this message translates to:
  /// **'Grams to move'**
  String get splitGrams;

  /// No description provided for @splitFreeze.
  ///
  /// In en, this message translates to:
  /// **'Freeze the new bag'**
  String get splitFreeze;

  /// No description provided for @splitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get splitConfirm;

  /// No description provided for @bagSplitOff.
  ///
  /// In en, this message translates to:
  /// **'Split from another bag'**
  String get bagSplitOff;

  /// No description provided for @frozenDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{less than a day frozen} =1{1 day frozen} other{{days} days frozen}}'**
  String frozenDays(int days);

  /// No description provided for @adviseMilkDrinks.
  ///
  /// In en, this message translates to:
  /// **'Advice on milk drinks'**
  String get adviseMilkDrinks;

  /// No description provided for @adviseMilkDrinksHint.
  ///
  /// In en, this message translates to:
  /// **'Read milk drinks without flags when suggesting the next shot'**
  String get adviseMilkDrinksHint;

  /// No description provided for @statCups.
  ///
  /// In en, this message translates to:
  /// **'Cups'**
  String get statCups;

  /// No description provided for @statCupsSplit.
  ///
  /// In en, this message translates to:
  /// **'{home} at home, {cafe} café'**
  String statCupsSplit(int home, int cafe);

  /// No description provided for @statGrams.
  ///
  /// In en, this message translates to:
  /// **'Coffee brewed'**
  String get statGrams;

  /// No description provided for @statBeans.
  ///
  /// In en, this message translates to:
  /// **'Beans tried'**
  String get statBeans;

  /// No description provided for @statRoasters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no roaster yet} =1{from 1 roaster} other{from {count} roasters}}'**
  String statRoasters(int count);

  /// No description provided for @statGrade.
  ///
  /// In en, this message translates to:
  /// **'Average rating'**
  String get statGrade;

  /// No description provided for @statGradeCaption.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no rated cup yet} =1{over 1 rated cup} other{over {count} rated cups}}'**
  String statGradeCaption(int count);

  /// No description provided for @rankingsTitle.
  ///
  /// In en, this message translates to:
  /// **'What you like best'**
  String get rankingsTitle;

  /// No description provided for @rankRoaster.
  ///
  /// In en, this message translates to:
  /// **'Roaster'**
  String get rankRoaster;

  /// No description provided for @rankProcess.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get rankProcess;

  /// No description provided for @rankVariety.
  ///
  /// In en, this message translates to:
  /// **'Variety'**
  String get rankVariety;

  /// No description provided for @rankCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get rankCountry;

  /// No description provided for @rankRoastStep.
  ///
  /// In en, this message translates to:
  /// **'Roast'**
  String get rankRoastStep;

  /// No description provided for @rankCups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cup} other{{count} cups}}'**
  String rankCups(int count);

  /// No description provided for @rankEmpty.
  ///
  /// In en, this message translates to:
  /// **'Rate at least {count} cups in a group to rank it.'**
  String rankEmpty(int count);

  /// No description provided for @remakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes to brew again'**
  String get remakeTitle;

  /// No description provided for @monthsTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get monthsTitle;

  /// No description provided for @monthLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cup} =1{1 cup} other{{count} cups}} · {grams}'**
  String monthLine(int count, String grams);

  /// No description provided for @startSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar beans'**
  String get startSimilar;

  /// No description provided for @startSimilarHint.
  ///
  /// In en, this message translates to:
  /// **'New bag: starts from what worked for {beans}'**
  String startSimilarHint(String beans);

  /// No description provided for @hitRateLine.
  ///
  /// In en, this message translates to:
  /// **'worked {better} of {followed} times for you'**
  String hitRateLine(int better, int followed);

  /// No description provided for @methodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Methods'**
  String get methodsTitle;

  /// No description provided for @methodsHint.
  ///
  /// In en, this message translates to:
  /// **'Add your own fields, or a new brewer'**
  String get methodsHint;

  /// No description provided for @newMethod.
  ///
  /// In en, this message translates to:
  /// **'New method'**
  String get newMethod;

  /// No description provided for @editMethod.
  ///
  /// In en, this message translates to:
  /// **'Edit method'**
  String get editMethod;

  /// No description provided for @methodName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get methodName;

  /// No description provided for @methodBase.
  ///
  /// In en, this message translates to:
  /// **'Starts from'**
  String get methodBase;

  /// No description provided for @baseFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get baseFilter;

  /// No description provided for @baseEspresso.
  ///
  /// In en, this message translates to:
  /// **'Espresso'**
  String get baseEspresso;

  /// No description provided for @builtInFields.
  ///
  /// In en, this message translates to:
  /// **'Built-in fields'**
  String get builtInFields;

  /// No description provided for @yourFields.
  ///
  /// In en, this message translates to:
  /// **'Your fields'**
  String get yourFields;

  /// No description provided for @noCustomFields.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get noCustomFields;

  /// No description provided for @addField.
  ///
  /// In en, this message translates to:
  /// **'Add a field'**
  String get addField;

  /// No description provided for @editField.
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get editField;

  /// No description provided for @removeField.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeField;

  /// No description provided for @fieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get fieldLabel;

  /// No description provided for @fieldTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get fieldTypeNumber;

  /// No description provided for @fieldTypeChoice.
  ///
  /// In en, this message translates to:
  /// **'Choice'**
  String get fieldTypeChoice;

  /// No description provided for @fieldTypeYesNo.
  ///
  /// In en, this message translates to:
  /// **'Yes / no'**
  String get fieldTypeYesNo;

  /// No description provided for @fieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit (optional)'**
  String get fieldUnit;

  /// No description provided for @fieldMin.
  ///
  /// In en, this message translates to:
  /// **'Min (optional)'**
  String get fieldMin;

  /// No description provided for @fieldMax.
  ///
  /// In en, this message translates to:
  /// **'Max (optional)'**
  String get fieldMax;

  /// No description provided for @fieldStep.
  ///
  /// In en, this message translates to:
  /// **'Precision'**
  String get fieldStep;

  /// No description provided for @fieldOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get fieldOptions;

  /// No description provided for @addOption.
  ///
  /// In en, this message translates to:
  /// **'Add an option'**
  String get addOption;

  /// No description provided for @optionN.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String optionN(int n);

  /// No description provided for @labelTaken.
  ///
  /// In en, this message translates to:
  /// **'Another field has this name'**
  String get labelTaken;

  /// No description provided for @rangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Min must be below max'**
  String get rangeInvalid;

  /// No description provided for @optionsFew.
  ///
  /// In en, this message translates to:
  /// **'At least 2 options'**
  String get optionsFew;

  /// No description provided for @optionsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Two options have the same name'**
  String get optionsDuplicate;

  /// No description provided for @migrateTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove logged values?'**
  String get migrateTitle;

  /// No description provided for @migrateBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cup has a value you removed. It will be cleared.} other{{count} cups have values you removed. They will be cleared.}}'**
  String migrateBody(int count);

  /// No description provided for @migrateConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear and save'**
  String get migrateConfirm;

  /// No description provided for @yourFieldCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Built-in fields only} =1{1 field of yours} other{{count} fields of yours}}'**
  String yourFieldCount(int count);

  /// App icon quick action: log a cup of this bag.
  ///
  /// In en, this message translates to:
  /// **'Log {bean}'**
  String quickLogBag(String bean);

  /// No description provided for @logStepResult.
  ///
  /// In en, this message translates to:
  /// **'What did you get?'**
  String get logStepResult;

  /// No description provided for @logResultHint.
  ///
  /// In en, this message translates to:
  /// **'Starts on the recipe\'s targets: change what came out different.'**
  String get logResultHint;

  /// No description provided for @targetYield.
  ///
  /// In en, this message translates to:
  /// **'Target yield'**
  String get targetYield;

  /// No description provided for @targetTime.
  ///
  /// In en, this message translates to:
  /// **'Target time'**
  String get targetTime;

  /// No description provided for @actualYield.
  ///
  /// In en, this message translates to:
  /// **'Actual yield'**
  String get actualYield;

  /// No description provided for @actualTime.
  ///
  /// In en, this message translates to:
  /// **'Actual time'**
  String get actualTime;

  /// No description provided for @actualRatio.
  ///
  /// In en, this message translates to:
  /// **'Actual ratio'**
  String get actualRatio;

  /// No description provided for @targetNote.
  ///
  /// In en, this message translates to:
  /// **'Target {value}'**
  String targetNote(String value);

  /// No description provided for @resultOnTarget.
  ///
  /// In en, this message translates to:
  /// **'On target'**
  String get resultOnTarget;

  /// No description provided for @resultYieldOver.
  ///
  /// In en, this message translates to:
  /// **'{grams} g past the target: ratio 1:{ratio} instead of 1:{target}'**
  String resultYieldOver(String grams, String ratio, String target);

  /// No description provided for @resultYieldUnder.
  ///
  /// In en, this message translates to:
  /// **'{grams} g short of the target: ratio 1:{ratio} instead of 1:{target}'**
  String resultYieldUnder(String grams, String ratio, String target);

  /// No description provided for @resultSlow.
  ///
  /// In en, this message translates to:
  /// **'Ran slow: {actual} where about {expected} was expected for this yield'**
  String resultSlow(String actual, String expected);

  /// No description provided for @resultFast.
  ///
  /// In en, this message translates to:
  /// **'Ran fast: {actual} where about {expected} was expected for this yield'**
  String resultFast(String actual, String expected);

  /// No description provided for @cupResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get cupResult;

  /// No description provided for @suggestYieldTarget.
  ///
  /// In en, this message translates to:
  /// **'Stop at the recipe\'s {grams} g'**
  String suggestYieldTarget(String grams);

  /// No description provided for @reasonYieldOff.
  ///
  /// In en, this message translates to:
  /// **'{actual} g pulled for a {target} g target'**
  String reasonYieldOff(String actual, String target);

  /// No description provided for @reasonFlowOff.
  ///
  /// In en, this message translates to:
  /// **'{actual} where about {expected} was expected for that yield'**
  String reasonFlowOff(String actual, String expected);

  /// No description provided for @reasonTasteAgrees.
  ///
  /// In en, this message translates to:
  /// **'The taste agrees ({signal})'**
  String reasonTasteAgrees(String signal);

  /// No description provided for @logStepBrew.
  ///
  /// In en, this message translates to:
  /// **'Brew'**
  String get logStepBrew;

  /// No description provided for @brewFinishBy.
  ///
  /// In en, this message translates to:
  /// **'Aim to finish by {time}'**
  String brewFinishBy(String time);

  /// No description provided for @brewStepBloom.
  ///
  /// In en, this message translates to:
  /// **'Bloom'**
  String get brewStepBloom;

  /// No description provided for @brewStepPour.
  ///
  /// In en, this message translates to:
  /// **'Pour {n}'**
  String brewStepPour(String n);

  /// No description provided for @brewOpenValve.
  ///
  /// In en, this message translates to:
  /// **'Open the valve'**
  String get brewOpenValve;

  /// No description provided for @brewCloseValve.
  ///
  /// In en, this message translates to:
  /// **'Close the valve'**
  String get brewCloseValve;

  /// No description provided for @brewStir.
  ///
  /// In en, this message translates to:
  /// **'Stir'**
  String get brewStir;

  /// No description provided for @brewSwirl.
  ///
  /// In en, this message translates to:
  /// **'Swirl'**
  String get brewSwirl;

  /// No description provided for @brewSwirlAndStir.
  ///
  /// In en, this message translates to:
  /// **'Swirl and stir'**
  String get brewSwirlAndStir;

  /// No description provided for @brewValveOpen.
  ///
  /// In en, this message translates to:
  /// **'Valve open'**
  String get brewValveOpen;

  /// No description provided for @brewValveClosed.
  ///
  /// In en, this message translates to:
  /// **'Valve closed'**
  String get brewValveClosed;

  /// No description provided for @brewPourTo.
  ///
  /// In en, this message translates to:
  /// **'+{add} g → {to} g'**
  String brewPourTo(String add, String to);

  /// No description provided for @recipeBy.
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String recipeBy(String author);

  /// No description provided for @recipeAsPublished.
  ///
  /// In en, this message translates to:
  /// **'As published: {dose} g of coffee, {water} g of water at {temp}'**
  String recipeAsPublished(String dose, String water, String temp);

  /// No description provided for @recipeGrind.
  ///
  /// In en, this message translates to:
  /// **'Grind: {grind}'**
  String recipeGrind(String grind);

  /// No description provided for @recipeNeedsTempControl.
  ///
  /// In en, this message translates to:
  /// **'Changes the water temperature mid-brew: needs a temperature-controlled kettle.'**
  String get recipeNeedsTempControl;

  /// No description provided for @recipeSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get recipeSource;

  /// No description provided for @recipeTranscribedFrom.
  ///
  /// In en, this message translates to:
  /// **'Steps from'**
  String get recipeTranscribedFrom;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
