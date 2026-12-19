// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get brand => 'جدول طفلي المصور';

  @override
  String get settings => 'الإعدادات';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'المظهر';

  @override
  String get system => 'النظام';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get privacy => 'خصوصية التطبيق';

  @override
  String get terms => 'الشروط وإخلاء المسؤولية';

  @override
  String get developer => 'من RoidNet';

  @override
  String get fullTerms => 'افتح شروط RoidNet في المتصفح';

  @override
  String get portfolioPrivacy => 'افتح سياسة RoidNet العامة في المتصفح';

  @override
  String get cannotOpen => 'تعذر فتح الرابط.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get done => 'تم';

  @override
  String get back => 'رجوع';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get remove => 'إزالة';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get website => 'موقعنا';

  @override
  String get adPrivacyOptions => 'خيارات خصوصية الإعلانات';

  @override
  String get ourApps => 'تطبيقاتنا الأخرى';

  @override
  String get rateApp => 'قيّم التطبيق';

  @override
  String get contact => 'تواصل معنا';

  @override
  String get whatsappCta => 'راسلنا على واتساب';

  @override
  String get emailCta => 'راسلنا بالبريد';

  @override
  String version(String v) {
    return 'الإصدار $v';
  }

  @override
  String get welcomeTitle => 'يوم يراه طفلك';

  @override
  String welcomeBody(int routines, int cards) {
    return 'جداول مصورة للصباح والنوم والمدرسة والخروج. $routines جدولاً جاهزاً و$cards بطاقة مصورة وأزواج أولاً-ثم للحظات الصعبة. مجانًا: 30 جدولاً و228 بطاقة و47 زوجًا ولوحة اليوم.';
  }

  @override
  String get childNameLabel => 'اسم طفلك';

  @override
  String get childNameHint => 'مثال: آدم';

  @override
  String get startButton => 'ابدأ';

  @override
  String get skipForNow => 'ليس الآن';

  @override
  String get todayTitle => 'اليوم';

  @override
  String todayEyebrow(String name) {
    return 'اليوم مع $name';
  }

  @override
  String get todayIntro => 'اضغط على البطاقة عند إنجازها، وتتقدم التالية.';

  @override
  String get nowLabel => 'الآن';

  @override
  String get nextLabel => 'بعدها';

  @override
  String get doneLabel => 'تم';

  @override
  String get noRoutineTitle => 'اختر جدولاً أولاً';

  @override
  String get noRoutineBody => 'اختر أحد الجداول الجاهزة ليصبح لوحة اليوم.';

  @override
  String get chooseRoutine => 'اختر جدولاً';

  @override
  String get allDone => 'كل ما في اللوحة منجز.';

  @override
  String progress(String done, String total) {
    return '$done من $total منجز';
  }

  @override
  String streak(String n) {
    return '$n يوم متتابع';
  }

  @override
  String get routinesTitle => 'الجداول';

  @override
  String get routinesIntro => 'جداول جاهزة تستخدمها الليلة. 30 من 85 مجانًا.';

  @override
  String get useRoutine => 'استخدم هذا الجدول';

  @override
  String get routineInUse => 'جدول اليوم';

  @override
  String stepsCount(String n) {
    return '$n خطوة';
  }

  @override
  String get firstThenTitle => 'أولاً، ثم';

  @override
  String get firstThenIntro =>
      'بطاقتان كبيرتان تكفيان للإشارة. الصعب أولاً والمحبب بعده. 47 من 133 زوجًا جاهزًا مجانًا.';

  @override
  String get firstCard => 'أولاً';

  @override
  String get thenCard => 'ثم';

  @override
  String get pickFirst => 'اختر البطاقة الأولى';

  @override
  String get pickThen => 'اختر بطاقة ثم';

  @override
  String get clearBoard => 'مسح';

  @override
  String get cardsTitle => 'البطاقات المصورة';

  @override
  String cardsIntro(int cards, int groups) {
    return '$cards بطاقة في $groups مجموعة. 228 بطاقة مجانية، منها في كل مجموعة. علّم بالمفضلة ما تستخدمه ليأتي أولاً.';
  }

  @override
  String get searchCards => 'ابحث في البطاقات';

  @override
  String get favourites => 'المفضلة';

  @override
  String get allCards => 'كل البطاقات';

  @override
  String get catMorning => 'الصباح';

  @override
  String get catHygiene => 'النظافة';

  @override
  String get catDressing => 'الملابس';

  @override
  String get catMeals => 'الطعام';

  @override
  String get catSchool => 'المدرسة';

  @override
  String get catHomework => 'الواجب';

  @override
  String get catPlay => 'اللعب';

  @override
  String get catTidy => 'الترتيب';

  @override
  String get catBedtime => 'النوم';

  @override
  String get catOutings => 'الخروج';

  @override
  String get catHealth => 'الصحة';

  @override
  String get catFeelings => 'المشاعر';

  @override
  String get catFamily => 'مهام العائلة';

  @override
  String get catSpecial => 'الزيارات وأشياء أخرى';

  @override
  String get startRoutine => 'ابدأ';

  @override
  String stepOf(String n, String total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get childProfile => 'ملف الطفل';

  @override
  String get childName => 'الاسم';

  @override
  String get reminderTitle => 'تذكير يومي';

  @override
  String get reminderBody => 'تنبيه قصير لفتح لوحة اليوم.';

  @override
  String reminderOn(String time) {
    return 'التذكير مفعّل عند $time';
  }

  @override
  String get reminderOff => 'التذكير متوقف';

  @override
  String get reminderDenied =>
      'الإشعارات مغلقة لهذا التطبيق في إعدادات النظام.';

  @override
  String get proTitle => 'برو';

  @override
  String get proBody =>
      'كل الجداول الـ85 وكل البطاقات الـ652 وكل أزواج أولاً-ثم الـ133 وقائمة للطباعة.';

  @override
  String get proActive => 'برو مفعّل';

  @override
  String get restore => 'استعادة المشتريات';

  @override
  String get restoreDone => 'تمت استعادة المشتريات.';

  @override
  String get restoreNone => 'لا شيء للاستعادة في هذا الحساب.';

  @override
  String get purchaseUnavailable => 'المتجر غير متاح الآن.';

  @override
  String get planWeekly => 'أسبوعي';

  @override
  String get planMonthly => 'شهري';

  @override
  String get planYearly => 'سنوي';

  @override
  String get planYearlyDiscount => 'سنوي للسنة الأولى';

  @override
  String get planLifetime => 'مدى الحياة';

  @override
  String get planLifetimeDiscount => 'مدى الحياة بسعر الإطلاق';

  @override
  String get planPerWeek => 'في الأسبوع';

  @override
  String get planPerMonth => 'في الشهر';

  @override
  String get planPerYear => 'في السنة';

  @override
  String get planOnce => 'مرة واحدة';

  @override
  String get termsNote =>
      'تتجدد الاشتراكات تلقائياً حتى الإلغاء. يمكنك الإدارة أو الإلغاء من حساب المتجر.';

  @override
  String get homeTab => 'اليوم';

  @override
  String get routinesTab => 'الجداول';

  @override
  String get firstThenTab => 'أولاً، ثم';

  @override
  String get cardsTab => 'البطاقات';

  @override
  String get lockedTitle => 'هذا القسم ضمن برو';

  @override
  String lockedBody(String n) {
    return '$n جدولاً إضافياً وكل البطاقات الـ652 وكل أزواج أولاً-ثم الـ133.';
  }

  @override
  String get unlockPro => 'افتح برو';

  @override
  String get watchAd => 'شاهد إعلاناً لفتح 24 ساعة';

  @override
  String get adLoading => 'جارٍ تحميل الإعلان';

  @override
  String get adFailed => 'الإعلان غير جاهز. حاول بعد دقيقة.';

  @override
  String get rewardedDismissed => 'أُغلق الإعلان قبل انتهائه.';

  @override
  String get rewardedConfirmTitle => 'تشاهد إعلاناً قصيراً؟';

  @override
  String get rewardedConfirmBody => 'يُفتح كل شيء 24 ساعة على هذا الجهاز.';

  @override
  String get watchNow => 'شاهد';

  @override
  String get watchAdUnlock => 'افتح كل شيء 24 ساعة';

  @override
  String get proLockedNote =>
      'خطتك تبقى مجانية: 30 جدولاً و228 بطاقة و47 زوج أولاً-ثم ولوحة اليوم.';

  @override
  String get adLabel => 'إعلان';

  @override
  String get continueFree => 'تابع بالخطة المجانية';

  @override
  String get discountTitle => 'شيء أخير';

  @override
  String get discountBody =>
      'هذا السعر للسنة الأولى فقط، ويتجدد بالسعر السنوي العادي ما لم تُلغِ الاشتراك.';

  @override
  String get planAutoRenew => 'يتجدد تلقائياً';

  @override
  String get planOneTime => 'دفعة واحدة';

  @override
  String get proBilling =>
      'الدفع يتم عبر حساب المتجر. يمكنك الإلغاء في أي وقت من إعدادات المتجر.';

  @override
  String get proBuy => 'متابعة';

  @override
  String get proError => 'لم تكتمل عملية الشراء. حاول بعد قليل.';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get rewardedFailed => 'لم يكتمل الإعلان ولم يُفتح شيء.';

  @override
  String get unitTasks => 'نشاطاً';

  @override
  String get unitMinutes => 'دقيقة';

  @override
  String get unitRooms => 'كلمة';

  @override
  String get printable => 'قائمة للطباعة';

  @override
  String get printableBody =>
      'قائمة بسيطة بخطوات اليوم للطباعة أو الإرسال إلى الجدة.';

  @override
  String get shareList => 'شارك القائمة';

  @override
  String get boardSaved => 'تم حفظ اللوحة.';

  @override
  String get pickTwoCards => 'اختر بطاقتين لبناء اللوحة.';

  @override
  String cardCount(String n) {
    return '$n بطاقة';
  }

  @override
  String get searchHint => 'ابحث في البطاقات';

  @override
  String get noResults => 'لا شيء يطابق هذا البحث.';

  @override
  String get openRoutine => 'افتح';

  @override
  String get doneToday => 'أُنجز اليوم';

  @override
  String get resetDayConfirm =>
      'يُمسح التأشير لليوم فقط. يبقى روتينك وسجل الأيام الماضية كما هما.';

  @override
  String get resetDay => 'ابدأ اليوم من جديد';

  @override
  String get resetBody => 'مسح علامات اليوم؟ يبقى عدد الأيام المتتابعة.';

  @override
  String get privacyBody =>
      'كل شيء في هذا التطبيق يبقى على هاتفك. اسم الطفل والجدول الذي اخترته وعلامات اليوم واللوحات المحفوظة تُخزَّن في مساحة التطبيق على هذا الجهاز. لا يوجد نظام حسابات ولا نستلم هذه البيانات.\n\nيعرض التطبيق إعلانات عبر Google AdMob، وقد تستخدم AdMob معرّفاً للجهاز لاختيار الإعلان وقياسه وفق سياسة خصوصية Google. شراء برو يزيل كل الإعلانات. التطبيق لا يطلب موقعك ولا جهات اتصالك ولا الكاميرا ولا الميكروفون.\n\nإذا راسلتنا نرى رسالتك فقط. حذف التطبيق يحذف كل ما خزّنه.';

  @override
  String get termsBody =>
      'هذا التطبيق أداة جداول مصورة للوالدين ومقدمي الرعاية، وليس جهازاً طبياً ولا يشخّص أي حالة. الجداول المصورة دعم شائع للأطفال الذين يفهمون أفضل عندما يرون ما سيحدث، وهي ليست علاجاً ولا بديلاً عن نصيحة مختص يعرف طفلك.\n\nالبطاقات اقتراحات، وتبقى مسؤولاً عن مراقبة طفلك واختيار ما يناسبه.\n\nيُباع برو عبر Google Play أو App Store. الاشتراكات تتجدد تلقائياً حتى الإلغاء، ويمكنك الإلغاء من حساب المتجر. الأسعار تظهر في المتجر قبل الدفع.';

  @override
  String get readyPairs => 'أزواج جاهزة';

  @override
  String freeOfTotal(String free, String total) {
    return '$free من $total مجانًا';
  }

  @override
  String matchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مطابقة',
      many: '$count مطابقة',
      few: '$count مطابقات',
      two: 'مطابقتان',
      one: 'مطابقة واحدة',
      zero: 'لا مطابقة',
    );
    return '$_temp0';
  }
}
