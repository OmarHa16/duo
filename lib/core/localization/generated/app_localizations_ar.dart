// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Duo';

  @override
  String get splashTagline => 'أقرب، حتى عن بُعد.';

  @override
  String get signInTitle => 'مرحبًا بك في Duo';

  @override
  String get signInBody => 'سجّل الدخول لتبدأ الاقتران مع شريكك.';

  @override
  String get signInGoogle => 'المتابعة باستخدام Google';

  @override
  String get signInFailed => 'لم ينجح تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingBack => 'رجوع';

  @override
  String get onboardingFinish => 'إنهاء';

  @override
  String get onboardingNameTitle => 'بماذا نناديك؟';

  @override
  String get onboardingNameHint => 'اسمك';

  @override
  String get onboardingNameError => 'أدخل اسمًا لا يزيد عن 30 حرفًا.';

  @override
  String get onboardingBirthTitle => 'متى وُلدت؟';

  @override
  String get onboardingBirthPick => 'اختر تاريخ ميلادك';

  @override
  String get onboardingBirthAdultOnly =>
      'يجب أن يكون عمرك 18 عامًا أو أكثر لاستخدام Duo.';

  @override
  String get onboardingPhotoTitle => 'أضف صورة';

  @override
  String get onboardingPhotoBody => 'سيراها شريكك في الشاشة الرئيسية.';

  @override
  String get onboardingPhotoAdd => 'اختر صورة';

  @override
  String get onboardingPhotoSkip => 'تخطَّ الآن';

  @override
  String get onboardingLanguageTitle => 'اختر لغتك';

  @override
  String get onboardingConsentTitle => 'قبل أن تبدأ';

  @override
  String get onboardingConsentTerms => 'أوافق على شروط الخدمة';

  @override
  String get onboardingConsentPrivacy => 'أوافق على سياسة الخصوصية';

  @override
  String get onboardingConsentRequired => 'يلزم قبول الاتفاقيتين للمتابعة.';

  @override
  String get pairingTitle => 'اقترن مع شريكك';

  @override
  String get pairingYourCode => 'رمزك';

  @override
  String pairingExpiresIn(String time) {
    return 'ينتهي خلال $time';
  }

  @override
  String get pairingExpired => 'انتهت صلاحية هذا الرمز.';

  @override
  String get pairingNewCode => 'احصل على رمز جديد';

  @override
  String get pairingEnterTitle => 'لديك رمز شريكك؟';

  @override
  String get pairingEnterHint => 'أدخل الرمز';

  @override
  String get pairingEnterButton => 'اقترن';

  @override
  String pairingConfirmTitle(String name) {
    return 'هل تقترن مع $name؟';
  }

  @override
  String get pairingConfirmBody =>
      'ستشاركان المزاج واللقاءات والألعاب. يمكنك إلغاء الاقتران لاحقًا من الإعدادات.';

  @override
  String get pairingConfirm => 'تأكيد';

  @override
  String get pairingDecline => 'ليس الآن';

  @override
  String get pairingErrorNotFound =>
      'لم نجد هذا الرمز. تحقق منه وحاول مرة أخرى.';

  @override
  String get pairingErrorExpired =>
      'انتهت صلاحية هذا الرمز. اطلب من شريكك رمزًا جديدًا.';

  @override
  String get pairingErrorOwnCode =>
      'هذا رمزك أنت. شاركه مع شريكك بدلًا من ذلك.';

  @override
  String get pairingErrorAlreadyPaired => 'أحدكما مقترن بشخص آخر بالفعل.';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeComingSoon => 'ستظهر صفحتك الرئيسية في القسم التالي.';

  @override
  String get homeOpenSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsUnpair => 'إلغاء الاقتران';

  @override
  String get settingsLogoutBody =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى لاستخدام Duo.';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteAccountBody =>
      'سيؤدي هذا إلى حذف حسابك والارتباط وكل البيانات المشتركة لكليكما نهائيًا. لا يمكن التراجع عن هذا.';

  @override
  String get confirmDeleteAccount => 'حذف';

  @override
  String get settingsUnpairBody => 'سيتم إلغاء الاقتران بينك وبين شريكك.';

  @override
  String get confirmCancel => 'إلغاء';

  @override
  String get confirmLogout => 'تسجيل الخروج';

  @override
  String get confirmUnpair => 'إلغاء الاقتران';

  @override
  String get homeMeetupTitle => 'اللقاء القادم';

  @override
  String get homeMeetupEmpty => 'لم يُخطَّط لأي لقاء بعد.';

  @override
  String get homeMeetupSuggest => 'اقترح لقاءً';

  @override
  String homeMeetupWaiting(String name) {
    return 'في انتظار موافقة $name.';
  }

  @override
  String homeMeetupIncoming(String name) {
    return 'اقترح $name لقاءً.';
  }

  @override
  String get homeMeetupAgree => 'موافق';

  @override
  String get homeMeetupSuggestAnother => 'اقترح موعدًا آخر';

  @override
  String get homeMeetupChange => 'تغيير';

  @override
  String get homeMeetupNow => 'حان وقت اللقاء!';

  @override
  String homeMeetupWhen(String when, String place) {
    return '$when · $place';
  }

  @override
  String get countdownDays => 'أيام';

  @override
  String get countdownHours => 'ساعات';

  @override
  String get countdownMinutes => 'دقائق';

  @override
  String get countdownSeconds => 'ثوانٍ';

  @override
  String get meetupSheetTitle => 'خطط للقاء';

  @override
  String get meetupSheetDate => 'التاريخ';

  @override
  String get meetupSheetTime => 'الوقت';

  @override
  String get meetupSheetPlace => 'المكان';

  @override
  String get meetupSheetPlaceHint => 'مثلًا، مقهانا المفضل';

  @override
  String get meetupSheetPlaceError => 'أضف مكانًا لا يزيد عن 60 حرفًا.';

  @override
  String get meetupSheetSave => 'اقترح';

  @override
  String moodCardTitle(String name) {
    return 'مزاج $name';
  }

  @override
  String get moodNotShared => 'لم تتم مشاركته بعد.';

  @override
  String get moodUpdateMine => 'حدّث مزاجي';

  @override
  String get moodSheetTitle => 'كيف تشعر؟';

  @override
  String get moodEcstatic => 'في قمة السعادة';

  @override
  String get moodHappy => 'سعيد';

  @override
  String get moodCalm => 'هادئ';

  @override
  String get moodNeutral => 'محايد';

  @override
  String get moodTired => 'متعب';

  @override
  String get moodStressed => 'متوتر';

  @override
  String get moodSad => 'حزين';

  @override
  String get moodAnxious => 'قلق';

  @override
  String get moodAngry => 'غاضب';

  @override
  String get moodLonely => 'وحيد';

  @override
  String get moodSick => 'مريض';

  @override
  String get moodExcited => 'متحمس';

  @override
  String get updatedJustNow => 'تم التحديث الآن';

  @override
  String updatedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم التحديث قبل $count دقيقة',
      one: 'تم التحديث قبل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String updatedHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم التحديث قبل $count ساعات',
      one: 'تم التحديث قبل ساعة',
    );
    return '$_temp0';
  }

  @override
  String updatedDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم التحديث قبل $count أيام',
      one: 'تم التحديث قبل يوم',
    );
    return '$_temp0';
  }

  @override
  String get affectionCardTitle => 'احتياجات القرب';

  @override
  String affectionCardPartner(String name) {
    return 'احتياجات $name';
  }

  @override
  String get affectionLevel1 => 'أريد عناقًا فقط';

  @override
  String get affectionLevel2 => 'أشتاق للقرب';

  @override
  String get affectionLevel3 => 'أفتقدك كثيرًا';

  @override
  String get affectionLevel4 => 'أحتاج وقتًا معًا';

  @override
  String get affectionLevel5 => 'أريدك هنا الآن';

  @override
  String get affectionUpdateMine => 'حدّث احتياجاتي';

  @override
  String get affectionSheetTitle => 'ما الذي تحتاجه الآن؟';

  @override
  String get affectionSave => 'حفظ';

  @override
  String get affectionHide => 'إخفاء هذه البطاقة';

  @override
  String get affectionShow => 'إظهار هذه البطاقة';

  @override
  String get affectionHiddenByMe =>
      'أخفيت هذه البطاقة. ستبقى مخفية عن شريكك أيضًا.';

  @override
  String affectionHiddenByPartner(String name) {
    return 'أخفى $name هذه البطاقة، لذلك فهي مخفية عنك أيضًا.';
  }

  @override
  String get homePartnerFallback => 'شريكك';

  @override
  String get homeSaveError => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get homeLoadError => 'تعذّر التحميل. اسحب للأسفل للمحاولة مرة أخرى.';

  @override
  String get gamesTitle => 'الألعاب';

  @override
  String get gamesGuessTitle => 'خمّن يومي';

  @override
  String get gamesGuessBlurb => 'يجيب أحدكما، ويحاول الآخر التخمين.';

  @override
  String get gamesWyrTitle => 'هل تفضّل؟';

  @override
  String get wyrLdBlurb =>
      'ادعُ شريكك. يختار كل منكما على هاتفه، ثم ترَيان أين تتفقان.';

  @override
  String get wyrLdInvite => 'ادعُ شريكك';

  @override
  String get wyrLdJoin => 'انضم الآن';

  @override
  String get wyrLdJoinInvite => 'دعاك شريكك للعب.';

  @override
  String get wyrLdWaiting => 'في انتظار انضمام شريكك…';

  @override
  String get wyrLdWaitingAnswer =>
      'تم تسجيل اختياراتك. في انتظار أن ينتهي شريكك…';

  @override
  String get wyrLdExpired => 'انتهت صلاحية الدعوة. أرسل دعوة جديدة.';

  @override
  String get wyrLdRematch => 'العب مرة أخرى';

  @override
  String get wyrLdErrorBusy => 'هناك جولة مفتوحة بالفعل.';

  @override
  String get wyrLdErrorExpired => 'انتهت صلاحية هذه الدعوة.';

  @override
  String get wyrLdErrorGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get tnlLdSubmit => 'أرسل إلى شريكك';

  @override
  String get tnlLdWaitingGuess => 'في انتظار أن يخمّن شريكك الكذبة...';

  @override
  String get tnlLdErrorBusy => 'ما زالت هناك جولة تنتظر التخمين.';

  @override
  String get tnlLdErrorGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get tnlLdWriterCaught => 'اكتشف شريكك الكذبة!';

  @override
  String get tnlLdWriterMissed => 'لم يكتشف شريكك الكذبة.';

  @override
  String get gamesWyrBlurb => 'اختر جانبًا، ثم اكتشف أين تتفقان.';

  @override
  String get gamesComingSoon => 'قريبًا';

  @override
  String get gamesFreeRoundLeft => 'جولة مجانية اليوم';

  @override
  String get gamesLocked => 'افتح اليوم للعب';

  @override
  String get gamesPlay => 'العب';

  @override
  String get gamesUnlockTitle => 'افتح اليوم';

  @override
  String get gamesUnlockBody => 'شاهد 3 إعلانات قصيرة للعب كل الألعاب اليوم.';

  @override
  String gamesAdsProgress(int done, int total) {
    return 'شاهدت $done من $total إعلانات';
  }

  @override
  String get gamesWatchAd => 'شاهد إعلانًا';

  @override
  String get gamesPassPhone => 'أعطِ الهاتف لشريكك. لا تنظر!';

  @override
  String get gamesReady => 'أنا جاهز';

  @override
  String get gamesAnswerPrompt => 'أجب عن نفسك';

  @override
  String get gamesGuessPrompt => 'خمّن ما اختاره';

  @override
  String gamesQuestionCount(int current, int total) {
    return 'السؤال $current من $total';
  }

  @override
  String get gamesNext => 'التالي';

  @override
  String get gamesFinish => 'عرض النتيجة';

  @override
  String gamesScore(int score, int total) {
    return '$score من $total صحيحة';
  }

  @override
  String get gamesPlayAgain => 'العب مرة أخرى';

  @override
  String get gamesBackToHub => 'العودة إلى الألعاب';

  @override
  String gamesWyrSame(int count) {
    return '$count/10 بنفس التفكير';
  }

  @override
  String get gamesOptionA => 'الخيار A';

  @override
  String get gamesOptionB => 'الخيار B';

  @override
  String get gamesMatch => 'تطابق';

  @override
  String get gamesMismatch => 'مختلف';

  @override
  String get gamesWhyLabel => 'لماذا؟ (اختياري)';

  @override
  String get gamesWhyHint => 'جملة واحدة عن اختيارك';

  @override
  String get gamesSwipeHint => 'اسحب لليمين لـ A ولليسار لـ B، أو اضغط زرًا.';

  @override
  String gamesSliderValue(int value) {
    return 'إجابتك: $value من 5';
  }

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get twoTruthsTitle => 'حقيقتان وكذبة';

  @override
  String get twoTruthsBlurb =>
      'ثلاث عبارات وكذبة واحدة. هل يستطيع شريكك اكتشافها؟';

  @override
  String get twoTruthsWriteTitle => 'اكتب ثلاث عبارات';

  @override
  String twoTruthsStatementLabel(int number) {
    return 'العبارة $number';
  }

  @override
  String get twoTruthsLieLabel => 'هذه هي الكذبة';

  @override
  String get twoTruthsSubmit => 'أخفِها ومرّر الهاتف';

  @override
  String get twoTruthsError => 'املأ العبارات الثلاث وحدد الكذبة.';

  @override
  String get twoTruthsGuessTitle => 'أيّها الكذبة؟';

  @override
  String get twoTruthsGuessButton => 'خمّن هذه';

  @override
  String get twoTruthsRightGuess => 'لقد اكتشفتها!';

  @override
  String get twoTruthsWrongGuess => 'ليس هذه المرة.';

  @override
  String twoTruthsRevealLie(int number) {
    return 'كانت الكذبة هي العبارة $number.';
  }

  @override
  String get sbLdWaiting => 'في انتظار أن يكتب شريكك الجملة التالية...';

  @override
  String get sbLdStart => 'ابدأ قصة جديدة';

  @override
  String get sbLdErrorBusy => 'ما زالت قصة أخرى قيد الكتابة.';

  @override
  String get sbLdErrorGeneric => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get sbLdYou => 'أنت';

  @override
  String get sbLdPartner => 'شريكك';

  @override
  String get storyBuilderTitle => 'منشئ القصص';

  @override
  String get storyBuilderBlurb => 'تناوبا على كتابة قصة من ثماني جولات.';

  @override
  String storyBuilderTurnOf(int number, int total) {
    return 'الجولة $number من $total';
  }

  @override
  String get storyBuilderSeedLabel => 'ابدأ بهذا';

  @override
  String get storyBuilderSentenceHint => 'اكتب الجملة التالية';

  @override
  String get storyBuilderOrPick => 'أو اختر مسارًا';

  @override
  String get storyBuilderAdd => 'أضِف إلى القصة';

  @override
  String get storyBuilderEmpty => 'اكتب جملة أولاً.';

  @override
  String get storyBuilderPassTo => 'مرّر الهاتف إلى شريكك.';

  @override
  String get storyBuilderEnd => 'النهاية';

  @override
  String get storyBuilderShare => 'مشاركة بطاقة القصة';

  @override
  String get storyBuilderCardCaption => 'قصتنا، صُنعت في Duo';

  @override
  String get storyBuilderShareFailed => 'تعذّرت مشاركة البطاقة. حاول مرة أخرى.';

  @override
  String get sameBrainTitle => 'عقل واحد';

  @override
  String get sameBrainBlurb =>
      'عشرة أسئلة سريعة، عشر ثوانٍ لكل سؤال. كم تتشابهان؟';

  @override
  String get sameBrainInvite => 'ادعُ شريكك';

  @override
  String get sameBrainWaiting => 'في انتظار انضمام شريكك…';

  @override
  String get sameBrainJoin => 'انضم الآن';

  @override
  String get sameBrainJoinInvite => 'دعاك شريكك للعب.';

  @override
  String get sameBrainExpired => 'انتهت صلاحية هذه الدعوة. أرسل دعوة جديدة.';

  @override
  String sameBrainQuestionOf(int number, int total) {
    return 'السؤال $number من $total';
  }

  @override
  String sameBrainSecondsLeft(int seconds) {
    return '$seconds ث';
  }

  @override
  String get sameBrainWaitingAnswer => 'في انتظار إجابة شريكك…';

  @override
  String get sameBrainMatch => 'تطابقتما!';

  @override
  String get sameBrainMismatch => 'مختلفان هذه المرة.';

  @override
  String get sameBrainNext => 'السؤال التالي';

  @override
  String get sameBrainScoreTitle => 'نتيجة العقل الواحد';

  @override
  String sameBrainScorePercent(int percent) {
    return '$percent% عقل واحد';
  }

  @override
  String get sameBrainShare => 'مشاركة بطاقة النتيجة';

  @override
  String get sameBrainRematch => 'مباراة ثانية';

  @override
  String get sameBrainCardCaption => 'عقل واحد، صُنع في Duo';

  @override
  String get sameBrainErrorExpired =>
      'أُغلقت الردهة بعد خمس دقائق. أرسل دعوة جديدة.';

  @override
  String get sameBrainErrorBusy => 'هناك جولة جارية بالفعل.';

  @override
  String get sameBrainErrorGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get locationTitle => 'الموقع';

  @override
  String get locationAddPlace => 'إضافة مكان';

  @override
  String get locationEditPlace => 'تعديل المكان';

  @override
  String get locationPartnerLabel => 'شريكك';

  @override
  String get locationYou => 'أنت';

  @override
  String get locationSharingTitle => 'مشاركة موقعي';

  @override
  String get locationSharingOn => 'يمكن لشريكك رؤيتك مباشرةً.';

  @override
  String get locationSharingOff => 'لا يستطيع شريكك رؤيتك الآن.';

  @override
  String get locationPartnerPaused => 'متوقف. أوقف شريكك المشاركة.';

  @override
  String get locationPartnerWaiting => 'في انتظار موقع شريكك';

  @override
  String locationDistanceMeters(String value) {
    return 'على بعد $value م';
  }

  @override
  String locationDistanceKilometers(String value) {
    return 'على بعد $value كم';
  }

  @override
  String get locationDistanceUnknown => 'فعّل المشاركة لرؤية المسافة';

  @override
  String get locationPermissionDenied =>
      'إذن الموقع متوقف. اسمح به لمشاركة موقعك.';

  @override
  String get locationPermissionForever =>
      'الموقع محظور لتطبيق Duo. اسمح به من إعدادات النظام.';

  @override
  String get locationServiceOff => 'فعّل خدمات الموقع على هذا الجهاز للمشاركة.';

  @override
  String get locationTryAgain => 'حاول مرة أخرى';

  @override
  String get locationOpenSettings => 'فتح الإعدادات';

  @override
  String get locationPlacesTitle => 'الأماكن المحفوظة';

  @override
  String get locationNoPlaces => 'لا توجد أماكن محفوظة بعد. أضف أول مكان.';

  @override
  String get locationPlaceName => 'الاسم';

  @override
  String get locationPlaceCategory => 'الفئة';

  @override
  String get locationCategoryFavorite => 'المفضلة';

  @override
  String get locationCategoryLove => 'الحب';

  @override
  String get locationCategoryHome => 'المنزل';

  @override
  String get locationCategoryWantToGo => 'أرغب في زيارته';

  @override
  String get locationSavePlace => 'حفظ';

  @override
  String get locationDeletePlace => 'حذف';

  @override
  String get locationDeleteTitle => 'حذف هذا المكان؟';

  @override
  String get locationDeleteBody => 'سيُحذف لكما معاً.';

  @override
  String get locationCancel => 'إلغاء';

  @override
  String get locationNameEmpty => 'أدخل اسماً لهذا المكان';

  @override
  String locationNameTooLong(String max) {
    return 'اجعل الاسم $max حرفاً أو أقل';
  }

  @override
  String get locationNoCurrentFix =>
      'تعذّر تحديد موقعك. حاول مرة أخرى عند توفر الإشارة.';

  @override
  String get locationSaveFailed =>
      'تعذّر الحفظ. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get aiTitle => 'حلّ المشكلات';

  @override
  String get aiIntro => 'أخبرني بما حدث. سأساعدكما على الاستماع لبعضكما.';

  @override
  String get aiInputHint => 'صف ما حدث';

  @override
  String get aiSend => 'إرسال';

  @override
  String get aiTyping => 'أفكّر…';

  @override
  String get aiUpgradeTitle => 'لقد استخدمتَ جلستك المجانية';

  @override
  String get aiUpgradeBody => 'اشترك في النسخة المميزة لجلسات غير محدودة.';

  @override
  String get aiUpgradeAction => 'فهمت';

  @override
  String get aiCrisisBody =>
      'يبدو أنك تمر بوقت صعب. يرجى التواصل الآن مع شخص تثق به أو مع خدمات الأزمات المحلية.';

  @override
  String get aiSafetyBody =>
      'لا أستطيع المساعدة في الوساطة في هذا الأمر. إذا شعر أحدكما بعدم الأمان، فاتصل بخدمات الطوارئ المحلية أو بخط الدعم.';

  @override
  String get aiFailed => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get aiWriteLetters => 'كتابة رسائل الاعتذار';

  @override
  String get aiLetterIntro =>
      'اكتب اعتذارًا قصيرًا وصادقًا بكلماتك. سيراه شريكك بعد اكتمال الرسالتين.';

  @override
  String get aiLetterHint => 'رسالتك';

  @override
  String get aiLetterMinimum => '80 حرفًا على الأقل';

  @override
  String get aiLetterSubmit => 'إرسال رسالتي';

  @override
  String get aiLetterWaiting => 'تم إرسال رسالتك. بانتظار رسالة شريكك.';

  @override
  String get aiLetterTooShort => 'يجب أن تحتوي رسالتك على 80 حرفًا على الأقل.';

  @override
  String get aiPartnerLetterTitle => 'رسالة شريكك';

  @override
  String get aiAcceptApology => 'قبول الاعتذار';

  @override
  String get aiAcceptWarningTitle => 'هل تقبل هذا الاعتذار؟';

  @override
  String get aiAcceptWarning =>
      'قبول الاعتذار يغلق هذه الجلسة ويحفظها في سجلك. يمكنك دائمًا فتح جلسة جديدة.';

  @override
  String get aiAcceptConfirm => 'قبول';

  @override
  String get aiCancel => 'إلغاء';

  @override
  String get aiAcceptedWaiting => 'قبلت. بانتظار قبول شريكك.';

  @override
  String get aiResolvedTitle => 'تم حل الجلسة';

  @override
  String get aiResolvedBody => 'قبلتما الاعتذار معًا. تم حفظ الجلسة في سجلك.';

  @override
  String get aiHistoryTitle => 'سجل الجلسات';

  @override
  String get aiHistoryTooltip => 'السجل';

  @override
  String get aiHistoryEmpty => 'لا توجد جلسات بعد.';

  @override
  String get aiPhaseActive => 'قيد التقدم';

  @override
  String get aiPhaseApology => 'رسائل الاعتذار';

  @override
  String get aiPhaseResolved => 'تم الحل';

  @override
  String get aiNeedsReply =>
      'احصل على رد من الذكاء الاصطناعي أولًا، ثم اكتب رسائل الاعتذار.';

  @override
  String get aiNewSession => 'جلسة جديدة';

  @override
  String get adRewardMissed =>
      'لا يوجد إعلان متاح الآن. شاهد إعلانًا كاملًا لفتح المحتوى.';

  @override
  String get adRewardPending =>
      'ما زالت مكافأتك قيد التأكيد. حاول مرة أخرى بعد قليل.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navGames => 'الألعاب';

  @override
  String get navMap => 'الخريطة';

  @override
  String get navAi => 'الذكاء';

  @override
  String get navProfile => 'الملف';

  @override
  String get pairHomeTitle => 'ازدوج مع شريكك';

  @override
  String get pairGateTitle => 'ازدوج أولاً لاستخدام هذه الميزة';

  @override
  String get pairCardBody =>
      'اربط حسابيكما لمشاركة المزاج والمواعيد والألعاب والخريطة.';

  @override
  String get pairCardAction => 'ازدوج الآن';

  @override
  String get profileSave => 'حفظ';

  @override
  String get settingsName => 'الاسم';

  @override
  String get settingsBirthday => 'تاريخ الميلاد';

  @override
  String get settingsChangePhoto => 'تغيير الصورة';

  @override
  String get settingsRemovePhoto => 'إزالة الصورة';

  @override
  String get photoTooLarge => 'هذه الصورة كبيرة جداً. جرّب صورة أصغر.';

  @override
  String get gamesHowTo => 'طريقة اللعب';

  @override
  String get gamesModeTitle => 'كيف ستلعبان؟';

  @override
  String get gamesModeTogether => 'معًا على هذا الهاتف';

  @override
  String get gamesModeTogetherBody =>
      'أنتما بجانب بعضكما وتشاركان هاتفًا واحدًا.';

  @override
  String get gamesModeLongDistance => 'عن بُعد';

  @override
  String get gamesModeLongBody =>
      'يشارك شريكك من هاتفه الخاص. تنتظر اللعبة حتى ينضم.';

  @override
  String get gamesModeComingSoon => 'قريبًا';

  @override
  String get gamesLdInvite => 'ادعُ شريكك';

  @override
  String get gamesLdJoin => 'انضم إلى الجولة';

  @override
  String get gamesLdJoinBody => 'دعاك شريكك للعب. انضم حين تكون جاهزًا.';

  @override
  String get gamesLdWaitJoin => 'في انتظار انضمام شريكك.';

  @override
  String get gamesLdAnswerIntro =>
      'أجب عن خمسة أسئلة عن يومك. سيخمّن شريكك إجاباتك.';

  @override
  String get gamesLdWaitAnswers => 'في انتظار إجابات شريكك.';

  @override
  String get gamesLdGuessIntro => 'خمّن إجابات شريكك.';

  @override
  String get gamesLdWaitGuess => 'أُرسلت إجاباتك. في انتظار تخمين شريكك.';

  @override
  String get gamesLdPlayAgain => 'العب مرة أخرى';

  @override
  String get gamesLdBusy => 'هناك جولة قيد التشغيل بالفعل.';

  @override
  String get gamesLdError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get howToPlayTitle => 'طريقة اللعب';

  @override
  String get howToGuessGoal =>
      'يجيب أحدكما عن خمسة أسئلة، ويخمّن الآخر إجاباته.';

  @override
  String get howToGuessStep1 =>
      'أجب عن نفسك. اختر خياراً أو رمزاً تعبيرياً، أو رقماً على شريط التمرير.';

  @override
  String get howToGuessStep2 => 'مرّر الهاتف. يخمّن شريكك ما اخترته.';

  @override
  String get howToGuessStep3 => 'في النهاية ترى كم تخمينًا كان صحيحًا.';

  @override
  String get howToWyrGoal => 'تختار كلاكما بين خيارين، ثم تقارنان.';

  @override
  String get howToWyrStep1 => 'اقرأ الخيارين واختر ما تفضّله.';

  @override
  String get howToWyrStep2 =>
      'اسحب يميناً للخيار A ويساراً للخيار B، أو اضغط زراً.';

  @override
  String get howToWyrStep3 => 'أضف سبباً قصيراً إن أردت، ثم انظر أين اتفقتما.';

  @override
  String get howToTwoTruthsGoal => 'يخفي أحدكما الكذبة، ويكتشفها الآخر.';

  @override
  String get howToTwoTruthsStep1 =>
      'اكتب ثلاث عبارات عن نفسك، وحدّد العبارة الكاذبة.';

  @override
  String get howToTwoTruthsStep2 =>
      'أخفِها ومرّر الهاتف. يخمّن شريكك أيها الكاذبة.';

  @override
  String get howToTwoTruthsStep3 => 'تُكشف الكذبة بعد كل تخمين.';

  @override
  String get howToStoryGoal => 'اكتبا قصة معاً، بالتناوب، على ثماني جولات.';

  @override
  String get howToStoryStep1 =>
      'اقرأ الجملة الافتتاحية واكتب الجملة التالية، أو اختر فرعاً.';

  @override
  String get howToStoryStep2 => 'مرّر الهاتف بعد دورك ليكمل شريكك القصة.';

  @override
  String get howToStoryStep3 =>
      'بعد ثماني جولات تنتهي القصة. يمكنك مشاركتها كبطاقة.';

  @override
  String get howToSameGoal => 'أجب عن عشرة أسئلة وانظر إلى مدى تشابه تفكيركما.';

  @override
  String get howToSameStep1 => 'ادعُ شريكك. ينضم كلاكما إلى الجولة من هاتفه.';

  @override
  String get howToSameStep2 =>
      'أجب عن كل سؤال خلال عشر ثوانٍ. تبقى إجابتك مخفية حتى تجيبا كلاكما.';

  @override
  String get howToSameStep3 => 'انظر كم إجابة تطابقت، وشارك بطاقة نتيجتك.';

  @override
  String get aiAdviceLabel => 'ملاحظة لطيفة من الوسيط لك';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get paywallTitle => 'Duo المميز';

  @override
  String get paywallBody =>
      'جلسات ذكاء اصطناعي غير محدودة وكل الألعاب كل يوم. عملية شراء واحدة تشملكما معًا.';

  @override
  String get paywallBenefitAi =>
      'جلسات غير محدودة مع مساعد حل المشكلات بالذكاء الاصطناعي';

  @override
  String get paywallBenefitGames => 'الألعاب الخمس كل يوم دون مشاهدة إعلانات';

  @override
  String get paywallBenefitBoth => 'عملية شراء واحدة تشملك وشريكك';

  @override
  String get paywallMonthly => 'شهري';

  @override
  String get paywallYearly => 'سنوي';

  @override
  String paywallPriceMonth(String price) {
    return '$price / شهر';
  }

  @override
  String paywallPriceYear(String price) {
    return '$price / سنة';
  }

  @override
  String paywallSave(int percent) {
    return 'وفر $percent%';
  }

  @override
  String paywallPromoEnds(int days, int hours, int minutes) {
    return 'ينتهي عرض الإطلاق خلال $days يوم و$hours ساعة و$minutes دقيقة';
  }

  @override
  String get paywallPurchase => 'اشترك في المميز';

  @override
  String get paywallRestore => 'استعادة المشتريات';

  @override
  String get paywallUnavailable => 'المشتريات غير متاحة الآن. حاول لاحقًا.';

  @override
  String get paywallPurchased => 'أنت الآن مميز. استمتع بكل جلسة.';

  @override
  String get paywallRestored => 'تمت استعادة المشتريات.';

  @override
  String get aiGoPremium => 'اشترك في المميز';

  @override
  String get gamesUpgrade => 'الترقية إلى المميز';

  @override
  String get paywallLifetime => 'مدى الحياة';

  @override
  String paywallPriceOnce(String price) {
    return '$price مرة واحدة، يشملكما معًا';
  }

  @override
  String paywallOff(int percent) {
    return 'خصم $percent%';
  }

  @override
  String get paywallNewYearBanner => 'عرض رأس السنة: خصم 50% حتى 31 يناير 2027';
}
