import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S10SmallBusiness extends StatelessWidget {
  const S10SmallBusiness({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'إدارة المشروع الصغير',
            sub: 'التكلفة والسعر والهامش، ونقطة التعادل بالأرقام.',
            icon: Icons.storefront_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(height: 600, child: _UnitPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 380, child: _BreakEvenPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 430, child: _PacePanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 300, child: _SensitivityPanel()),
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
            title: 'إدارة المشروع الصغير',
            sub: 'التكلفة والسعر والهامش، ونقطة التعادل بالأرقام.',
            icon: Icons.storefront_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(
            height: 372,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 108, child: _UnitPanel()),
                SizedBox(width: 16),
                Expanded(flex: 100, child: _BreakEvenPanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 100, child: _PacePanel()),
                SizedBox(width: 16),
                Expanded(flex: 108, child: _SensitivityPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitPanel extends StatelessWidget {
  const _UnitPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PanelHead(
              title: 'أرقام الوحدة',
              icon: Icons.straighten_rounded,
              trailing: InkWell(
                onTap: () => _editNumbers(context, s),
                child: LinkMore('تعديل'),
              ),
            ),
            MzStatStrip(
              children: [
                MiniStat(k: 'تكلفة الوحدة', v: egp(s.unitCost), unit: 'ج.م'),
                MiniStat(k: 'سعر البيع', v: egp(s.unitPrice), unit: 'ج.م'),
                MiniStat(k: 'التكاليف الثابتة', v: egp(s.fixedCosts), unit: 'ج.م'),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text('هامش الربح للوحدة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
                ),
                Text('${egp(s.businessMargin)} ج.م',
                    style: mzt(size: 13, weight: FontWeight.w800)),
                const SizedBox(width: 8),
                ChipSoft('${s.businessMarginPct.round()}% من السعر', height: 22, size: 10),
              ],
            ),
            const SizedBox(height: 8),
            BarLine(pct: s.businessMarginPct, height: 9, color: Mz.green),
            const SizedBox(height: 14),
            MzStatStrip(
              children: [
                MiniStat(k: 'نقطة التعادل', v: egp(s.businessBreakEven), unit: 'وحدة'),
                MiniStat(
                    k: 'إيراد التعادل',
                    v: egp(s.businessBreakEven * s.unitPrice),
                    unit: 'ج.م'),
                MiniStat(
                    k: 'تكلفة التعادل',
                    v: egp(s.businessBreakEven * s.unitCost + s.fixedCosts),
                    unit: 'ج.م'),
              ],
            ),
            const SizedBox(height: 14),
            Btn(
              label: 'عدّل أرقام الوحدة',
              kind: BtnKind.outline,
              icon: Icons.tune_rounded,
              height: 40,
              onTap: () => _editNumbers(context, s),
            ),
            const SizedBox(height: 10),
            ImpactStrip(
              s.businessMargin > 0
                  ? 'من أول وحدة ${egp(s.businessBreakEven + 1)} كل جنيه ربح صافي.'
                  : 'السعر أقل من التكلفة — المشروع بيخسر على كل وحدة.',
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakEvenPanel extends StatelessWidget {
  const _BreakEvenPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'نقطة التعادل', icon: Icons.show_chart_rounded),
          Row(
            children: [
              _legend(Mz.green2, 'الإيراد'),
              const SizedBox(width: 14),
              _legend(Mz.amber, 'التكلفة'),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: BreakEvenChart(
              units: s.businessBreakEven.round(),
              unitPrice: s.unitPrice,
              unitCost: s.unitCost,
              fixedCosts: s.fixedCosts,
            ),
          ),
          const SizedBox(height: 8),
          Text(
              'عند ${egp(s.businessBreakEven)} وحدة الإيراد يساوي التكلفة. فوق الرقم ده المشروع بيبدأ يكسب.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: mzt(size: 11, weight: FontWeight.w700, color: Mz.ink2)),
      ],
    );
  }
}

class _PacePanel extends StatelessWidget {
  const _PacePanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final profit = s.unitsPerMonth * s.businessMargin - s.fixedCosts;
    final daysToBreak = s.unitsPerDay <= 0 ? 0.0 : s.businessBreakEven / s.unitsPerDay;
    final pct = s.businessBreakEven <= 0
        ? 0.0
        : (s.unitsPerMonth / s.businessBreakEven * 100).clamp(0, 200).toDouble();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'لو المشروع مشي بالسرعة دي', icon: Icons.speed_rounded),
          MzStatStrip(
            children: [
              MiniStat(k: 'الوحدات في اليوم', v: egp(s.unitsPerDay), unit: 'وحدة'),
              MiniStat(k: 'الوصول للتعادل', v: daysToBreak.round().toString(), unit: 'أيام'),
              MiniStat(k: 'ربح آخر الشهر', v: egp(profit), unit: 'ج.م'),
            ],
          ),
          const SizedBox(height: 14),
          BarLine(pct: pct, height: 9, color: Mz.navy600),
          const SizedBox(height: 8),
          Text(
              'على أساس ${egp(s.unitsPerMonth)} وحدة في الشهر بهامش ${egp(s.businessMargin)} ج.م وتكاليف ثابتة ${egp(s.fixedCosts)} ج.م.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
          const Spacer(),
          CmpRow(label: 'الوحدات المطلوبة للتعادل', value: '${egp(s.businessBreakEven)} وحدة'),
          CmpRow(
              label: 'الوحدات المتوقعة الشهر ده',
              value: '${egp(s.unitsPerMonth)} وحدة',
              border: false),
        ],
      ),
    );
  }
}

