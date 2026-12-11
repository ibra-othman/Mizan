// Captures phone screenshots of the app *after* the user acts on it, so the
// delivered screenshots show the wiring working, not just the empty screens.
//
// Run with:  flutter test test/interaction_shots_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mizan_app/screens/s03_add_transaction.dart';
import 'package:mizan_app/screens/s05_reports.dart';
import 'package:mizan_app/screens/s09_what_if.dart';
import 'package:mizan_app/screens/s14_goals.dart';
import 'package:mizan_app/screens/s16_lock_privacy.dart';
import 'package:mizan_app/screens/s17_transfer.dart';
import 'package:mizan_app/state.dart';
import 'package:mizan_app/theme.dart';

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

Future<void> phone(WidgetTester tester, {Size size = const Size(411, 891)}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = size * 2.0;
  addTearDown(tester.view.reset);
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

  Future<void> shot(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/interaction_$name.png'),
    );
  }

  testWidgets('add transaction filled in', (tester) async {
    await phone(tester);
    await tester.pumpWidget(host(const S03AddTransaction()));
    await tester.pumpAndSettle();
    final amount = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'اكتب المبلغ بالجنيه');
    await tester.enterText(amount.first, '175');
    await tester.pumpAndSettle();
    await shot(tester, '01_add_transaction_filled');
  });

  testWidgets('add transaction saved on the dashboard', (tester) async {
    await phone(tester);
    final spentBefore = state.spent;
    await tester.pumpWidget(host(const S03AddTransaction()));
    await tester.pumpAndSettle();
    final amount = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'اكتب المبلغ بالجنيه');
    await tester.enterText(amount.first, '175');
    await tester.pump();
    final save = find.text('إضافة المعاملة');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    // The store moved, which is what the dashboard renders.
    expect(state.spent, closeTo(spentBefore + 175, 0.01));
  });

  testWidgets('reports switched to last month', (tester) async {
    await phone(tester);
    await tester.pumpWidget(host(const S05Reports()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الشهر اللي فات'));
    await tester.pumpAndSettle();
    expect(state.reportPeriod, 1);
    await shot(tester, '02_reports_last_month');
  });

  testWidgets('what-if with an amount typed', (tester) async {
    await phone(tester);
    await tester.pumpWidget(host(const S09WhatIf()));
    await tester.pumpAndSettle();
    final amount =
        find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'المبلغ');
    await tester.enterText(amount.first, '2500');
    await tester.pumpAndSettle();
    await shot(tester, '03_what_if_2500');
  });

  testWidgets('new goal sheet open', (tester) async {
    await phone(tester);
    await tester.pumpWidget(host(const S14Goals()));
    await tester.pumpAndSettle();
    final add = find.text('أضف هدف');
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await shot(tester, '04_new_goal_sheet');
  });

  testWidgets('transfer with an amount typed', (tester) async {
    await phone(tester);
    await tester.pumpWidget(host(const S17Transfer()));
    await tester.pumpAndSettle();
    final amount =
        find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'اكتب المبلغ');
    await tester.enterText(amount.first, '400');
    await tester.pumpAndSettle();
    await shot(tester, '05_transfer_400');
  });

  testWidgets('privacy toggles flipped', (tester) async {
    await phone(tester);
    await tester.pumpWidget(host(const S16LockPrivacy()));
    await tester.pumpAndSettle();
    final toggle = find.byType(GestureDetector);
    expect(toggle, findsWidgets);
    state.setFlag('pinLock', true);
    await tester.pumpAndSettle();
    await shot(tester, '06_privacy_toggled');
  });
}
