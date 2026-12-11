import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/actions.dart';
import '../widgets/charts.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

/// Answers built only from the saved numbers — no model, no network.
String answerQuestion(MzState s, String q) {
  final text = q.trim();
  if (text.isEmpty) return 'اسألني عن مصروفك، فئة معينة، هدف، أو فاتورة.';
  final lower = text;
  for (final c in kCats) {
    if (lower.contains(c.name) || lower.contains(c.name.split(' ').first)) {
      final share = s.dashShares.where((x) => x.id == c.id).toList();
      if (share.isEmpty) return 'مفيش مصاريف مسجلة في «${c.name}» الشهر ده.';
      return 'صرفت ${egp(share.first.amount)} ج.م على «${c.name}» الشهر ده، '
          'ودي ${share.first.pct.round()}% من مصروفك.';
    }
  }
  if (lower.contains('هدف') || lower.contains('أهداف')) {
    if (s.goals.isEmpty) return 'مفيش أهداف مسجلة. تقدر تضيف هدف من شاشة الأهداف.';
    final g = s.goals.first;
    return 'هدف «${g.name}» وصل ${(g.pct * 100).round()}% '
        '(${egp(g.saved)} من ${egp(g.target)} ج.م)، وفاضل ${egp(g.remaining)} ج.م.';
  }
  if (lower.contains('فاتورة') || lower.contains('التزام')) {
    final unpaid = s.bills.where((b) => !b.paid).toList();
    if (unpaid.isEmpty) return 'كل الالتزامات اتدفعت.';
    return 'فاضل ${unpaid.length} التزام بإجمالي ${egp(s.unpaidThisMonth)} ج.م الشهر ده، '
        'أقربهم ${unpaid.first.name} يوم ${unpaid.first.due.day}.';
  }
  if (lower.contains('أمان') || lower.contains('امان')) {
    return 'مؤشر الأمان ${s.safety.round()}%، ومحسوب من نسبة صرفك: '
        '${s.spentPct.round()}% من الميزانية.';
  }
  if (lower.contains('ادخار') || lower.contains('استثمار')) {
    return 'عندك ${egp(s.savings)} ج.م ادخار و${egp(s.investments)} ج.م استثمار، '
        'والمتاح في محفظتك ${egp(s.wallet)} ج.م.';
  }
  if (lower.contains('مصروف') || lower.contains('صرفت')) {
    return 'صرفت ${egp(s.spent)} ج.م من ${egp(s.budget)} ج.م، يعني ${s.spentPct.round()}%. '
        'فاضل ${egp(s.left)} ج.م لـ${s.daysLeft} يوم.';
  }
  if (lower.contains('فاضل') || lower.contains('متبقي') || lower.contains('باقي')) {
    return 'فاضل ${egp(s.left)} ج.م، يعني ${egp(s.perDay)} ج.م في اليوم لآخر الشهر.';
  }
  return 'ملخص سريع: صرفت ${egp(s.spent)} ج.م (${s.spentPct.round()}%)، '
      'فاضل ${egp(s.left)} ج.م، ومؤشر الأمان ${s.safety.round()}%.';
}

class S11AssistantReports extends StatefulWidget {
  const S11AssistantReports({super.key});

  @override
  State<S11AssistantReports> createState() => _S11AssistantReportsState();
}

class _S11AssistantReportsState extends State<S11AssistantReports> {
  final _q = TextEditingController();
  String? _answer;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _ask() {
    final s = MzScope.of(context);
    setState(() => _answer = answerQuestion(s, _q.text));
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'المساعد والتقارير',
            sub: 'تنبيهات ذكية قبل ما تحصل مشكلة، وتقرير واضح كل شهر.',
            icon: Icons.smart_toy_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          SizedBox(height: 500, child: _askPanel(s)),
          const SizedBox(height: 14),
          SizedBox(height: 355, child: _alertsPanel(s)),
          const SizedBox(height: 14),
          const SizedBox(height: 310, child: _WeekPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 390, child: _ReportPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 280, child: _ForecastPanel()),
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
            title: 'المساعد والتقارير',
            sub: 'تنبيهات ذكية قبل ما تحصل مشكلة، وتقرير واضح كل شهر.',
            icon: Icons.smart_toy_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          SizedBox(
            height: 220,
            child: _askPanel(s),
          ),
          const SizedBox(height: 16),
          const SizedBox(
            height: 300,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 112, child: _AlertsPanel()),
                SizedBox(width: 16),
                Expanded(flex: 92, child: _WeekPanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 118, child: _ReportPanel()),
                SizedBox(width: 16),
                Expanded(flex: 96, child: _ForecastPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _askPanel(MzState s) {
    return Panel(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Mz.c(Color(0xFFF6F9FF)), Mz.c(Color(0xFFEDF3FE))],
      ),
      borderColor: Mz.c(Color(0xFFDCE6F7)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy_outlined, size: 18, color: Mz.acc),
              const SizedBox(width: 8),
              Text('اسأل ميزان', style: mzt(size: 14.5, weight: FontWeight.w800)),
              const Spacer(),
              ChipSoft('محلي على جهازك',
                  bg: Mz.surface, fg: Mz.acc, height: 24, size: 10),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MzTextField(
                  hint: 'مثال: صرفت كام على الأكل؟',
                  controller: _q,
                  height: 44,
                  onChanged: (_) {},
                ),
              ),
              const SizedBox(width: 8),
              Btn(label: 'اسأل', icon: Icons.send_rounded, height: 44, onTap: _ask),
            ],
          ),
          const SizedBox(height: 10),
          if (_answer != null)
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: Mz.surface,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: Mz.c(Color(0xFFDCE6F7))),
                  ),
                  child: Text(_answer!,
                      style: mzt(size: 12, weight: FontWeight.w700, color: Mz.ink2, height: 1.7)),
                ),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final q in const [
                      'صرفت كام على الأكل؟',
                      'فاضل كام في الشهر؟',
                      'أهدافي وصلت فين؟',
                      'فواتيري الجاية؟',
                    ])
                      InkWell(
                        onTap: () {
                          _q.text = q;
                          _ask();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: ChipSoft(q,
                            bg: Mz.surface, fg: Mz.acc, height: 26, size: 10.5),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _alertsPanel(MzState s) {
    final alerts = mzAlerts(s);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: PanelHead(title: 'تنبيهات ذكية', icon: Icons.notifications_active_outlined),
              ),
              Text('${alerts.length} تنبيهات',
                  style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final a in alerts)
                    AlertRow(title: a.title, sub: a.sub, icon: a.icon),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Btn(
            label: 'شوف كل التنبيهات',
            height: 40,
            onTap: () => showNotifications(context),
          ),
        ],
      ),
    );
  }
}

