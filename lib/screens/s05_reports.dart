import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/ui.dart';

class S05Reports extends StatelessWidget {
  const S05Reports({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final tabs = Segmented(
      items: const ['هذا الشهر', 'الشهر اللي فات', 'السنة دي'],
      index: s.reportPeriod,
      onChanged: s.setPeriod,
    );
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'التقارير',
            sub: 'تابع صرفك وشوف الصورة كاملة قبل آخر الشهر.',
            icon: Icons.bar_chart_rounded,
            trailing: tabs,
          ),
          const SizedBox(height: 430, child: _CategoriesPanel(compact: true)),
          const SizedBox(height: 14),
          const SizedBox(height: 330, child: _TrendPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 400, child: _InsightsPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 300, child: _ComparePanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 300, child: _SharePanel()),
          const SizedBox(height: 8),
        ],
      );
    }
    return FillBody(
      minHeight: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: 'التقارير',
            sub: 'تابع صرفك وشوف الصورة كاملة قبل آخر الشهر.',
            icon: Icons.bar_chart_rounded,
            trailing: tabs,
          ),
          const SizedBox(
            height: 330,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 108, child: _CategoriesPanel()),
                SizedBox(width: 16),
                Expanded(flex: 100, child: _TrendPanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 130, child: _InsightsPanel()),
                SizedBox(width: 16),
                Expanded(flex: 100, child: _ComparePanel()),
                SizedBox(width: 16),
                Expanded(flex: 78, child: _SharePanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesPanel extends StatelessWidget {
  const _CategoriesPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final shares = s.reportShares;
    final total = s.reportTotal;
    final segments = [
      for (final c in shares) DonutSeg(c.amount, c.color),
      if (shares.isEmpty) DonutSeg(1, Mz.c(Color(0xFFEDF1F8))),
    ];
    final legend = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final c in shares)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3.5),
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
                      style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.ink2)),
                ),
                Text('${egp(c.amount)} ج.م', style: mzt(size: 11, weight: FontWeight.w700)),
                SizedBox(
                  width: 34,
                  child: Text('${c.pct.round()}%',
                      textAlign: TextAlign.left, style: mzt(size: 10.5, color: Mz.muted)),
                ),
              ],
            ),
          ),
        if (shares.isEmpty)
          Text('مفيش مصاريف في الفترة دي',
              style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
      ],
    );
    final donut = Donut(
      segments: segments,
      size: 168,
      thickness: 30,
      centerTop: egp(total),
      centerBottom: 'ج.م مصروف',
      centerTopSize: 20,
    );
    if (compact) {
      return Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PanelHead(
                title: 'المصروفات حسب الفئة', icon: Icons.donut_small_rounded, sub: s.periodLabel),
            Center(child: donut),
            const SizedBox(height: 16),
            Expanded(child: SingleChildScrollView(child: legend)),
          ],
        ),
      );
    }
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
              title: 'المصروفات حسب الفئة', icon: Icons.donut_small_rounded, sub: s.periodLabel),
          Expanded(
            child: Row(
              children: [
                donut,
                const SizedBox(width: 18),
                Expanded(child: legend),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendPanel extends StatelessWidget {
  const _TrendPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final values = s.trend;
    final labels = s.trendLabels;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: PanelHead(title: 'الاتجاه الشهري', icon: Icons.show_chart_rounded),
              ),
              _legend(Mz.accStrong, 'المصروف'),
              const SizedBox(width: 12),
              _legend(Mz.c(Color(0xFFDCE6F7)), 'الميزانية'),
            ],
          ),
          Expanded(
            child: TrendBars(
              data: [
                for (var i = 0; i < values.length; i++)
                  BarDatum(labels[i], values[i], s.budget),
              ],
              height: 150,
            ),
          ),
          const SizedBox(height: 10),
          MzStatStrip(
            children: [
              MiniStat(k: 'المتاح في اليوم', v: egp(s.perDay), unit: 'ج.م'),
              MiniStat(k: 'أعلى يوم صرف', v: egp(s.maxDay), unit: 'ج.م'),
              MiniStat(k: 'أيام فيها صرف', v: '${s.dailySpend.length}', unit: 'أيام'),
            ],
          ),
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
        Text(label, style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.muted)),
      ],
    );
  }
}

