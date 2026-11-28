# تقرير Phase A — إغلاق F12 وتوحيد قواعد البيانات الحية

**التاريخ:** 2026-11-28 (آخر تحديث: الجولة الثانية — إزالة الافتراضات المُختلقة من كل المسارات)
**المرجع:** `C:\Users\mnour\.opencode\plan\toki-go-implementation-plan-2026-11-27.md` (القسم 2 / Phase A)
**نوع التنفيذ:** كود + اختبارات وحدوية/Contract فقط. لا بحث حي، لا Sandbox، لا Production، لا دفع أو حجز.

---

## 1. اسم المرحلة ونطاقها

بنود الخطة الخمسة (سطور 151–156):

1. إزالة القيم المُختلقة من `hotel_repository_impl.dart`: لا `USD`، لا `Nuitee`، لا `DateTime.now()`.
2. البيانات الناقصة تبقى `unknown` أو يُسقط العرض (قرار ثابت 13/14).
3. استكمال F7: عملة طلب Nuitee صريحة عبر `NUITEE_CURRENCY` بدل fallback صامت، منفصلة عن عملة العرض (MarketContext).
4. توحيد/توثيق TTL: 15 دقيقة في كاش الجهاز مقابل 45 ثانية في كاش البحث الحي بالباكند.
5. اختبار على **مسار البحث نفسه** (Controller → Repository → استجابة وهمية)، لا على `mapOffer` فقط.

**الجولة الثانية (داخل نطاق Phase A نفسه) استكملت ثلاثة نقاط وُجدت أثناء المراجعة:**

- `NUITEE_CURRENCY` لم يكن موجوداً في `backend/.env.example` — أي أن «التهيئة الصريحة» لم تكن قابلة للاكتشاف من القالب.
- اختلاف قواعد التحقق بين مسار البحث الحي ومسار الكاش المشترك `mapOffer`.
- بقايا اختلاق من نفس النوع خارج الملف الذي ذكرته الخطة: `customer_price`، `promotional_stay`، سجل الحجز، تنسيق السعر على البطاقات، تسليمات الحجز في Home/AI/Offer-details، و`CarRepositoryImpl.getById`.

---

## 2. Git قبل/بعد

| | القيمة |
|---|---|
| Branch | `Main` |
| HEAD قبل | `72d6d3acc569589d7ef9dbbc91d08b5d587cff07` |
| Upstream | `origin/Main` |
| HEAD بعد | `72d6d3acc569589d7ef9dbbc91d08b5d587cff07` (بدون commit) |
| staged | 0 |
| معدّلة | **18 ملف** |
| جديدة | **6 ملفات** |
| حجم التغيير | 220 إضافة / 80 حذف |
| `git diff --check` | نظيف (تحذير CRLF فقط) |

## 3. baseline

الشجرة كانت **نظيفة تماماً** عند بداية المرحلة (`## Main...origin/Main`، 0 staged، 0 untracked، 0 deleted). كل ما هو مذكور أدناه ناتج عن هذه المرحلة فقط.

## 4. العيوب المؤكدة

1. **F12 (Client):** `_offerFromMap` كان يملأ `checkIn` بـ`DateTime.now()` و`checkOut` بـ`now + 2 days`، ويضيف `providerId: 'nuitee'` و`providerName: 'Nuitee'` و`currency: 'USD'` و`price: 0` عند غياب البيانات — مخالف للقرارين الثابتين 13/14.
2. **F7 (Backend):** مُنشئ `NuiteeService` كان يرجع إلى `USD` بصمت عند غياب/فساد `NUITEE_CURRENCY`، والمفتاح نفسه غير موجود في `.env.example`.
3. **TTL:** فرق 15 دقيقة (Flutter) مقابل 45 ثانية (الباكند) كان غير موثّق، فبدا كتناقض بدل كونه قرار طبقتين مختلفتين.
4. **انحراف مسارين:** `mapOffer` (الكاش/الطيران/السيارات) كان يقبل صفاً فندقياً بلا عملة ويعيده بعملة `''` وسعر `0`، بينما البحث الحي يُسقطه — نفس الـpayload ونتيجتان مختلفتان.
5. **بقايا اختلاق:** `CustomerPrice.fromJson` (`USD`/`EGP`/`0`)، `PromotionalStay` (`'nuitee'`/`'USD'`)، سجل الحجز و`priceBreakdown` (`'USD'`)، `formatCardPrice` (يطبع `USD` عند غياب العملة)، تسليمات الحجز في `home_page`/`ai_chat_page`/`offer_details_page`/`offer_details_summary`، و`CarRepositoryImpl.getById` (عرض سيارة وهمي بالكامل).

## 5. الإصلاحات والسبب الجذري

