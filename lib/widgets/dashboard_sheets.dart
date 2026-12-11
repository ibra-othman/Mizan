import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import 'ui.dart';

/// The bottom sheets behind the dashboard's tappable parts: the three stat
/// cards, the calendar days, the month chip and the transaction rows.
///
/// Everything is read from [MzState] when the sheet builds, so a sheet can
/// never disagree with the cards behind it. Days with no transactions say so
/// instead of showing a fake row.

const List<String> _weekdaysAr = [
  'الأحد',
  'الإتنين',
  'التلات',
  'الأربع',
  'الخميس',
  'الجمعة',
  'السبت',
];

String _weekdayName(DateTime d) => _weekdaysAr[d.weekday % 7];

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

Future<T?> _openSheet<T>(
  BuildContext context, {
  required Key key,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Mz.page,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.82),
        child: SingleChildScrollView(
          key: key,
          padding: EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: builder(ctx),
        ),
      ),
    ),
  );
}

Widget _head(
  BuildContext ctx, {
  required IconData icon,
  required String title,
  required String sub,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      IconBox(icon: icon, size: 34, radius: 11, iconSize: 17),
      SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: mzt(size: 14.5, weight: FontWeight.w800, height: 1.35)),
            SizedBox(height: 2),
            Text(sub,
                style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.5)),
          ],
        ),
      ),
      InkWell(
        onTap: () => Navigator.of(ctx).pop(),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Mz.surface,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Mz.line),
          ),
          child: Icon(Icons.close_rounded, size: 15, color: Mz.muted),
        ),
      ),
    ],
  );
}

Widget _box(String k, String v, {Color? color}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    decoration: BoxDecoration(
      color: Mz.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Mz.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(k,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mzt(size: 10, weight: FontWeight.w700, color: Mz.muted)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(v, maxLines: 1, style: mzt(size: 13.5, weight: FontWeight.w800, color: color)),
        ),
      ],
    ),
  );
}

Widget _card({required Widget child}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(
      color: Mz.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Mz.line),
    ),
    child: child,
  );
}

Widget _sectionTitle(String text, {String? trailing}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: mzt(size: 12, weight: FontWeight.w800, color: Mz.ink2)),
        ),
        if (trailing != null)
          Text(trailing, style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.muted)),
      ],
    ),
  );
}

Widget _txLine(MzTx t) {
  final cat = catById(t.catId);
  return Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: TxRow(
      icon: cat.icon,
      title: t.title,
      sub: '${cat.name} • ${t.method}',
      amount: '${t.isIn ? '+' : '-'}${egp(t.amount)} ج.م',
      isIn: t.isIn,
      iconBg: t.isIn ? Mz.mintBg : Mz.softBlue,
      iconColor: t.isIn ? Mz.green : Mz.acc,
    ),
  );
}

