// The four things this build adds, driven through the real app:
//   1. a brand-new install registers first (no name, no numbers, no demo data)
//   2. the sample month can be loaded or dropped, and "clear everything" really
//      clears everything and goes back to the registration
//   3. dark mode flips the whole app and is remembered
//   4. the person enters their own income and expenses, and edits their numbers
//
// Run with:  flutter test test/onboarding_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mizan_app/data.dart';
import 'package:mizan_app/main.dart';
import 'package:mizan_app/screens/s02_dashboard.dart';
import 'package:mizan_app/screens/s03_add_transaction.dart';
import 'package:mizan_app/screens/s18_settings.dart';
import 'package:mizan_app/state.dart';
import 'package:mizan_app/theme.dart';

late MzState state;

Future<MzState> freshState() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return MzState.load();
}

Future<void> phone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(430, 900) * 2.0;
  addTearDown(tester.view.reset);
}

Widget host(Widget child) => MzScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: Mz.theme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: child),
      ),
    );

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  expect(f, findsWidgets, reason: 'no "$text" on screen');
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

Future<void> typeInto(WidgetTester tester, String hint, String text) async {
  final f = find.byWidgetPredicate(
      (w) => w is TextField && (w.decoration?.hintText ?? '') == hint);
  expect(f, findsWidgets, reason: 'no field "$hint"');
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.enterText(f.first, text);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    state = await freshState();
  });

  testWidgets('a brand-new install opens the registration, not a dashboard',
      (tester) async {
    await phone(tester);
    expect(state.onboarded, isFalse);
    expect(state.userName, isEmpty, reason: 'no name is registered yet');
    expect(state.txs, isEmpty, reason: 'no demo data on a fresh install');
    expect(state.budget, 0);

    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('أهلاً بيك في ميزان'), findsOneWidget);
    expect(find.byType(S02Dashboard), findsNothing);
  });

  testWidgets('registering with the sample month fills the dashboard',
      (tester) async {
    await phone(tester);
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tapText(tester, 'يلا نبدأ');
    expect(find.text('عرّفنا بنفسك'), findsOneWidget);

    await typeInto(tester, 'اكتب اسمك', 'إبراهيم');
    await typeInto(tester, 'مثال: 15000', '15000');
    await typeInto(tester, 'كاش', '5000');
    await tapText(tester, 'كمّل');

    await tapText(tester, 'حمّل بيانات تجريبية');
    await tapText(tester, 'ابدأ استخدام ميزان');
    await tester.pumpAndSettle();

    expect(state.onboarded, isTrue);
    expect(state.userName, 'إبراهيم');
    expect(state.budget, 15000);
    expect(state.wallet, 5000);
    expect(state.demoData, isTrue);
    expect(state.txs, isNotEmpty);
    expect(find.byType(S02Dashboard), findsOneWidget);
    expect(find.textContaining('إبراهيم'), findsWidgets);
  });

  testWidgets('starting empty keeps the book empty and says what to do',
      (tester) async {
    await phone(tester);
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();

    await tapText(tester, 'يلا نبدأ');
    await typeInto(tester, 'اكتب اسمك', 'منة');
    await tapText(tester, 'كمّل');
    await tapText(tester, 'أبدأ فاضي');
    await tapText(tester, 'ابدأ استخدام ميزان');
    await tester.pumpAndSettle();

    expect(state.onboarded, isTrue);
    expect(state.demoData, isFalse);
    expect(state.txs, isEmpty);
    expect(find.text('دفترك لسه فاضي'), findsOneWidget);
  });

  testWidgets('dark mode flips the app and is remembered', (tester) async {
    await phone(tester);
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 15000, cash: 5000, saving: 0, demo: true);
    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();
    expect(Mz.dark, isFalse);

    state.setDark(true);
    await tester.pumpAndSettle();
    expect(Mz.dark, isTrue, reason: 'the whole tree is rebuilt in dark');
    expect(Mz.page, isNot(const Color(0xFFF4F7FD)));

    final reloaded = await MzState.load();
    expect(reloaded.dark, isTrue, reason: 'the choice survives a restart');
  });

  testWidgets('the settings screen flips dark mode from its own switch',
      (tester) async {
    await phone(tester);
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 15000, cash: 5000, saving: 0, demo: true);
    await tester.pumpWidget(host(const S18Settings()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings-dark-mode')));
    await tester.pumpAndSettle();
    expect(state.dark, isTrue);
  });

  testWidgets('clearing everything empties the store and returns to registration',
      (tester) async {
    await phone(tester);
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 15000, cash: 5000, saving: 3000, demo: true);
    expect(state.txs, isNotEmpty);

    await tester.pumpWidget(MizanApp(state: state));
    await tester.pumpAndSettle();
    await state.clearAll();
    await tester.pumpAndSettle();

    expect(state.onboarded, isFalse);
    expect(state.userName, isEmpty);
    expect(state.txs, isEmpty);
    expect(state.bills, isEmpty);
    expect(state.goals, isEmpty);
    expect(state.budget, 0);
    expect(find.text('أهلاً بيك في ميزان'), findsOneWidget);
  });

  testWidgets('the settings clear-all button asks first, then wipes',
      (tester) async {
    await phone(tester);
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 15000, cash: 5000, saving: 0, demo: true);
    await tester.pumpWidget(host(const S18Settings()));
    await tester.pumpAndSettle();

    final wipe = find.text('امسح كل البيانات');
    expect(wipe, findsWidgets);
    await tester.ensureVisible(wipe.last);
    await tester.pumpAndSettle();
    await tester.tap(wipe.last);
    await tester.pumpAndSettle();

    expect(find.text('امسح كل البيانات؟'), findsOneWidget);
    expect(state.txs, isNotEmpty, reason: 'nothing is wiped before confirming');

    await tester.tap(find.byKey(const ValueKey('confirm-clear-all')));
    await tester.pumpAndSettle();
    expect(state.onboarded, isFalse);
    expect(state.txs, isEmpty);
  });

  testWidgets('income and an expense typed by hand move the dashboard numbers',
      (tester) async {
    await phone(tester);
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 10000, cash: 0, saving: 0, demo: false);
    await tester.pumpWidget(host(const S03AddTransaction()));
    await tester.pumpAndSettle();

    // an expense of 250
    await typeInto(tester, 'اكتب المبلغ بالجنيه', '250');
    await tapText(tester, 'إضافة المعاملة');
    expect(state.spent, closeTo(250, 0.01));

    // then an income of 900
    await tapText(tester, 'دخل');
    await typeInto(tester, 'اكتب المبلغ بالجنيه', '900');
    await tapText(tester, 'إضافة المعاملة');
    expect(state.incomeIn(state.familyTxs), closeTo(900, 0.01));
    expect(state.spent, closeTo(250, 0.01), reason: 'income is not spending');
  });

  testWidgets('Arabic-Indic digits typed on the phone are read correctly',
      (tester) async {
    expect(mzAmount('١٥٬٠٠٠'), 15000);
    expect(mzAmount('١٢٣٤'), 1234);
    expect(mzAmount('15,000'), 15000);
    expect(mzAmount(''), 0);
  });

  testWidgets('the monthly budget is edited from the settings screen',
      (tester) async {
    await phone(tester);
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 15000, cash: 0, saving: 0, demo: true);
    await tester.pumpWidget(host(const S18Settings()));
    await tester.pumpAndSettle();

    await tapText(tester, 'الميزانية الشهرية');
    await tester.enterText(find.byType(TextField).last, '12000');
    await tapText(tester, 'حفظ');
    expect(state.budget, 12000);
  });
}
