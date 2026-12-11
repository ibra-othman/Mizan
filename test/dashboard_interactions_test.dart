// Drives the dashboard's own controls against the real store: the three stat
// cards, the calendar days, the month arrows and chip, the bell and the search.
//
// Run with:  flutter test test/dashboard_interactions_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mizan_app/data.dart';
import 'package:mizan_app/screens/s02_dashboard.dart';
import 'package:mizan_app/state.dart';
import 'package:mizan_app/theme.dart';
import 'package:mizan_app/widgets/shell.dart';

late MzState state;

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
  final iconFont =
      File('${_flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconFont.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(iconFont.readAsBytes().then((b) => ByteData.view(Uint8List.fromList(b).buffer)));
    await loader.load();
  }
}

Widget host({bool shell = false}) {
  final Widget app = MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: Mz.theme(),
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: shell
        ? AppShell(index: 1, onSelect: (_) {}, child: const S02Dashboard())
        : const Scaffold(body: S02Dashboard()),
  );
  return MzScope(state: state, child: app);
}

Future<void> phone(WidgetTester tester, {Size size = const Size(360, 800)}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = size * 2.0;
  addTearDown(tester.view.reset);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  expect(finder, findsOneWidget, reason: 'missing widget $key');
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  expect(finder, findsWidgets, reason: 'missing text $text');
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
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

  group('stat cards open real details', () {
    testWidgets('the budget card opens the budget plan screen', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      await tapKey(tester, 'stat-budget');
      expect(state.index, 3, reason: 'خطة الميزانية is screen 3');
    });

    testWidgets('the spent card opens the month breakdown and can jump to reports',
        (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      final spent = egp(state.spent);
      final topCat = state.dashShares.first.name;

      await tapKey(tester, 'stat-spent');

      expect(find.byKey(const ValueKey('spent-sheet')), findsOneWidget);
      expect(find.text(spent), findsWidgets, reason: 'the sheet must show the real spent total');
      expect(find.text(topCat), findsWidgets, reason: 'and the category the money went to');
      expect(find.textContaining('صرفت ${state.spentPct.round()}%'), findsWidgets);

      await tapText(tester, 'افتح التقارير');
      expect(state.index, 4, reason: 'التقارير is screen 4');
      expect(state.reportPeriod, 0, reason: 'filtered to this month');
    });

    testWidgets('the left card shows the daily allowance and the bills still due',
        (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      await tapKey(tester, 'stat-left');

      expect(find.byKey(const ValueKey('left-sheet')), findsOneWidget);
      expect(find.textContaining(egp(state.perDay)), findsWidgets);
      expect(find.textContaining('فاضل ${state.daysLeft} يوم'), findsWidgets);

      final unpaid = state.bills.where((b) => !b.paid).toList();
      if (unpaid.isNotEmpty) {
        expect(find.text(unpaid.first.name), findsWidgets,
            reason: 'a bill that still has to be paid must be listed');
      }
    });
  });

  group('the calendar', () {
    testWidgets('tapping a day shows that day\'s real transactions', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      final day = state.familyTxs.first.date.day;
      final dayTxs = [for (final t in state.familyTxs) if (t.date.day == day) t];
      final daySpent = state.spentIn(dayTxs);
      expect(dayTxs, isNotEmpty);

      await tapKey(tester, 'cal-day-$day');

      expect(find.byKey(const ValueKey('day-sheet')), findsOneWidget);
      expect(find.text('${egp(daySpent)} ج.م'), findsWidgets,
          reason: 'the sheet total must be the sum of that day');
      for (final t in dayTxs) {
        expect(find.text(t.title), findsWidgets, reason: '${t.title} belongs to day $day');
      }
    });

    testWidgets('an empty day says so instead of inventing rows', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      final busy = {for (final t in state.txs) t.date.day};
      final empty = [
        for (var d = 1; d <= state.daysInMonth; d++)
          if (!busy.contains(d)) d
      ].first;

      await tapKey(tester, 'cal-day-$empty');

      expect(find.byKey(const ValueKey('day-sheet')), findsOneWidget);
      expect(find.text('مفيش معاملات مسجّلة في اليوم ده'), findsOneWidget);
      expect(find.text('0 ج.م'), findsWidgets, reason: 'an empty day totals zero');
    });

    testWidgets('the arrows move the month and the figures follow it', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final prev = DateTime(now.year, now.month - 1);
      expect(find.text(monthLabel(now)), findsWidgets);

      await tapKey(tester, 'cal-prev');

      expect(find.text(monthLabel(prev)), findsNWidgets(2),
          reason: 'the calendar header and the month chip both move');

      // Last month has no transactions in the seed, so the calendar's own
      // totals must read zero rather than repeating this month's numbers.
      expect(find.text('0'), findsWidgets,
          reason: 'the calendar recomputes the month it is showing');
    });

    testWidgets('the month chip opens the picker and switches the calendar', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      final now = DateTime.now();
      final target = DateTime(now.year, now.month - 3);

      await tapKey(tester, 'month-pill');
      expect(find.byKey(const ValueKey('month-picker')), findsOneWidget);

      await tapKey(tester, 'pick-month-${target.year}-${target.month}');

      expect(find.byKey(const ValueKey('month-picker')), findsNothing);
      expect(find.text(monthLabel(target)), findsWidgets);
    });
  });

  group('the top bar on a phone', () {
    testWidgets('the bell opens the computed alerts and can unmask the amounts',
        (tester) async {
      await phone(tester);
      await tester.pumpWidget(host(shell: true));
      await tester.pumpAndSettle();

      await tapKey(tester, 'topbar-bell');

      expect(find.text('تنبيهات ميزان'), findsOneWidget);
      final topCat = state.dashShares.first.name;
      expect(find.textContaining(topCat), findsWidgets,
          reason: 'the alerts are computed from the real transactions');

      final before = state.flags['hideNotifs'];
      await tapKey(tester, 'alerts-mask');
      expect(state.flags['hideNotifs'], !(before ?? false));
    });

    testWidgets('the search button searches the real transactions', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host(shell: true));
      await tester.pumpAndSettle();

      await tapKey(tester, 'topbar-search');
      expect(find.text('ابحث في معاملاتك'), findsOneWidget);

      final field = find.byWidgetPredicate((w) =>
          w is TextField && (w.decoration?.hintText ?? '').contains('اسم المعاملة'));
      expect(field, findsOneWidget);
      await tester.enterText(field, 'سوبر');
      await tester.pumpAndSettle();

      expect(find.text('سوبر ماركت'), findsWidgets);
    });
  });

  group('the dashboard lists', () {
    testWidgets('a transaction row opens that transaction', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      final newest = ([...state.txs]..sort((a, b) => b.date.compareTo(a.date))).first;

      await tapKey(tester, 'dash-tx-${newest.id}');

      expect(find.byKey(const ValueKey('tx-sheet')), findsOneWidget);
      expect(find.text(newest.title), findsWidgets);
      expect(find.textContaining(egp(newest.amount)), findsWidgets);
    });

    testWidgets('a legend row opens that category', (tester) async {
      await phone(tester);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      final top = state.dashShares.first;

      await tapKey(tester, 'legend-${top.id}');

      expect(find.byKey(const ValueKey('category-sheet')), findsOneWidget);
      expect(find.text('${egp(top.amount)} ج.م'), findsWidgets);
    });
  });
}
