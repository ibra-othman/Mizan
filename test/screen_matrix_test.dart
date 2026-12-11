// One picture of every screen, in both themes, with a full sample month and
// with an empty ledger:  screenshots/nav-audit/<ledger>_<theme>_<screen>.png
//
// Run with:  flutter test test/screen_matrix_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mizan_app/main.dart';
import 'package:mizan_app/navigation.dart';

import 'audit_support.dart';

Future<void> shot(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('matrix-root')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final file = File('screenshots/nav-audit/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(loadFonts);

  for (final demo in <bool>[true, false]) {
    for (final dark in <bool>[false, true]) {
      final ledger = demo ? 'demo' : 'empty';
      final theme = dark ? 'dark' : 'light';

      testWidgets('pictures: $ledger ledger, $theme theme', (tester) async {
        desktop(tester);
        final state = await freshState(demo: demo);
        state.setDark(dark);
        await tester.pumpWidget(RepaintBoundary(
          key: const ValueKey('matrix-root'),
          child: MizanApp(state: state),
        ));
        await tester.pumpAndSettle();

        for (var i = 0; i < MzIdx.count; i++) {
          state.go(i);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'screen ${slugs[i]} threw');
          await shot(tester, '${ledger}_${theme}_${slugs[i]}');
        }
      });
    }
  }
}
