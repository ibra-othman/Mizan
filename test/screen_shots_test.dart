// Captures a phone screenshot of every screen *while it is being used*, so the
// delivered pictures show the wiring working instead of the idle layout.
//
// Run with:  flutter test test/screen_shots_test.dart
// Output:    screenshots/interactions/<name>.png (720x1600, 2x)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mizan_app/data.dart';
import 'package:mizan_app/main.dart';
import 'package:mizan_app/state.dart';
import 'package:mizan_app/theme.dart';
import 'package:mizan_app/widgets/shell.dart';
import 'package:mizan_app/widgets/ui.dart';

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

/// The real app shell, driven by the real store, so taps that navigate land on
/// the next screen exactly as they do in the app.
class _App extends StatelessWidget {
  const _App();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return AppShell(
      index: s.index,
      onSelect: s.go,
      fullBleed: s.index == 0,
      child: mzScreens[s.index],
    );
  }
}

Widget app() => RepaintBoundary(
      key: const ValueKey('shot-root'),
      child: MzScope(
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
          home: const _App(),
        ),
      ),
    );

Future<void> open(WidgetTester tester, int index) async {
  state.index = index;
  await tester.pumpWidget(app());
  await tester.pumpAndSettle();
}

Future<void> shot(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot-root')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('screenshots/interactions/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> tapAny(WidgetTester tester, Finder finder, {bool settle = true}) async {
  expect(finder, findsWidgets, reason: 'nothing to tap');
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  if (settle) await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) =>
    tapAny(tester, find.byKey(ValueKey(key)));

Future<void> enter(WidgetTester tester, String hintPart, String text) async {
  final field = find.byWidgetPredicate(
      (w) => w is TextField && (w.decoration?.hintText ?? '').contains(hintPart));
  expect(field, findsWidgets, reason: 'no field with hint containing $hintPart');
  await tester.ensureVisible(field.first);
  await tester.pumpAndSettle();
  await tester.enterText(field.first, text);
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

  Future<void> phone(WidgetTester tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(360, 800) * 2.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('01 login — start-over confirm', (tester) async {
    await phone(tester);
    await open(tester, 0);
    await tapAny(tester, find.text('مش انت؟ ابدأ من جديد'));
    await shot(tester, 'screen_01_login');
  });

  testWidgets('02 dashboard — day sheet', (tester) async {
    await phone(tester);
    await open(tester, 1);
    final day = state.familyTxs.first.date.day;
    await tapKey(tester, 'cal-day-$day');
    await shot(tester, 'screen_02_dashboard_day');
  });

  testWidgets('02b dashboard — spent card', (tester) async {
    await phone(tester);
    await open(tester, 1);
    await tapKey(tester, 'stat-spent');
    await shot(tester, 'screen_02_dashboard_spent');
  });

  testWidgets('02c dashboard — left card', (tester) async {
    await phone(tester);
    await open(tester, 1);
    await tapKey(tester, 'stat-left');
    await shot(tester, 'screen_02_dashboard_left');
  });

  testWidgets('02d dashboard — month picker', (tester) async {
    await phone(tester);
    await open(tester, 1);
    await tapKey(tester, 'month-pill');
    await shot(tester, 'screen_02_dashboard_month');
  });

  testWidgets('02e dashboard — previous month', (tester) async {
    await phone(tester);
    await open(tester, 1);
    await tapKey(tester, 'cal-prev');
    await shot(tester, 'screen_02_dashboard_prev_month');
  });

  testWidgets('02f dashboard — alerts from the bell', (tester) async {
    await phone(tester);
    await open(tester, 1);
    await tapKey(tester, 'topbar-bell');
    await shot(tester, 'screen_02_dashboard_alerts');
  });

  testWidgets('02g dashboard — search', (tester) async {
    await phone(tester);
    await open(tester, 1);
    await tapKey(tester, 'topbar-search');
    await enter(tester, 'اسم المعاملة', 'سوبر');
    await shot(tester, 'screen_02_dashboard_search');
  });

  testWidgets('03 add transaction — amount typed', (tester) async {
    await phone(tester);
    await open(tester, 2);
    await enter(tester, 'اكتب المبلغ بالجنيه', '175');
    await shot(tester, 'screen_03_add_transaction');
  });

  testWidgets('04 budget plan — edit limits', (tester) async {
    await phone(tester);
    await open(tester, 3);
    await tapAny(tester, find.text('عدّل حدود الفئات'));
    await shot(tester, 'screen_04_budget_plan');
  });

  testWidgets('05 reports — last month', (tester) async {
    await phone(tester);
    await open(tester, 4);
    await tapAny(tester, find.text('الشهر اللي فات'));
    await shot(tester, 'screen_05_reports');
  });

  testWidgets('06 investment — invest dialog', (tester) async {
    await phone(tester);
    await open(tester, 5);
    await tapAny(tester, find.text('شهادة ادخار'));
    await shot(tester, 'screen_06_investment');
  });

  testWidgets('07 family budget — month summary', (tester) async {
    await phone(tester);
    await open(tester, 6);
    await tapAny(tester, find.byType(MonthPill));
    await shot(tester, 'screen_07_family_budget');
  });

  testWidgets('08 voice entry — sentence analysed', (tester) async {
    await phone(tester);
    await open(tester, 7);
    await enter(tester, 'اكتب الجملة', 'صرفت 250 جنيه أكل و 120 مواصلات');
    await tapAny(tester, find.text('حلّل تاني'));
    await shot(tester, 'screen_08_voice_entry');
  });

  testWidgets('09 what if — amount typed', (tester) async {
    await phone(tester);
    await open(tester, 8);
    await enter(tester, 'المبلغ', '2500');
    await shot(tester, 'screen_09_what_if');
  });

  testWidgets('10 small business — edit unit numbers', (tester) async {
    await phone(tester);
    await open(tester, 9);
    await tapAny(tester, find.text('عدّل أرقام الوحدة'));
    await shot(tester, 'screen_10_small_business');
  });

  testWidgets('11 assistant — answer to a question', (tester) async {
    await phone(tester);
    await open(tester, 10);
    await enter(tester, 'صرفت كام', 'صرفت كام على الأكل؟');
    await tapAny(tester, find.text('اسأل'));
    await shot(tester, 'screen_11_assistant_reports');
  });

  testWidgets('12 two accounts — month summary', (tester) async {
    await phone(tester);
    await open(tester, 11);
    await tapAny(tester, find.byType(MonthPill));
    await shot(tester, 'screen_12_two_accounts');
  });

  testWidgets('13 bills — pay sheet', (tester) async {
    await phone(tester);
    await open(tester, 12);
    final unpaid = state.bills.firstWhere((b) => !b.paid);
    await tapKey(tester, 'bill-${unpaid.id}');
    await shot(tester, 'screen_13_bills');
  });

  testWidgets('14 goals — add goal dialog', (tester) async {
    await phone(tester);
    await open(tester, 13);
    await tapAny(tester, find.text('أضف هدف'));
    await shot(tester, 'screen_14_goals');
  });

  testWidgets('15 sharing — permission toggled', (tester) async {
    await phone(tester);
    await open(tester, 14);
    await tapAny(tester, find.byType(MzSwitch));
    await shot(tester, 'screen_15_sharing');
  });

  testWidgets('16 lock and privacy — toggle flipped', (tester) async {
    await phone(tester);
    await open(tester, 15);
    await tapAny(tester, find.text('إخفاء المبالغ في التنبيهات'));
    await shot(tester, 'screen_16_lock_privacy');
  });

  testWidgets('17 transfer — amount typed', (tester) async {
    await phone(tester);
    await open(tester, 16);
    await enter(tester, 'اكتب المبلغ', '400');
    await shot(tester, 'screen_17_transfer');
  });

  testWidgets('18 add transaction — saved into the dashboard', (tester) async {
    await phone(tester);
    await open(tester, 2);
    await enter(tester, 'اكتب المبلغ بالجنيه', '175');
    await tapAny(tester, find.text('إضافة المعاملة'));
    await tester.pumpAndSettle();
    // The save navigates back to the dashboard, which now shows the new row.
    await shot(tester, 'screen_18_saved_dashboard');
    expect(state.txs.first.amount, 175);
    expect(egp(state.spent), isNotEmpty);
  });
}
