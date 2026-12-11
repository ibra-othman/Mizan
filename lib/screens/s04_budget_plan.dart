import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S04BudgetPlan extends StatelessWidget {
  const S04BudgetPlan({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'خطة الميزانية',
            sub: 'وزّع ميزانيتك الشهرية بذكاء، وخلي لكل جنيه مكان.',
            icon: Icons.pie_chart_outline,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const _PlanCard(compact: true),
          const SizedBox(height: 14),
          _SuggestionCard(scroll: false),
        ],
      );
    }
    return FillBody(
      minHeight: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: 'خطة الميزانية',
            sub: 'وزّع ميزانيتك الشهرية بذكاء، وخلي لكل جنيه مكان.',
            icon: Icons.pie_chart_outline,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 138, child: _PlanCard()),
                SizedBox(width: 16),
                Expanded(flex: 100, child: _SuggestionCard()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    double pct(double v) => s.budget <= 0 ? 0 : (v / s.budget * 100).clamp(0, 100);
    final unallocated =
        (s.budget - s.spent - s.savings - s.investments).clamp(-999999.0, 999999.0);
    final top = s.dashShares.take(4).toList();
    final rows = [
      _SliderRow(name: 'مصروف البيت', pct: pct(s.spent), amount: '${egp(s.spent)} ج.م', color: Mz.c(Color(0xFF1E3E78))),
      _SliderRow(name: 'الادخار', pct: pct(s.savings), amount: '${egp(s.savings)} ج.م', color: Mz.green2),
      _SliderRow(name: 'الاستثمار', pct: pct(s.investments), amount: '${egp(s.investments)} ج.م', color: Mz.amber2),
    ];
    return Panel(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PanelHead(title: 'توزيع الميزانية', icon: Icons.donut_small_rounded),
            if (compact)
              Column(
                children: [
                  Donut(
                    segments: [
                      DonutSeg(s.spent.clamp(1, double.infinity), Mz.c(Color(0xFF1E3E78))),
                      DonutSeg(s.savings.clamp(0, double.infinity), Mz.green2),
                      DonutSeg(s.investments.clamp(0, double.infinity), Mz.amber2),
                      if (unallocated > 0) DonutSeg(unallocated, Mz.c(Color(0xFFEDF1F8))),
                    ],
                    size: 168,
                    thickness: 22,
                    centerTop: egp(s.budget),
                    centerBottom: 'ج.م إجمالي',
                    centerTopSize: 20,
                  ),
                  const SizedBox(height: 18),
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    rows[i],
                  ],
                ],
              )
            else
              Row(
                children: [
                  Donut(
                    segments: [
                      DonutSeg(s.spent.clamp(1, double.infinity), Mz.c(Color(0xFF1E3E78))),
                      DonutSeg(s.savings.clamp(0, double.infinity), Mz.green2),
                      DonutSeg(s.investments.clamp(0, double.infinity), Mz.amber2),
                      if (unallocated > 0) DonutSeg(unallocated, Mz.c(Color(0xFFEDF1F8))),
                    ],
                    size: 190,
                    thickness: 24,
                    centerTop: egp(s.budget),
                    centerBottom: 'ج.م إجمالي',
                    centerTopSize: 22,
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[
                          if (i > 0) const SizedBox(height: 16),
                          rows[i],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: MiniStat(k: 'غير موزّع', v: egp(unallocated), unit: 'ج.م')),
                const SizedBox(width: 10),
                Expanded(child: MiniStat(k: 'المتاح في اليوم', v: egp(s.perDay), unit: 'ج.م')),
                const SizedBox(width: 10),
                Expanded(child: MiniStat(k: 'متبقي من الشهر', v: '${s.daysLeft}', unit: 'يوم')),
              ],
            ),
            const SizedBox(height: 18),
            Text('أكبر بنود المصروف الشهر ده',
                style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.ink)),
            const SizedBox(height: 10),
            for (final it in top)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(it.name,
                              style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.ink2)),
                        ),
                        Text('${egp(it.amount)} ج.م', style: mzt(size: 11.5, weight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    BarLine(pct: it.pct * 2.2, color: it.color, height: 7),
                  ],
                ),
              ),
            if (top.isEmpty)
              Text('مفيش مصاريف متسجلة الشهر ده',
                  style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 16),
            Text('التوزيع بيتحدّث لوحده من المصاريف المسجلة.',
                style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2)),
            const SizedBox(height: 12),
            Btn(
              label: 'عدّل حدود الفئات',
              icon: Icons.tune_rounded,
              onTap: () => _editLimits(context, s),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({required this.name, required this.pct, required this.amount, required this.color});

  final String name;
  final double pct;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(name, style: mzt(size: 12, weight: FontWeight.w700, color: Mz.ink2)),
            ),
            Text('${pct.round()}%', style: mzt(size: 12, weight: FontWeight.w800)),
            SizedBox(
              width: 78,
              child: Text(amount,
                  textAlign: TextAlign.left,
                  style: mzt(size: 11.5, color: Mz.muted)),
            ),
          ],
        ),
        const SizedBox(height: 7),
        SizedBox(
          height: 16,
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Mz.c(Color(0xFFEDF1F8)),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (pct / 100).clamp(0.0, 1.0),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
                ),
              ),
              Align(
                alignment: Alignment((pct / 100).clamp(0.0, 1.0) * 2 - 1, 0),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Mz.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x2E0F1B33), blurRadius: 6, offset: Offset(0, 2))],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({this.scroll = true});

  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final saving = s.budget * 0.2;
    final invest = s.budget * 0.1;
    final spend = s.budget * 0.7;
    return Panel(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Mz.c(Color(0xFFFFF7E8)), Mz.c(Color(0xFFFDF0DC))],
      ),
      borderColor: Mz.creamLine,
      child: _wrap(Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined, size: 18, color: Mz.amber),
                SizedBox(width: 8),
                Text('اقتراح ميزان',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Mz.ink)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'الأفضل تخلي 20% على الأقل للادخار و10% للاستثمار، عشان تبني أمان مالي على المدى الطويل.',
              style: mzt(size: 12, weight: FontWeight.w600, color: Mz.c(Color(0xFF6A5220)), height: 1.75),
            ),
            const SizedBox(height: 14),
            AiItem('20% ادخار = ${egp(saving)} ج.م شهريًا'),
            const SizedBox(height: 8),
            AiItem('10% استثمار = ${egp(invest)} ج.م شهريًا'),
            const SizedBox(height: 8),
            AiItem('70% مصروف = ${egp(spend)} ج.م'),
            const SizedBox(height: 14),
            CmpRow(label: 'مؤشر الأمان', value: '${s.safety.round()}%', up: s.safety >= 60),
            CmpRow(label: 'الادخار الحالي', value: '${egp(s.savings)} ج.م', up: s.savings >= saving),
            CmpRow(label: 'المصروف المتوقع آخر الشهر', value: '${egp(s.forecast)} ج.م',
                up: s.forecast <= s.budget),
            CmpRow(label: 'المتبقي من الميزانية', value: '${egp(s.left)} ج.م', up: s.left > 0, border: false),
            const SizedBox(height: 12),
            Text(
              'لو الادخار قل عن 15%، الشهر اللي بعده بيبقى أصعب، وده اللي بيخلي الميزانية تلف في مكانها.',
              style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.c(Color(0xFF6A5220)), height: 1.7),
            ),
            const SizedBox(height: 14),
            Text('لو مشيت على الخطة دي',
                style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.ink)),
            const SizedBox(height: 4),
            CmpRow(label: 'بعد 3 شهور', value: '${egp(s.savings + saving * 3)} ج.م'),
            CmpRow(label: 'بعد 6 شهور', value: '${egp(s.savings + saving * 6)} ج.م'),
            CmpRow(label: 'بعد سنة', value: '${egp(s.savings + saving * 12)} ج.م', border: false),
            const SizedBox(height: 12),
            Btn(
              label: 'طبّق الاقتراح',
              kind: BtnKind.amber,
              icon: Icons.bolt_outlined,
              onTap: () {
                s.setLimit('housing', s.budget * 0.28);
                s.setLimit('food', s.budget * 0.22);
                s.setLimit('transport', s.budget * 0.08);
                s.setLimit('education', s.budget * 0.06);
                s.setLimit('fun', s.budget * 0.06);
                showMzSnack(context, 'حدود الفئات اتظبطت على 70% من الميزانية');
              },
            ),
          ]),
        ),
    );
  }

  Widget _wrap(Widget child) => scroll ? SingleChildScrollView(child: child) : child;
}

Future<void> _editLimits(BuildContext context, MzState s) async {
  final controllers = {
    for (final c in kCats) c.id: TextEditingController(text: (s.limits[c.id] ?? 0).round().toString())
  };
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('حدود الفئات', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 360,
        height: 380,
        child: ListView(
          children: [
            for (final c in kCats)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Icon(c.icon, size: 16, color: c.color),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 96,
                      child: Text(c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: mzt(size: 11.5, weight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MzTextField(
                        hint: 'الحد',
                        controller: controllers[c.id],
                        height: 40,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('إلغاء', style: mzt(size: 12.5, weight: FontWeight.w700, color: Mz.muted)),
        ),
        TextButton(
          onPressed: () {
            for (final c in kCats) {
              final v = double.tryParse(controllers[c.id]!.text.trim()) ?? 0;
              s.setLimit(c.id, v);
            }
            Navigator.of(ctx).pop();
            showMzSnack(context, 'حدود الفئات اتحدثت');
          },
          child: Text('حفظ', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}