/// One day of the calendar: the real transactions recorded that day, split by
/// account, plus any bill due on it. An empty day says it is empty.
Future<void> showDaySheet(BuildContext context, DateTime day) {
  return _openSheet<void>(context, key: const ValueKey('day-sheet'), builder: (ctx) {
    final s = MzScope.of(ctx);
    final all = [for (final t in s.txs) if (_sameDay(t.date, day)) t]
      ..sort((a, b) => b.date.compareTo(a.date));
    final family = [for (final t in all) if (t.account == 'family') t];
    final business = [for (final t in all) if (t.account != 'family') t];
    final bills = [for (final b in s.bills) if (_sameDay(b.due, day)) b];
    final now = DateTime.now();
    final isToday = _sameDay(day, now);
    final isFuture =
        DateTime(day.year, day.month, day.day).isAfter(DateTime(now.year, now.month, now.day));
    final spent = s.spentIn(family);
    final income = s.incomeIn(family);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _head(
          ctx,
          icon: Icons.event_note_outlined,
          title: '${_weekdayName(day)} ${arDate(day)}',
          sub: all.isEmpty
              ? (isToday ? 'النهارده • مفيش معاملات لسه' : 'مفيش معاملات في اليوم ده')
              : '${isToday ? 'النهارده • ' : ''}${all.length} معاملة مسجّلة',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _box('مصروف البيت', '${egp(spent)} ج.م', color: Mz.amber)),
            const SizedBox(width: 8),
            Expanded(child: _box('دخل البيت', '${egp(income)} ج.م', color: Mz.green)),
            const SizedBox(width: 8),
            Expanded(child: _box('كل المعاملات', '${all.length}', color: Mz.acc)),
          ],
        ),
        if (bills.isNotEmpty) ...[
          const SizedBox(height: 12),
          _sectionTitle('التزامات مستحقة في اليوم ده'),
          for (final b in bills)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _card(
                child: Row(
                  children: [
                    IconBox(
                      icon: kBillIcons[b.icon] ?? Icons.receipt_outlined,
                      size: 30,
                      radius: 10,
                      iconSize: 15,
                      bg: Mz.creamBg,
                      color: Mz.amber,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.name, style: mzt(size: 12, weight: FontWeight.w800)),
                          Text(b.paid ? 'اتدفع خلاص' : 'لسه مستحق',
                              style: mzt(
                                  size: 10.5,
                                  weight: FontWeight.w600,
                                  color: b.paid ? Mz.green : Mz.amber)),
                        ],
                      ),
                    ),
                    Text('${egp(b.amount)} ج.م',
                        style: mzt(size: 12.5, weight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 12),
        if (all.isEmpty)
          _card(
            child: Column(
              children: [
                Icon(Icons.receipt_long_outlined, size: 26, color: Mz.muted2),
                const SizedBox(height: 8),
                Text('مفيش معاملات مسجّلة في اليوم ده',
                    textAlign: TextAlign.center,
                    style: mzt(size: 12.5, weight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                    isFuture
                        ? 'اليوم لسه جاي — أول ما تسجّل فيه مصروف هيظهر هنا.'
                        : 'اليوم عدّى من غير أي مصروف مسجّل.',
                    textAlign: TextAlign.center,
                    style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
              ],
            ),
          )
        else ...[
          if (family.isNotEmpty) ...[
            _sectionTitle('حساب البيت', trailing: '${egp(spent)} ج.م مصروف'),
            for (final t in family) _txLine(t),
          ],
          if (business.isNotEmpty) ...[
            const SizedBox(height: 4),
            _sectionTitle('حساب المشروع', trailing: '${business.length} معاملة'),
            for (final t in business) _txLine(t),
          ],
        ],
        const SizedBox(height: 10),
        Btn(
          label: 'أضف معاملة',
          icon: Icons.add_rounded,
          height: 44,
          onTap: () {
            Navigator.of(ctx).pop();
            s.go(2);
          },
        ),
      ],
    );
  });
}

