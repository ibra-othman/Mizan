import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'navigation.dart';

/// Everything the app knows, kept in one place and saved on the device.
///
/// The screens read from this store and call its methods; every number that
/// appears on screen is derived from [txs], [goals], [bills] and the balances
/// below, so adding a transaction moves the dashboard, the reports and the
/// safety score at the same time.
class MzState extends ChangeNotifier {
  MzState._(this._prefs);

  static const String storageKey = 'mizan_state_v2';

  /// The store the first build wrote its demo data into. It is dropped on
  /// load so an install of that build starts clean, like a fresh download.
  static const String legacyKey = 'mizan_state_v1';

  final SharedPreferences _prefs;

  // ---------------------------------------------------------------- profile
  /// Empty until the person finishes the first-run registration.
  String userName = '';
  bool onboarded = false;

  /// Appearance + where the numbers came from.
  bool dark = false;
  bool demoData = false;

  // --------------------------------------------------------------- balances
  double budget = 0; // monthly family budget
  double wallet = 0; // cash available outside the budget plan
  double savings = 0; // savings bucket (certificate)
  double investments = 0; // fund + stocks
  double fund = 0;
  double stocks = 0;

  // ------------------------------------------------------------- business
  double unitCost = 45;
  double unitPrice = 80;
  double fixedCosts = 3500;
  double unitsPerDay = 10;
  double unitsPerMonth = 160;

  // --------------------------------------------------------------- records
  List<MzTx> txs = [];
  List<MzGoal> goals = [];
  List<MzBill> bills = [];
  Map<String, double> limits = {};

  /// Simple on/off settings, all persisted.
  Map<String, bool> flags = {
    'pinLock': false,
    'biometric': false,
    'hideAmounts': false,
    // Alerts show their real numbers out of the box; the toggle in
    // «القفل والخصوصية» (and inside the alerts sheet) masks them again.
    'hideNotifs': false,
    'protectedExport': true,
    'reminders': true,
  };

  String pin = '';
  bool locked = false;

  // ------------------------------------------------------------ ui state
  int reportPeriod = 0; // 0 this month, 1 last month, 2 this year
  String whatIfItem = 'موبايل جديد';
  double whatIfAmount = 4000;

  // navigation (not persisted)
  int index = 1;
  final List<int> _history = [];

