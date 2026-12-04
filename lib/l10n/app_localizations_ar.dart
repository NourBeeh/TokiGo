// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'TokiGo';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'بحث';

  @override
  String get navExplore => 'استكشف';

  @override
  String get navAi => 'المساعد الذكي';

  @override
  String get bag => 'رحلاتي';

  @override
  String get bagSubtitle => 'رحلاتي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsSubtitle => 'الإشعارات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get profileSubtitle => 'الملف الشخصي';

  @override
  String get profileGuestTitle => 'أنت تتصفّح كضيف';

  @override
  String get profileGuestBody => 'سجّل دخولك للحفاظ على رحلاتك وتفضيلاتك.';

  @override
  String get profileTraveller => 'مسافر';

  @override
  String get profileErrorTitle => 'تعذّر تحميل حسابك';

  @override
  String get back => 'رجوع';

  @override
  String get searchHint => 'رايح فين؟';

  @override
  String get aiSearchHint => 'عايز تسافر فين؟';

  @override
  String get homeSearchHint => 'ابحث عن وجهات وفنادق والمزيد';

  @override
  String get aiSend => 'إرسال';

  @override
  String get aiOpenChat => 'افتح TokiGo AI';

  @override
  String get aiHintPhrase1 => 'اسأل Toki — مساعدك السياحي';

  @override
  String get aiHintPhrase2 => 'إلى أين تريد السفر؟';

  @override
  String get aiHintPhrase3 => 'فنادق في إستنبول؟ رحلات إلى القاهرة؟';

  @override
  String get aiSearchSheetHint => 'عايز تسافر فين؟';

  @override
  String get aiChatSubtitle => 'المساعد الذكي';

  @override
  String get askAssistantTitle => 'اسأل مساعدك';

  @override
  String get askAssistantSubtitle =>
      'محتاج مساعدة في الاختيار؟ قارن الخيارات بالذكاء الاصطناعي';

  @override
  String askAssistantFlightPrompt(
    String origin,
    String destination,
    String date,
  ) {
    return 'ساعدني في الاختيار بين نتائج الرحلات هذه من $origin إلى $destination في $date';
  }

  @override
  String askAssistantHotelPrompt(
    String destination,
    String checkIn,
    String checkOut,
  ) {
    return 'ساعدني في الاختيار بين نتائج الفنادق هذه في $destination من $checkIn إلى $checkOut';
  }

  @override
  String get aiSearchNoSuggestions => 'مفيش اقتراحات دلوقتي. جرب صيغة تانية.';

  @override
  String get aiSearchError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get aiSearchSuggestions => 'اقتراحات';

  @override
  String get recentSearches => 'آخر عمليات البحث';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get aiSearchEditQuery => 'تعديل';

  @override
  String aiSearchResultsFor(Object query) {
    return 'نتائج عن «$query»';
  }

  @override
  String get aiSearchPersonalizedHint => 'مرتّبة حسب تفضيلاتك';

  @override
  String get aiSearchSort => 'ترتيب';

  @override
  String get aiSearchSortRecommended => 'الأنسب';

  @override
  String get aiSearchSortPriceLow => 'السعر: من الأقل';

  @override
  String get aiSearchSortPriceHigh => 'السعر: من الأعلى';

  @override
  String get aiSearchSortRating => 'التقييم';

  @override
  String get aiSearchRefine => 'تصفية';

  @override
  String get aiSearchRefineClear => 'مسح الفلاتر';

  @override
  String get aiSearchRefineTitle => 'تصفية النتائج';

  @override
  String get aiSearchApply => 'تطبيق';

  @override
  String get aiSearchFilterPriceMax => 'أقصى سعر';

  @override
  String get aiSearchFilterMinStars => 'أقل نجوم';

  @override
  String get aiSearchFilterMaxStops => 'أقصى توقفات';

  @override
  String get aiSearchFilterMinSeats => 'أقل مقاعد';

  @override
  String get aiSearchFilterAny => 'الكل';

  @override
  String get aiSearchCompare => 'قارن';

  @override
  String get aiSearchCompareMode => 'اختر من 2 لـ3 للمقارنة';

  @override
  String aiSearchCompareOpen(Object count) {
    return 'قارن ($count)';
  }

  @override
  String get aiSearchCompareTitle => 'المقارنة';

  @override
  String get aiSearchCompareCancel => 'إلغاء';

  @override
  String get aiSearchCompareSameType => 'اختر منتجات من نفس النوع للمقارنة.';

  @override
  String get aiSearchCompareMissing => '—';

  @override
  String get cmpPrice => 'السعر';

  @override
  String get cmpStars => 'النجوم';

  @override
  String get cmpRating => 'التقييم';

  @override
  String get cmpLocation => 'الموقع';

  @override
  String get cmpAmenities => 'المرافق';

  @override
  String get cmpCancellation => 'الإلغاء';

  @override
  String get cmpAirline => 'شركة الطيران';

  @override
  String get cmpDuration => 'المدة';

  @override
  String get cmpStops => 'التوقفات';

  @override
  String get cmpBaggage => 'الأمتعة';

  @override
  String get cmpDeparture => 'المغادرة';

  @override
  String get cmpArrival => 'الوصول';

  @override
  String get cmpCategory => 'الفئة';

  @override
  String get cmpSeats => 'المقاعد';

  @override
  String get cmpBags => 'الحقائب';

  @override
  String get cmpTransmission => 'ناقل الحركة';

  @override
  String get cmpMileage => 'المسافة';

  @override
  String get cmpDestination => 'الوجهة';

  @override
  String get cmpInclusions => 'يشمل';

  @override
  String get searchPromptTitle => 'رايح فين بعد؟';

  @override
  String get searchPromptSubtitle =>
      'خطط لرحلة مدينة، هروب للشاطئ أو ويك إند سريع.';

  @override
  String get searchAllServices => 'كل الخدمات';

  @override
  String homeHelloName(Object name) {
    return 'أهلاً، $name';
  }

  @override
  String get homeStaysTitle => 'إقامات مقترحة';

  @override
  String get homeContinuePlanning => 'كمّل تخطيطك';

  @override
  String get homeWelcome => 'أهلاً بعودتك';

  @override
  String get homeWelcomeSub => 'رحلات وأفكار مختارة لك';

  @override
  String get searchFlights => 'طيران';

  @override
  String get searchHotels => 'إقامات';

  @override
  String get searchCars => 'تأجير سيارات';

  @override
  String get searchPackages => 'إجازات';

  @override
  String get homeNavActivities => 'الباقات';

  @override
  String get homeNavTrips => 'رحلاتي';

  @override
  String get searchTransfers => ' transfére المطار';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get continueAsGuest => 'الاستكشاف كضيف';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get authSubtitle => 'احفظ رحلاتك ومفضلتك وتفضيلاتك في حساب واحد.';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get googleSignInNotConfigured =>
      'تسجيل الدخول باستخدام Google غير مُعدّ.';

  @override
  String get signInSheetTitle => 'سجّل دخولك عشان تحفظ';

  @override
  String get signInSheetBody => 'احفظ اللي بيعجبك واستمتع بكل مزايا TokiGo.';

  @override
  String get signInSheetBenefitPrice => 'تابع تغيّر الأسعار';

  @override
  String get signInSheetBenefitTrips => 'احفظ الفنادق والرحلات';

  @override
  String get signInSheetBenefitFeatures => 'استمتع بكل مزايا التطبيق';

  @override
  String get signInSheetBenefitSync => 'احفظ معلوماتك على كل أجهزتك';

  @override
  String get signInSheetNotNow => 'مش دلوقتي';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsSubtitle => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get currency => 'العملة';

  @override
  String get wishlist => 'المفضلة';

  @override
  String get wishlistSubtitle => 'المفضلة';

  @override
  String get myTrips => 'رحلاتي';

  @override
  String get tripDetails => 'تفاصيل الرحلة';

  @override
  String get tripDetailsSubtitle => 'تفاصيل الرحلة';

  @override
  String get upcoming => 'القادمة';

  @override
  String get cancelled => 'ملغاة';

  @override
  String get past => 'السابقة';

  @override
  String get tripsEmptyUpcomingTitle => 'لا رحلات قادمة بعد';

  @override
  String get tripsEmptyCancelledTitle => 'لا توجد حجوزات ملغاة';

  @override
  String get tripsEmptyPastTitle => 'لا رحلات سابقة بعد';

  @override
  String get tripsEmptyBody => 'تظهر حجوزاتك المؤكَّدة هنا تلقائيًا.';

  @override
  String tripTravellersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مسافر',
      many: '$count مسافرًا',
      few: '$count مسافرين',
      two: 'مسافران',
      one: 'مسافر واحد',
    );
    return '$_temp0';
  }

  @override
  String get tripNotFoundTitle => 'الرحلة غير موجودة';

  @override
  String get tripNotFoundBody =>
      'هذه الرحلة غير موجودة في رحلاتي. تظهر الرحلات هنا بعد تأكيد الحجز داخل التطبيق.';

  @override
  String get tripStatusPending => 'قيد الانتظار';

  @override
  String get tripStatusCancelled => 'ملغاة';

  @override
  String get tripStatusFailed => 'فشل';

  @override
  String get tripStatusDraft => 'مسودة';

  @override
  String get tripTypeHotel => 'فندق';

  @override
  String get tripTypeFlight => 'طيران';

  @override
  String get tripTypeCar => 'سيارة';

  @override
  String get tripTypePackage => 'باقة';

  @override
  String get tripTypeBooking => 'حجز';

  @override
  String get readyToBook => 'جاهز للحجز؟';

  @override
  String get reviewBooking => 'مراجعة الحجز';

  @override
  String get reviewBookingSubtitle => 'مراجعة الحجز';

  @override
  String get passengerDetails => 'بيانات المسافرين';

  @override
  String get passengerDetailsSubtitle => 'مين اللي مسافر وازاي نوصل لك.';

  @override
  String get addOns => 'إضافات';

  @override
  String get addOnsSubtitle => 'إضافات';

  @override
  String bookingStepOf(String current, String total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get checkoutPaymentMethod => 'طريقة الدفع';

  @override
  String get checkoutCard => 'بطاقة ائتمان / خصم';

  @override
  String get checkoutWallet => 'محفظة رقمية';

  @override
  String get checkoutCardDetails => 'بيانات البطاقة';

  @override
  String get checkoutPriceBreakdown => 'تفاصيل السعر';

  @override
  String get checkoutProcessing => 'جاري تنفيذ الدفع…';

  @override
  String get payment => 'الدفع';

  @override
  String get paymentSubtitle => 'الدفع';

  @override
  String get confirmation => 'التأكيد';

  @override
  String get bookNow => 'احجز الآن';

  @override
  String get total => 'الإجمالي';

  @override
  String get continueAction => 'متابعة';

  @override
  String get adminPanel => 'لوحة الأدمن';

  @override
  String get adminContent => 'محتوى الصفحة الرئيسية';

  @override
  String get adminProviders => 'مزوّدو الخدمات (API)';

  @override
  String get adminAddSection => 'إضافة قسم';

  @override
  String get adminAddCard => 'إضافة كارت';

  @override
  String get adminEditCard => 'تعديل الكارت';

  @override
  String get adminType => 'نوع الكارت';

  @override
  String get adminTitle => 'العنوان';

  @override
  String get adminSubtitle => 'العنوان الفرعي';

  @override
  String get adminImageUrl => 'رابط الصورة';

  @override
  String get adminPrice => 'السعر';

  @override
  String get adminCurrency => 'العملة';

  @override
  String get adminRating => 'التقييم';

  @override
  String get adminBadge => 'الشارة';

  @override
  String get adminActionLabel => 'نص الزر';

  @override
  String get adminStatus => 'الحالة';

  @override
  String get adminDraft => 'مسودة';

  @override
  String get adminPublished => 'منشور';

  @override
  String get adminVisible => 'ظاهر';

  @override
  String get adminDelete => 'حذف';

  @override
  String get adminMoveUp => 'تحريك لأعلى';

  @override
  String get adminMoveDown => 'تحريك لأسفل';

  @override
  String get adminSave => 'حفظ';

  @override
  String get adminCancel => 'إلغاء';

  @override
  String get adminPreview => 'معاينة حية';

  @override
  String get adminHealthCheck => 'فحص الحالة';

  @override
  String get adminLatency => 'زمن الاستجابة';

  @override
  String get adminActive => 'نشط';

  @override
  String get adminPriority => 'الأولوية';

  @override
  String get adminRefreshRegistry => 'تطبيق التغييرات';

  @override
  String get adminEmpty => 'لا يوجد محتوى بعد. أضف أول قسم.';

  @override
  String get adminError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get adminRetry => 'إعادة المحاولة';

  @override
  String get adminLoading => 'جارٍ التحميل…';

  @override
  String get adminSaved => 'تم الحفظ';

  @override
  String get adminFlight => 'طيران';

  @override
  String get adminHotel => 'فنادق';

  @override
  String get adminCar => 'عربيات';

  @override
  String get adminPackage => 'برامج';

  @override
  String get adminDestination => 'وجهات';

  @override
  String get adminDeal => 'عروض';

  @override
  String get adminTabletOnlyTitle => 'افتح لوحة الأدمن على شاشة أكبر';

  @override
  String get adminTabletOnlyBody =>
      'جداول الأدمن تحتاج عرض 480 نقطة على الأقل. افتح توكيغو على جهاز لوحي أو في متصفح سطح المكتب لإدارة المحتوى والمزوّدين.';

  @override
  String get adminTableSection => 'القسم';

  @override
  String get adminTableCards => 'الكروت';

  @override
  String get adminTableStatus => 'الحالة';

  @override
  String get adminTableProvider => 'المزوّد';

  @override
  String get adminTablePriority => 'الأولوية';

  @override
  String get adminTableLatency => 'زمن الاستجابة';

  @override
  String get adminHealthy => 'سليم';

  @override
  String get adminUnhealthy => 'غير سليم';

  @override
  String get adminUnknown => 'غير معروف';

  @override
  String get adminFallback => 'احتياطي';

  @override
  String get adminLayout => 'التخطيط';

  @override
  String get adminPriorityUp => 'رفع الأولوية';

  @override
  String get adminPriorityDown => 'خفض الأولوية';

  @override
  String get adminToggleCards => 'عرض كروت القسم';

  @override
  String get adminNoProviders => 'لا يوجد مزوّد مُهيّأ لهذا القسم بعد.';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsAppLanguage => 'لغة التطبيق';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeSystem => 'النظام';

  @override
  String get settingsPreferences => 'التفضيلات';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get settingsDangerZone => 'منطقة الخطر';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get aiMemoryTitle => 'اللي أعرفه عنك';

  @override
  String get aiMemorySubtitle => 'الذاكرة';

  @override
  String get aiMemorySignInPrompt =>
      'سجّل الدخول لتشاهد وتتحكم في اللي المساعد الذكي يتذكره عنك.';

  @override
  String get aiMemoryEmpty =>
      'مفيش حاجة بعد. الحقائق اللي هتشاركها مع المساعد الذكي هتظهر هنا.';

  @override
  String get aiMemoryEdit => 'تعديل';

  @override
  String get aiMemoryDelete => 'حذف';

  @override
  String get aiMemoryDeleted => 'تم الحذف.';

  @override
  String get aiMemoryClearAll => 'حذف الكل';

  @override
  String get aiMemoryClearAllConfirm =>
      'تحذف كل الحقائق المعروضة هنا؟ ملفك الشخصي وسجل سفرك مش هيتأثروا.';

  @override
  String get aiMemoryClearedAll => 'تم حذف كل الحقائق.';

  @override
  String get aiMemoryFieldDestination => 'الوجهة';

  @override
  String get aiMemoryFieldBudgetMin => 'أقل ميزانية';

  @override
  String get aiMemoryFieldBudgetMax => 'أقصى ميزانية';

  @override
  String get aiMemoryFieldBudgetCurrency => 'عملة الميزانية';

  @override
  String get aiMemoryBudgetCurrencyNone => 'بدون عملة';

  @override
  String get aiMemoryFieldStyles => 'أساليب السفر';

  @override
  String get aiMemoryFieldStylesHelper => 'افصل بين الأساليب بفواصل';

  @override
  String get aiMemoryMemoryButton => 'اللي أعرفه عنك';

  @override
  String get voiceSearch => 'البحث الصوتي';

  @override
  String get voiceStarting => 'جارٍ بدء البحث الصوتي…';

  @override
  String get voiceStop => 'إيقاف البحث الصوتي';

  @override
  String get voiceErrorPermission => 'الوصول للمايك مطلوب للبحث الصوتي.';

  @override
  String get voiceErrorUnavailable => 'البحث الصوتي غير متاح على هذا الجهاز.';

  @override
  String get voiceErrorEmpty => 'لم أسمع شيئًا — حاول التحدث مرة أخرى.';

  @override
  String get onboardingHeroTitle => 'مغامرتك القادمة في انتظارك';

  @override
  String get onboardingHeroBody =>
      'احجز الطيران والفنادق والمزيد — كل ذلك في مكان واحد.';

  @override
  String get onboardingAiTitle => 'رفيق سفرك بالذكاء الاصطناعي';

  @override
  String get onboardingAiBody =>
      'اسأل عن أي شيء: خطّط لعطلة نهاية أسبوع، اعثر على بدائل أرخص، وقارن العروض.';

  @override
  String get onboardingBagTitle => 'كل رحلاتك في مكان واحد';

  @override
  String get onboardingBagBody =>
      'كل حجز يُحفظ في مكان واحد — مع فحوصات الجاهزية ومتابعة الأسعار.';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingStartExploring => 'ابدأ الاستكشاف';

  @override
  String get onboardingSkip => 'تخطّي';

  @override
  String get onboardingHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get onboardingLogIn => 'تسجيل الدخول';

  @override
  String get packagesUnavailableTitle => 'الإجازات قادمة قريبًا';

  @override
  String get packagesUnavailableBody =>
      'نعمل على إضافة مزوّدي الباكدجات. الرحلات والفنادق متاحة الآن.';

  @override
  String get carsUnavailableTitle => 'تأجير السيارات قادم قريبًا';

  @override
  String get carsUnavailableBody =>
      'نعمل على إضافة مزوّدي تأجير السيارات. الرحلات والإقامات متاحة الآن.';

  @override
  String get findFlights => 'ابحث عن رحلات';

  @override
  String get findHotels => 'ابحث عن إقامات';

  @override
  String get packagesSubtitle => 'الباقات';

  @override
  String get carsSubtitle => 'تأجير سيارات';

  @override
  String get carsLiveSubtitle => 'تأجير سيارات';

  @override
  String get aiSomethingWentWrong => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get aiNoSuggestions => 'لا توجد اقتراحات الآن. جرّب طلبًا مختلفًا.';

  @override
  String get aiTryAgain => 'حاول مرة أخرى';

  @override
  String get aiSendPrompt => 'إرسال الطلب';

  @override
  String get aiModeActive => 'وضع الذكاء الاصطناعي مفعّل';

  @override
  String get aiTravelCopilot => 'رفيقك في السفر';

  @override
  String get viewList => 'قائمة';

  @override
  String get viewMap => 'خريطة';

  @override
  String get sortResults => 'ترتيب النتائج';

  @override
  String get bookingNoSelection => 'لا يوجد حجز محدد';

  @override
  String get bookingStatusTitle => 'الحالة';

  @override
  String get bookingStepPreparing => 'جارٍ تجهيز الحجز';

  @override
  String get bookingStepValidatingPrice => 'جارٍ التحقق من السعر';

  @override
  String get bookingStepReady => 'جاهز للتأكيد';

  @override
  String get bookingPriceChanged => 'تغيّر السعر';

  @override
  String get bookingAcceptNewPrice => 'قبول السعر الجديد';

  @override
  String get bookingUpdatePrice => 'تحديث السعر';

  @override
  String get bookingDeclinePriceChange => 'رفض';

  @override
  String get bookingChooseAnotherOffer => 'اختر عرضًا آخر';

  @override
  String get bookingPriceChangeDeclined =>
      'لقد رفضت السعر المحدث. اختر عرضًا آخر للمتابعة.';

  @override
  String get bookingPreviousPrice => 'السعر السابق';

  @override
  String get bookingUpdatedPrice => 'السعر المحدث';

  @override
  String get bookingPriceDifference => 'الفرق';

  @override
  String get bookingConditionsChanged => 'تغيّرت الشروط';

  @override
  String get bookingNoChargeYet => 'لم يتم إجراء أي حجز بالسعر المحدث.';

  @override
  String get bookingTermFareConditions => 'شروط التذكرة';

  @override
  String get bookingTermBaggage => 'وزن الأمتعة المسموح';

  @override
  String get bookingTermFareBrand => 'نوع التعرفة';

  @override
  String get bookingTermCabin => 'درجة السفر';

  @override
  String get bookingTermItinerary => 'مسار الرحلة';

  @override
  String get bookingTermCancellation => 'سياسة الإلغاء';

  @override
  String get bookingTermBoard => 'نظام الوجبات';

  @override
  String get bookingPrepare => 'تجهيز الحجز';

  @override
  String get bookingValidating => 'جارٍ التحقق…';

  @override
  String get bookingValidatePrice => 'تحقق من السعر';

  @override
  String get bookingConfirming => 'جارٍ التأكيد…';

  @override
  String get bookingViewTrip => 'اعرض رحلتي';

  @override
  String get bookingOfferUnavailable =>
      'هذا العرض لم يعد متاحًا. اختر عرضًا آخر.';

  @override
  String get bookingOfferExpired => 'انتهت صلاحية هذا العرض. ابحث مرة أخرى.';

  @override
  String get bookingRevalidationFailed =>
      'تعذّر إعادة التحقق من هذا العرض. حاول مرة أخرى.';

  @override
  String get carPickupLocation => 'موقع الاستلام';

  @override
  String get mapViewComingSoon => 'عرض الخريطة قريبًا';

  @override
  String get mapIntegrationUnavailable =>
      'تكامل الخريطة غير متاح بعد. ارجع إلى وضع القائمة لعرض النتائج.';

  @override
  String get carDropoffLocation => 'موقع التسليم';

  @override
  String get carPickupHint => 'موقع الاستلام';

  @override
  String get carDropoffHint => 'موقع التسليم';

  @override
  String get carPickUpShort => 'الاستلام';

  @override
  String get carDropOffShort => 'التسليم';

  @override
  String get carSearchCta => 'ابحث عن سيارة';

  @override
  String get carFindYourRide => 'اعثر على سيارتك';

  @override
  String get carNoMatchesTitle => 'لا نتائج لعوامل التصفية';

  @override
  String get carNoCarsTitle => 'لا توجد سيارات';

  @override
  String get carConnectionErrorTitle => 'خطأ في الاتصال';

  @override
  String get bookingAddTraveller => 'أضف مسافرًا';

  @override
  String get bookingContactInformation => 'معلومات التواصل';

  @override
  String get bookingRemoveTraveller => 'احذف المسافر';

  @override
  String get bookingFirstName => 'الاسم الأول';

  @override
  String get bookingLastName => 'اسم العائلة';

  @override
  String get bookingRequiredField => 'مطلوب';

  @override
  String get bookingEmailLabel => 'البريد الإلكتروني';

  @override
  String get bookingPhoneLabel => 'رقم الهاتف';

  @override
  String get bookingValidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get bookingValidPhone => 'أدخل رقم هاتف صحيحًا';

  @override
  String get bookingTitleLabel => 'اللقب';

  @override
  String get bookingPassengerTypeAdult => 'بالغ';

  @override
  String get bookingPassengerTypeChild => 'طفل';

  @override
  String get bookingPassengerTypeInfant => 'رضيع';

  @override
  String get bookingAccompanyingAdultLabel => 'يسافر مع';

  @override
  String get bookingAccompanyingAdultRequired =>
      'اختر البالغ الذي يسافر معه هذا الرضيع';

  @override
  String get bookingPhoneCountryCodeLabel => 'رمز الدولة';

  @override
  String get bookingPhoneCountryCodeHint => 'مثال: 20';

  @override
  String get bookingValidPhoneCountryCode => 'أدخل رمزًا من 1 إلى 3 أرقام';

  @override
  String get bookingDocumentTypeLabel => 'نوع المستند';

  @override
  String get bookingDocumentTypePassport => 'جواز سفر';

  @override
  String get bookingDocumentTypeNationalId => 'بطاقة وطنية';

  @override
  String get bookingDocumentNumberLabel => 'رقم المستند';

  @override
  String get bookingDocumentIssueCountryLabel => 'بلد الإصدار (ISO)';

  @override
  String get bookingDocumentExpiryLabel => 'تاريخ الانتهاء (YYYY-MM-DD)';

  @override
  String get carIdleBody =>
      'قارن عروض تأجير السيارات في نقاط الاستلام حول العالم';

  @override
  String get carNoMatchesBody => 'جرّب توسيع نطاق السعر أو مسح عوامل التصفية';

  @override
  String get carNoCarsBody => 'جرّب مكانًا أو تواريخ أخرى';

  @override
  String get offlineShowingCached =>
      'أنت غير متصل بالإنترنت — نعرض آخر بيانات تم حفظها';

  @override
  String get homePriceUnverified => 'السعر غير مؤكد';

  @override
  String get homePriceUpdateFailed =>
      'تعذّر تحديث السعر. تحقّق من اتصال الإنترنت وحاول مرة أخرى.';

  @override
  String get homeCompleteYourTrip => 'أكمل رحلتك';

  @override
  String get homeFinishWhatYouStarted => 'أكمل ما بدأته';

  @override
  String homeForYourTripTo(Object destination) {
    return 'لرحلة إلى $destination';
  }

  @override
  String homeBecauseYouViewed(Object title) {
    return 'لأنك شاهدت $title';
  }

  @override
  String get homePicksRelatedToWhatYouSaw => 'اختيارات مرتبطة بما شاهدته';

  @override
  String get homePickedForYou => 'مختارة لك';

  @override
  String get homeBasedOnYourProfile => 'بناءً على ملفك';

  @override
  String get homeBasedOnRecentSearches => 'بناءً على عمليات بحثك الأخيرة';

  @override
  String get homeBasedOnWhatYouViewed => 'بناءً على ما شاهدته';

  @override
  String get homeYourFavoritesFirst => 'مفضلاتك أولًا';

  @override
  String get homeMatchedToYourPreferences => 'مطابقة لتفضيلاتك';

  @override
  String get homeForYourUpcomingTrip => 'لرحلتك القادمة';

  @override
  String get homePopularNearYou => 'شائع بالقرب منك';

  @override
  String get homeBecauseYouViewedThis => 'لأنك شاهدت هذا';

  @override
  String get tripCancelBooking => 'إلغاء الحجز';

  @override
  String get tripCancelTitle => 'هل تريد إلغاء هذا الحجز؟';

  @override
  String get tripCancelBody =>
      'المزوّد هو من يقرر ما إذا كان يمكن إلغاء هذا الحجز. وإن لم يكن، ف سيخبرك بالسبب.';

  @override
  String get tripCancelConfirm => 'إلغاء الحجز';

  @override
  String get tripCancelKeep => 'أبقِ الحجز';

  @override
  String get tripCancelled => 'تم إلغاء الحجز';

  @override
  String get profileGuestSavedPlaces => 'الأماكن المحفوظة';

  @override
  String get profileGuestSavedPlacesBody =>
      'الإقامات التي حفظتها بعلامة القلب موجودة على هذا الجهاز — بدون حساب.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get addOnsProviderTitle => 'الإضافات بسعر المزوّد';

  @override
  String get addOnsProviderBody =>
      'الشنط الإضافية والمقاعد والوجبات بيبيعها المزوّد لسعرك المحدد. هتظهر هنا بسعر المزوّد نفسه أول ما يتوصل، وإحنا مبنقدّرش سعر من عندنا.';

  @override
  String get notificationsEmptyTitle => 'مفيش إشعارات لحد الآن';

  @override
  String get notificationsEmptyBody =>
      'هتظهر هنا تحديثات الحجز الحقيقية لما يتأكد أو يفشل أو يتلغى أو يحتاج متابعة.';

  @override
  String get notificationToday => 'اليوم';

  @override
  String get notificationEarlier => 'في وقت سابق';

  @override
  String get notificationUnread => 'غير مقروء';

  @override
  String get notificationsLoadFailed =>
      'تعذر تحميل الإشعارات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get notificationRetry => 'حاول مرة أخرى';

  @override
  String get notificationBookingConfirmedTitle => 'تم تأكيد الحجز';

  @override
  String get notificationBookingConfirmedBody =>
      'حجزك اتأكد. افتح رحلاتي لمزيد من التفاصيل.';

  @override
  String get notificationBookingFailedTitle => 'لم يكتمل الحجز';

  @override
  String get notificationBookingFailedBody =>
      'تعذر تأكيد حجزك. راجع تفاصيل رحلتك أو حاول مرة أخرى.';

  @override
  String get notificationBookingCancelledTitle => 'تم إلغاء الحجز';

  @override
  String get notificationBookingCancelledBody =>
      'تم إلغاء هذا الحجز. افتح رحلاتي لمزيد من التفاصيل.';

  @override
  String get notificationBookingExpiredTitle => 'انتهت صلاحية الحجز';

  @override
  String get notificationBookingExpiredBody =>
      'انتهت صلاحية هذا الحجز. ابحث مرة أخرى عن عرض متاح.';

  @override
  String get notificationBookingPendingTitle => 'الحجز يحتاج متابعة';

  @override
  String get notificationBookingPendingBody =>
      'نتحقق من حالة حجزك. سيظهر آخر تحديث هنا.';

  @override
  String get notificationsPermissionTitle => 'سماح إشعارات';

  @override
  String get notificationsPermissionBody =>
      'هسلم تحديثات الحجز وتنبيهات الأسعار وتذكيرات التسجيل. تقدر تدير هذا في الإعدادات في أي وقت.';

  @override
  String get notificationsPermissionAllow => 'سماح الإشعارات';

  @override
  String get notificationsPermissionNotNow => 'الآن لا';

  @override
  String get unifiedPermissionTitle => 'الموقع والإشعارات';

  @override
  String get unifiedPermissionBody =>
      'فعّل الموقع لاقتراح الإقامات القريبة، وافعل الإشعارات لتلقي تحديثات الحجوزات وتنبيهات الأسعار.';

  @override
  String get unifiedPermissionAllow => 'متابعة';

  @override
  String get wishlistEmptyTitle => 'مفيش حاجة محفوظة لحد الآن';

  @override
  String get wishlistEmptyBody =>
      'دوس على القلب في أي فندق أو رحلة أو باقة عشان تحفظها هنا. الأسعار المعروضة هي أسعار المزوّد.';

  @override
  String wishlistSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محفوظ',
      one: 'محفوظ واحد',
    );
    return '$_temp0';
  }

  @override
  String get wishlistExploreStays => 'استكشف الفنادق';

  @override
  String get exploreCitiesTitle => 'المدن';

  @override
  String get createNewTrip => 'أنشئ رحلة جديدة';

  @override
  String get tripBuilderTitle => 'خطط رحلتك';

  @override
  String get tripBuilderCancel => 'إلغاء التخطيط';

  @override
  String get tripBuilderStartFromHome => 'ابدأ باختيار مدينة من الرئيسية.';

  @override
  String get tripBuilderAddProducts => 'أضف إلى رحلتك';

  @override
  String get tripBuilderSelected => 'اختيارات رحلتك';

  @override
  String get tripBuilderEmpty =>
      'اختار فندقًا أو رحلة طيران أو سيارة لإضافتها هنا.';

  @override
  String get tripBuilderSubtitle => 'خطط رحلتك';

  @override
  String get tripBuilderRemove => 'إزالة من الرحلة';

  @override
  String get tripBuilderTotal => 'الإجمالي الحالي';

  @override
  String get tripBuilderTotalNote =>
      'الإجمالي يجمع أسعار الاختيارات الحالية. قد تختلف العملة بين المزودين، والحجز والدفع يتمان لكل اختيار عبر المزود.';

  @override
  String get tripBuilderAddToTrip => 'أضف إلى الرحلة';

  @override
  String get homeEmptyTitle => 'لا توجد توصيات الآن';

  @override
  String get homeEmptyBody =>
      'لا توجد فنادق متاحة للنصيحة بها حاليًا. ابحث عن وجهة، أو حاول مرة أخرى بعد قليل.';

  @override
  String get homeErrorTitle => 'تعذّر الوصول إلى خدمة السفر';

  @override
  String get homeErrorBody =>
      'قد تكون مشكلة في الاتصال أو عند مزوّد الخدمة. لا شيء ضائع — حاول مرة أخرى.';

  @override
  String get checkoutNoBookingTitle => 'الحجز ده لسه مش جاهز للدفع';

  @override
  String get checkoutNoBookingBody =>
      'مفيش حجز مُجهَّز للرحلة دي، فمفيش حاجة تتحصّل. ارجع لمراجعة الحجز وجهّزه من جديد.';

  @override
  String get hotelGuestInvalidTitle => 'بيانات الضيوف مش متطابقة مع الحجز';

  @override
  String get hotelGuestInvalidBody =>
      'بيانات الضيوف مش متطابقة مع حجز الفندق ده. ارجع وادخل بيانات ضيوف الإقامة دي.';

  @override
  String get checkoutProviderPrice => 'سعر الرحلة (من المزوّد)';

  @override
  String get paymentFailedBody =>
      'الدفع مكتملش، فمفيش حجز اتعمل ومفيش مبلغ اتحصّل.';

  @override
  String get paymentUnavailableBody =>
      'الدفع مش متاح دلوقتي، فمفيش حجز اتعمل. جرّب تاني بعد شوية.';

  @override
  String get paymentPendingBody =>
      'البنك لسه بيتحقق من الدفع. الحجز هيتأكد أول ما الدفع يكتمل.';

  @override
  String get bookingConfirmFailedBody =>
      'الدفع مكتملش، فالحجز متأكّدش. مفيش حجز اتعمل.';

  @override
  String get bookingOutcomePendingTitle => 'الحجز قيد التحقق';

  @override
  String get bookingOutcomePendingBody =>
      'المزوّد لسه ما أكّدش الحجز ده. متحاولش تحجز تاني ولا تدفع تاني. إحنا بنراجع الحالة النهائية، وهتظهر في رحلاتي بس بعد ما تتأكد.';

  @override
  String get bookingConfirmLabel => 'تأكيد الحجز';

  @override
  String payAmount(String amount) {
    return 'ادفع $amount';
  }

  @override
  String get confirmationNoneTitle => 'مفيش حجز مؤكَّد لعرضه';

  @override
  String get confirmationNoneBody =>
      'الشاشة دي بتعرض الحجز اللي المزوّد أكّده فعلًا. مفيش حاجة متأكّدة للرحلة دي لحد الآن.';

  @override
  String get bookingConfirmedTitle => 'تم تأكيد الحجز';

  @override
  String get confirmationSubtitle => 'احتفظ برقم الحجز لإدارة حجزك مع المزوّد.';

  @override
  String get confirmationCopyReference => 'نسخ رقم الحجز';

  @override
  String get confirmationCopied => 'تم النسخ';

  @override
  String get confirmationDeparture => 'المغادرة';

  @override
  String get confirmationArrival => 'الوصول';

  @override
  String get bookingReferenceLabel => 'رقم الحجز';

  @override
  String get bookingStatusConfirmed => 'مؤكَّد';

  @override
  String get statusLabel => 'الحالة';

  @override
  String get bookingTravellersLabel => 'المسافرون';

  @override
  String get bookingBackHome => 'الرجوع للرئيسية';

  @override
  String get flightSearchSubtitle => 'طيران';

  @override
  String get tripTypeOneWay => 'ذهاب فقط';

  @override
  String get tripTypeMultiCity => 'رحلة متعددة المدن';

  @override
  String get flightAddLeg => 'أضف رحلة أخرى';

  @override
  String get flightRemoveLeg => 'احذف الرحلة';

  @override
  String flightLegLabel(int n) {
    return 'الرحلة $n';
  }

  @override
  String get flightLegsIncomplete => 'أكمل بيانات كل رحلة قبل البحث';

  @override
  String get flightLegsMax => 'الرحلة متعددة المدن 최대 6 رحلات';

  @override
  String get tripTypeRoundTrip => 'ذهاب وعودة';

  @override
  String get fieldFrom => 'من';

  @override
  String get fieldTo => 'إلى';

  @override
  String get fieldDeparture => 'المغادرة';

  @override
  String get fieldReturn => 'العودة';

  @override
  String get selectAirport => 'اختر المطار';

  @override
  String get selectAction => 'اختر';

  @override
  String get pickDateHint => 'اختر التاريخ';

  @override
  String get swapRoute => 'تبديل نقطة الانطلاق والوصول';

  @override
  String get cabinEconomy => 'اقتصادية';

  @override
  String get cabinPremiumEconomy => 'بريميوم';

  @override
  String get cabinBusiness => 'أعمال';

  @override
  String get cabinFirst => 'أولى';

  @override
  String get cabinLabel => 'الدرجة';

  @override
  String get directFlightsOnly => 'رحلات مباشرة فقط';

  @override
  String passengersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مسافر',
      many: '$count مسافرًا',
      few: '$count مسافرين',
      two: 'مسافران',
      one: 'مسافر واحد',
      zero: 'لا مسافرين',
    );
    return '$_temp0';
  }

  @override
  String get sortRecommended => 'المقترح';

  @override
  String get sortCheapest => 'الأرخص';

  @override
  String get sortFastest => 'الأسرع';

  @override
  String get sortLongest => 'الأطول';

  @override
  String get sortTopRated => 'الأعلى تقييماً';

  @override
  String get carTransmissionAutomatic => 'أوتوماتيك';

  @override
  String get carTransmissionManual => 'مانيوال';

  @override
  String get filtersAction => 'الفلاتر';

  @override
  String get filtersReset => 'إعادة تعيين';

  @override
  String get filtersApply => 'تطبيق الفلاتر';

  @override
  String get filterPriceRange => 'نطاق السعر';

  @override
  String get filterHotelClass => 'تصنيف الفندق';

  @override
  String get filterGuestScore => 'تقييم النزلاء';

  @override
  String get filterStops => 'الوقفات';

  @override
  String get filterDirect => 'مباشر';

  @override
  String get filterDirectOnly => 'مباشر فقط';

  @override
  String get filterAny => 'أي';

  @override
  String get filterAirlines => 'شركات الطيران';

  @override
  String get flightIdleTitle => 'دوّر على رحلتك';

  @override
  String get flightIdleBody => 'قارن الأسعار بين شركات الطيران لرحلتك القادمة';

  @override
  String get flightEmptyTitle => 'مفيش رحلات';

  @override
  String get flightEmptyBody => 'جرّب تواريخ تانية أو مطارات قريبة';

  @override
  String get searchFilteredEmptyTitle => 'مفيش نتائج للفلاتر';

  @override
  String searchBudgetCap(Object amount, Object currency) {
    return 'حتى $amount $currency';
  }

  @override
  String searchBudgetNoCurrency(Object amount) {
    return 'الميزانية $amount بدون عملة — لم تُطبَّق';
  }

  @override
  String get searchBudgetRemove => 'إزالة فلتر الميزانية';

  @override
  String get searchBudgetApply => 'تطبيق فلتر الميزانية';

  @override
  String searchBudgetNotApplicable(Object currency) {
    return 'الميزانية غير مطبَّقة — الأسعار المعروضة بـ $currency';
  }

  @override
  String get searchFilteredEmptyBody => 'جرّب توسّع نطاق السعر أو شيل الفلاتر';

  @override
  String get searchErrorTitle => 'خطأ في الاتصال';

  @override
  String get searchErrorBody => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get pickerFromTitle => 'من فين؟';

  @override
  String get pickerToTitle => 'رايح فين؟';

  @override
  String get pickerSearchHint => 'ابحث…';

  @override
  String get pickerNoMatches => 'مفيش نتائج';

  @override
  String get flightRouteRequired => 'اختر نقطة الانطلاق والوصول الأول.';

  @override
  String get hotelDestination => 'الوجهة';

  @override
  String get hotelIdleTitle => 'دوّر على إقامتك';

  @override
  String get hotelIdleBody =>
      'أدخل وجهتك وتواريخ الإقامة لاستعراض الفنادق المتاحة ومقارنة أسعارها وتقييماتها.';

  @override
  String get hotelEmptyTitle => 'لا توجد إقامات';

  @override
  String get hotelEmptyBody => 'جرّب وجهة تانية أو تواريخ تانية';

  @override
  String get hotelDestinationRequired => 'اكتب الوجهة الأول.';

  @override
  String get hotelSortTopRated => 'الأعلى تقييمًا';

  @override
  String get hotelRatingAll => 'الكل';

  @override
  String get hotelLoading => 'جارٍ تحميل الفندق';

  @override
  String get hotelFreeCancellation => 'إلغاء مجاني';

  @override
  String hotelNightsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ليلة',
      many: '$count ليلة',
      few: '$count ليالٍ',
      two: 'ليلتان',
      one: 'ليلة واحدة',
    );
    return '$_temp0';
  }

  @override
  String hotelGuestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ضيف',
      many: '$count ضيفًا',
      few: '$count ضيوف',
      two: 'ضيفان',
      one: 'ضيف واحد',
    );
    return '$_temp0';
  }

  @override
  String hotelRoomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count غرفة',
      many: '$count غرفة',
      few: '$count غرف',
      two: 'غرفتان',
      one: 'غرفة واحدة',
    );
    return '$_temp0';
  }

  @override
  String hotelRoomNumber(int n) {
    return 'غرفة $n';
  }

  @override
  String hotelChildrenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طفل',
      many: '$count طفلاً',
      few: '$count أطفال',
      two: 'طفلان',
      one: 'طفل واحد',
      zero: 'لا أطفال',
    );
    return '$_temp0';
  }

  @override
  String get addRoom => 'أضف غرفة';

  @override
  String cityStaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إقامة',
      one: 'إقامة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get discoverTitle => 'استكشف';

  @override
  String get discoverMore => 'اكتشف المزيد';

  @override
  String get exploreCitySearch => 'ابحث عن مدينة أو دولة';

  @override
  String get exploreFilterAll => 'الكل';

  @override
  String get exploreFilterYouth => 'شبابي';

  @override
  String get exploreFilterFamilies => 'عائلات';

  @override
  String get exploreFilterHoneymoon => 'شهر عسل';

  @override
  String get exploreFilterBeach => 'شاطئ';

  @override
  String get exploreFilterNature => 'طبيعة';

  @override
  String get exploreFilterCity => 'مدن';

  @override
  String get exploreFilterShopping => 'تسوق';

  @override
  String get exploreFilterSnow => 'ثلوج';

  @override
  String get exploreNoCities => 'لا توجد مدن للاستكشاف حاليًا';

  @override
  String get exploreNoCitiesBody => 'ستظهر هنا المدن المنشورة في قسم اكتشف.';

  @override
  String get exploreNoMatchingCities => 'لا توجد وجهات مطابقة';

  @override
  String get exploreNoMatchingCitiesBody =>
      'جرّب بحثًا آخر أو امسح الفلاتر المحددة.';

  @override
  String get exploreCitiesErrorTitle => 'تعذّر تحميل الوجهات';

  @override
  String get exploreCitiesErrorBody => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String hotelResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إقامة',
      many: '$count إقامة',
      few: '$count إقامات',
      two: 'إقامتان',
      one: 'إقامة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get editSearch => 'تعديل البحث';

  @override
  String hotelStarClass(Object count) {
    return 'فنادق $count نجوم';
  }

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String hotelRatingSemantics(Object rating, Object count) {
    return '$rating نجوم، $count مراجعة';
  }

  @override
  String get unitNight => 'ليلة';

  @override
  String get unitDay => 'يوم';

  @override
  String get unitPerson => 'شخص';

  @override
  String get cardTotalLabel => 'الإجمالي';

  @override
  String get cardFromLabel => 'من';

  @override
  String cardSaveLabel(Object amount) {
    return 'وفّر $amount';
  }

  @override
  String dealDiscountLabel(Object percent) {
    return 'خصم $percent٪';
  }

  @override
  String get cardTaxesIncludedLabel => 'شامل الضرائب';

  @override
  String get cardTaxesExtraLabel => 'ضرائب إضافية';

  @override
  String cardPerUnitSemantics(Object unit, Object amount, Object currency) {
    return '$amount $currency لكل $unit';
  }

  @override
  String cardPerUnitLabel(Object unit) {
    return 'لكل $unit';
  }

  @override
  String cardTotalSemantics(Object amount, Object currency) {
    return 'الإجمالي $amount $currency';
  }

  @override
  String get offerAbout => 'عن العرض';

  @override
  String get offerAmenities => 'المرافق';

  @override
  String get offerAircraft => 'الطائرة';

  @override
  String get offerBaggage => 'الأمتعة';

  @override
  String get offerBoard => 'الوجبات';

  @override
  String get offerCabin => 'الدرجة';

  @override
  String get offerCancellation => 'سياسة الإلغاء';

  @override
  String get offerCarType => 'النوع';

  @override
  String get offerCheckIn => 'تسجيل الدخول';

  @override
  String get offerCheckOut => 'تسجيل الخروج';

  @override
  String get offerDestination => 'الوجهة';

  @override
  String get offerDuration => 'المدة';

  @override
  String get offerFare => 'نوع التذكرة';

  @override
  String get offerFeatures => 'المزايا';

  @override
  String get offerInclusions => 'المشمولات';

  @override
  String get offerMileage => 'الكيلومترات';

  @override
  String get offerNonRefundableRate => 'سعر غير قابل للاسترداد';

  @override
  String get offerPickup => 'الاستلام';

  @override
  String get offerDropOff => 'التسليم';

  @override
  String get offerPrice => 'السعر';

  @override
  String get offerPriceNote =>
      'هذا إجمالي المزوّد نفسه، ولا نضيف عليه أي مبلغ.';

  @override
  String get offerProvider => 'المزوّد';

  @override
  String get offerRating => 'التقييم';

  @override
  String get offerRefundable => 'قابل للاسترداد';

  @override
  String get offerRefundableRate => 'سعر قابل للاسترداد';

  @override
  String get offerRefundableYes => 'نعم';

  @override
  String get offerRevalidated => 'يُعاد تأكيده عند الحجز';

  @override
  String get offerRoom => 'الغرفة';

  @override
  String get offerChooseRoom => 'اختر غرفة';

  @override
  String get offerChooseFare => 'اختر نوع التذكرة';

  @override
  String offerFareOption(int number) {
    return 'التذكرة $number';
  }

  @override
  String offerFareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سعر',
      many: '$count سعرًا',
      few: '$count أسعار',
      two: 'سعران',
      one: 'سعر واحد',
    );
    return '$_temp0';
  }

  @override
  String get offerBaggageCabin => 'حقيبة يد';

  @override
  String get offerBaggageChecked => 'حقيبة مسجّلة';

  @override
  String get offerBaggageEquipment => 'معدات رياضية';

  @override
  String offerBaggageCabinCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حقيبة يد',
      many: '$count حقيبة يد',
      few: '$count حقائب يد',
      two: 'حقيبتا يد',
      one: 'حقيبة يد واحدة',
    );
    return '$_temp0';
  }

  @override
  String offerBaggageCheckedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حقيبة مسجّلة',
      many: '$count حقيبة مسجّلة',
      few: '$count حقائب مسجّلة',
      two: 'حقيبتان مسجّلتان',
      one: 'حقيبة مسجّلة واحدة',
    );
    return '$_temp0';
  }

  @override
  String offerBaggageWeight(String allowance, String weight) {
    return '$allowance ($weight كجم)';
  }

  @override
  String get offerConditionsUnknown => 'شروط التذكرة عند الحجز';

  @override
  String get offerNotChangeable => 'غير قابلة للتغيير';

  @override
  String get offerChanges => 'التغييرات';

  @override
  String get offerChangeable => 'قابلة للتغيير';

  @override
  String offerChangeableWithFee(String fee) {
    return 'قابلة للتغيير · رسوم $fee';
  }

  @override
  String get offerChangeableFeeOnRequest => 'قابلة للتغيير · الرسوم عند الطلب';

  @override
  String offerRefundableWithFee(String fee) {
    return 'قابلة للاسترداد · رسوم $fee';
  }

  @override
  String get offerRefundableFeeOnRequest =>
      'قابلة للاسترداد · الرسوم عند الطلب';

  @override
  String get offerRestrictions => 'القيود';

  @override
  String offerOperatedBy(String carrier) {
    return 'تشغلها $carrier';
  }

  @override
  String get offerFreeCancellation => 'إلغاء مجاني';

  @override
  String get offerNonRefundable => 'غير قابل للاسترداد';

  @override
  String get offerCancellationUnknown => 'شروط الإلغاء عند الحجز';

  @override
  String get offerPerStay => 'لكل إقامة';

  @override
  String get offerSeats => 'المقاعد';

  @override
  String get offerStars => 'النجوم';

  @override
  String get offerTaxesFees => 'الضرائب والرسوم';

  @override
  String get offerTotalFromProvider => 'الإجمالي (من المزوّد)';

  @override
  String get offerTransmission => 'ناقل الحركة';

  @override
  String get offerBadgeCheapest => 'الأرخص';

  @override
  String get offerBadgeFastest => 'الأسرع';

  @override
  String get offerBadgeBestValue => 'أفضل قيمة';

  @override
  String get offerWarningSelfTransfer => 'ترانزيت ذاتي';

  @override
  String get offerWarningAirportChange => 'تغيير مطار';

  @override
  String get offerWarningRiskyConnection => 'ترانزيت ضيق';

  @override
  String get offerWarningOvernight => 'رحلة ليلية';

  @override
  String get offerWarningLongLayover => 'انتظار طويل';

  @override
  String get offerLoadingFlight => 'جارٍ تحميل الرحلة';

  @override
  String get offerSaved => 'محفوظة';

  @override
  String get offerTaxesIncluded => '(مضمنة في السعر)';

  @override
  String offerReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة',
      many: '$count مراجعة',
      few: '$count مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get offerPerNightStated => 'سعر المزوّد المعلن لليلة';

  @override
  String offerPerNightDerived(Object nights) {
    return 'إجمالي المزوّد ÷ $nights';
  }

  @override
  String get offerCheckAvailability => 'تحقق من التوفر';

  @override
  String offerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String offerStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وقفة',
      many: '$count وقفة',
      few: '$count وقفات',
      two: 'وقفتان',
      one: 'وقفة واحدة',
      zero: 'بدون وقفات',
    );
    return '$_temp0';
  }

  @override
  String offerStopsWithAirport(Object airport) {
    return 'وقفة واحدة ($airport)';
  }

  @override
  String offerLayover(Object duration) {
    return 'انتظار $duration';
  }

  @override
  String offerSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقعد فقط',
      many: '$count مقعدًا فقط',
      few: '$count مقاعد فقط',
      two: 'مقعدان فقط',
      one: 'مقعد واحد فقط',
    );
    return '$_temp0';
  }

  @override
  String offerCardTotal(Object amount) {
    return 'الإجمالي $amount';
  }

  @override
  String offerFreeCancellationUntil(Object date) {
    return 'إلغاء مجاني حتى $date';
  }

  @override
  String offerCancellationFeeNote(Object fee) {
    return 'رسوم الإلغاء بعد ذلك: $fee';
  }

  @override
  String offerSemanticsFlightRoute(Object origin, Object destination) {
    return 'رحلة من $origin إلى $destination';
  }

  @override
  String offerSemanticsFlightNumber(Object number) {
    return 'رحلة $number';
  }

  @override
  String offerSemanticsDeparts(Object time) {
    return 'المغادرة $time';
  }

  @override
  String offerSemanticsArrives(Object time) {
    return 'الوصول $time';
  }

  @override
  String offerSemanticsDuration(Object duration) {
    return 'المدة $duration';
  }

  @override
  String offerSemanticsPrice(Object amount) {
    return 'السعر $amount';
  }

  @override
  String offerSemanticsTotal(Object amount) {
    return 'الإجمالي $amount';
  }

  @override
  String get locationPromptTitle => 'فعّل موقعك لاقتراح مطار الإقلاع الصح';

  @override
  String get locationPromptBody =>
      'بنقرأ بلدك مرة واحدة لاقتراح مطار إقلاع. موقعك الدقيق مش بيتخزّن في التطبيق.';

  @override
  String get locationPromptAllow => 'تفعيل الموقع';

  @override
  String get locationPromptNotNow => 'مش دلوقتي';

  @override
  String get locationPromptBlockedTitle => 'صلاحية الموقع مقفولة';

  @override
  String get locationPromptBlockedBody =>
      'اسمح بالموقع لتوكي جو من إعدادات النظام عشان نحدد مدينتك ونعرض الإقامات القريبة منك.';

  @override
  String get locationPromptOpenSettings => 'فتح الإعدادات';

  @override
  String get locationPromptServiceOffTitle => 'خدمة الموقع مقفولة';

  @override
  String get locationPromptServiceOffBody =>
      'فعّل خدمة الموقع عشان نحدد مدينتك ونعرض الإقامات القريبة منك.';

  @override
  String get locationPromptLocationSettings => 'إعدادات الموقع';

  @override
  String get locationChooseCountry => 'اختار بلدك يدويًا';

  @override
  String get locationCountrySaveFailed => 'تعذر حفظ البلد. حاول مرة أخرى.';

  @override
  String get settingsCountry => 'البلد';

  @override
  String get editProfile => 'تعديل البروفايل';

  @override
  String get editProfileSubtitle => 'تعديل الملف الشخصي';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get middleName => 'الاسم الأوسط';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get gender => 'الجنس';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get genderOther => 'آخر';

  @override
  String get genderPreferNotToSay => 'أفضل عدم الإفصاح';

  @override
  String get nationality => 'الجنسية';

  @override
  String get avatarUrl => 'رابط الصورة';

  @override
  String get save => 'حفظ';

  @override
  String get profileSaved => 'تم حفظ البروفايل';

  @override
  String get settingsCountryNotSet => 'اختار البلد';

  @override
  String get homeCityExploreStays => 'استكشف الإقامات';

  @override
  String get homeCityAbout => 'عن المدينة';

  @override
  String homeCityOverviewFallback(Object city) {
    return 'لاقي إقامتك في $city واستكشف كل اللي المدينة بتقدمه.';
  }

  @override
  String get homeCityNotFoundTitle => 'المدينة مش موجودة';

  @override
  String get homeCityNotFoundBody => 'ارجع لاكتشاف واختار مدينة.';

  @override
  String homeCityPhotoCredit(Object credit) {
    return 'الصورة: $credit';
  }

  @override
  String hotelDistanceFromCenter(Object distance) {
    return '$distance كم من السنتر';
  }

  @override
  String get hotelOpenLocationInMaps => 'افتح الموقع في الخرائط';

  @override
  String destinationCityName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'abu_dhabi': 'أبو ظبي',
      'alexandria': 'الإسكندرية',
      'amsterdam': 'أمستردام',
      'antalya': 'أنطاليا',
      'aswan': 'أسوان',
      'athens': 'أثينا',
      'bali': 'بالي',
      'bangkok': 'بانكوك',
      'barcelona': 'برشلونة',
      'beirut': 'بيروت',
      'berlin': 'برلين',
      'cairo': 'القاهرة',
      'cancun': 'كانكون',
      'cape_town': 'كيب تاون',
      'casablanca': 'الدار البيضاء',
      'dahab': 'دهب',
      'doha': 'الدوحة',
      'dubai': 'دبي',
      'gudauri': 'جوداوري',
      'hong_kong': 'هونغ كونغ',
      'hurghada': 'الغردقة',
      'innsbruck': 'إنسبروك',
      'istanbul': 'إسطنبول',
      'jeddah': 'جدة',
      'kuala_lumpur': 'كوالالمبور',
      'kuwait_city': 'الكويت',
      'lisbon': 'لشبونة',
      'london': 'لندن',
      'luxor': 'الأقصر',
      'madrid': 'مدريد',
      'maldives': 'المالديف',
      'marrakech': 'مراكش',
      'marsa_alam': 'مرسى علم',
      'miami': 'ميامي',
      'milan': 'ميلان',
      'munich': 'ميونخ',
      'muscat': 'مسقط',
      'new_york': 'نيويورك',
      'nice': 'نيس',
      'nuweiba': 'نويبع',
      'oslo': 'أوسلو',
      'paris': 'باريس',
      'prague': 'براغ',
      'rio_de_janeiro': 'ريو دي جانيرو',
      'riyadh': 'الرياض',
      'rome': 'روما',
      'rovaniemi': 'رو�انييمي',
      'santorini': 'سانتوريني',
      'shahdag': 'شاهداغ',
      'sharm_el_sheikh': 'شرم الشيخ',
      'singapore': 'سنغافورة',
      'sydney': 'سيدني',
      'tokyo': 'طوكيو',
      'venice': 'البندقية',
      'vienna': 'فيينا',
      'amman': 'عمّان',
      'fez': 'فاس',
      'tunis': 'تونس',
      'goreme': 'غوريم',
      'petra': 'البتراء',
      'lyon': 'ليون',
      'florence': 'فلورنسا',
      'naples': 'نابولي',
      'seville': 'إشبيلية',
      'porto': 'بورتو',
      'edinburgh': 'إدنبرة',
      'zurich': 'زيورخ',
      'reykjavik': 'ريكيافيك',
      'stockholm': 'ستوكهولم',
      'copenhagen': 'كوبنهاغن',
      'helsinki': 'هلسنكي',
      'budapest': 'بودابست',
      'kyoto': 'كيوتو',
      'osaka': 'أوساكا',
      'seoul': 'سول',
      'denpasar': 'دينباسار',
      'jakarta': 'جاكرتا',
      'shanghai': 'شنغهاي',
      'beijing': 'بكين',
      'agra': 'أغرا',
      'new_delhi': 'نيودلهي',
      'male': 'مالِه',
      'colombo': 'كولومبو',
      'kathmandu': 'كاتماندو',
      'los_angeles': 'لوس أنجلوس',
      'san_francisco': 'سان فرانسيسكو',
      'las_vegas': 'لاس فيغاس',
      'honolulu': 'هونولولو',
      'mexico_city': 'مكسيكو سيتي',
      'havana': 'هافانا',
      'panama_city': 'مدينة بنما',
      's_o_paulo': 'ساو باولو',
      'buenos_aires': 'بوينس آيرس',
      'lima': 'ليما',
      'cusco': 'كوسكو',
      'cartagena': 'قرطاجنة',
      'santiago': 'سانتياغو',
      'johannesburg': 'جوهانسبرغ',
      'nairobi': 'نيروبي',
      'zanzibar_city': 'مدينة زنجبار',
      'port_louis': 'بورت لويس',
      'melbourne': 'ملبورن',
      'brisbane': 'برزبين',
      'queenstown': 'كوينزتاون',
      'auckland': 'أوكلاند',
      'suva': 'سوفا',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String destinationRegionName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'australia': 'أستراليا',
      'austria': 'النمسا',
      'brazil': 'البرازيل',
      'czechia': 'التشيك',
      'egypt': 'مصر',
      'finland': 'فنلندا',
      'france': 'فرنسا',
      'georgia': 'جورجيا',
      'germany': 'ألمانيا',
      'greece': 'اليونان',
      'hong_kong': 'هونغ كونغ',
      'indonesia': 'إندونيسيا',
      'italy': 'إيطاليا',
      'japan': 'اليابان',
      'jordan': 'الأردن',
      'kuwait': 'الكويت',
      'maldives': 'المالديف',
      'malaysia': 'ماليزيا',
      'mexico': 'المكسيك',
      'morocco': 'المغرب',
      'netherlands': 'هولندا',
      'norway': 'النرويج',
      'oman': 'عُمان',
      'portugal': 'البرتغال',
      'qatar': 'قطر',
      'saudi_arabia': 'السعودية',
      'singapore': 'سنغافورة',
      'south_africa': 'جنوب أفريقيا',
      'spain': 'إسبانيا',
      'thailand': 'تايلاند',
      'turkey': 'تركيا',
      'united_arab_emirates': 'الإمارات العربية المتحدة',
      'united_kingdom': 'المملكة المتحدة',
      'united_states': 'الولايات المتحدة',
      'middle_east_north_africa': 'الشرق الأوسط وشمال أفريقيا',
      'europe': 'أوروبا',
      'asia': 'آسيا',
      'north_america': 'أمريكا الشمالية',
      'south_america': 'أمريكا الجنوبية',
      'sub_saharan_africa': 'أفريقيا جنوب الصحراء',
      'oceania': 'أوقيانوسيا',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String get staysSubtitle => 'إقامات';

  @override
  String get offerAirline => 'شركة الطيران';

  @override
  String get offerFlightNumber => 'رقم الرحلة';

  @override
  String get offerDeparture => 'المغادرة';

  @override
  String get offerArrival => 'الوصول';

  @override
  String get offerStops => 'المحطات';

  @override
  String get offerLayoverLabel => 'التوقف';

  @override
  String get flightCardShowDetails => 'تفاصيل الرحلة';

  @override
  String get flightCardHideDetails => 'إخفاء التفاصيل';

  @override
  String get flightCardViewOffer => 'عرض العرض والحجز';

  @override
  String get homeNearbyLocationTitle => 'فعّل الموقع لرؤية الإقامات القريبة';

  @override
  String get homeNearbyLocationBody =>
      'بنستخدم منطقتك ندور على فنادق قريبة منك فعلًا. موقعك الدقيق لا يتم تخزينه أبدًا.';

  @override
  String get homeNearbyEmptyTitle => 'لا توجد إقامات قريبة الآن';

  @override
  String get homeNearbyEmptyBody => 'حاول تاني بعد قوي أو اختر منطقة مختلفة.';

  @override
  String get homeNearbyErrorTitle => 'تعذر التحميل';

  @override
  String get homeNearbyErrorBody => 'يرجى التحقق من اتصالك بالإنترنت.';

  @override
  String get homeNearbyPromotionalNote =>
      'سعر ترويجي لليلة الواحدة خلال الـ 7 ليالي الجاية. السعر الفعلي يظهر بعد ما تختار التواريخ.';

  @override
  String homeNearbyRadius(String radius) {
    return 'نطاق البحث $radius كم';
  }

  @override
  String nearbyHotelDistanceFromYou(String distance) {
    return '$distance كم منك';
  }

  @override
  String nearbyHotelReviews(String count) {
    return '$count تقييم';
  }

  @override
  String get nearbyHotelSelectDates => 'اختر التواريخ';

  @override
  String get nearbyHotelCheckIn => 'تسجيل الوصول';

  @override
  String get nearbyHotelCheckOut => 'تسجيل المغادرة';

  @override
  String get nearbyHotelAdults => 'بالغين';

  @override
  String get nearbyHotelRooms => 'غرف';

  @override
  String get nearbyHotelSearchAvailability => 'تحقق من التوفر';

  @override
  String get nearbyHotelLiveResults => 'أسعار فعلية لتواريخك';

  @override
  String get nearbyHotelNoLiveOffer =>
      'لا يوجد عرض فعلي لهذا الفندق في التواريخ المحددة.';

  @override
  String get nearbyHotelPromotionalCaption =>
      'سعر ترويجي للاكتشاف (مش عرض حجز فعلي)';

  @override
  String get settingsCitySelection => 'اختيار المدينة';

  @override
  String get settingsCityNotSet => 'اختار مدينة';

  @override
  String get settingsCityLoading => 'بيتم التحميل…';

  @override
  String get settingsCityUnavailable => 'غير متاح';

  @override
  String get cityPickerTitle => 'اختار مدينتك';

  @override
  String get cityPickerSearch => 'ابحث عن مدينة أو بلد';

  @override
  String get cityPickerLoading => 'بيتم تحميل المدن…';

  @override
  String get cityPickerUnavailableTitle => 'المدن غير متاحة';

  @override
  String get cityPickerUnavailableBody => 'اتأكد من اتصالك وحاول تاني.';

  @override
  String get cityPickerRetry => 'حاول تاني';

  @override
  String get cityPickerEmptyTitle => 'مفيش مدن';

  @override
  String get cityPickerEmptyBody => 'جرّب بحث تاني.';

  @override
  String get cityPickerCurrent => 'الاختيار الحالي';

  @override
  String get locationCardTitle =>
      'فعّل الموقع لاكتشاف الفنادق والإقامات القريبة منك';

  @override
  String get locationCardBody =>
      'بنستخدم منطقتك نعرض لك إقامات حواليك. موقعك الدقيق لا يتم تخزينه أبدًا.';

  @override
  String get locationCardEnable => 'فعّل الموقع';

  @override
  String get locationCardNotNow => 'مش دلوقتي';

  @override
  String get locationCardOpenSettings => 'افتح الإعدادات';

  @override
  String get locationCardServicesOff => 'فعّل خدمات الموقع من إعدادات الجهاز.';
}
