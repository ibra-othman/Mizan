// Walks every screen and fails if anything that looks pressable has no
// handler. A control that is intentionally switched off must also look
// switched off (wrapped in Opacity/IgnorePointer), which is what the
// `_looksDisabled` check allows for.
//
// Run with:  flutter test test/no_dead_controls_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
import 'package:mizan_app/state.dart';
import 'package:mizan_app/theme.dart';
import 'package:mizan_app/widgets/shell.dart';
import 'package:mizan_app/widgets/ui.dart';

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
];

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

Widget appFor(int index) {
  return MzScope(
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
      home: AppShell(
        index: index,
        onSelect: (_) {},
        fullBleed: index == 0,
        child: screens[index],
      ),
    ),
  );
}

/// True when an ancestor makes the control look switched off, so having no
/// handler is the honest state.
bool _looksDisabled(Element element) {
  var disabled = false;
  element.visitAncestorElements((ancestor) {
    final w = ancestor.widget;
    if (w is Opacity && w.opacity < 1) {
      disabled = true;
      return false;
    }
    if (w is IgnorePointer && w.ignoring) {
      disabled = true;
      return false;
    }
    return true;
  });
  return disabled;
}

/// The handler a pressable widget is expected to carry, or null when the
/// widget is not one of the pressable kinds.
bool? _handlerState(Widget w) {
  if (w is InkWell) return w.onTap != null;
  if (w is GestureDetector) {
    return w.onTap != null ||
        w.onTapDown != null ||
        w.onLongPress != null ||
        w.onHorizontalDragUpdate != null ||
        w.onHorizontalDragStart != null ||
        w.onVerticalDragUpdate != null ||
        w.onPanUpdate != null;
  }
  if (w is IconButton) return w.onPressed != null;
  if (w is TextButton) return w.onPressed != null;
  if (w is ElevatedButton) return w.onPressed != null;
  if (w is OutlinedButton) return w.onPressed != null;
  if (w is Btn) return w.onTap != null;
  if (w is StatCard) return w.onTap != null;
  if (w is MonthPill) return w.onTap != null;
  if (w is MzSwitch) return w.onTap != null;
  return null;
}

String _labelOf(Widget w) {
  if (w is Btn) return 'Btn("${w.label}")';
  if (w is StatCard) return 'StatCard("${w.label}")';
  if (w is MonthPill) return 'MonthPill("${w.text}")';
  if (w is IconButton) return 'IconButton(${w.tooltip ?? ''})';
  return w.runtimeType.toString();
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

  for (var i = 0; i < screens.length; i++) {
    for (final entry in <String, Size>{
      '360x800': const Size(360, 800),
      '1440x900': const Size(1440, 900),
    }.entries) {
      testWidgets('${screenNames[i]} has no dead controls at ${entry.key}', (tester) async {
        tester.view.devicePixelRatio = entry.key == '360x800' ? 2.0 : 1.0;
        tester.view.physicalSize = entry.value * tester.view.devicePixelRatio;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(appFor(i));
        await tester.pumpAndSettle();

        final dead = <String>[];
        var pressables = 0;
        for (final element in tester.allElements) {
          final w = element.widget;
          final has = _handlerState(w);
          if (has == null) continue;
          pressables++;
          if (has) continue;
          if (_looksDisabled(element)) continue;
          dead.add(_labelOf(w));
        }

        expect(dead, isEmpty,
            reason: '${screenNames[i]} @ ${entry.key}: ${dead.length} pressable '
                'widget(s) without a handler: ${dead.join(', ')}');
        expect(pressables, greaterThan(0),
            reason: '${screenNames[i]} should expose at least one pressable control');
      });
    }
  }
}