class _AlertsPanel extends StatelessWidget {
  const _AlertsPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final alerts = mzAlerts(s);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: PanelHead(title: 'تنبيهات ذكية', icon: Icons.notifications_active_outlined),
              ),
              Text('${alerts.length} تنبيهات',
                  style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final a in alerts) AlertRow(title: a.title, sub: a.sub, icon: a.icon),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Btn(label: 'شوف كل التنبيهات', onTap: () => showNotifications(context)),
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
    var peak = 0;
    var low = 0;
    for (var i = 1; i < values.length; i++) {
      if (values[i] > values[peak]) peak = i;
      if (values[i] < values[low]) low = i;
    }
    const days = ['سبت', 'أحد', 'إتنين', 'تلات', 'أربع', 'خميس', 'جمعة'];
    final peakDay = days[(s.now.weekday + peak) % 7];
    final lowDay = days[(s.now.weekday + low) % 7];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'الإنفاق آخر 7 أيام', icon: Icons.bar_chart_rounded),
          Text('المتوسط ${egp(s.avgLast7)} ج.م • المتاح ${egp(s.perDay)} ج.م',
              style: mzt(size: 11, weight: FontWeight.w700, color: Mz.muted)),
          const SizedBox(height: 10),
          MiniBars(values: values, height: 118),
          const Spacer(),
          CmpRow(label: 'أعلى يوم', value: '$peakDay ${egp(values[peak])} ج.م', up: false),
          CmpRow(label: 'أقل يوم', value: '$lowDay ${egp(values[low])} ج.م', up: true, border: false),
        ],
      ),
    );
  }
}

class _ReportPanel extends StatelessWidget {
  const _ReportPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final top = s.dashShares.isEmpty ? null : s.dashShares.first;
    return Panel(
      child: SingleChildScrollView(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'تقرير الشهر',
            icon: Icons.description_outlined,
            trailing: InkWell(
              onTap: () => s.go(4),
              child: LinkMore('تقرير كامل'),
            ),
          ),
          Row(
            children: [
              Expanded(child: MiniStat(k: 'المصروف', v: egp(s.spent), unit: 'ج.م')),
              const SizedBox(width: 10),
              Expanded(child: MiniStat(k: 'الادخار', v: egp(s.savings), unit: 'ج.م')),
            ],
          ),
          const SizedBox(height: 14),
          BarLine(pct: s.spentPct, height: 9),
          const SizedBox(height: 10),
          Text(
            'الشهر ده صرفت ${s.spentPct.round()}% من الميزانية'
            '${top == null ? '' : '، وأعلى بند ${top.name} بـ${egp(top.amount)} ج.م'}'
            '. ${s.left > 0 ? 'وفاضل ${egp(s.left)} ج.م لآخر الشهر.' : 'والميزانية خلصت.'}',
            style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.7),
          ),
          const SizedBox(height: 10),
          Text(
            s.reserve >= 0
                ? 'لو كمّلت بنفس المعدل، هتقفل الشهر بـ${egp(s.reserve)} ج.م احتياطي.'
                : 'لو كمّلت بنفس المعدل، هتعدّي الميزانية بـ${egp(-s.reserve)} ج.م.',
            style: mzt(size: 11, weight: FontWeight.w700, color: Mz.acc, height: 1.6),
          ),
        ],
        ),
      ),
    );
  }
}

class _ForecastPanel extends StatelessWidget {
  const _ForecastPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final pct = s.forecastPct;
    return Panel(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Mz.c(Color(0xFFEAF7EE)), Mz.c(Color(0xFFD9F0E2))],
      ),
      borderColor: Mz.c(Color(0xFFC4E4D2)),
      child: SingleChildScrollView(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'توقع آخر الشهر', icon: Icons.query_stats_rounded),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(egp(s.forecast), style: mzt(size: 34, weight: FontWeight.w800, letterSpacing: -1)),
              const SizedBox(width: 6),
              Text('ج.م', style: mzt(size: 14, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          Text('المصروف + الالتزامات المستحقة',
              style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF3F6E56)))),
          const SizedBox(height: 10),
          BarLine(pct: pct, color: Mz.green, height: 9),
          const SizedBox(height: 10),
          Text(
              '${pct.round()}% من الميزانية، يعني ${s.reserve >= 0 ? 'فاضل ${egp(s.reserve)} ج.م احتياطي' : 'زيادة ${egp(-s.reserve)} ج.م'}.',
              style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.c(Color(0xFF3F6E56)), height: 1.6)),
          const SizedBox(height: 12),
          Btn(
            label: 'انسخ التقرير',
            kind: BtnKind.ghost,
            icon: Icons.download_rounded,
            height: 40,
            onTap: () => s.go(4),
          ),
        ],
        ),
      ),
    );
  }
}
