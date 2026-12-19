import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Visual Schedule for Kids'**
  String get brand;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'App privacy'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms and disclaimer'**
  String get terms;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Made by RoidNet'**
  String get developer;

  /// No description provided for @fullTerms.
  ///
  /// In en, this message translates to:
  /// **'Open RoidNet terms in a browser'**
  String get fullTerms;

  /// No description provided for @portfolioPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Open the general RoidNet policy in a browser'**
  String get portfolioPrivacy;

  /// No description provided for @cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get cannotOpen;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get aboutApp;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Our website'**
  String get website;

  /// No description provided for @adPrivacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy options'**
  String get adPrivacyOptions;

  /// No description provided for @ourApps.
  ///
  /// In en, this message translates to:
  /// **'Our other apps'**
  String get ourApps;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate this app'**
  String get rateApp;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contact;

  /// No description provided for @whatsappCta.
  ///
  /// In en, this message translates to:
  /// **'Message us on WhatsApp'**
  String get whatsappCta;

  /// No description provided for @emailCta.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get emailCta;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String version(String v);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A day your child can see'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Picture routines for mornings, bedtime, school and outings. {routines} ready routines, {cards} picture cards, and first-then pairs for the hard moments. Free: 30 routines, 228 cards, 47 pairs and today\'s board.'**
  String welcomeBody(int routines, int cards);

  /// No description provided for @childNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your child\'s name'**
  String get childNameLabel;

  /// No description provided for @childNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Adam'**
  String get childNameHint;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startButton;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get skipForNow;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @todayEyebrow.
  ///
  /// In en, this message translates to:
  /// **'TODAY WITH {name}'**
  String todayEyebrow(String name);

  /// No description provided for @todayIntro.
  ///
  /// In en, this message translates to:
  /// **'Tap a card when it is done. The next one moves up.'**
  String get todayIntro;

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowLabel;

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLabel;

  /// No description provided for @doneLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneLabel;

  /// No description provided for @noRoutineTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a routine first'**
  String get noRoutineTitle;

  /// No description provided for @noRoutineBody.
  ///
  /// In en, this message translates to:
  /// **'Choose one of the ready routines and it becomes today\'s board.'**
  String get noRoutineBody;

  /// No description provided for @chooseRoutine.
  ///
  /// In en, this message translates to:
  /// **'Choose a routine'**
  String get chooseRoutine;

  /// No description provided for @allDone.
  ///
  /// In en, this message translates to:
  /// **'Everything on the board is done.'**
  String get allDone;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String progress(String done, String total);

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'{n} day streak'**
  String streak(String n);

  /// No description provided for @routinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get routinesTitle;

  /// No description provided for @routinesIntro.
  ///
  /// In en, this message translates to:
  /// **'Ready routines you can use tonight. 30 of 85 are free.'**
  String get routinesIntro;

  /// No description provided for @useRoutine.
  ///
  /// In en, this message translates to:
  /// **'Use this routine'**
  String get useRoutine;

  /// No description provided for @routineInUse.
  ///
  /// In en, this message translates to:
  /// **'Today\'s routine'**
  String get routineInUse;

  /// No description provided for @stepsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} steps'**
  String stepsCount(String n);

  /// No description provided for @firstThenTitle.
  ///
  /// In en, this message translates to:
  /// **'First, then'**
  String get firstThenTitle;

  /// No description provided for @firstThenIntro.
  ///
  /// In en, this message translates to:
  /// **'Two cards, big enough to point at. The hard thing first, the good thing after. 47 of 133 ready pairs are free.'**
  String get firstThenIntro;

  /// No description provided for @firstCard.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get firstCard;

  /// No description provided for @thenCard.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get thenCard;

  /// No description provided for @pickFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick the first card'**
  String get pickFirst;

  /// No description provided for @pickThen.
  ///
  /// In en, this message translates to:
  /// **'Pick the then card'**
  String get pickThen;

  /// No description provided for @clearBoard.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearBoard;

  /// No description provided for @cardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Picture cards'**
  String get cardsTitle;

  /// No description provided for @cardsIntro.
  ///
  /// In en, this message translates to:
  /// **'{cards} cards in {groups} groups. 228 cards are free, some in every group. Star the ones you use and they come first.'**
  String cardsIntro(int cards, int groups);

  /// No description provided for @searchCards.
  ///
  /// In en, this message translates to:
  /// **'Search cards'**
  String get searchCards;

  /// No description provided for @favourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favourites;

  /// No description provided for @allCards.
  ///
  /// In en, this message translates to:
  /// **'All cards'**
  String get allCards;

  /// No description provided for @catMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get catMorning;

  /// No description provided for @catHygiene.
  ///
  /// In en, this message translates to:
  /// **'Hygiene'**
  String get catHygiene;

  /// No description provided for @catDressing.
  ///
  /// In en, this message translates to:
  /// **'Dressing'**
  String get catDressing;

  /// No description provided for @catMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get catMeals;

  /// No description provided for @catSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get catSchool;

  /// No description provided for @catHomework.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get catHomework;

  /// No description provided for @catPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get catPlay;

  /// No description provided for @catTidy.
  ///
  /// In en, this message translates to:
  /// **'Tidy up'**
  String get catTidy;

  /// No description provided for @catBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get catBedtime;

  /// No description provided for @catOutings.
  ///
  /// In en, this message translates to:
  /// **'Outings'**
  String get catOutings;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catFeelings.
  ///
  /// In en, this message translates to:
  /// **'Feelings'**
  String get catFeelings;

  /// No description provided for @catFamily.
  ///
  /// In en, this message translates to:
  /// **'Family jobs'**
  String get catFamily;

  /// No description provided for @catSpecial.
  ///
  /// In en, this message translates to:
  /// **'Visits and extras'**
  String get catSpecial;

  /// No description provided for @startRoutine.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startRoutine;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String stepOf(String n, String total);

  /// No description provided for @childProfile.
  ///
  /// In en, this message translates to:
  /// **'Child profile'**
  String get childProfile;

  /// No description provided for @childName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get childName;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'One short nudge to open today\'s board.'**
  String get reminderBody;

  /// No description provided for @reminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder on at {time}'**
  String reminderOn(String time);

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Reminder off'**
  String get reminderOff;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for this app in the system settings.'**
  String get reminderDenied;

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proTitle;

  /// No description provided for @proBody.
  ///
  /// In en, this message translates to:
  /// **'All 85 routines, all 652 cards, all 133 first-then pairs and the printable list.'**
  String get proBody;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active'**
  String get proActive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restore;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get restoreDone;

  /// No description provided for @restoreNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to restore on this account.'**
  String get restoreNone;

  /// No description provided for @purchaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store is not reachable right now.'**
  String get purchaseUnavailable;

  /// No description provided for @planWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get planWeekly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planYearlyDiscount.
  ///
  /// In en, this message translates to:
  /// **'Yearly, first year'**
  String get planYearlyDiscount;

  /// No description provided for @planLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planLifetime;

  /// No description provided for @planLifetimeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Lifetime, launch price'**
  String get planLifetimeDiscount;

  /// No description provided for @planPerWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get planPerWeek;

  /// No description provided for @planPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get planPerMonth;

  /// No description provided for @planPerYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get planPerYear;

  /// No description provided for @planOnce.
  ///
  /// In en, this message translates to:
  /// **'one time'**
  String get planOnce;

  /// No description provided for @termsNote.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically until cancelled. Manage or cancel in your store account.'**
  String get termsNote;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTab;

  /// No description provided for @routinesTab.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get routinesTab;

  /// No description provided for @firstThenTab.
  ///
  /// In en, this message translates to:
  /// **'First, then'**
  String get firstThenTab;

  /// No description provided for @cardsTab.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cardsTab;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This part is in Pro'**
  String get lockedTitle;

  /// No description provided for @lockedBody.
  ///
  /// In en, this message translates to:
  /// **'{n} more routines, all 652 cards and all 133 first-then pairs.'**
  String lockedBody(String n);

  /// No description provided for @unlockPro.
  ///
  /// In en, this message translates to:
  /// **'Open Pro'**
  String get unlockPro;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to open 24 hours'**
  String get watchAd;

  /// No description provided for @adLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the ad'**
  String get adLoading;

  /// No description provided for @adFailed.
  ///
  /// In en, this message translates to:
  /// **'The ad is not ready. Try again in a minute.'**
  String get adFailed;

  /// No description provided for @rewardedDismissed.
  ///
  /// In en, this message translates to:
  /// **'The ad was closed before it finished.'**
  String get rewardedDismissed;

  /// No description provided for @rewardedConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad?'**
  String get rewardedConfirmTitle;

  /// No description provided for @rewardedConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Everything opens for 24 hours on this device.'**
  String get rewardedConfirmBody;

  /// No description provided for @watchNow.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watchNow;

  /// No description provided for @watchAdUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock everything for 24 hours'**
  String get watchAdUnlock;

  /// No description provided for @proLockedNote.
  ///
  /// In en, this message translates to:
  /// **'Your plan stays free: 30 routines, 228 cards, 47 first-then pairs and today\'s board.'**
  String get proLockedNote;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;

  /// No description provided for @continueFree.
  ///
  /// In en, this message translates to:
  /// **'Continue with the free plan'**
  String get continueFree;

  /// No description provided for @discountTitle.
  ///
  /// In en, this message translates to:
  /// **'One more thing'**
  String get discountTitle;

  /// No description provided for @discountBody.
  ///
  /// In en, this message translates to:
  /// **'This price is for the first year only. It renews at the regular yearly price unless you cancel.'**
  String get discountBody;

  /// No description provided for @planAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically'**
  String get planAutoRenew;

  /// No description provided for @planOneTime.
  ///
  /// In en, this message translates to:
  /// **'One payment'**
  String get planOneTime;

  /// No description provided for @proBilling.
  ///
  /// In en, this message translates to:
  /// **'Payment goes through your store account. Cancel any time in the store settings.'**
  String get proBilling;

  /// No description provided for @proBuy.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get proBuy;

  /// No description provided for @proError.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Try again in a moment.'**
  String get proError;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @rewardedFailed.
  ///
  /// In en, this message translates to:
  /// **'The ad did not finish. Nothing was unlocked.'**
  String get rewardedFailed;

  /// No description provided for @unitTasks.
  ///
  /// In en, this message translates to:
  /// **'activities'**
  String get unitTasks;

  /// No description provided for @unitMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get unitMinutes;

  /// No description provided for @unitRooms.
  ///
  /// In en, this message translates to:
  /// **'words'**
  String get unitRooms;

  /// No description provided for @printable.
  ///
  /// In en, this message translates to:
  /// **'Printable list'**
  String get printable;

  /// No description provided for @printableBody.
  ///
  /// In en, this message translates to:
  /// **'A plain list of today\'s steps to print or send to a grandparent.'**
  String get printableBody;

  /// No description provided for @shareList.
  ///
  /// In en, this message translates to:
  /// **'Share the list'**
  String get shareList;

  /// No description provided for @boardSaved.
  ///
  /// In en, this message translates to:
  /// **'Board saved.'**
  String get boardSaved;

  /// No description provided for @pickTwoCards.
  ///
  /// In en, this message translates to:
  /// **'Pick two cards to build the board.'**
  String get pickTwoCards;

  /// No description provided for @cardCount.
  ///
  /// In en, this message translates to:
  /// **'{n} cards'**
  String cardCount(String n);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search cards'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this search.'**
  String get noResults;

  /// No description provided for @openRoutine.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openRoutine;

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get doneToday;

  /// No description provided for @resetDayConfirm.
  ///
  /// In en, this message translates to:
  /// **'This clears the checkmarks for today. Your routine and earlier days stay as they are.'**
  String get resetDayConfirm;

  /// No description provided for @resetDay.
  ///
  /// In en, this message translates to:
  /// **'Start the day again'**
  String get resetDay;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Clear today\'s ticks? The streak stays.'**
  String get resetBody;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'This app keeps everything on your phone. The child\'s name, the routine you chose, the ticks of the day and your saved boards stay in the app\'s own storage on this device. There is no account and we never receive that data.\n\nThe app shows ads through Google AdMob. AdMob may use a device identifier to choose and measure ads, under Google\'s own privacy policy. Purchasing Pro removes every ad. The app does not ask for your location, your contacts, your camera or your microphone.\n\nIf you write to us, we see the message you send and nothing else. Deleting the app deletes everything it stored.'**
  String get privacyBody;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'This app is a picture routine tool for parents and carers. It is not a medical device and it does not diagnose anything. Visual schedules are a common support for children who do better when they can see what happens next; they are not a treatment, and they do not replace advice from a professional who knows your child.\n\nThe cards are suggestions. You stay responsible for supervising your child and for choosing steps that suit them.\n\nPro is sold through Google Play or the App Store. Subscriptions renew automatically until cancelled, and you can cancel in your store account. Prices are shown by the store before you pay.'**
  String get termsBody;

  /// No description provided for @readyPairs.
  ///
  /// In en, this message translates to:
  /// **'Ready pairs'**
  String get readyPairs;

  /// No description provided for @freeOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{free} of {total} free'**
  String freeOfTotal(String free, String total);

  /// No description provided for @matchesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no match} =1{1 matching} other{{count} matching}}'**
  String matchesCount(int count);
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
