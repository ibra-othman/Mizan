import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/charts.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S13Bills extends StatelessWidget {
  const S13Bills({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'الفواتير والالتزامات',
            sub: 'كل اللي جاي في الشهر، قبل ما يفوتك ميعاده.',
            icon: Icons.receipt_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(height: 470, child: _BillsPanel(compact: true)),
          const SizedBox(height: 14),
          SizedBox(height: 380, child: _SummaryCard()),
          const SizedBox(height: 14),
          const SizedBox(height: 495, child: _RemindersPanel(compact: true)),
          const SizedBox(height: 14),
          const SizedBox(height: 480, child: _MonthLoadPanel()),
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
            title: 'الفواتير والالتزامات',
            sub: 'كل اللي جاي في الشهر، قبل ما يفوتك ميعاده.',
            icon: Icons.receipt_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          SizedBox(
            height: 352,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 112, child: _BillsPanel()),
                SizedBox(width: 16),
                Expanded(flex: 92, child: _SummaryCard()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 104, child: _RemindersPanel()),
                SizedBox(width: 16),
                Expanded(flex: 96, child: _MonthLoadPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BillsPanel extends StatelessWidget {
  const _BillsPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final bills = [...s.bills]..sort((a, b) => a.due.compareTo(b.due));
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'الالتزامات الشهر ده',
            icon: Icons.event_note_rounded,
            trailing: InkWell(
              onTap: () => _addBill(context, s),
              child: LinkMore('أضف التزام'),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final b in bills)
                    InkWell(
                      key: ValueKey('bill-${b.id}'),
                      onTap: () => _pay(context, s, b),
                      borderRadius: BorderRadius.circular(13),
                      child: DetRow(
                        icon: kBillIcons[b.icon] ?? Icons.receipt_outlined,
                        title: b.name,
                        sub: b.paid
                            ? 'اتدفعت ${arDateShort(b.due)}'
                            : 'مستحق ${arDateShort(b.due)} • اضغط للدفع',
                        amount: '${egp(b.amount)} ج.م',
                        conf: b.paid ? 'مدفوع' : 'مستحق',
                        iconBg: b.paid ? Mz.mintBg : Mz.creamBg,
                        iconColor: b.paid ? Mz.green : Mz.amber,
                        compact: compact,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const ImpactStrip(
            'لما تدفع التزام، بيتسجل معاملة في حساب البيت والأرقام بتتحدّث.',
            icon: Icons.shield_outlined,
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final unpaid = s.unpaidThisMonth;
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
          Row(
            children: [
              Icon(Icons.summarize_outlined, size: 18, color: Mz.amber),
              SizedBox(width: 8),
              Text('ملخص الالتزامات',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Mz.ink)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(egp(s.billsTotal), style: mzt(size: 30, weight: FontWeight.w800, letterSpacing: -1)),
              const SizedBox(width: 5),
              Text('ج.م', style: mzt(size: 12, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          Text('إجمالي الشهر',
              style: mzt(size: 11, weight: FontWeight.w700, color: Mz.c(Color(0xFF8C6420)))),
          const SizedBox(height: 6),
          Text('اتدفع ${egp(s.billsPaid)} ج.م • مستحق ${egp(unpaid)} ج.م',
              style: mzt(size: 11, weight: FontWeight.w700, color: Mz.c(Color(0xFF6A5220)))),
          const SizedBox(height: 14),
          AlertRow(
            title: 'باقي ${s.bills.where((b) => !b.paid).length} التزام مستحق',
            sub: unpaid == 0
                ? 'كل الالتزامات اتدفعت الشهر ده.'
                : 'إجمالي ${egp(unpaid)} ج.م، منها ${egp(s.unpaidThisMonth)} مستحقة الشهر ده.',
          ),
          CmpRow(
              label: 'ذكّرني قبل 3 أيام + احجز المبلغ',
              value: s.flags['reminders'] == true ? 'مفتوح' : 'مقفول',
              up: s.flags['reminders'] == true),
          const Spacer(),
          Btn(
            label: 'أضف التزام جديد',
            kind: BtnKind.amber,
            icon: Icons.add_rounded,
            onTap: () => _addBill(context, s),
          ),
        ],
      ),
    );
  }
}

class _RemindersPanel extends StatelessWidget {
  const _RemindersPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final unpaid = s.bills.where((b) => !b.paid).toList()..sort((a, b) => a.due.compareTo(b.due));
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: PanelHead(title: 'التذكيرات', icon: Icons.alarm_rounded),
              ),
              Text('${unpaid.length} مواعيد قريبة',
                  style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          if (!(s.flags['reminders'] ?? true))
            Expanded(
              child: Center(
                child: Text('التذكيرات مقفولة — شغّلها من هنا.',
                    textAlign: TextAlign.center,
                    style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
              ),
            )
          else
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final b in unpaid)
                      InkWell(
                        key: ValueKey('reminder-${b.id}'),
                        onTap: () => _pay(context, s, b),
                        borderRadius: BorderRadius.circular(13),
                        child: DetRow(
                          icon: kBillIcons[b.icon] ?? Icons.receipt_outlined,
                          title: '${b.name} — قبل 3 أيام',
                          sub:
                              '${arDateShort(b.due.subtract(const Duration(days: 3)))}، الساعة 9 الصبح',
                          conf: 'تذكير',
                          iconBg: Mz.softBlue,
                          iconColor: Mz.acc,
                          compact: compact,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Btn(
            label: s.flags['reminders'] == true ? 'اقفل التذكيرات' : 'شغّل التذكيرات',
            kind: BtnKind.ghost,
            height: 38,
            onTap: () {
              s.setFlag('reminders', !(s.flags['reminders'] ?? true));
              showMzSnack(context,
                  s.flags['reminders'] == true ? 'التذكيرات شغالة' : 'التذكيرات اتقفلت');
            },
          ),
          const SizedBox(height: 8),
          Text('التذكيرات دي محلية جوه التطبيق — مش بتوصل على واتساب في النسخة دي.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
        ],
      ),
    );
  }
}

class _MonthLoadPanel extends StatelessWidget {
  const _MonthLoadPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final values = <double>[];
    for (var d = 1; d <= s.daysInMonth; d++) {
      values.add(s.bills
          .where((b) => b.due.year == s.now.year && b.due.month == s.now.month && b.due.day == d)
          .fold(0.0, (a, b) => a + b.amount));
    }
    final variable = s.bills
        .where((b) => b.icon == 'bolt' || b.icon == 'wifi' || b.icon == 'water')
        .fold(0.0, (a, b) => a + b.amount);
    final fixed = s.billsTotal - variable;
    final pct = s.budget <= 0 ? 0 : (s.billsTotal / s.budget * 100).round();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'الالتزامات على الشهر', icon: Icons.calendar_month_rounded),
          MzStatStrip(
            children: [
              MiniStat(k: 'فواتير متغيرة', v: egp(variable), unit: 'ج.م'),
              MiniStat(k: 'إيجار وأقساط', v: egp(fixed), unit: 'ج.م'),
              MiniStat(k: 'نسبة من الميزانية', v: '$pct', unit: '%'),
            ],
          ),
          const SizedBox(height: 16),
          MiniBars(values: values, height: 90, color: Mz.amber2),
          const SizedBox(height: 8),
          Text('أعمدة الشهر دي بتيجي من مواعيد الالتزامات المسجلة.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
          const Spacer(),
          CmpRow(label: 'إجمالي الالتزامات', value: '${egp(s.billsTotal)} ج.م'),
          CmpRow(label: 'من الميزانية الشهرية', value: '$pct%', border: false),
        ],
      ),
    );
  }
}

void _pay(BuildContext context, MzState s, MzBill b) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Mz.page,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(b.paid ? '${b.name} — مدفوع' : 'دفع ${b.name}',
                style: mzt(size: 14.5, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${egp(b.amount)} ج.م • ${b.paid ? 'اتدفع' : 'مستحق'} ${arDateShort(b.due)}',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 14),
            if (b.paid)
              Btn(
                label: 'تمام',
                kind: BtnKind.ghost,
                onTap: () => Navigator.of(ctx).pop(),
              )
            else
              Btn(
                label: 'سجّلها مدفوعة',
                icon: Icons.check_rounded,
                onTap: () {
                  Navigator.of(ctx).pop();
                  s.payBill(b.id);
                  showMzSnack(context, 'اتدفعت ${b.name} واتسجلت في حساب البيت');
                },
              ),
            const SizedBox(height: 8),
            Text(
                b.paid
                    ? 'الدفعة اتسجلت معاملة في حساب البيت — تقدر تلاقيها في لوحة التحكم.'
                    : 'دي تسجيل محلي إنك دفعت — مفيش ربط ببنك أو محفظة.',
                style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2)),
          ],
        ),
      ),
    ),
  );
}

Future<void> _addBill(BuildContext context, MzState s) async {
  final name = TextEditingController();
  final amount = TextEditingController();
  final day = TextEditingController(text: '15');
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('التزام جديد', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MzTextField(hint: 'اسم الالتزام', controller: name),
            const SizedBox(height: 10),
            MzTextField(
              hint: 'المبلغ',
              controller: amount,
              icon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 10),
            MzTextField(
              hint: 'يوم الاستحقاق في الشهر',
              controller: day,
              icon: Icons.calendar_today_rounded,
              keyboardType: TextInputType.number,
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
            final v = double.tryParse(amount.text.trim()) ?? 0;
            final d = (int.tryParse(day.text.trim()) ?? 0).clamp(1, 28);
            Navigator.of(ctx).pop();
            if (name.text.trim().isEmpty || v <= 0) {
              showMzSnack(context, 'كمّل اسم الالتزام والمبلغ', good: false);
              return;
            }
            s.addBill(
              name: name.text.trim(),
              amount: v,
              due: DateTime(DateTime.now().year, DateTime.now().month, d),
            );
            showMzSnack(context, 'اتضاف التزام ${name.text.trim()}');
          },
          child: Text('أضف', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}
