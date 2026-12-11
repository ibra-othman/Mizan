// Sidebar audit, one combination per file: demo ledger, light theme.
//
// Taps every sidebar entry from every screen (17 x 17) plus the logout row, and
// fails if any of them throws or lands on the wrong screen. One combination per
// file because a single test process cannot hold all four on a 2 GB machine.
//
// Run with:  flutter test test/sidebar_audit_demo_light_test.dart
import 'package:flutter_test/flutter_test.dart';

import 'audit_support.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('every sidebar entry opens from every screen: demo, light', (tester) async {
    await runSidebarAudit(tester, demo: true, dark: false);
  });
}
