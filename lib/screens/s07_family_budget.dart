import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S07FamilyBudget extends StatelessWidget {
  const S07FamilyBudget({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'ميزانية الأسرة',
            sub: 'المتبقي والأيام ومؤشر الأمان، في شاشة واحدة.',
            icon: Icons.groups_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(height: 470, child: _RemainingPanel(compact: true)),
          const SizedBox(height: 14),
          const SizedBox(height: 320, child: _SafetyPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 340, child: _ItemsPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 360, child: _WeekPanel()),
          const SizedBox(height: 8),
        ],
      );
    }
    return FillBody(
      minHeight: 720,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: 'ميزانية الأسرة',
            sub: 'المتبقي والأيام ومؤشر الأمان، في شاشة واحدة.',
            icon: Icons.groups_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(
            height: 352,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 108, child: _RemainingPanel()),
                SizedBox(width: 16),
                Expanded(flex: 100, child: _SafetyPanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 110, child: _ItemsPanel()),
                SizedBox(width: 16),
                Expanded(flex: 100, child: _WeekPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RemainingPanel extends StatelessWidget {
  const _RemainingPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanelHead(
            title: 'المتبقي من ميزانية الشهر',
            icon: Icons.account_balance_wallet_outlined,
            trailing: InkWell(
              onTap: () => s.go(16),
              child: LinkMore('التفاصيل'),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(egp(s.left), style: mzt(size: 34, weight: FontWeight.w800, letterSpacing: -1)),
              const SizedBox(width: 6),
              Text('ج.م', style: mzt(size: 14, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          const SizedBox(height: 2),
          Text('من أصل ${egp(s.budget)} ج.م',
              style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
          const SizedBox(height: 12),
          BarLine(pct: s.leftPct, height: 9),
          const SizedBox(height: 10),
          Text(
              'صرفت ${egp(s.spent)} ج.م (${s.spentPct.round()}%) وفاضل ${s.daysLeft} يوم على آخر الشهر',
              style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
          const SizedBox(height: 14),
          if (compact)
            Column(
              children: [
                MiniStat(k: 'المصروف', v: egp(s.spent), unit: 'ج.م'),
                const SizedBox(height: 8),
                MiniStat(k: 'متبقي من الشهر', v: '${s.daysLeft}', unit: 'يوم'),
                const SizedBox(height: 8),
                MiniStat(k: 'المتاح في اليوم', v: egp(s.perDay), unit: 'ج.م'),
              ],
            )
          else
            Row(
              children: [
                Expanded(child: MiniStat(k: 'المصروف', v: egp(s.spent), unit: 'ج.م')),
                const SizedBox(width: 10),
                Expanded(child: MiniStat(k: 'متبقي من الشهر', v: '${s.daysLeft}', unit: 'يوم')),
                const SizedBox(width: 10),
                Expanded(child: MiniStat(k: 'المتاح في اليوم', v: egp(s.perDay), unit: 'ج.م')),
              ],
            ),
          const Spacer(),
          ImpactStrip(
            s.perDay <= 0
                ? 'الميزانية خلصت — أي مصروف جديد بيطلع من الاحتياطي.'
                : 'لو صرفت ${egp(s.perDay)} ج.م في اليوم، الشهر يقفل على الميزانية بالظبط.',
          ),
        ],
      ),
    );
  }
}

class _SafetyPanel extends StatelessWidget {
  const _SafetyPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final label = s.safety >= 80 ? 'آمن' : (s.safety >= 50 ? 'مستقر' : 'خطر');
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'مؤشر الأمان المالي', icon: Icons.shield_outlined),
          Gauge(pct: s.safety, valueLabel: '${s.safety.round()}%', caption: label),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0% خطر', style: mzt(size: 9.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF9AA7BC)))),
              Text('50%', style: mzt(size: 9.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF9AA7BC)))),
              Text('100% آمن', style: mzt(size: 9.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF9AA7BC)))),
            ],
          ),
          const Spacer(),
          CmpRow(label: 'المؤشر = 100 − نص نسبة الصرف', value: '${s.spentPct.round()}% صرف'),
          CmpRow(
              label: s.safety >= 80 ? 'آمن 80% وأكثر' : 'مستقر 50% إلى 79%',
              value: 'أنت هنا',
              border: false),
        ],
      ),
    );
  }
}

class _ItemsPanel extends StatelessWidget {
  const _ItemsPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final items = s.dashShares;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'أبرز البنود الشهر ده',
            icon: Icons.format_list_bulleted_rounded,
            trailing: InkWell(
              onTap: () => s.go(4),
              child: LinkMore('التقرير'),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final it in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(it.name,
                                    style: mzt(size: 12, weight: FontWeight.w700, color: Mz.ink2)),
                              ),
                              Text('${egp(it.amount)} ج.م',
                                  style: mzt(size: 12, weight: FontWeight.w800)),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 36,
                                child: Text('${it.pct.round()}%',
                                    textAlign: TextAlign.left,
                                    style: mzt(size: 11, weight: FontWeight.w700, color: Mz.muted)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          BarLine(pct: it.pct * 2.2, color: it.color, height: 7),
                        ],
                      ),
                    ),
                  if (items.isEmpty)
                    Text('مفيش مصاريف الشهر ده',
                        style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekPanel extends StatelessWidget {
  const _WeekPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final values = s.last7;
    final avg = s.avgLast7;
    final peak = s.maxDay;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'مصروف آخر 7 أيام', icon: Icons.bar_chart_rounded),
          MiniBars(values: values, height: 120),
          const SizedBox(height: 12),
          Text(
            peak > 0
                ? 'أعلى يوم في الأسبوع بـ${egp(peak)} ج.م، ${peak > s.perDay ? 'وده فوق المتاح اليومي بـ${egp(peak - s.perDay)} ج.م.' : 'وده جوّه المتاح اليومي.'}'
                : 'مفيش مصاريف مسجلة في آخر 7 أيام.',
            style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.7),
          ),
          const Spacer(),
          CmpRow(label: 'متوسط آخر 7 أيام', value: '${egp(avg)} ج.م'),
          CmpRow(label: 'المتاح في اليوم', value: '${egp(s.perDay)} ج.م', border: false),
        ],
      ),
    );
  }
}