class _InsightsPanel extends StatelessWidget {
  const _InsightsPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final top = s.reportShares.isEmpty ? null : s.reportShares.first;
    final elapsed = s.now.day / s.daysInMonth * 100;
    final pace = s.spentPct - elapsed;
    final rows = <({String title, String sub})>[
      pace > 0
          ? (
              title: 'مصروفك أسرع من الشهر',
              sub:
                  'صرفت ${s.spentPct.round()}% من الميزانية في ${elapsed.round()}% من الشهر، بفرق ${pace.round()} نقطة.'
            )
          : (
              title: 'مصروفك على المسار',
              sub:
                  'صرفت ${s.spentPct.round()}% في ${elapsed.round()}% من الشهر، وفاضل ${egp(s.left)} ج.م.'
            ),
      (
        title: 'ادخارك الشهر ده',
        sub: '${egp(s.savings)} ج.م في الادخار و${egp(s.investments)} ج.م في الاستثمار.',
      ),
      (
        title: 'أعلى فئة في صرفك',
        sub: top == null
            ? 'مفيش مصاريف متسجلة في الفترة دي.'
            : '${top.name} بـ${egp(top.amount)} ج.م، ${top.pct.round()}% من المصروف.',
      ),
      (
        title: 'الالتزامات الجاية',
        sub: s.unpaidThisMonth == 0
            ? 'مفيش فواتير مستحقة باقية الشهر ده.'
            : 'فاضل ${egp(s.unpaidThisMonth)} ج.م فواتير مستحقة الشهر ده.',
      ),
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'أهم الملاحظات',
            icon: Icons.insights_rounded,
            trailing: InkWell(
              onTap: () => _copyReport(context, s),
              child: LinkMore('تقرير كامل'),
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            CheckRow(title: rows[i].title, sub: rows[i].sub),
          ],
          const SizedBox(height: 8),
          ImpactStrip(
            s.perDay <= 0
                ? 'الميزانية خلصت. أي مصروف جديد هيطلع من الاحتياطي.'
                : 'لو صرفت ${egp(s.perDay)} ج.م في اليوم، الميزانية تكفي لآخر الشهر.',
            icon: Icons.savings_outlined,
          ),
        ],
      ),
    );
  }
}

class _ComparePanel extends StatelessWidget {
  const _ComparePanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final prev = s.spentPrev;
    final diff = prev <= 0 ? 0.0 : ((s.spent - prev) / prev * 100);
    final txCount = s.familyTxs.length;
    final prevCount = s.familyMonth(DateTime(s.now.year, s.now.month - 1)).length;
    final countDiff = prevCount == 0 ? 0.0 : ((txCount - prevCount) / prevCount * 100);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'مقارنة بالشهر اللي فات', icon: Icons.compare_arrows_rounded),
          CmpRow(
            label: 'إجمالي المصروف',
            value: prev <= 0 ? 'مفيش بيانات' : '${diff >= 0 ? '+' : ''}${diff.round()}%',
            up: diff < 0,
          ),
          CmpRow(
            label: 'الادخار',
            value: '${egp(s.savings)} ج.م',
            up: true,
          ),
          CmpRow(
            label: 'الاستثمار',
            value: '${egp(s.investments)} ج.م',
            up: true,
          ),
          CmpRow(
            label: 'عدد المعاملات',
            value: prevCount == 0
                ? '$txCount'
                : '${countDiff >= 0 ? '+' : ''}${countDiff.round()}%',
            up: countDiff < 0,
            border: false,
          ),
          const Spacer(),
          Text(
              diff <= 0
                  ? 'الشهر ده أقل من الشهر اللي فات بـ${egp(prev - s.spent)} ج.م.'
                  : 'الشهر ده أعلى من الشهر اللي فات بـ${egp(s.spent - prev)} ج.م.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
        ],
      ),
    );
  }
}

class _SharePanel extends StatelessWidget {
  const _SharePanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Donut(
              segments: [
                DonutSeg(s.spentPct.clamp(0, 100), Mz.accStrong),
                DonutSeg((100 - s.spentPct).clamp(1, 100), Mz.c(Color(0xFFEDF1F8))),
              ],
              size: 118,
              thickness: 12,
              centerTop: '${s.spentPct.round()}%',
              centerTopSize: 18,
            ),
          ),
          const SizedBox(height: 12),
          Text('صرفت ${s.spentPct.round()}% من ميزانية الشهر',
              textAlign: TextAlign.center,
              style: mzt(size: 12.5, weight: FontWeight.w800, height: 1.5)),
          const SizedBox(height: 4),
          Text(s.left > 0 ? 'وفاضل ${egp(s.left)} ج.م.' : 'والميزانية خلصت.',
              textAlign: TextAlign.center,
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted)),
          const Spacer(),
          Btn(
            label: 'شارك التقرير',
            kind: BtnKind.ghost,
            icon: Icons.ios_share_rounded,
            height: 40,
            onTap: () => _copyReport(context, s),
          ),
        ],
      ),
    );
  }
}

Future<void> _copyReport(BuildContext context, MzState s) async {
  await Clipboard.setData(ClipboardData(text: s.reportText()));
  if (!context.mounted) return;
  showMzSnack(context, 'التقرير اتنسخ — الصقه في أي مكان');
}
