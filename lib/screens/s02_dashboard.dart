import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/calendar.dart';
import '../widgets/charts.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/responsive.dart';
import '../widgets/ui.dart';

class S02Dashboard extends StatefulWidget {
  const S02Dashboard({super.key});

  @override
  State<S02Dashboard> createState() => _S02DashboardState();
}

class _S02DashboardState extends State<S02Dashboard> {
  /// The month the calendar panel shows. The two arrows and the month chip all
  /// move it, and every figure inside the panel is recomputed from it.
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _showMonth(DateTime m) => setState(() => _month = DateTime(m.year, m.month));

  void _pickMonth(BuildContext context) => showMonthPickerSheet(
        context,
        selected: _month,
        onPick: _showMonth,
      );

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) return _phone(context, s);
    final fresh = s.txs.isEmpty && s.bills.isEmpty && s.goals.isEmpty;
    return FillBody(
      minHeight: fresh ? 900 : 800,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _greet(context, s),
          if (fresh) ...[
            const SizedBox(height: 14),
            const _StartStrip(),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  key: const ValueKey('stat-budget'),
                  kind: StatKind.navy,
                  label: 'الميزانية الشهرية',
                  value: egp(s.budget),
                  sub: s.monthName,
                  icon: Icons.account_balance_wallet_outlined,
                  tapHint: 'افتح خطة الميزانية',
                  onTap: () => s.go(3),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: StatCard(
                  key: const ValueKey('stat-spent'),
                  kind: StatKind.mint,
                  label: 'المصروف حتى الآن',
                  value: egp(s.spent),
                  sub: '${s.spentPct.round()}% من الميزانية',
                  icon: Icons.receipt_long_outlined,
                  tapHint: 'افتح تفاصيل المصروف',
                  onTap: () => showSpentSheet(context),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: StatCard(
                  key: const ValueKey('stat-left'),
                  kind: StatKind.cream,
                  label: 'المتبقي',
                  value: egp(s.left),
                  sub: 'فاضل ${s.daysLeft} يوم',
                  icon: Icons.savings_outlined,
                  tapHint: 'افتح تفاصيل المتبقي',
                  onTap: () => showLeftSheet(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 330,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 100, child: _calendarPanel(context)),
                const SizedBox(width: 16),
                const Expanded(flex: 100, child: _InvestCard()),
                const SizedBox(width: 16),
                const Expanded(flex: 118, child: _SpendPanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 96, child: _GoalPanel()),
                SizedBox(width: 16),
                Expanded(flex: 136, child: _TxPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Single-column layout for a phone-width window.
  Widget _phone(BuildContext context, MzState s) {
    return PhoneBody(
      children: [
        _greet(context, s, compact: true),
        if (s.txs.isEmpty && s.bills.isEmpty && s.goals.isEmpty) ...[
          const SizedBox(height: 14),
          const _StartStrip(compact: true),
        ],
        const SizedBox(height: 14),
        StatCard(
          key: const ValueKey('stat-budget'),
          kind: StatKind.navy,
          label: 'الميزانية الشهرية',
          value: egp(s.budget),
          sub: s.monthName,
          icon: Icons.account_balance_wallet_outlined,
          tapHint: 'افتح خطة الميزانية',
          onTap: () => s.go(3),
        ),
        const SizedBox(height: 10),
        StatCard(
          key: const ValueKey('stat-spent'),
          kind: StatKind.mint,
          label: 'المصروف حتى الآن',
          value: egp(s.spent),
          sub: '${s.spentPct.round()}% من الميزانية',
          icon: Icons.receipt_long_outlined,
          tapHint: 'افتح تفاصيل المصروف',
          onTap: () => showSpentSheet(context),
        ),
        const SizedBox(height: 10),
        StatCard(
          key: const ValueKey('stat-left'),
          kind: StatKind.cream,
          label: 'المتبقي',
          value: egp(s.left),
          sub: 'فاضل ${s.daysLeft} يوم',
          icon: Icons.savings_outlined,
          tapHint: 'افتح تفاصيل المتبقي',
          onTap: () => showLeftSheet(context),
        ),
        const SizedBox(height: 14),
        SizedBox(height: 380, child: _calendarPanel(context)),
        const SizedBox(height: 14),
        const SizedBox(height: 300, child: _InvestCard()),
        const SizedBox(height: 14),
        const SizedBox(height: 390, child: _SpendPanel(compact: true)),
        const SizedBox(height: 14),
        const SizedBox(height: 300, child: _GoalPanel()),
        const SizedBox(height: 14),
        const SizedBox(height: 360, child: _TxPanel()),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _calendarPanel(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: MonthCalendar(
        month: _month,
        onMonthChanged: _showMonth,
        onDayTap: (day) => showDaySheet(context, day),
      ),
    );
  }

  Widget _greet(BuildContext context, MzState s, {bool compact = false}) {
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                    text: 'أهلاً يا ${s.userName}',
                    style: mzt(size: 22, weight: FontWeight.w800, height: 1.35)),
                const TextSpan(text: ' 👋', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text('خلّي ميزانيتك تكفي الشهر كله، وابدأ من النهارده.',
              style: mzt(size: 12.5, weight: FontWeight.w500, color: Mz.muted)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: MonthPill(
              monthLabel(_month),
              key: const ValueKey('month-pill'),
              onTap: () => _pickMonth(context),
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                        text: 'أهلاً يا ${s.userName}',
                        style: mzt(size: 26, weight: FontWeight.w800, height: 1.35)),
                    const TextSpan(text: ' 👋', style: TextStyle(fontSize: 22)),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text('خلّي ميزانيتك تكفي الشهر كله، وابدأ من النهارده.',
                  style: mzt(size: 13, weight: FontWeight.w500, color: Mz.muted)),
            ],
          ),
        ),
        const SizedBox(width: 20),
        MonthPill(
          monthLabel(_month),
          key: const ValueKey('month-pill'),
          onTap: () => _pickMonth(context),
        ),
      ],
    );
  }
}

class _SpendPanel extends StatelessWidget {
  const _SpendPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final shares = s.dashShares;
    final segments = [
      for (final c in shares) DonutSeg(c.amount, c.color),
      if (shares.isEmpty) DonutSeg(1, Mz.c(Color(0xFFEDF1F8))),
    ];
    final legend = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final c in shares.take(5))
          InkWell(
            key: ValueKey('legend-${c.id}'),
            onTap: () => showCategorySheet(context, c.id),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.5, horizontal: 2),
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: c.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: mzt(size: 12, weight: FontWeight.w600, color: Mz.ink2)),
                  ),
                  Text('${egp(c.amount)} ج.م', style: mzt(size: 11.5, weight: FontWeight.w700)),
                  SizedBox(
                    width: 38,
                    child: Text('${c.pct.round()}%',
                        textAlign: TextAlign.left, style: mzt(size: 11, color: Mz.muted)),
                  ),
                ],
              ),
            ),
          ),
        if (shares.isEmpty)
          Text('لسه مفيش مصاريف الشهر ده',
              style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
      ],
    );
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'نظرة على المصروفات',
            icon: Icons.pie_chart_outline,
            trailing: _link(context, 'التفاصيل', () => s.go(4)),
          ),
          if (compact)
            Expanded(
              child: Column(
                children: [
                  Donut(
                    segments: segments,
                    size: 168,
                    thickness: 22,
                    centerTop: '${s.spentPct.round()}%',
                    centerBottom: 'من الميزانية',
                  ),
                  const SizedBox(height: 14),
                  Expanded(child: SingleChildScrollView(child: legend)),
                ],
              ),
            )
          else
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Donut(
                      segments: segments,
                      size: 186,
                      thickness: 22,
                      centerTop: '${s.spentPct.round()}%',
                      centerBottom: 'من الميزانية',
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(child: SingleChildScrollView(child: legend)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InvestCard extends StatelessWidget {
  const _InvestCard();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final total = s.savingsTotal;
    final pctOfBudget = s.budget <= 0 ? 0.0 : (total / s.budget * 100).clamp(0, 100).toDouble();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Mz.c(Color(0xFFEAF7EE)), Mz.c(Color(0xFFD9F0E2)), Mz.c(Color(0xFFCBEBD8))],
          stops: [0.0, 0.45, 1.0],
        ),
        borderRadius: BorderRadius.circular(Mz.radiusLg),
        border: Border.all(color: Mz.c(Color(0xFFC4E4D2))),
        boxShadow: Mz.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الاستثمار والادخار',
                        style: mzt(size: 15, weight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text('ابدأ صح، ومستقبلك يبقى أأمن',
                        style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.c(Color(0xFF3F6E56)))),
                  ],
                ),
              ),
              Icon(Icons.eco_outlined, size: 18, color: Mz.green),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stat(Icons.receipt_long_outlined, '${(100 - pctOfBudget).round()}%', 'مصروف'),
              const SizedBox(width: 10),
              _stat(Icons.savings_outlined,
                  s.budget <= 0 ? '0%' : '${(s.savings / s.budget * 100).round()}%', 'ادخار'),
              const SizedBox(width: 10),
              _stat(Icons.trending_up_rounded,
                  s.budget <= 0 ? '0%' : '${(s.investments / s.budget * 100).round()}%', 'استثمار'),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text('ادخار واستثمار الشهر',
                    style: mzt(size: 11, weight: FontWeight.w700, color: Mz.c(Color(0xFF3F6E56)))),
              ),
              Text('${egp(total)} ج.م', style: mzt(size: 12.5, weight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 6),
          BarLine(pct: pctOfBudget, color: Mz.green, height: 7),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Btn(
              label: 'التفاصيل',
              kind: BtnKind.dark,
              icon: Icons.arrow_back_rounded,
              height: 38,
              onTap: () => s.go(5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: Mz.surface.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Mz.c(Color(0xFFC4E4D2))),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: Mz.green),
            const SizedBox(height: 5),
            Text(value, style: mzt(size: 17, weight: FontWeight.w800, color: Mz.c(Color(0xFF1E4A34)))),
            Text(label,
                style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.c(Color(0xFF4E7A63)))),
          ],
        ),
      ),
    );
  }
}

