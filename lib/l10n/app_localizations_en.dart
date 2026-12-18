// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brand => 'Visual Schedule for Kids';

  @override
  String get settings => 'Settings';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get privacy => 'App privacy';

  @override
  String get terms => 'Terms and disclaimer';

  @override
  String get developer => 'Made by RoidNet';

  @override
  String get fullTerms => 'Open RoidNet terms in a browser';

  @override
  String get portfolioPrivacy => 'Open the general RoidNet policy in a browser';

  @override
  String get cannotOpen => 'Could not open the link.';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get back => 'Back';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get tryAgain => 'Try again';

  @override
  String get remove => 'Remove';

  @override
  String get aboutApp => 'About the app';

  @override
  String get website => 'Our website';

  @override
  String get adPrivacyOptions => 'Ad privacy options';

  @override
  String get ourApps => 'Our other apps';

  @override
  String get rateApp => 'Rate this app';

  @override
  String get contact => 'Contact us';

  @override
  String get whatsappCta => 'Message us on WhatsApp';

  @override
  String get emailCta => 'Email support';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get welcomeTitle => 'A day your child can see';

  @override
  String welcomeBody(int routines, int cards) {
    return 'Picture routines for mornings, bedtime, school and outings. $routines ready routines, $cards picture cards, and first-then pairs for the hard moments. Free: 30 routines, 228 cards, 47 pairs and today\'s board.';
  }

  @override
  String get childNameLabel => 'Your child\'s name';

  @override
  String get childNameHint => 'For example: Adam';

  @override
  String get startButton => 'Start';

  @override
  String get skipForNow => 'Not now';

  @override
  String get todayTitle => 'Today';

  @override
  String todayEyebrow(String name) {
    return 'TODAY WITH $name';
  }

  @override
  String get todayIntro => 'Tap a card when it is done. The next one moves up.';

  @override
  String get nowLabel => 'Now';

  @override
  String get nextLabel => 'Next';

  @override
  String get doneLabel => 'Done';

  @override
  String get noRoutineTitle => 'Pick a routine first';

  @override
  String get noRoutineBody =>
      'Choose one of the ready routines and it becomes today\'s board.';

  @override
  String get chooseRoutine => 'Choose a routine';

  @override
  String get allDone => 'Everything on the board is done.';

  @override
  String progress(String done, String total) {
    return '$done of $total done';
  }

  @override
  String streak(String n) {
    return '$n day streak';
  }

  @override
  String get routinesTitle => 'Routines';

  @override
  String get routinesIntro =>
      'Ready routines you can use tonight. 30 of 85 are free.';

  @override
  String get useRoutine => 'Use this routine';

  @override
  String get routineInUse => 'Today\'s routine';

  @override
  String stepsCount(String n) {
    return '$n steps';
  }

  @override
  String get firstThenTitle => 'First, then';

  @override
  String get firstThenIntro =>
      'Two cards, big enough to point at. The hard thing first, the good thing after. 47 of 133 ready pairs are free.';

  @override
  String get firstCard => 'First';

  @override
  String get thenCard => 'Then';

  @override
  String get pickFirst => 'Pick the first card';

  @override
  String get pickThen => 'Pick the then card';

  @override
  String get clearBoard => 'Clear';

  @override
  String get cardsTitle => 'Picture cards';

  @override
  String cardsIntro(int cards, int groups) {
    return '$cards cards in $groups groups. 228 cards are free, some in every group. Star the ones you use and they come first.';
  }

  @override
  String get searchCards => 'Search cards';

  @override
  String get favourites => 'Favourites';

  @override
  String get allCards => 'All cards';

  @override
  String get catMorning => 'Morning';

  @override
  String get catHygiene => 'Hygiene';

  @override
  String get catDressing => 'Dressing';

  @override
  String get catMeals => 'Meals';

  @override
  String get catSchool => 'School';

  @override
  String get catHomework => 'Homework';

  @override
  String get catPlay => 'Play';

  @override
  String get catTidy => 'Tidy up';

  @override
  String get catBedtime => 'Bedtime';

  @override
  String get catOutings => 'Outings';

  @override
  String get catHealth => 'Health';

  @override
  String get catFeelings => 'Feelings';

  @override
  String get catFamily => 'Family jobs';

  @override
  String get catSpecial => 'Visits and extras';

  @override
  String get startRoutine => 'Start';

  @override
  String stepOf(String n, String total) {
    return 'Step $n of $total';
  }

  @override
  String get childProfile => 'Child profile';

  @override
  String get childName => 'Name';

  @override
  String get reminderTitle => 'Daily reminder';

  @override
  String get reminderBody => 'One short nudge to open today\'s board.';

  @override
  String reminderOn(String time) {
    return 'Reminder on at $time';
  }

  @override
  String get reminderOff => 'Reminder off';

  @override
  String get reminderDenied =>
      'Notifications are turned off for this app in the system settings.';

  @override
  String get proTitle => 'Pro';

  @override
  String get proBody =>
      'All 85 routines, all 652 cards, all 133 first-then pairs and the printable list.';

  @override
  String get proActive => 'Pro is active';

  @override
  String get restore => 'Restore purchases';

  @override
  String get restoreDone => 'Purchases restored.';

  @override
  String get restoreNone => 'Nothing to restore on this account.';

  @override
  String get purchaseUnavailable => 'The store is not reachable right now.';

  @override
  String get planWeekly => 'Weekly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planYearlyDiscount => 'Yearly, first year';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String get planLifetimeDiscount => 'Lifetime, launch price';

  @override
  String get planPerWeek => 'per week';

  @override
  String get planPerMonth => 'per month';

  @override
  String get planPerYear => 'per year';

  @override
  String get planOnce => 'one time';

  @override
  String get termsNote =>
      'Subscriptions renew automatically until cancelled. Manage or cancel in your store account.';

  @override
  String get homeTab => 'Today';

  @override
  String get routinesTab => 'Routines';

  @override
  String get firstThenTab => 'First, then';

  @override
  String get cardsTab => 'Cards';

  @override
  String get lockedTitle => 'This part is in Pro';

  @override
  String lockedBody(String n) {
    return '$n more routines, all 652 cards and all 133 first-then pairs.';
  }

  @override
  String get unlockPro => 'Open Pro';

  @override
  String get watchAd => 'Watch an ad to open 24 hours';

  @override
  String get adLoading => 'Loading the ad';

  @override
  String get adFailed => 'The ad is not ready. Try again in a minute.';

  @override
  String get rewardedDismissed => 'The ad was closed before it finished.';

  @override
  String get rewardedConfirmTitle => 'Watch a short ad?';

  @override
  String get rewardedConfirmBody =>
      'Everything opens for 24 hours on this device.';

  @override
  String get watchNow => 'Watch';

  @override
  String get watchAdUnlock => 'Unlock everything for 24 hours';

  @override
  String get proLockedNote =>
      'Your plan stays free: 30 routines, 228 cards, 47 first-then pairs and today\'s board.';

  @override
  String get adLabel => 'Ad';

  @override
  String get continueFree => 'Continue with the free plan';

  @override
  String get discountTitle => 'One more thing';

  @override
  String get discountBody =>
      'This price is for the first year only. It renews at the regular yearly price unless you cancel.';

  @override
  String get planAutoRenew => 'Renews automatically';

  @override
  String get planOneTime => 'One payment';

  @override
  String get proBilling =>
      'Payment goes through your store account. Cancel any time in the store settings.';

  @override
  String get proBuy => 'Continue';

  @override
  String get proError =>
      'The purchase did not go through. Try again in a moment.';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get rewardedFailed => 'The ad did not finish. Nothing was unlocked.';

  @override
  String get unitTasks => 'activities';

  @override
  String get unitMinutes => 'minutes';

  @override
  String get unitRooms => 'words';

  @override
  String get printable => 'Printable list';

  @override
  String get printableBody =>
      'A plain list of today\'s steps to print or send to a grandparent.';

  @override
  String get shareList => 'Share the list';

  @override
  String get boardSaved => 'Board saved.';

  @override
  String get pickTwoCards => 'Pick two cards to build the board.';

  @override
  String cardCount(String n) {
    return '$n cards';
  }

  @override
  String get searchHint => 'Search cards';

  @override
  String get noResults => 'Nothing matches this search.';

  @override
  String get openRoutine => 'Open';

  @override
  String get doneToday => 'Done today';

  @override
  String get resetDayConfirm =>
      'This clears the checkmarks for today. Your routine and earlier days stay as they are.';

  @override
  String get resetDay => 'Start the day again';

  @override
  String get resetBody => 'Clear today\'s ticks? The streak stays.';

  @override
  String get privacyBody =>
      'This app keeps everything on your phone. The child\'s name, the routine you chose, the ticks of the day and your saved boards stay in the app\'s own storage on this device. There is no account and we never receive that data.\n\nThe app shows ads through Google AdMob. AdMob may use a device identifier to choose and measure ads, under Google\'s own privacy policy. Purchasing Pro removes every ad. The app does not ask for your location, your contacts, your camera or your microphone.\n\nIf you write to us, we see the message you send and nothing else. Deleting the app deletes everything it stored.';

  @override
  String get termsBody =>
      'This app is a picture routine tool for parents and carers. It is not a medical device and it does not diagnose anything. Visual schedules are a common support for children who do better when they can see what happens next; they are not a treatment, and they do not replace advice from a professional who knows your child.\n\nThe cards are suggestions. You stay responsible for supervising your child and for choosing steps that suit them.\n\nPro is sold through Google Play or the App Store. Subscriptions renew automatically until cancelled, and you can cancel in your store account. Prices are shown by the store before you pay.';

  @override
  String get readyPairs => 'Ready pairs';

  @override
  String freeOfTotal(String free, String total) {
    return '$free of $total free';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching',
      one: '1 matching',
      zero: 'no match',
    );
    return '$_temp0';
  }
}