/// The month a screen is talking about: real totals for that month, so the
/// date chip answers "what is this month?" on every screen.
Future<void> showMonthSummarySheet(BuildContext context, {DateTime? month}) {
  return _openSheet<void>(context, key: const ValueKey('month-sheet'), builder: (ctx) {
    final s = MzScope.of(ctx);
    final m = month ?? s.monthStart;
    final txs = s.familyMonth(m);
    final spent = s.spentIn(txs);
    final income = s.incomeIn(txs);
    final left = s.budget - spent;
    final days = DateTime(m.year, m.month + 1, 0).day;
    final avg = spent / days;
    final pct = s.budget <= 0 ? 0.0 : (spent / s.budget * 100);
    final isCurrent = m.year == s.now.year && m.month == s.now.month;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _head(
          ctx,
          icon: Icons.calendar_month_outlined,
          title: monthLabel(m),
          sub: isCurrent
              ? 'الشهر الحالي • ${txs.length} معاملة على حساب البيت'
              : '${txs.length} معاملة على حساب البيت في الشهر ده',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _box('الميزانية', '${egp(s.budget)} ج.م')),
            const SizedBox(width: 8),
            Expanded(child: _box('المصروف', '${egp(spent)} ج.م', color: Mz.amber)),
            const SizedBox(width: 8),
            Expanded(
                child: _box('المتبقي', '${egp(left)} ج.م', color: left < 0 ? Mz.red : Mz.green)),
          ],
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${pct.round()}% من الميزانية',
                        style: mzt(size: 11.5, weight: FontWeight.w800)),
                  ),
                  Text('${egp(avg)} ج.م متوسط اليوم',
                      style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted)),
                ],
              ),
              const SizedBox(height: 7),
              BarLine(pct: pct, color: pct > 100 ? Mz.amber : Mz.green, height: 8),
              const SizedBox(height: 9),
              Text(
                  'دخل الشهر ${egp(income)} ج.م • $days يوم • ${txs.length} معاملة',
                  style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Btn(
          label: 'افتح التقارير',
          icon: Icons.bar_chart_rounded,
          height: 44,
          onTap: () {
            Navigator.of(ctx).pop();
            s.setPeriod(0);
            s.go(4);
          },
        ),
      ],
    );
  });
}

/// What the "المصروف حتى الآن" card opens: the month's spending broken down by
/// the categories the transactions actually use.
Future<void> showSpentSheet(BuildContext context) {
  return _openSheet<void>(context, key: const ValueKey('spent-sheet'), builder: (ctx) {
    final s = MzScope.of(ctx);
    final expenses = [for (final t in s.familyTxs) if (t.kind == TxKind.expense) t];
    final elapsed = s.daysInMonth == 0 ? 0.0 : s.now.day / s.daysInMonth * 100;
    final shares = s.dashShares;
    final ahead = s.spentPct > elapsed + 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _head(
          ctx,
          icon: Icons.receipt_long_outlined,
          title: 'المصروف حتى الآن',
          sub: '${s.monthName} • ${expenses.length} معاملة على حساب البيت',
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(egp(s.spent), style: mzt(size: 26, weight: FontWeight.w800)),
                  const SizedBox(width: 4),
                  Text('ج.م', style: mzt(size: 12.5, weight: FontWeight.w700)),
                  const Spacer(),
                  Text('من ${egp(s.budget)} ج.م',
                      style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
                ],
              ),
              const SizedBox(height: 9),
              BarLine(pct: s.spentPct, color: ahead ? Mz.amber : Mz.green, height: 9),
              const SizedBox(height: 9),
              Text(
                  'صرفت ${s.spentPct.round()}% من الميزانية في ${elapsed.round()}% من أيام الشهر.',
                  style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ChipSoft(
                  ahead ? 'مصروفك سابق الشهر' : 'مصروفك متوافق مع الشهر',
                  bg: ahead ? Mz.creamBg : Mz.mintBg,
                  fg: ahead ? Mz.amber : Mz.green,
                  height: 24,
                  size: 10,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionTitle('أعلى الفئات', trailing: '${shares.length} فئة'),
        if (shares.isEmpty)
          _card(
            child: Text('مفيش مصاريف مسجّلة الشهر ده لسه.',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
          )
        else
          for (final c in shares.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration:
                            BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(3)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(c.name, style: mzt(size: 12, weight: FontWeight.w700)),
                      ),
                      Text('${egp(c.amount)} ج.م',
                          style: mzt(size: 12, weight: FontWeight.w800)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 32,
                        child: Text('${c.pct.round()}%',
                            textAlign: TextAlign.left,
                            style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  BarLine(pct: c.pct, color: c.color, height: 6),
                ],
              ),
            ),
        const SizedBox(height: 6),
        Btn(
          label: 'افتح التقارير',
          icon: Icons.bar_chart_rounded,
          height: 44,
          onTap: () {
            Navigator.of(ctx).pop();
            s.setPeriod(0);
            s.go(4);
          },
        ),
      ],
    );
  });
}