| العيب | الإصلاح | السبب الجذري |
|---|---|---|
| F12 | فحص الهوية والسعر والعملة قبل بناء `HotelOffer`؛ العرض الناقص يُسقط؛ التواريخ عبر `DateTime.tryParse` وتبقى `null` عند الغياب | افتراض أن حقول النموذج `required` تعني تعبئتها بقيم افتراضية |
| F7 | `resolveNuiteeSettlementCurrency()`: `NUITEE_CURRENCY` هو المصدر الصريح، والـ`USD` يبقى اتفاقية طلب **مع تحذير**، والمفتاح أُضيف إلى `.env.example` مع شرح أنه عملة طلب لا عملة عرض | fallback مدمج في المُنشئ بلا سجل ولا تمييز بين «مُهيّأ» و«مُفترض»، ومفتاح غير مكتشف |
| TTL | تعليق صريح في الملفين يربط 15 دقيقة بكاش العرض على الجهاز و45 ثانية بكاش البحث الحي، ويؤكد أن الحجز يعيد التحقق دائماً | غياب التوثيق، لا خطأ في القيم |
| انحراف المسارين | دالة واحدة `hasCompleteProviderFacts()` في `lib/core/mappers/provider_facts.dart` يستخدمها البحث الحي و`_mapOffer` معاً | القاعدة كانت مكتوبة في مسار واحد فقط |
| بقايا الاختلاق | إسقاط/`null`/سلسلة فارغة بدل `USD`/`EGP`/`nuitee`/`0`؛ الحجز لا يُسلَّم بلا سعر وعملة؛ و`getById` غير المنفَّذ يفشل صراحةً | نفس سبب F12 لكن في مواضع لم يشملها الملف الأصلي |

> لم يتغيّر أي سلوك طلب حي: عملة طلب Nuitee عند غياب التهيئة ما زالت `USD` (اتفاقية المزوّد القديمة)، لكنها الآن معلَنة ومسجَّلة وموثّقة في القالب.

## 6. الملفات المعدّلة / الجديدة

**معدّلة (18):**

| الملف | ± |
|---|---|
| `backend/.env.example` | +6 / −0 |
| `backend/src/modules/nuitee/nuitee.service.ts` | +14 / −5 |
| `backend/src/modules/providers/hotel-search-key.ts` | +10 / −1 |
| `lib/core/domain/models/offers/customer_price.dart` | +45 / −14 |
| `lib/core/mappers/offer_mapper_fixed.dart` | +16 / −1 |
| `lib/core/repositories/booking_repository_impl.dart` | +6 / −3 |
| `lib/core/repositories/impl/car_repository_impl.dart` | +7 / −14 |
| `lib/core/repositories/impl/hotel_repository_impl.dart` | +42 / −12 |
| `lib/core/storage/offline_cache_serializers.dart` | +9 / −1 |
| `lib/core/widgets/cards/card_price.dart` | +5 / −2 |
| `lib/features/ai/presentation/pages/ai_chat_page.dart` | +13 / −2 |
| `lib/features/booking/presentation/pages/booking_confirmation_page.dart` | +3 / −1 |
| `lib/features/home/domain/promotional_stay.dart` | +4 / −2 |
| `lib/features/home/presentation/pages/home_page.dart` | +12 / −2 |
| `lib/features/search/presentation/pages/booking_review_page.dart` | +3 / −1 |
| `lib/features/search/presentation/pages/offer_details_page.dart` | +13 / −14 |
| `lib/features/search/presentation/widgets/offer_details/offer_details_summary.dart` | +5 / −1 |
| `test/hotel_offer_phase2c_test.dart` | +7 / −4 |

**جديدة (6):**

- `backend/src/modules/nuitee/settlement-currency.ts` — resolver عملة التسوية.
- `backend/test/nuitee.settlement-currency.spec.ts` — 3 اختبارات Contract.
- `lib/core/mappers/provider_facts.dart` — القاعدة المشتركة لهوية/سعر/عملة المزوّد.
- `test/hotel_search_phase_a_contract_test.dart` — 8 اختبارات على مسار البحث الحي + الكاش + تنسيق السعر.
- `test/offer_handoff_honesty_test.dart` — 2 اختبارات على تسليمات الحجز و`getById`.
- هذا التقرير.

> **تصحيح:** النسخة الأولى من التقرير ذكرت في هذا القسم 4 ملفات معدّلة و3 جديدة، وفي القسم 3 «5 معدّلة + 2 جديدة». الأرقام الصحيحة هي المذكورة أعلاه.

## 7. migrations / قاعدة البيانات

- **لا توجد.** لم تُنفَّذ أي migration، ولم يُفتح `.env`، ولم يُقرأ أي secret، ولم يُجرَّ اتصال بقاعدة بيانات.

## 8–9. الاختبارات والنتائج (أرقام فعلية على الشجرة النهائية)

