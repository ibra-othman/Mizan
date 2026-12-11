// Opens every screen in the app, in both themes, with a full sample month and
// with an empty ledger, and fails on any exception: a RangeError, a red error
// screen, a failed assertion or a layout overflow.
//
// Run with:  flutter test test/nav_audit_test.dart
// Pictures of the same matrix:  test/screen_matrix_test.dart
// Every sidebar entry from every screen:  test/sidebar_audit_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mizan_app/main.dart';
import 'package:mizan_app/navigation.dart';
//import 'package:mizan_app/state.dart';
import 'package:mizan_app/widgets/shell.dart';

import 'audit_support.dart';

void main() {
  setUpAll(loadFonts);

  test('every screen number points at a screen', () {
    expect(mzScreens.length, MzIdx.count,
        reason: 'mzScreens must hold one screen per number in MzIdx');
    expect(slugs.length, MzIdx.count);
    for (final e in allNav) {
      expect(e.index, inInclusiveRange(0, MzIdx.count - 1), reason: 'nav «${e.label}»');
    }
    for (final e in primaryNav) {
      expect(e.index, inInclusiveRange(0, MzIdx.count - 1), reason: 'primary «${e.label}»');
      expect(allNav.any((a) => a.index == e.index), isTrue,
          reason: 'primary «${e.label}» is missing from the full list');
    }
    final seen = <int>{};
    for (final e in allNav) {
      expect(seen.add(e.index), isTrue, reason: 'screen ${e.index} is listed twice');
    }
    expect(seen.length, MzIdx.count, reason: 'the sidebar must list every screen');
  });

  for (final demo in <bool>[true, false]) {
    for (final dark in <bool>[false, true]) {
      final ledger = demo ? 'demo' : 'empty';
      final theme = dark ? 'dark' : 'light';

      testWidgets('every screen renders: $ledger ledger, $theme theme', (tester) async {
        desktop(tester);
        final state = await freshState(demo: demo);
        state.setDark(dark);
        await tester.pumpWidget(app(state));
        await tester.pumpAndSettle();

        for (var i = 0; i < MzIdx.count; i++) {
          state.go(i);
          await tester.pumpAndSettle();
          expect(state.index, i, reason: 'screen $i (${slugs[i]}) was refused');
          expect(tester.takeException(), isNull, reason: 'screen $i (${slugs[i]}) threw');
          expect(find.byType(ErrorWidget), findsNothing,
              reason: 'screen $i (${slugs[i]}) drew the red screen');
        }
      });
    }
  }

  testWidgets('the login screen reaches settings and the dashboard', (tester) async {
    desktop(tester);
    final state = await freshState(demo: true);
    await tester.pumpWidget(app(state));
    await tester.pumpAndSettle();
    state.go(MzIdx.login);
    await tester.pumpAndSettle();

    final settingsLink = find.text('الإعدادات والقفل والخصوصية');
    expect(settingsLink, findsWidgets);
    await tester.tap(settingsLink.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(state.index, MzIdx.settings);

    state.go(MzIdx.login);
    await tester.pumpAndSettle();
    await tester.tap(find.text('دخول').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(state.index, MzIdx.dashboard);
  });

  testWidgets('phone width: the drawer opens the settings screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = await freshState(demo: true);
    await tester.pumpWidget(app(state));
    await tester.pumpAndSettle();

    for (var i = 0; i < MzIdx.count; i++) {
      state.go(i);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'phone screen $i threw');

      if (i == MzIdx.login) continue; // no sidebar on the login screen
      final button = find.byIcon(Icons.menu_rounded);
      expect(button, findsWidgets, reason: 'no menu button on screen $i');
      await tester.tap(button.first);
      await tester.pumpAndSettle();
      final settings =
          find.descendant(of: find.byType(SidebarBody), matching: find.text('الإعدادات'));
      expect(settings, findsWidgets);
      await tester.ensureVisible(settings.first);
      await tester.pumpAndSettle();
      await tester.tap(settings.first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'settings from phone screen $i threw');
      expect(state.index, MzIdx.settings);
    }
  });

  testWidgets('a screen number past the end falls back instead of crashing', (tester) async {
    desktop(tester);
    final state = await freshState(demo: true);
    await tester.pumpWidget(app(state));
    await tester.pumpAndSettle();

    state.go(MzIdx.count); // exactly what the settings entry used to ask for
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(state.index, MzIdx.dashboard);

    // A stale number that reached the store another way still paints a screen.
    state.index = 999;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ErrorWidget), findsNothing);
  });
}