/// What the "المتبقي" card opens: the daily allowance left, and the bills that
/// still have to come out of it.
Future<void> showLeftSheet(BuildContext context) {
  return _openSheet<void>(context, key: const ValueKey('left-sheet'), builder: (ctx) {
    final s = MzScope.of(ctx);
    final due = [for (final b in s.bills) if (!b.paid && b.due.year == s.now.year && b.due.month == s.now.month) b]
      ..sort((a, b) => a.due.compareTo(b.due));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _head(
          ctx,
          icon: Icons.savings_outlined,
          title: 'المتبقي من ميزانية ${s.monthName}',
          sub: 'فاضل ${s.daysLeft} يوم في الشهر',
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(egp(s.left), style: mzt(size: 26, weight: FontWeight.w800)),
                  const SizedBox(width: 4),
                  Text('ج.م', style: mzt(size: 12.5, weight: FontWeight.w700)),
                  const Spacer(),
                  Text('${s.leftPct.round()}% من الميزانية',
                      style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
                ],
              ),
              const SizedBox(height: 9),
              BarLine(pct: s.leftPct, height: 9),
              const SizedBox(height: 9),
              Text(
                  'يعني ${egp(s.perDay)} ج.م كل يوم لحد آخر الشهر، والباقي بعد الالتزامات ${egp(s.reserve)} ج.م.',
                  style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _sectionTitle('التزامات لسه مستحقة',
            trailing: '${egp(s.unpaidThisMonth)} ج.م'),
        if (due.isEmpty)
          _card(
            child: Text('مفيش التزامات مستحقة الشهر ده — كله متسجّل مدفوع.',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
          )
        else
          for (final b in due)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _card(
                child: Row(
                  children: [
                    IconBox(
                      icon: kBillIcons[b.icon] ?? Icons.receipt_outlined,
                      size: 30,
                      radius: 10,
                      iconSize: 15,
                      bg: Mz.creamBg,
                      color: Mz.amber,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.name, style: mzt(size: 12, weight: FontWeight.w800)),
                          Text('مستحق ${arDateShort(b.due)}',
                              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                        ],
                      ),
                    ),
                    Text('${egp(b.amount)} ج.م',
                        style: mzt(size: 12.5, weight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 6),
        Btn(
          label: 'خطة الميزانية',
          icon: Icons.pie_chart_outline,
          height: 44,
          onTap: () {
            Navigator.of(ctx).pop();
            s.go(3);
          },
        ),
      ],
    );
  });
}

/// Picks the month the calendar panel shows. Each row carries the real total
/// spent in that month, so the choice is informed before it is made.
Future<void> showMonthPickerSheet(
  BuildContext context, {
  required DateTime selected,
  required ValueChanged<DateTime> onPick,
}) {
  return _openSheet<void>(context, key: const ValueKey('month-picker'), builder: (ctx) {
    final s = MzScope.of(ctx);
    final now = DateTime.now();
    final months = [for (var i = 11; i >= 0; i--) DateTime(now.year, now.month - i)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _head(
          ctx,
          icon: Icons.calendar_month_outlined,
          title: 'اختار الشهر',
          sub: 'التقويم والإجماليات بيتغيروا على الشهر اللي تختاره',
        ),
        const SizedBox(height: 12),
        for (final m in months)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              key: ValueKey('pick-month-${m.year}-${m.month}'),
              onTap: () {
                Navigator.of(ctx).pop();
                onPick(m);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  color: (m.year == selected.year && m.month == selected.month)
                      ? Mz.softBlue
                      : Mz.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: (m.year == selected.year && m.month == selected.month)
                          ? Mz.c(Color(0xFFCFDCF4))
                          : Mz.line),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(monthLabel(m),
                          style: mzt(size: 12.5, weight: FontWeight.w700)),
                    ),
                    Text('${egp(s.spentIn(s.familyMonth(m)))} ج.م',
                        style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
                    if (m.year == selected.year && m.month == selected.month) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.check_circle_rounded, size: 16, color: Mz.green),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  });
}

/// A single transaction's full record, opened from the dashboard's list.
Future<void> showTransactionSheet(BuildContext context, MzTx tx) {
  return _openSheet<void>(context, key: const ValueKey('tx-sheet'), builder: (ctx) {
    final s = MzScope.of(ctx);
    final cat = catById(tx.catId);
    final monthSpent = s.spentIn([
      for (final t in s.familyTxs)
        if (t.kind == TxKind.expense && t.catId == tx.catId) t
    ]);
    final share = s.spent <= 0 ? 0.0 : (monthSpent / s.spent * 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _head(
          ctx,
          icon: cat.icon,
          title: tx.title,
          sub: '${cat.name} • ${tx.account == 'family' ? 'حساب البيت' : 'حساب المشروع'}',
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('${tx.isIn ? '+' : '-'}${egp(tx.amount)}',
                      style: mzt(
                          size: 26,
                          weight: FontWeight.w800,
                          color: tx.isIn ? Mz.green : Mz.red)),
                  const SizedBox(width: 4),
                  Text('ج.م', style: mzt(size: 12.5, weight: FontWeight.w700)),
                  const Spacer(),
                  ChipSoft(tx.kind == TxKind.income ? 'دخل' : 'مصروف',
                      bg: tx.isIn ? Mz.mintBg : Mz.creamBg,
                      fg: tx.isIn ? Mz.green : Mz.amber,
                      height: 24,
                      size: 10),
                ],
              ),
              const SizedBox(height: 10),
              _kv('التاريخ', '${_weekdayName(tx.date)} ${arDate(tx.date)}'),
              _kv('طريقة الدفع', tx.method),
              if (tx.note.isNotEmpty) _kv('ملاحظة', tx.note),
              if (!tx.isIn)
                _kv('من مصروف الشهر', '${share.round()}% من مصروف ${cat.name}',
                    last: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Btn(
          label: 'كل معاملات ${cat.name}',
          icon: Icons.receipt_long_outlined,
          kind: BtnKind.ghost,
          height: 44,
          onTap: () {
            Navigator.of(ctx).pop();
            showCategorySheet(context, cat.id);
          },
        ),
      ],
    );
  });
}

Widget _kv(String k, String v, {bool last = false}) {
  return Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(k, style: mzt(size: 11, weight: FontWeight.w700, color: Mz.muted)),
        ),
        Expanded(
          child: Text(v, style: mzt(size: 11.5, weight: FontWeight.w700, height: 1.5)),
        ),
      ],
    ),
  );
}