class _GoalPanel extends StatelessWidget {
  const _GoalPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final goal = s.goals.isEmpty ? null : (s.goals.toList()..sort((a, b) => b.pct.compareTo(a.pct))).first;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'هدف الادخار', icon: Icons.flag_outlined),
          if (goal == null)
            Expanded(
              child: Center(
                child: Text('مفيش هدف بعد — أضف هدف من شاشة الأهداف.',
                    textAlign: TextAlign.center,
                    style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
              ),
            )
          else ...[
            Row(
              children: [
                Ring(pct: goal.pct * 100, size: 104, thickness: 10),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.name, style: mzt(size: 13, weight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('${egp(goal.saved)} من ${egp(goal.target)} ج.م',
                          style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted)),
                      const SizedBox(height: 10),
                      BarLine(pct: goal.pct * 100, height: 8),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
                'بتدّخر ${egp(goal.monthly)} ج.م كل شهر، وتخلص الهدف في ${monthLabel(goal.due)}.',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
          ],
          const Spacer(),
          Btn(
            label: 'زوّد الادخار',
            kind: BtnKind.ghost,
            height: 44,
            onTap: () => s.go(16),
          ),
        ],
      ),
    );
  }
}

class _TxPanel extends StatelessWidget {
  const _TxPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final list = [...s.txs]..sort((a, b) => b.date.compareTo(a.date));
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'آخر المعاملات',
            icon: Icons.receipt_long_outlined,
            trailing: _link(context, 'كل المعاملات', () => s.go(2)),
          ),
          for (final t in list.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: InkWell(
                key: ValueKey('dash-tx-${t.id}'),
                onTap: () => showTransactionSheet(context, t),
                borderRadius: BorderRadius.circular(12),
                child: TxRow(
                  icon: catById(t.catId).icon,
                  title: t.title,
                  sub: '${catById(t.catId).name} • ${relativeDay(t.date)}',
                  amount: '${t.isIn ? '+' : '-'}${egp(t.amount)} ج.م',
                  isIn: t.isIn,
                  iconBg: t.isIn ? Mz.mintBg : Mz.creamBg,
                  iconColor: t.isIn ? Mz.green : Mz.amber,
                ),
              ),
            ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text('مفيش معاملات لسه — أضف أول معاملة.',
                  style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
            ),
        ],
      ),
    );
  }
}

