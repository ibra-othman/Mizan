import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/s00_onboarding.dart';
import 'screens/s01_login.dart';
import 'screens/s02_dashboard.dart';
import 'screens/s03_add_transaction.dart';
import 'screens/s04_budget_plan.dart';
import 'screens/s05_reports.dart';
import 'screens/s06_investment.dart';
import 'screens/s07_family_budget.dart';
import 'screens/s08_voice_entry.dart';
import 'screens/s09_what_if.dart';
import 'screens/s10_small_business.dart';
import 'screens/s11_assistant_reports.dart';
import 'screens/s12_two_accounts.dart';
import 'screens/s13_bills.dart';
import 'screens/s14_goals.dart';
import 'screens/s15_sharing.dart';
import 'screens/s16_lock_privacy.dart';
import 'screens/s17_transfer.dart';
import 'screens/s18_settings.dart';
import 'navigation.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets/lock.dart';
import 'widgets/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await MzState.load();
  runApp(MizanApp(state: state));
}

class MizanApp extends StatelessWidget {
  const MizanApp({super.key, required this.state});

  final MzState state;

  @override
  Widget build(BuildContext context) {
    return MzScope(state: state, child: const _ThemedApp());
  }
}

/// Rebuilds the whole tree when the light/dark choice changes: the key change
/// remounts the app so every colour token is read again.
class _ThemedApp extends StatelessWidget {
  const _ThemedApp();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    Mz.dark = s.dark;
    return MaterialApp(
      key: ValueKey<String>('mizan-${s.dark ? 'dark' : 'light'}'),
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
      home: const _Gate(),
    );
  }
}

/// One screen per number in [MzIdx], in that order: index 0 is the login
/// screen, index 17 is the settings screen. The sidebar and every `go(...)`
/// call name these numbers through [MzIdx], so nothing can ask for a screen
/// past the end of this list.
const List<Widget> mzScreens = <Widget>[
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

class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    assert(mzScreens.length == MzIdx.count,
        'mzScreens has ${mzScreens.length} entries but MzIdx.count is ${MzIdx.count}');
    // A brand-new install starts with the registration, not with a filled-in
    // dashboard that belongs to nobody.
    if (!s.onboarded) return const OnboardingScreen();
    if (s.locked) return const LockScreen();
    // A screen number with no screen behind it must never paint a red screen
    // (that is what the settings entry did). Land on the dashboard instead.
    final i = (s.index >= 0 && s.index < mzScreens.length) ? s.index : MzIdx.dashboard;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (s.canGoBack) {
          s.back();
        } else if (s.index != MzIdx.dashboard) {
          s.go(MzIdx.dashboard);
        }
      },
      child: AppShell(
        index: i,
        onSelect: s.go,
        fullBleed: i == MzIdx.login,
        child: mzScreens[i],
      ),
    );
  }
}