class _SensitivityPanel extends StatelessWidget {
  const _SensitivityPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final lowerPrice = s.unitPrice - 10;
    final beLower = (lowerPrice - s.unitCost) <= 0
        ? 0.0
        : (s.fixedCosts / (lowerPrice - s.unitCost)).ceilToDouble();
    final beFixed = (s.unitPrice - s.unitCost) <= 0
        ? 0.0
        : ((s.fixedCosts + 500) / (s.unitPrice - s.unitCost)).ceilToDouble();
    return Panel(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Mz.c(Color(0xFFFFF7E8)), Mz.c(Color(0xFFFDF0DC))],
      ),
      borderColor: Mz.creamLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'لو غيّرت رقم', icon: Icons.tune_rounded),
          AlertRow(
            title: 'لو نزّلت السعر لـ${egp(lowerPrice)} ج.م',
            sub: 'نقطة التعادل تطلع ${egp(beLower)} وحدة بدل ${egp(s.businessBreakEven)}.',
            icon: Icons.trending_down_rounded,
          ),
          AlertRow(
            title: 'لو التكاليف الثابتة زادت 500 ج.م',
            sub:
                'التعادل يزيد ${egp(beFixed - s.businessBreakEven)} وحدة، يعني ${egp((beFixed - s.businessBreakEven) * s.unitPrice)} ج.م إيراد زيادة.',
            icon: Icons.trending_up_rounded,
          ),
          const Spacer(),
          Text('جرّب أي رقم من «تعديل» وشوف نقطة التعادل بتتحرك إزاي قبل ما تقرر.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.c(Color(0xFF7A5F28)), height: 1.6)),
        ],
      ),
    );
  }
}

Future<void> _editNumbers(BuildContext context, MzState s) async {
  final cost = TextEditingController(text: s.unitCost.round().toString());
  final price = TextEditingController(text: s.unitPrice.round().toString());
  final fixed = TextEditingController(text: s.fixedCosts.round().toString());
  final perDay = TextEditingController(text: s.unitsPerDay.round().toString());
  final perMonth = TextEditingController(text: s.unitsPerMonth.round().toString());
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('أرقام المشروع', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MzTextField(
                hint: 'تكلفة الوحدة',
                controller: cost,
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            MzTextField(
                hint: 'سعر البيع',
                controller: price,
                icon: Icons.sell_outlined,
                keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            MzTextField(
                hint: 'التكاليف الثابتة',
                controller: fixed,
                icon: Icons.receipt_long_outlined,
                keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            MzTextField(
                hint: 'وحدات في اليوم',
                controller: perDay,
                icon: Icons.today_outlined,
                keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            MzTextField(
                hint: 'وحدات في الشهر',
                controller: perMonth,
                icon: Icons.calendar_month_outlined,
                keyboardType: TextInputType.number),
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
            Navigator.of(ctx).pop();
            s.setBusiness(
              unitCost: double.tryParse(cost.text.trim()) ?? s.unitCost,
              unitPrice: double.tryParse(price.text.trim()) ?? s.unitPrice,
              fixedCosts: double.tryParse(fixed.text.trim()) ?? s.fixedCosts,
              unitsPerDay: double.tryParse(perDay.text.trim()) ?? s.unitsPerDay,
              unitsPerMonth: double.tryParse(perMonth.text.trim()) ?? s.unitsPerMonth,
            );
            showMzSnack(context, 'أرقام المشروع اتحدثت');
          },
          child: Text('حفظ', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}