Widget _link(BuildContext context, String text, VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: LinkMore(text),
    ),
  );
}


/// Shown only while the book is empty: says what to do next instead of leaving
/// a dashboard of zeros with no explanation.
class _StartStrip extends StatelessWidget {
  const _StartStrip({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final body = Row(
      children: [
        IconBox(icon: Icons.edit_note_rounded, size: 38, radius: 11, iconSize: 19),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('دفترك لسه فاضي',
                  style: mzt(size: 13.5, weight: FontWeight.w800, height: 1.4)),
              const SizedBox(height: 2),
              Text('سجّل أول مصروف أو دخل، وميزان هيحسب الميزانية والتقارير لوحده.',
                  style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        if (compact)
          Icon(Icons.arrow_back_rounded, size: 16, color: Mz.acc)
        else ...[
          Btn(
            label: 'سجّل معاملة',
            icon: Icons.add_rounded,
            height: 38,
            onTap: () => s.go(2),
          ),
          const SizedBox(width: 8),
          Btn(
            label: 'شهر تجريبي',
            kind: BtnKind.outline,
            height: 38,
            onTap: () {
              s.seedDemo();
              showMzSnack(context, 'الشهر التجريبي اتحمّل');
            },
          ),
        ],
      ],
    );
    return InkWell(
      key: const ValueKey('dashboard-start'),
      onTap: () => s.go(2),
      borderRadius: BorderRadius.circular(Mz.radiusLg),
      child: Panel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderColor: Mz.creamLine,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Mz.creamBg, Mz.surface],
        ),
        child: body,
      ),
    );
  }
}