  // ------------------------------------------------------------- lifecycle
  static Future<MzState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final s = MzState._(prefs);
    await prefs.remove(legacyKey);
    s._restore();
    return s;
  }

  void _restore() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) {
      // A brand-new install: nothing is registered and nothing is recorded.
      _reset();
      _save();
      return;
    }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      userName = j['userName'] as String? ?? userName;
      onboarded = j['onboarded'] as bool? ?? false;
      dark = j['dark'] as bool? ?? false;
      demoData = j['demoData'] as bool? ?? false;
      budget = (j['budget'] as num?)?.toDouble() ?? budget;
      wallet = (j['wallet'] as num?)?.toDouble() ?? wallet;
      savings = (j['savings'] as num?)?.toDouble() ?? savings;
      investments = (j['investments'] as num?)?.toDouble() ?? investments;
      fund = (j['fund'] as num?)?.toDouble() ?? fund;
      stocks = (j['stocks'] as num?)?.toDouble() ?? stocks;
      unitCost = (j['unitCost'] as num?)?.toDouble() ?? unitCost;
      unitPrice = (j['unitPrice'] as num?)?.toDouble() ?? unitPrice;
      fixedCosts = (j['fixedCosts'] as num?)?.toDouble() ?? fixedCosts;
      unitsPerDay = (j['unitsPerDay'] as num?)?.toDouble() ?? unitsPerDay;
      unitsPerMonth = (j['unitsPerMonth'] as num?)?.toDouble() ?? unitsPerMonth;
      pin = j['pin'] as String? ?? pin;
      reportPeriod = (j['reportPeriod'] as num?)?.toInt() ?? 0;
      whatIfItem = j['whatIfItem'] as String? ?? whatIfItem;
      whatIfAmount = (j['whatIfAmount'] as num?)?.toDouble() ?? whatIfAmount;
      txs = [
        for (final t in (j['txs'] as List? ?? const []))
          MzTx.fromJson(t as Map<String, dynamic>)
      ];
      goals = [
        for (final g in (j['goals'] as List? ?? const []))
          MzGoal.fromJson(g as Map<String, dynamic>)
      ];
      bills = [
        for (final b in (j['bills'] as List? ?? const []))
          MzBill.fromJson(b as Map<String, dynamic>)
      ];
      limits = {
        for (final e in (j['limits'] as Map? ?? const {}).entries)
          e.key as String: (e.value as num).toDouble()
      };
      flags = {
        ...flags,
        for (final e in (j['flags'] as Map? ?? const {}).entries)
          e.key as String: e.value as bool
      };
      locked = j['locked'] as bool? ?? false;
    } catch (_) {
      _reset();
    }
  }

  /// Everything a brand-new install holds: no profile, no records.
  void _reset() {
    userName = '';
    onboarded = false;
    demoData = false;
    budget = 0;
    wallet = 0;
    savings = 0;
    investments = 0;
    fund = 0;
    stocks = 0;
    unitCost = 45;
    unitPrice = 80;
    fixedCosts = 3500;
    unitsPerDay = 10;
    unitsPerMonth = 160;
    txs = [];
    goals = [];
    bills = [];
    limits = {};
    flags = {
      'pinLock': false,
      'biometric': false,
      'hideAmounts': false,
      'hideNotifs': false,
      'protectedExport': true,
      'reminders': true,
    };
    pin = '';
    locked = false;
    reportPeriod = 0;
    whatIfItem = 'موبايل جديد';
    whatIfAmount = 4000;
    index = 1;
    _history.clear();
  }

  /// Fills the app with the sample month so it can be shown off, and remembers
  /// that these numbers are samples (the settings screen says so and can drop
  /// them again).
  void seedDemo() {
    final now = DateTime.now();
    txs = seedTransactions(now);
    goals = seedGoals(now);
    bills = seedBills(now);
    limits = {'housing': 4000, 'food': 3200, 'transport': 1500, 'education': 1200, 'fun': 1600};
    if (budget <= 0) budget = 15000;
    if (wallet <= 0) wallet = 5000;
    if (savings <= 0) savings = 3000;
    investments = 1500;
    fund = 1000;
    stocks = 500;
    demoData = true;
    _changed();
  }

  /// Drops the sample month and keeps the person's own profile and balances.
  void clearDemo() {
    txs = [];
    goals = [];
    bills = [];
    limits = {};
    demoData = false;
    _changed();
  }

  /// First-run registration.
  void completeOnboarding({
    required String name,
    required double monthlyBudget,
    required double cash,
    required double saving,
    required bool demo,
  }) {
    userName = name.trim();
    budget = monthlyBudget;
    wallet = cash;
    savings = saving;
    onboarded = true;
    index = 1;
    _history.clear();
    _save();
    if (demo) {
      seedDemo();
    } else {
      notifyListeners();
    }
  }

  /// Wipes every record and the profile, then lands on the first-run screen.
  Future<void> clearAll() async {
    final keepDark = dark;
    await _prefs.remove(storageKey);
    _reset();
    dark = keepDark;
    _save();
    notifyListeners();
  }

  void setDark(bool value) {
    dark = value;
    _changed();
  }

  void setBudget(double v) {
    budget = v < 0 ? 0 : v;
    _changed();
  }

  void setWallet(double v) {
    wallet = v < 0 ? 0 : v;
    _changed();
  }

  void setSavings(double v) {
    savings = v < 0 ? 0 : v;
    _changed();
  }

  void _save() {
    final j = {
      'userName': userName,
      'onboarded': onboarded,
      'dark': dark,
      'demoData': demoData,
      'budget': budget,
      'wallet': wallet,
      'savings': savings,
      'investments': investments,
      'fund': fund,
      'stocks': stocks,
      'unitCost': unitCost,
      'unitPrice': unitPrice,
      'fixedCosts': fixedCosts,
      'unitsPerDay': unitsPerDay,
      'unitsPerMonth': unitsPerMonth,
      'pin': pin,
      'reportPeriod': reportPeriod,
      'whatIfItem': whatIfItem,
      'whatIfAmount': whatIfAmount,
      'txs': [for (final t in txs) t.toJson()],
      'goals': [for (final g in goals) g.toJson()],
      'bills': [for (final b in bills) b.toJson()],
      'limits': limits,
      'flags': flags,
      'locked': locked,
    };
    _prefs.setString(storageKey, jsonEncode(j));
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  // ------------------------------------------------------------------ time
  DateTime get now => DateTime.now();
  DateTime get monthStart => DateTime(now.year, now.month);
  int get daysInMonth => DateTime(now.year, now.month + 1, 0).day;
  int get daysLeft => (daysInMonth - now.day).clamp(1, 31);
  String get monthName => monthLabel(now);

  // ------------------------------------------------------------ navigation
  void go(int i) {
    // There is no screen behind a number outside the list: ignore it instead of
    // letting it reach `mzScreens[i]`.
    if (i < 0 || i >= MzIdx.count) return;
    if (i == index) return;
    _history.add(index);
    if (_history.length > 24) _history.removeAt(0);
    index = i;
    notifyListeners();
  }

  void back() {
    if (_history.isEmpty) {
      index = MzIdx.dashboard;
    } else {
      index = _history.removeLast();
    }
    notifyListeners();
  }

  bool get canGoBack => _history.isNotEmpty;

  // -------------------------------------------------------------- records
  List<MzTx> familyMonth(DateTime month) => [
        for (final t in txs)
          if (t.account == 'family' &&
              t.date.year == month.year &&
              t.date.month == month.month)
            t
      ];

  List<MzTx> get familyTxs => familyMonth(now);

  List<MzTx> get businessTxs => [
        for (final t in txs)
          if (t.account == 'business' &&
              t.date.year == now.year &&
              t.date.month == now.month)
            t
      ];

  /// Transactions included by the report period switch.
  List<MzTx> periodTxs(int period) {
    if (period == 0) return familyMonth(now);
    if (period == 1) return familyMonth(DateTime(now.year, now.month - 1));
    return [
      for (final t in txs)
        if (t.account == 'family' && t.date.year == now.year) t
    ];
  }

  double spentIn(List<MzTx> list) => list
      .where((t) => t.kind == TxKind.expense)
      .fold(0.0, (a, t) => a + t.amount);

  double incomeIn(List<MzTx> list) => list
      .where((t) => t.kind == TxKind.income)
      .fold(0.0, (a, t) => a + t.amount);

  double get spent => spentIn(familyTxs);
  double get spentPrev => spentIn(familyMonth(DateTime(now.year, now.month - 1)));
  double get spentYear => spentIn([
        for (final t in txs)
          if (t.account == 'family' && t.date.year == now.year) t
      ]);

  double get left => budget - spent;
  double get spentPct => budget <= 0 ? 0 : (spent / budget * 100).clamp(0, 999);
  double get leftPct => budget <= 0 ? 0 : (left / budget * 100).clamp(0, 100);
  double get perDay => left <= 0 ? 0 : left / daysLeft;

  /// 100 minus half the spent share: simple, monotone, and shown in the UI.
  double get safety => (100 - spentPct / 2).clamp(0, 100);

  /// Money already spent plus the bills still due this month.
  double get forecast => spent + unpaidThisMonth;
  double get forecastPct => budget <= 0 ? 0 : (forecast / budget * 100).clamp(0, 999);
  double get reserve => budget - forecast;

  double get unpaidThisMonth => bills
      .where((b) => !b.paid && b.due.year == now.year && b.due.month == now.month)
      .fold(0.0, (a, b) => a + b.amount);

  double get billsTotal =>
      bills.fold(0.0, (a, b) => a + b.amount);
  double get billsPaid => bills
      .where((b) => b.paid)
      .fold(0.0, (a, b) => a + b.amount);

  double get savingsTotal => savings + investments;
  double get goalsSaved => goals.fold(0.0, (a, g) => a + g.saved);
  double get goalsMonthly => goals.fold(0.0, (a, g) => a + g.monthly);

  double get businessRevenue => incomeIn(businessTxs);
  double get businessCosts => spentIn(businessTxs);
  double get businessProfit => businessRevenue - businessCosts;

  double get businessBreakEven =>
      (unitPrice - unitCost) <= 0 ? 0 : (fixedCosts / (unitPrice - unitCost)).ceilToDouble();
  double get businessMargin => unitPrice - unitCost;
  double get businessMarginPct =>
      unitPrice <= 0 ? 0 : (businessMargin / unitPrice * 100);

  List<MzGoal> get activeGoals => goals;

  // ----------------------------------------------------------- categories
  List<CatShare> shares(List<MzTx> list) {
    final total = spentIn(list);
    final byCat = <String, double>{};
    for (final t in list.where((t) => t.kind == TxKind.expense)) {
      byCat[t.catId] = (byCat[t.catId] ?? 0) + t.amount;
    }
    final out = [
      for (final c in kCats)
        if ((byCat[c.id] ?? 0) > 0)
          CatShare(
            id: c.id,
            name: c.name,
            amount: byCat[c.id]!,
            pct: total <= 0 ? 0 : (byCat[c.id]! / total * 100),
            color: c.color,
            icon: c.icon,
          )
    ];
    out.sort((a, b) => b.amount.compareTo(a.amount));
    return out;
  }

  List<CatShare> get dashShares => shares(familyTxs);
  List<CatShare> get reportShares => shares(periodTxs(reportPeriod));

  double get reportTotal => spentIn(periodTxs(reportPeriod));
  String get periodLabel =>
      const ['هذا الشهر', 'الشهر اللي فات', 'السنة دي'][reportPeriod.clamp(0, 2)];

  /// Spend per day of the current month, for the calendar and the bars.
  Map<int, double> get dailySpend {
    final map = <int, double>{};
    for (final t in familyTxs.where((t) => t.kind == TxKind.expense)) {
      map[t.date.day] = (map[t.date.day] ?? 0) + t.amount;
    }
    return map;
  }

  /// Last seven days of spending (oldest first), used by the bar charts.
  List<double> get last7 {
    final out = <double>[];
    for (var i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final sum = familyTxs
          .where((t) =>
              t.kind == TxKind.expense &&
              t.date.year == d.year &&
              t.date.month == d.month &&
              t.date.day == d.day)
          .fold(0.0, (a, t) => a + t.amount);
      out.add(sum);
    }
    return out;
  }

  double get avgLast7 {
    final l = last7;
    final sum = l.fold(0.0, (a, v) => a + v);
    return sum / 7;
  }

  double get maxDay => last7.fold(0.0, (a, v) => v > a ? v : a);

  /// Monthly totals for the trend chart: last five months from saved history,
  /// the current month computed live.
  List<double> get trend {
    final out = <double>[];
    for (var i = 5; i >= 1; i--) {
      final m = DateTime(now.year, now.month - i);
      out.add(spentIn(familyMonth(m)));
    }
    out.add(spent);
    return out;
  }

  List<String> get trendLabels {
    final out = <String>[];
    for (var i = 5; i >= 1; i--) {
      final m = DateTime(now.year, now.month - i);
      out.add(monthNamesAr[m.month - 1]);
    }
    out.add(monthNamesAr[now.month - 1]);
    return out;
  }

  // ------------------------------------------------------------- mutations
  String _id() => 'tx-${DateTime.now().microsecondsSinceEpoch}';

  void addTransaction({
    required String title,
    required String catId,
    required double amount,
    required TxKind kind,
    required String account,
    required DateTime date,
    String method = 'كاش',
    String note = '',
  }) {
    txs.insert(
      0,
      MzTx(
        id: _id(),
        title: title,
        catId: catId,
        amount: amount,
        kind: kind,
        account: account,
        date: date,
        method: method,
        note: note,
      ),
    );
    _changed();
  }

  /// Moves money between the user's own buckets. This is not spending, so the
  /// monthly budget does not move.
  bool transfer({
    required double amount,
    required String target, // 'goal:<id>' | 'savings' | 'investment'
  }) {
    if (amount <= 0 || amount > wallet) return false;
    wallet -= amount;
    if (target == 'savings') {
      savings += amount;
    } else if (target == 'investment') {
      investments += amount;
      fund += amount;
    } else if (target.startsWith('goal:')) {
      final id = target.substring(5);
      final g = goals.firstWhere((g) => g.id == id, orElse: () => goals.first);
      g.saved += amount;
    }
    _changed();
    return true;
  }

  bool invest(double amount, String product) {
    if (amount <= 0 || amount > wallet) return false;
    wallet -= amount;
    if (product == 'certificate') {
      savings += amount;
    } else if (product == 'fund') {
      fund += amount;
      investments += amount;
    } else {
      stocks += amount;
      investments += amount;
    }
    _changed();
    return true;
  }

  void addGoal({
    required String name,
    required double target,
    required double monthly,
    required DateTime due,
  }) {
    goals.add(MzGoal(
      id: 'g-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      target: target,
      saved: 0,
      monthly: monthly,
      due: due,
    ));
    _changed();
  }

  void depositToGoal(String id, double amount) {
    final g = goals.firstWhere((g) => g.id == id);
    g.saved += amount;
    _changed();
  }

  void deleteGoal(String id) {
    goals.removeWhere((g) => g.id == id);
    _changed();
  }

  /// Paying a bill records a real transaction, so the dashboard moves.
  void payBill(String id) {
    final b = bills.firstWhere((b) => b.id == id);
    if (b.paid) return;
    b.paid = true;
    addTransaction(
      title: 'دفع ${b.name}',
      catId: 'housing',
      amount: b.amount,
      kind: TxKind.expense,
      account: 'family',
      date: DateTime.now(),
      method: 'محفظة إلكترونية',
      note: 'دفع التزام',
    );
  }

  void addBill({required String name, required double amount, required DateTime due}) {
    bills.add(MzBill(
      id: 'b-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      amount: amount,
      due: due,
      icon: 'bolt',
    ));
    _changed();
  }

  void setLimit(String catId, double value) {
    limits[catId] = value;
    _changed();
  }

  void setFlag(String key, bool value) {
    flags[key] = value;
    _changed();
  }

  void setPeriod(int p) {
    reportPeriod = p;
    _changed();
  }

  void setWhatIf(String item, double amount) {
    whatIfItem = item;
    whatIfAmount = amount;
    _changed();
  }

  void setBusiness({
    double? unitCost,
    double? unitPrice,
    double? fixedCosts,
    double? unitsPerDay,
    double? unitsPerMonth,
  }) {
    if (unitCost != null) this.unitCost = unitCost;
    if (unitPrice != null) this.unitPrice = unitPrice;
    if (fixedCosts != null) this.fixedCosts = fixedCosts;
    if (unitsPerDay != null) this.unitsPerDay = unitsPerDay;
    if (unitsPerMonth != null) this.unitsPerMonth = unitsPerMonth;
    _changed();
  }

  void setPin(String value) {
    pin = value;
    _changed();
  }

  void lock() {
    if (pin.isEmpty) return; // nothing to unlock with yet
    locked = true;
    _changed();
  }

  bool unlock(String value) {
    if (pin.isEmpty || value != pin) return false;
    locked = false;
    _changed();
    return true;
  }

  void renameUser(String name) {
    userName = name;
    _changed();
  }

  /// The whole month as plain text, used by the copy/export buttons.
  String reportText({bool hideAmounts = false}) {
    String m(double v) => hideAmounts ? '***' : '${egp(v)} ج.م';
    final b = StringBuffer()
      ..writeln('ميزان — تقرير $monthName')
      ..writeln('الميزانية الشهرية: ${m(budget)}')
      ..writeln('المصروف: ${m(spent)} (${spentPct.round()}%)')
      ..writeln('المتبقي: ${m(left)} • فاضل $daysLeft يوم')
      ..writeln('مؤشر الأمان: ${safety.round()}%')
      ..writeln('الادخار: ${m(savings)} • الاستثمار: ${m(investments)}')
      ..writeln('الالتزامات الجاية: ${m(unpaidThisMonth)}')
      ..writeln('المتوقع آخر الشهر: ${m(forecast)}')
      ..writeln()
      ..writeln('أعلى الفئات:');
    for (final c in reportShares.take(5)) {
      b.writeln('- ${c.name}: ${m(c.amount)} (${c.pct.round()}%)');
    }
    return b.toString().trimRight();
  }
}

class CatShare {
  const CatShare({
    required this.id,
    required this.name,
    required this.amount,
    required this.pct,
    required this.color,
    required this.icon,
  });

  final String id;
  final String name;
  final double amount;
  final double pct;
  final Color color;
  final IconData icon;
}

/// Hands the store to every screen and rebuilds them when it changes.
class MzScope extends InheritedNotifier<MzState> {
  const MzScope({super.key, required MzState state, required super.child})
      : super(notifier: state);

  static MzState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MzScope>();
    assert(scope != null, 'MzScope is missing above this widget');
    return scope!.notifier!;
  }
}
