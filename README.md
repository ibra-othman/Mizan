# ميزان — تطبيق Flutter (نسخة العرض)

## التصميم (Figma)
https://www.figma.com/design/5ugGaY3j45AnjnQr2CppsR/Mizan-%E2%80%93-17-Screens

مشروع Flutter كامل لواجهات **ميزان** الـ17، بنفس ألوان ومسافات وخطوط نسخة التصميم
(deep navy + كروت بيضاء + أخضر/أمبر هادي)، عربي RTL. التصميم الأساسي على 1440×900، ومعاه **تخطيط موبايل كامل** (عمود واحد)
بيتشتغل من 360px عرض من غير أي overflow ولا نص متقطّع.

## التشغيل

```bash
flutter pub get
flutter run -d chrome
```

النسخة اللي اتبنت واتظبطت عليها: **Flutter 3.50.2 / Dart 3.14.2**.

## الشاشات والتنقل

الشريط الجانبي فيه الست شاشات الأساسية، وتحته قائمة **كل الشاشات** (17 شاشة).
تقدر تفتح أي شاشة مباشرة من الرابط:

```
http://localhost:PORT/?s=0    # 0 = تسجيل الدخول … 16 = تحويل للادخار والاستثمار
```

| # | الشاشة | الملف |
|---|--------|-------|
| 0 | تسجيل الدخول | `lib/screens/s01_login.dart` |
| 1 | لوحة التحكم | `lib/screens/s02_dashboard.dart` |
| 2 | إضافة معاملة | `lib/screens/s03_add_transaction.dart` |
| 3 | خطة الميزانية | `lib/screens/s04_budget_plan.dart` |
| 4 | التقارير | `lib/screens/s05_reports.dart` |
| 5 | الاستثمار والادخار | `lib/screens/s06_investment.dart` |
| 6 | ميزانية الأسرة | `lib/screens/s07_family_budget.dart` |
| 7 | الإدخال بالصوت | `lib/screens/s08_voice_entry.dart` |
| 8 | محاكي «ماذا لو؟» | `lib/screens/s09_what_if.dart` |
| 9 | إدارة المشروع الصغير | `lib/screens/s10_small_business.dart` |
| 10 | المساعد والتقارير | `lib/screens/s11_assistant_reports.dart` |
| 11 | وضع واحد، حسابين منفصلين | `lib/screens/s12_two_accounts.dart` |
| 12 | الفواتير والالتزامات | `lib/screens/s13_bills.dart` |
| 13 | أهداف الادخار | `lib/screens/s14_goals.dart` |
| 14 | مشاركة ميزانية البيت | `lib/screens/s15_sharing.dart` |
| 15 | القفل والخصوصية | `lib/screens/s16_lock_privacy.dart` |
| 16 | تحويل للادخار والاستثمار | `lib/screens/s17_transfer.dart` |

## البنية

```
lib/
  main.dart            # MaterialApp + قائمة الشاشات + التنقل
  theme.dart           # ألوان ومسافات وخطوط المشروع (نفس توكنز التصميم)
  data.dart            # كل الأرقام الثابتة (demo data) في مكان واحد
  widgets/
    shell.dart         # الشريط الجانبي + التوب بار + الهيدر
    ui.dart            # كروت، أزرار، حقول، شرائح، مقاييس صغيرة…
    charts.dart        # دونات، رِنج، جيج، أعمدة
    calendar.dart      # تقويم الشهر بأسهم بتغيّر الشهر والأرقام فعليًا
    cards.dart         # صفوف التصنيف، قبل/بعد، بطاقات البدائل، موجة الصوت
  screens/             # ملف لكل شاشة
assets/fonts/          # Cairo (400/600/700/800) + Noto Kufi Arabic (400/500/700)
screenshots/
  desktop-1440x900/    # 17 صورة على مقاس الديسكتوب
  phone-360x800/       # 17 صورة على أصغر موبايل مدعوم
  phone-411x891/       # 17 صورة على موبايل أعرض شوية
```

## ملاحظات مهمة

- **الأرقام ثابتة (demo)**: مفيش API ولا قاعدة بيانات. كل الأرقام في `lib/data.dart`
  ومتسقة بين الشاشات (15,000 ميزانية / 8,600 مصروف / 6,400 متبقي / 23 يوم / 278 في اليوم).
- **تقويم الشهر** هو الجزء الوحيد التفاعلي فعليًا: أسهم الشهر بتعيد رسم الشبكة
  والإجماليات والمتوسط اليومي، وديسمبر 2026 بيطابق أرقام العرض بالظبط.
- **الأزرار والتنقل الداخلي**: واجهة عرض، مش منطق تطبيق كامل (مفيش حفظ فعلي).
- **الاستجابة**: تحت 1180px الشريط الجانبي بيبقى شريط أيقونات، وتحت 820px بيبقى Drawer،
  وتحت 700px كل شاشة بتتحول لتخطيط موبايل بعمود واحد (كروت فوق بعض، مقاييس عمودية،
  توب بار مختصر بالبراند بدل مربع البحث).
- **التحقق**: `flutter analyze` بيطلع **No issues found**، و`flutter build web --release` بينجح،
  واختبار `test/phone_layout_test.dart` بيرسم كل شاشة على 360×800 و411×891 و1440×900
  وبيفشل لو حصل overflow، وكمان بيبلّغ عن أي نص بيتقطع (ellipsis).

## اختبار التخطيط وإعادة توليد الصور

```bash
flutter test test/phone_layout_test.dart                    # لازم يعدّي: صفر overflow
flutter test test/phone_layout_test.dart --update-goldens    # يحدّث الصور في test/goldens/
```

الاختبار بيحمّل خطوط Cairo/Kufi من `assets/fonts` عشان العربي يترسم صح، وبيغطي
17 شاشة × 3 مقاسات. أي overflow جديد بيطلع في الرسالة باسم الملف والسطر.
- خطوط: Cairo + Noto Kufi Arabic مضمّنة كـ assets (مفيش تحميل من الإنترنت وقت التشغيل).
