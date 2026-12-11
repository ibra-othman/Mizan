// Shared helpers for the screen audit (not a test file itself).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mizan_app/main.dart';
import 'package:mizan_app/navigation.dart';
import 'package:mizan_app/state.dart';
import 'package:mizan_app/widgets/shell.dart';

const Map<String, List<String>> fonts = <String, List<String>>{
  'Cairo': <String>['cairo-400', 'cairo-600', 'cairo-700', 'cairo-800'],
  'Kufi': <String>['kufi-400', 'kufi-500', 'kufi-700'],
};

String flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  return (env != null && env.isNotEmpty) ? env : '${Platform.environment['HOME']}/fl/flutter';
}

/// Loads the app's own fonts and Material icons, so a test lays text out the
/// way the running app does instead of with the square test font.
Future<void> loadFonts() async {
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    for (final name in entry.value) {
      loader.addFont(File('assets/fonts/$name.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(Uint8List.fromList(b).buffer)));
    }
    await loader.load();
  }
  final iconFont =
      File('${flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconFont.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(iconFont.readAsBytes().then((b) => ByteData.view(Uint8List.fromList(b).buffer)));
    await loader.load();
  }
}

/// One name per screen number, for the picture files and failure messages.
const List<String> slugs = <String>[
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

/// The sidebar shows the six primary destinations under their own labels and
/// the rest of the screens under the full-list label.
String labelInSidebar(int index) {
  final primary = primaryNav.where((e) => e.index == index);
  if (primary.isNotEmpty) return primary.first.label;
  return allNav.firstWhere((e) => e.index == index).label;
}

Future<MzState> freshState({required bool demo}) async {
  SharedPreferences.setMockInitialValues({});
  final s = await MzState.load();
  if (demo) {
    s.completeOnboarding(
        name: 'إبراهيم', monthlyBudget: 15000, cash: 5000, saving: 3000, demo: true);
  } else {
    // A brand-new ledger: a name and a budget of zero, nothing recorded.
    s.completeOnboarding(name: 'إبراهيم', monthlyBudget: 0, cash: 0, saving: 0, demo: false);
  }
  return s;
}

Widget app(MzState state) => MizanApp(state: state);

/// A short pump instead of pumpAndSettle: 289 navigations per screen have to
/// stay light enough to run in one test process.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 260));
}

/// Taps every sidebar entry from every screen, then the logout row, and fails
/// if a tap throws or lands on the wrong screen.
Future<void> runSidebarAudit(WidgetTester tester,
    {required bool demo, required bool dark}) async {
  desktop(tester);
  final state = await freshState(demo: demo);
  state.setDark(dark);
  await tester.pumpWidget(app(state));
  await settle(tester);

  final sidebar = find.byType(SidebarBody);
  for (var from = 1; from < MzIdx.count; from++) {
    for (var to = 1; to < MzIdx.count; to++) {
      state.go(from);
      await settle(tester);
      final label = labelInSidebar(to);
      final item = find.descendant(of: sidebar, matching: find.text(label));
      expect(item, findsWidgets, reason: 'no «$label» in the sidebar');
      await tester.ensureVisible(item.first);
      await settle(tester);
      await tester.tap(item.first);
      await settle(tester);
      expect(tester.takeException(), isNull,
          reason: 'tapping «$label» (screen ${slugs[to]}) from ${slugs[from]} threw');
      expect(state.index, to, reason: '«$label» from ${slugs[from]} landed on ${state.index}');
    }
    // The logout row goes back to the login screen.
    state.go(from);
    await settle(tester);
    final logout = find.descendant(of: sidebar, matching: find.text('تسجيل الخروج'));
    expect(logout, findsWidgets, reason: 'no logout row on ${slugs[from]}');
    await tester.ensureVisible(logout.first);
    await settle(tester);
    await tester.tap(logout.first);
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'logout from ${slugs[from]} threw');
    expect(state.index, MzIdx.login);
  }
}

void desktop(WidgetTester tester) {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}
