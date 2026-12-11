// Flow tests for the local wiring: every one of these drives the real screens
// and the real MzState, then checks the numbers the user sees.
//
// Run with:  flutter test test/wiring_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mizan_app/data.dart';
import 'package:mizan_app/screens/s02_dashboard.dart';
import 'package:mizan_app/screens/s03_add_transaction.dart';
import 'package:mizan_app/screens/s05_reports.dart';
import 'package:mizan_app/screens/s09_what_if.dart';
import 'package:mizan_app/screens/s14_goals.dart';
import 'package:mizan_app/screens/s17_transfer.dart';
import 'package:mizan_app/state.dart';
import 'package:mizan_app/theme.dart';

late MzState state;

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

Future<void> phone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411, 891) * 2.0;
  addTearDown(tester.view.reset);
}

const Map<String, List<String>> _fonts = <String, List<String>>{
  'Cairo': <String>['cairo-400', 'cairo-600', 'cairo-700', 'cairo-800'],
  'Kufi': <String>['kufi-400', 'kufi-500', 'kufi-700'],
};

String _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  return (env != null && env.isNotEmpty) ? env : '${Platform.environment['HOME']}/fl/flutter';
}

Future<void> _loadFonts() async {
  for (final entry in _fonts.entries) {
    final loader = FontLoader(entry.key);
    for (final name in entry.value) {
      loader.addFont(File('assets/fonts/$name.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(Uint8List.fromList(b).buffer)));
    }
    await loader.load();
  }
  final iconFont = File('${_flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconFont.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(iconFont
          .readAsBytes()
          .then((b) => ByteData.view(Uint8List.fromList(b).buffer)));
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    state = await MzState.load();
    state.completeOnboarding(
      name: 'إبراهيم',
      monthlyBudget: 15000,
      cash: 5000,
      saving: 3000,
      demo: true,
    );
  });

  group('data flows', () {
    test('adding an expense moves spent/left and survives a restart', () async {
      final spent = state.spent;
      final left = state.left;
      final wallet = state.wallet;

      state.addTransaction(
        title: 'سوبر ماركت',
        catId: 'food',
        amount: 250,
        kind: TxKind.expense,
        account: 'family',
        date: DateTime.now(),
      );

      expect(state.spent, closeTo(spent + 250, 0.01));
      expect(state.left, closeTo(left - 250, 0.01));
      // An expense is money already inside the budget, not the cash wallet.
      expect(state.wallet, closeTo(wallet, 0.01));

      // Persistence: a fresh load reads the same numbers back.
      final reloaded = await MzState.load();
      expect(reloaded.txs.length, state.txs.length);
      expect(reloaded.spent, closeTo(state.spent, 0.01));
      expect(reloaded.txs.first.title, 'سوبر ماركت');
    });

    test('income does not count as spending', () async {
      final spent = state.spent;
      state.addTransaction(
        title: 'شغل فريلانس',
        catId: 'fun',
        amount: 900,
        kind: TxKind.income,
        account: 'family',
        date: DateTime.now(),
      );
      expect(state.spent, closeTo(spent, 0.01));
      expect(state.incomeIn(state.familyTxs), greaterThanOrEqualTo(900));
    });

    test('transfer moves wallet money into a goal without touching the budget',
        () async {
      final goal = state.goals.first;
      final wallet = state.wallet;
      final saved = goal.saved;
      final spent = state.spent;

      final ok = state.transfer(amount: 500, target: 'goal:${goal.id}');

      expect(ok, isTrue);
      expect(state.wallet, closeTo(wallet - 500, 0.01));
      expect(state.goals.first.saved, closeTo(saved + 500, 0.01));
      expect(state.spent, closeTo(spent, 0.01));
      expect(state.left, closeTo(state.budget - spent, 0.01));

      final reloaded = await MzState.load();
      expect(reloaded.wallet, closeTo(state.wallet, 0.01));
      expect(reloaded.goals.first.saved, closeTo(state.goals.first.saved, 0.01));
    });

    test('transfer refuses more than the wallet holds', () {
      final wallet = state.wallet;
      expect(state.transfer(amount: wallet + 1, target: 'savings'), isFalse);
      expect(state.transfer(amount: 0, target: 'savings'), isFalse);
      expect(state.wallet, closeTo(wallet, 0.01));
    });

    test('transfer into the investment wallet raises the invested total', () {
      final invested = state.investments;
      expect(state.transfer(amount: 300, target: 'investment'), isTrue);
      expect(state.investments, closeTo(invested + 300, 0.01));
    });

    test('goal add / deposit / delete all persist', () async {
      final count = state.goals.length;
      state.addGoal(
        name: 'لابتوب',
        target: 20000,
        monthly: 1000,
        due: DateTime.now().add(const Duration(days: 120)),
      );
      expect(state.goals.length, count + 1);

      final id = state.goals.last.id;
      state.depositToGoal(id, 750);
      expect(state.goals.last.saved, 750);

      var reloaded = await MzState.load();
      expect(reloaded.goals.length, count + 1);
      expect(reloaded.goals.last.saved, 750);

      state.deleteGoal(id);
      reloaded = await MzState.load();
      expect(reloaded.goals.length, count);
    });

    test('report period switching recomputes the totals from saved transactions',
        () {
      final thisMonth = state.reportTotal;
      state.setPeriod(1);
      final lastMonth = state.reportTotal;
      state.setPeriod(2);
      final thisYear = state.reportTotal;

      expect(state.reportPeriod, 2);
      expect(thisYear, greaterThanOrEqualTo(thisMonth));
      expect(lastMonth, isNot(equals(thisMonth)));

      state.setPeriod(0);
      expect(state.reportTotal, closeTo(thisMonth, 0.01));
    });

    test('privacy flags and the PIN lock persist', () async {
      state.setFlag('hideAmounts', true);
      state.setPin('1357');
      state.lock();
      expect(state.locked, isTrue);
      expect(state.unlock('2468'), isFalse);
      expect(state.locked, isTrue);
      expect(state.unlock('1357'), isTrue);
      expect(state.locked, isFalse);

      final reloaded = await MzState.load();
      expect(reloaded.flags['hideAmounts'], isTrue);
      expect(reloaded.pin, '1357');
      expect(reloaded.locked, isFalse);
    });

    test('paying a bill records a transaction', () {
      final spent = state.spent;
      final unpaid = state.bills.where((b) => !b.paid).toList();
      expect(unpaid, isNotEmpty);
      final bill = unpaid.first;
      state.payBill(bill.id);
      expect(state.spent, closeTo(spent + bill.amount, 0.01));
      expect(state.bills.firstWhere((b) => b.id == bill.id).paid, isTrue);
    });

    test('the what-if inputs are saved to the store', () {
      state.setWhatIf('موبايل جديد', 6000);
      expect(state.whatIfItem, 'موبايل جديد');
      expect(state.whatIfAmount, 6000);
    });
  });

  group('screens are wired to the store', () {
    testWidgets('add-transaction screen saves the typed amount', (tester) async {
      await phone(tester);
      final spent = state.spent;
      await tester.pumpWidget(host(const S03AddTransaction()));
      await tester.pumpAndSettle();

      final amount = find.byWidgetPredicate((w) =>
          w is TextField && w.decoration?.hintText == 'اكتب المبلغ بالجنيه');
      expect(amount, findsOneWidget);
      await tester.enterText(amount.first, '175');
      await tester.pump();

      final save = find.text('إضافة المعاملة');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(state.spent, closeTo(spent + 175, 0.01));
      expect(state.txs.first.amount, 175);
    });

    testWidgets('reports screen switches period from the segmented control',
        (tester) async {
      await phone(tester);
      await tester.pumpWidget(host(const S05Reports()));
      await tester.pumpAndSettle();

      expect(state.reportPeriod, 0);
      final before = state.reportTotal;
      await tester.tap(find.text('الشهر اللي فات'));
      await tester.pumpAndSettle();

      expect(state.reportPeriod, 1);
      expect(state.reportTotal, isNot(closeTo(before, 0.01)));
    });

    testWidgets('dashboard shows the number that the store holds',
        (tester) async {
      await phone(tester);
      await tester.pumpWidget(host(const S02Dashboard()));
      await tester.pumpAndSettle();

      final before = egp(state.spent);
      state.addTransaction(
        title: 'صيدلية',
        catId: 'health',
        amount: 120,
        kind: TxKind.expense,
        account: 'family',
        date: DateTime.now(),
      );
      await tester.pumpAndSettle();
      final after = egp(state.spent);

      expect(after, isNot(equals(before)));
      expect(find.textContaining(after).evaluate().isNotEmpty, isTrue);
    });

    testWidgets('what-if screen recomputes from the typed amount', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host(const S09WhatIf()));
      await tester.pumpAndSettle();

      final amount = find.byWidgetPredicate((w) =>
          w is TextField && w.decoration?.hintText == 'المبلغ');
      expect(amount, findsOneWidget);
      final beforeText = egp(state.left);
      await tester.enterText(amount.first, '2500');
      await tester.pumpAndSettle();

      // The "after" column must move away from the current left-over amount.
      final afterLeft = state.left - 2500;
      expect(afterLeft, isNot(closeTo(state.left, 0.01)));
      expect(find.text(egp(afterLeft)).evaluate().isNotEmpty, isTrue,
          reason: 'expected the what-if result ${egp(afterLeft)} on screen '
              '(current left ${egp(state.left)}, was $beforeText)');
    });

    testWidgets('goals screen opens the add-goal sheet and saves a goal',
        (tester) async {
      await phone(tester);
      await tester.pumpWidget(host(const S14Goals()));
      await tester.pumpAndSettle();
      final count = state.goals.length;

      final add = find.text('أضف هدف');
      expect(add, findsOneWidget);
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();

      // The sheet is open when the name field is on screen.
      final name = find.byWidgetPredicate((w) =>
          w is TextField && (w.decoration?.hintText ?? '').contains('اسم الهدف'));
      expect(name, findsOneWidget);
      await tester.enterText(name, 'دراجة');
      await tester.pumpAndSettle();

      final target = find.byWidgetPredicate((w) =>
          w is TextField && w.decoration?.hintText == 'المبلغ المطلوب');
      await tester.enterText(target.first, '9000');
      await tester.pumpAndSettle();

      final confirm = find.text('أضف');
      expect(confirm, findsOneWidget);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(state.goals.length, count + 1);
      expect(state.goals.last.name, 'دراجة');
    });

    testWidgets('transfer screen moves money and shows feedback', (tester) async {
      await phone(tester);
      final wallet = state.wallet;
      await tester.pumpWidget(host(const S17Transfer()));
      await tester.pumpAndSettle();

      final amount = find.byWidgetPredicate((w) =>
          w is TextField && w.decoration?.hintText == 'اكتب المبلغ');
      await tester.enterText(amount.first, '400');
      await tester.pumpAndSettle();

      final confirm = find.textContaining('حوّل 400');
      expect(confirm, findsWidgets);
      await tester.ensureVisible(confirm.first);
      await tester.tap(confirm.first);
      await tester.pumpAndSettle();

      expect(state.wallet, closeTo(wallet - 400, 0.01));
    });
  });
}
