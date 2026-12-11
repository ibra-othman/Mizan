// Dark-mode and first-run pictures, plus a check that every screen survives an
// empty book (a brand-new install with nothing recorded yet).
//
// Run with:  flutter test test/theme_shots_test.dart
// Output:    screenshots/dark/<name>.png, screenshots/onboarding/<name>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mizan_app/screens/s00_onboarding.dart';
import 'package:mizan_app/screens/s01_login.dart';
import 'package:mizan_app/screens/s02_dashboard.dart';
import 'package:mizan_app/screens/s03_add_transaction.dart';
import 'package:mizan_app/screens/s04_budget_plan.dart';
import 'package:mizan_app/screens/s05_reports.dart';
import 'package:mizan_app/screens/s06_investment.dart';
import 'package:mizan_app/screens/s07_family_budget.dart';
import 'package:mizan_app/screens/s08_voice_entry.dart';
import 'package:mizan_app/screens/s09_what_if.dart';
import 'package:mizan_app/screens/s10_small_business.dart';
import 'package:mizan_app/screens/s11_assistant_reports.dart';
import 'package:mizan_app/screens/s12_two_accounts.dart';
import 'package:mizan_app/screens/s13_bills.dart';
import 'package:mizan_app/screens/s14_goals.dart';
import 'package:mizan_app/screens/s15_sharing.dart';
import 'package:mizan_app/screens/s16_lock_privacy.dart';
import 'package:mizan_app/screens/s17_transfer.dart';
import 'package:mizan_app/screens/s18_settings.dart';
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

const List<String> screenNames = <String>[
  's01_login',
  's02_dashboard',
  's03_add_transaction',
  's04_budget_plan',
  's05_reports',
  's06_investment',
  's07_family_budget',
  's08_voice_entry',
  's09_what_if',
  's10_small_business',
  's11_assistant_reports',
  's12_two_accounts',
  's13_bills',
  's14_goals',
  's15_sharing',
  's16_lock_privacy',
  's17_transfer',
  's18_settings',
];

const List<Widget> screens = <Widget>[
  S01Login(),
  S02Dashboard(),
  S03AddTransaction(),
  S04BudgetPlan(),
  S05Reports(),
  S06Investment(),
  S07FamilyBudget(),
  S08VoiceEntry(),
  S09WhatIf(),
  S10SmallBusiness(),
  S11AssistantReports(),
  S12TwoAccounts(),
  S13Bills(),
  S14Goals(),
  S15Sharing(),
  S16LockPrivacy(),
  S17Transfer(),
  S18Settings(),
];

Widget app(Widget child) => RepaintBoundary(
      key: const ValueKey('shot-root'),
      child: MzScope(
        state: state,
        child: Builder(builder: (context) {
          Mz.dark = state.dark;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: Mz.theme(),
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: child,
          );
        }),
      ),
    );

Future<void> shot(WidgetTester tester, String folder, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot-root')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('screenshots/$folder/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    state = await MzState.load();
    state.completeOnboarding(
      name: 'إبراهيم',
      monthlyBudget: 15000,
      cash: 5000,
      saving: 3000,
      demo: true,
    );
    state.setDark(false);
  });

  Future<void> desktop(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
  }

  Future<void> phone(WidgetTester tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(360, 800) * 2.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('onboarding steps', (tester) async {
    await phone(tester);
    final fresh = await MzState.load();
    await tester.pumpWidget(app(OnboardingScreen(key: ValueKey(fresh.hashCode))));
    await tester.pumpAndSettle();
    await shot(tester, 'onboarding', '01_welcome');

    await tester.tap(find.text('يلا نبدأ'));
    await tester.pumpAndSettle();
    await shot(tester, 'onboarding', '02_profile');

    await tester.enterText(find.byType(TextField).first, 'إبراهيم');
    await tester.tap(find.text('كمّل'));
    await tester.pumpAndSettle();
    await shot(tester, 'onboarding', '03_ready_empty');

    await tester.tap(find.text('حمّل بيانات تجريبية'));
    await tester.pumpAndSettle();
    await shot(tester, 'onboarding', '04_ready_demo');
  });

  testWidgets('every screen in dark mode at 1440x900', (tester) async {
    await desktop(tester);
    state.setDark(true);
    for (var i = 0; i < screens.length; i++) {
      await tester.pumpWidget(app(AppShell(
        index: i,
        onSelect: state.go,
        fullBleed: i == 0,
        child: screens[i],
      )));
      await tester.pumpAndSettle();
      await shot(tester, 'dark', screenNames[i]);
      expect(tester.takeException(), isNull, reason: '${screenNames[i]} threw in dark mode');
    }
  });

  testWidgets('every screen survives an empty book', (tester) async {
    await desktop(tester);
    final empty = await MzState.load();
    state = empty;
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 0, cash: 0, saving: 0, demo: false);
    for (var i = 0; i < screens.length; i++) {
      await tester.pumpWidget(app(AppShell(
        index: i,
        onSelect: state.go,
        fullBleed: i == 0,
        child: screens[i],
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '${screenNames[i]} threw on an empty book');
    }
  });

  testWidgets('empty book, dark mode, phone width', (tester) async {
    await phone(tester);
    state.setDark(true);
    final empty = await MzState.load();
    state = empty;
    state.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 0, cash: 0, saving: 0, demo: false);
    for (var i = 0; i < screens.length; i++) {
      await tester.pumpWidget(app(AppShell(
        index: i,
        onSelect: state.go,
        fullBleed: i == 0,
        child: screens[i],
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
          reason: '${screenNames[i]} threw on an empty book at phone width');
    }
  });

  testWidgets('dashboard, settings and reports in both themes', (tester) async {
    await desktop(tester);
    for (final dark in [false, true]) {
      state.setDark(dark);
      final tag = dark ? 'dark' : 'light';
      for (final entry in <String, Widget>{
        'dashboard': const S02Dashboard(),
        'settings': const S18Settings(),
        'reports': const S05Reports(),
        'login': const S01Login(),
      }.entries) {
        await tester.pumpWidget(app(AppShell(
          index: 1,
          onSelect: state.go,
          fullBleed: entry.key == 'login',
          child: entry.value,
        )));
        await tester.pumpAndSettle();
        await shot(tester, 'themes', '${entry.key}_$tag');
      }
    }
  });
}