| الأمر | النتيجة | Exit code |
|---|---|---|
| `flutter test` (كامل) | **696 passed / 0 failed** | 0 |
| `flutter test test/hotel_search_phase_a_contract_test.dart` | 8/8 | 0 |
| `flutter test test/offer_handoff_honesty_test.dart` | 2/2 | 0 |
| `flutter test` للملفات المتأثرة (booking / home / offer details / phase A) | 84/84 | 0 |
| `flutter analyze` | **0 errors / 0 warnings**، 478 issue (كلها infos قديمة) | 1 (سلوك معروف في هذه الشجرة) |
| `dart format --output=none --set-exit-if-changed` على ملفات هذه المرحلة | 4 ملفات ترجع 1 — **drift قديم**: نسخة `HEAD` من نفس الملفات ترجع 1 أيضاً داخل الحزمة | 1 |
| `git diff --check` | نظيف (تحذير CRLF فقط) | 0 |
| `npx tsc --noEmit` (Backend) | نظيف | 0 |
| `npx jest test/nuitee.settlement-currency.spec.ts` | 3/3 | 0 |
| `npx jest --ci --runInBand` (Backend كامل) | 78 suite passed / 5 skipped؛ 893 passed / 115 skipped | 0 |

> اختبار الباكند الكامل شُغّل قبل تعديل **نص** رسالة التحذير في `nuitee.service.ts` فقط؛ لا اختبار يقيس نص الرسالة، و`tsc` + spec أُعيدا بعد التعديل.

## 10. Analyze

- `flutter analyze`: 478 issue كلها infos قديمة (`deprecated_member_use` وغيرها)، **0 errors و0 warnings** — نفس خط الأساس قبل المرحلة، بلا أي خطأ جديد.
- TypeScript: `tsc --noEmit` نظيف.

## 11. اختبارات Contract

- `nuitee.settlement-currency.spec.ts`: العملة المُهيّأة تُقرأ وتُطبَّع، الغياب/الفساد يُبلَّغ عنه صراحةً، وعملة العرض (EGP) لا تُستعار كعملة تسوية.
- `hotel_search_phase_a_contract_test.dart`: (أ) عرض بلا تواريخ يبقى `null`؛ (ب) عرض ناقص الهوية/السعر/العملة يُسقط؛ (ج) سعر `0` أو سالب أو غير رقمي يُسقط؛ (د) الـController لا ينشر عرضاً مختلقاً؛ (هـ) العرض الصالح يمرّ حرفياً؛ (و) **الكاش يطبّق نفس قاعدة الحي**؛ (ز) `CustomerPrice.tryParse` لا يختلق عملة؛ (ح) `formatCardPrice` لا يطبع كوداً مخترعاً.
- `offer_handoff_honesty_test.dart`: `CarRepositoryImpl.getById` يفشل بدل اختلاق عرض، و`offerDetailsSummaryOf` على vertical مجهول يعطي `currency: ''` بدل `USD`.
- `hotel_offer_phase2c_test.dart` (محدَّث): كان يثبت أن العملة الغائبة تبقى `''`؛ الآن يثبت أن الصف **يُسقط** — نفس النية مع القاعدة الجديدة.

## 12. Sandbox / Production

- **لم تُنفَّذ أي مكالمة Sandbox أو Production.** لا بحث حي، لا prebook/hold، لا حجز، لا دفع، لا مفتاح مزوّد، لا `.env`.
- كل ما سبق اختبارات وحدوية/Contract مع HTTP وهمي.

## 13. القيود والمتبقي (مقصود)

- `lib/core/geo/currency.dart:127` — `currencyForCountry(...) ?? 'USD'` سلوك سوق موثّق (بلد غير معروف → USD)، وليس اختلاق معلومة مزوّد.
- `lib/features/admin/presentation/widgets/admin_card_editor_sheet.dart:76` — قيمة ابتدائية لحقل إدخال في محرر الأدمن (`EGP`)، يعدّلها الأدمن قبل الحفظ.
- التحقق على جهاز فعلي/محاكي غير متاح من Windows؛ لم يُدَّع أي تحقق بصري.
- `quality-checks.yml` سيظل أحمر في خطوة `flutter analyze` بسبب الـ 478 issue القديمة (لا أخطاء جديدة من Phase A).
- الفحص الحي للبحث/الحجز يبقى موقوفاً على موافقة صريحة منفصلة.
- Phase B (تجميع عروض الفنادق) لم يبدأ.

## 14–15. الحفظ وعدم الدفع

- جميع ملفات baseline الأصلية محفوظة؛ لم يُحذف أي ملف أو مجلد.
- **لم يُعمل `git add` ولا commit ولا push** في هذه المرحلة. الشجرة تحوي التعديلات أعلاه فقط بانتظار قرار المالك.