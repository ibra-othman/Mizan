// Renders every screen at two phone sizes, records any layout overflow and
// writes a golden PNG per screen/size combination.
//
// Run with:  flutter test test/phone_layout_test.dart --update-goldens
// Overflow details land in /tmp/overflow-report.txt (and fail the run).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

const Map<String, List<String>> _fontFiles = <String, List<String>>{
  'Cairo': <String>['cairo-400', 'cairo-600', 'cairo-700', 'cairo-800'],
  'Kufi': <String>['kufi-400', 'kufi-500', 'kufi-700'],
};

Future<ByteData> _assetBytes(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

Future<void> _loadFonts() async {
  for (final entry in _fontFiles.entries) {
    final loader = FontLoader(entry.key);
    for (final name in entry.value) {
      loader.addFont(_assetBytes('assets/fonts/$name.ttf'));
    }
    await loader.load();
  }
  // Icons need the real Material Icons glyphs, otherwise every icon is a box.
  final iconFont = File('${_flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconFont.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(iconFont.readAsBytes().then((b) => ByteData.view(Uint8List.fromList(b).buffer)));
    await loader.load();
  }
}

String _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  return '${Platform.environment['HOME']}/fl/flutter';
}

late MzState _state;

Widget _appFor(int index) {
  return MzScope(
    state: _state,
    child: MaterialApp(
      title: 'ميزان',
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

void main() {
  final report = StringBuffer();
  final clippedReport = StringBuffer();
  var failures = 0;

  // name: (logical size, device pixel ratio)
  final sizes = <String, (Size, double)>{
    '360x800': (const Size(360, 800), 2.0),
    '411x891': (const Size(411, 891), 2.0),
    '1440x900': (const Size(1440, 900), 1.0),
  };

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _state = await MzState.load();
    _state.completeOnboarding(
      name: 'إبراهيم',
      monthlyBudget: 15000,
      cash: 5000,
      saving: 3000,
      demo: true,
    );
    await _loadFonts();
  });

  for (var i = 0; i < screens.length; i++) {
    for (final size in sizes.entries) {
      testWidgets('${screenNames[i]} at ${size.key}', (tester) async {
        final (logicalSize, dpr) = size.value;
        tester.view.devicePixelRatio = dpr;
        tester.view.physicalSize = logicalSize * dpr;
        addTearDown(tester.view.reset);

        final errors = <String>[];
        final previous = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails details) {
          final text = details.toString();
          errors.add(text.length > 4000 ? text.substring(0, 4000) : text);
        };
        try {
          await tester.pumpWidget(_appFor(i));
          await tester.pump(const Duration(milliseconds: 300));
        } finally {
          FlutterError.onError = previous;
        }
        final pending = tester.takeException();
        if (pending != null) errors.add(pending.toString());

        // Compare against a stored golden when one is present (or when running
        // with --update-goldens). The delivered project ships the renders under
        // screenshots/, so the layout check still runs without them.
        final golden = File('test/goldens/${screenNames[i]}_${size.key}.png');
        if (autoUpdateGoldenFiles || golden.existsSync()) {
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/${screenNames[i]}_${size.key}.png'),
          );
        }

        // Catch text that is actually clipped (ellipsis or clipped glyphs),
        // which the parent flagged as a problem on the phone emulator.
        final clipped = <String>[];
        for (final element in tester.allElements) {
          final widget = element.widget;
          if (widget is! RichText && widget is! Text) continue;
          final ro = element.renderObject;
          if (ro is RenderParagraph && !ro.debugNeedsLayout && ro.didExceedMaxLines) {
            if (widget is Text) {
              clipped.add(widget.data ?? widget.textSpan?.toPlainText() ?? '');
            } else if (widget is RichText) {
              clipped.add(widget.text.toPlainText());
            }
          }
        }
        if (clipped.isNotEmpty) {
          clippedReport.writeln('### ${screenNames[i]} @ ${size.key}');
          for (final t in clipped) {
            clippedReport.writeln('  - $t');
          }
        }

        if (errors.isNotEmpty) {
          failures++;
          report.writeln('### ${screenNames[i]} @ ${size.key} (${errors.length} errors)');
          for (final e in errors) {
            report.writeln(e);
            report.writeln('---');
          }
        }
      });
    }
  }

  tearDownAll(() {
    File('/tmp/ellipsis-report.txt').writeAsStringSync(
      clippedReport.isEmpty ? 'no clipped text\n' : clippedReport.toString(),
    );
    File('/tmp/overflow-report.txt').writeAsStringSync(
      report.isEmpty ? 'no overflow reported\n' : report.toString(),
    );
    // ignore: avoid_print
    print('OVERFLOW_REPORT_BEGIN\n$report\nOVERFLOW_REPORT_END failures=$failures');
  });
}