/// Every transaction of one category this month, with the category total.
Future<void> showCategorySheet(BuildContext context, String catId) {
  return _openSheet<void>(context, key: const ValueKey('category-sheet'), builder: (ctx) {
    final s = MzScope.of(ctx);
    final cat = catById(catId);
    final list = [for (final t in s.familyTxs) if (t.catId == catId) t]
      ..sort((a, b) => b.date.compareTo(a.date));
    final spent = s.spentIn(list);
    final total = s.spent;
    final pct = total <= 0 ? 0.0 : spent / total * 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _head(
          ctx,
          icon: cat.icon,
          title: cat.name,
          sub: '${s.monthName} • ${list.length} معاملة',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _box('المصروف', '${egp(spent)} ج.م', color: Mz.amber)),
            const SizedBox(width: 8),
            Expanded(child: _box('من مصروف الشهر', '${pct.round()}%', color: Mz.acc)),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          _card(
            child: Text('مفيش معاملات على الفئة دي الشهر ده.',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
          )
        else
          for (final t in list) _txLine(t),
        const SizedBox(height: 8),
        Btn(
          label: 'أضف معاملة على الفئة دي',
          icon: Icons.add_rounded,
          height: 44,
          onTap: () {
            Navigator.of(ctx).pop();
            s.go(2);
          },
        ),
      ],
    );
  });
}
