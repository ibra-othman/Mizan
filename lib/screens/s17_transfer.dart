import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S17Transfer extends StatefulWidget {
  const S17Transfer({super.key});

  @override
  State<S17Transfer> createState() => _S17TransferState();
}

class _S17TransferState extends State<S17Transfer> {
  final _amount = TextEditingController(text: '1000');
  String _target = 'goal';

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double get _value => double.tryParse(_amount.text.replaceAll(',', '').trim()) ?? 0;

  void _confirm(MzState s) {
    if (_value <= 0) {
      showMzSnack(context, 'اكتب مبلغ أكبر من صفر', good: false);
      return;
    }
    if (_value > s.wallet) {
      showMzSnack(context, 'المتاح في محفظتك ${egp(s.wallet)} ج.م بس', good: false);
      return;
    }
    final target = _target == 'goal' && s.goals.isNotEmpty
        ? 'goal:${s.goals.first.id}'
        : _target == 'goal'
            ? 'savings'
            : 'investment';
    s.transfer(amount: _value, target: target);
    showMzSnack(context,
        'اتحوّل ${egp(_value)} ج.م ${_target == 'goal' ? 'للهدف' : 'لمحفظة الاستثمار'}');
    s.go(1);
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'تحويل للادخار والاستثمار',
            sub: 'حوّل من فلوسك المتاحة لهدف أو لمحفظة الاستثمار، وشوف الأثر قبل ما تأكد.',
            icon: Icons.swap_horiz_rounded,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          _amountPanel(s),
          const SizedBox(height: 14),
          _impactPanel(s),
          const SizedBox(height: 14),
          _goalPanel(s),
          const SizedBox(height: 14),
          _walletPanel(s),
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
            title: 'تحويل للادخار والاستثمار',
            sub: 'حوّل من فلوسك المتاحة لهدف أو لمحفظة الاستثمار، وشوف الأثر قبل ما تأكد.',
            icon: Icons.swap_horiz_rounded,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          SizedBox(
            height: 430,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 108, child: _amountPanel(s)),
                const SizedBox(width: 16),
                Expanded(flex: 100, child: _impactPanel(s)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 112, child: _goalPanel(s)),
                const SizedBox(width: 16),
                Expanded(flex: 96, child: _walletPanel(s)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountPanel(MzState s) {
    final goal = s.goals.isEmpty ? null : s.goals.first;
    return Panel(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: PanelHead(title: 'المبلغ اللي هتحوّله', icon: Icons.payments_outlined),
                ),
                Flexible(
                  child: Text('المتاح ${egp(s.wallet)} ج.م',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
                ),
              ],
            ),
            MzTextField(
              hint: 'اكتب المبلغ',
              icon: Icons.payments_outlined,
              controller: _amount,
              height: 48,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 6),
            Text(
                s.wallet <= 0
                    ? 'مفيش فلوس متاحة في المحفظة'
                    : '${(100 * _value / s.wallet).clamp(0, 100).round()}% من المتاح',
                style: mzt(size: 11, weight: FontWeight.w700, color: Mz.muted)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in [250.0, 500.0, 1000.0, 2000.0])
                  InkWell(
                    onTap: () => setState(() => _amount.text = v.round().toString()),
                    borderRadius: BorderRadius.circular(8),
                    child: ChipSoft(egp(v),
                        bg: _value == v ? Mz.softBlue : Mz.c(Color(0xFFF4F7FD)),
                        fg: _value == v ? Mz.accStrong : Mz.ink2,
                        height: 28,
                        size: 11),
                  ),
                InkWell(
                  onTap: () => setState(() => _amount.text = s.wallet.round().toString()),
                  borderRadius: BorderRadius.circular(8),
                  child: ChipSoft('كل المتاح',
                      bg: Mz.c(Color(0xFFF4F7FD)), fg: Mz.ink2, height: 28, size: 11),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('تحوّل فين؟', style: mzt(size: 12, weight: FontWeight.w800, color: Mz.ink)),
            const SizedBox(height: 8),
            _targetRow(
              icon: Icons.flag_outlined,
              title: goal == null ? 'أهداف الادخار' : 'هدف ${goal.name}',
              sub: goal == null
                  ? 'مفيش هدف بعد'
                  : '${egp(goal.saved)} من ${egp(goal.target)} ج.م • فاضل ${egp(goal.remaining)}',
              pct: goal == null
                  ? 0
                  : ((goal.saved + _value) / goal.target * 100).clamp(0, 100).toDouble(),
              selected: _target == 'goal',
              onTap: () => setState(() => _target = 'goal'),
            ),
            const SizedBox(height: 8),
            _targetRow(
              icon: Icons.trending_up_rounded,
              title: 'محفظة الاستثمار',
              sub: '${egp(s.investments)} ج.م حاليًا • عائد تقديري 12% سنويًا',
              pct: s.budget <= 0 ? 0 : ((s.investments + _value) / s.budget * 100).clamp(0, 100),
              selected: _target == 'investment',
              onTap: () => setState(() => _target = 'investment'),
              trailing: egp(s.investments + _value),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Btn(label: 'إلغاء', kind: BtnKind.ghost, onTap: () => s.back()),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: Btn(
                    label: 'حوّل ${egp(_value)} ج.م',
                    icon: Icons.check_rounded,
                    onTap: () => _confirm(s),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _targetRow({
    required IconData icon,
    required String title,
    required String sub,
    required double pct,
    required bool selected,
    required VoidCallback onTap,
    String? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Mz.c(Color(0xFFF0F8F3)) : Mz.c(Color(0xFFFAFBFE)),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: selected ? Mz.c(Color(0xFFD6EBDD)) : Mz.c(Color(0xFFEEF2F9))),
        ),
        child: Column(
          children: [
            Row(
              children: [
                IconBox(
                  icon: icon,
                  size: 32,
                  radius: 10,
                  bg: selected ? Mz.mintBg : Mz.softBlue,
                  color: selected ? Mz.green : Mz.acc,
                  iconSize: 15,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: mzt(size: 12.5, weight: FontWeight.w800)),
                      Text(sub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted, height: 1.4)),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  Text(trailing, style: mzt(size: 12.5, weight: FontWeight.w800)),
                  const SizedBox(width: 8),
                ],
                ChipSoft(selected ? 'مختار' : 'اختار',
                    bg: selected ? Mz.mintBg : Mz.c(Color(0xFFF4F7FD)),
                    fg: selected ? Mz.green : Mz.muted,
                    height: 22,
                    size: 10),
              ],
            ),
            const SizedBox(height: 8),
            BarLine(pct: pct, color: selected ? Mz.green : Mz.navy600, height: 7),
          ],
        ),
      ),
    );
  }

  Widget _impactPanel(MzState s) {
    final after = s.wallet - _value;
    final targetName = _target == 'goal' ? 'الهدف' : 'الاستثمار';
    return Panel(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: PanelHead(title: 'أثر التحويل', icon: Icons.analytics_outlined),
                ),
                Text('قبل: ${egp(s.wallet)} ج.م',
                    style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
              ],
            ),
            MzStatStrip(
              children: [
                MiniStat(k: 'المتاح بعد التحويل', v: egp(after), unit: 'ج.م'),
                MiniStat(k: 'الميزانية الشهرية', v: egp(s.left), unit: 'ج.م'),
                MiniStat(k: 'مؤشر الأمان', v: '${s.safety.round()}', unit: '%'),
              ],
            ),
            const SizedBox(height: 14),
            CmpRow(label: 'المتاح في المحفظة', value: '-${egp(_value)} ج.م', up: false),
            CmpRow(label: 'فلوس محفوظة في $targetName', value: '+${egp(_value)} ج.م', up: true),
            CmpRow(label: 'مصروف الشهر', value: 'مش بيتأثر', up: null),
            CmpRow(label: 'فلوس محفوظة في التطبيق', value: '+${egp(_value)} ج.م', up: true, border: false),
            const SizedBox(height: 14),
            const ImpactStrip(
              'التحويل جوّه التطبيق: الفلوس بتتنقل من محفظتك للهدف، مش بتتصرف.',
              icon: Icons.savings_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _goalPanel(MzState s) {
    final goal = s.goals.isEmpty ? null : s.goals.first;
    final before = goal?.saved ?? 0;
    final after = before + _value;
    final pct = goal == null ? 0.0 : (after / goal.target * 100).clamp(0, 100).toDouble();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'تقدم الهدف بعد التحويل',
            icon: Icons.flag_outlined,
            trailing: InkWell(
              onTap: () => s.go(13),
              child: LinkMore('كل الأهداف'),
            ),
          ),
          if (goal == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text('أضف هدف من شاشة الأهداف عشان تحوّل له.',
                    textAlign: TextAlign.center,
                    style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
              ),
            )
          else ...[
            Row(
              children: [
                Donut(
                  segments: [
                    DonutSeg(pct, Mz.green2),
                    DonutSeg((100 - pct).clamp(1, 100), Mz.c(Color(0xFFEDF1F8))),
                  ],
                  size: 100,
                  thickness: 10,
                  centerTop: '${pct.round()}%',
                  centerTopSize: 17,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.name, style: mzt(size: 13, weight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('${egp(after)} من ${egp(goal.target)} ج.م • فاضل ${egp(goal.target - after)} ج.م',
                          style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted)),
                      const SizedBox(height: 3),
                      Text('لو حافظت على ${egp(goal.monthly)} ج.م شهريًا، توصل للهدف في ${monthLabel(goal.due)}.',
                          style:
                              mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MzStatStrip(
              children: [
                MiniStat(k: 'كان قبل التحويل', v: egp(before), unit: 'ج.م'),
                MiniStat(k: 'بقى بعد التحويل', v: egp(after), unit: 'ج.م'),
                MiniStat(
                    k: 'قربت من الهدف',
                    v: '+${(pct - (goal.pct * 100)).clamp(0, 100).round()}',
                    unit: '%'),
              ],
            ),
            const SizedBox(height: 14),
            BarLine(pct: pct, height: 8),
          ],
        ],
      ),
    );
  }

  Widget _walletPanel(MzState s) {
    return Panel(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Mz.c(Color(0xFFEAF7EE)), Mz.c(Color(0xFFD9F0E2))],
      ),
      borderColor: Mz.c(Color(0xFFC4E4D2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: PanelHead(title: 'محفظة الاستثمار', icon: Icons.trending_up_rounded),
              ),
              Text('لو حوّلت للمحفظة',
                  style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF3F6E56)))),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(egp(_target == 'investment' ? s.investments + _value : s.investments),
                  style: mzt(size: 30, weight: FontWeight.w800, letterSpacing: -1)),
              const SizedBox(width: 5),
              Text('ج.م', style: mzt(size: 12, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          Text(_target == 'investment' ? '+${egp(_value)} من المتاح' : 'من غير تغيير',
              style: mzt(size: 11, weight: FontWeight.w700, color: Mz.c(Color(0xFF3F6E56)))),
          const SizedBox(height: 10),
          CmpRow(label: 'ادخار الشهر', value: '${egp(s.savings)} ج.م'),
          CmpRow(label: 'استثمار الشهر', value: '${egp(s.investments)} ج.م'),
          CmpRow(label: 'عائد تقديري سنوي', value: '12%', up: true, border: false),
          const SizedBox(height: 12),
          Text('العائد رقم تقديري للتوضيح بس، مش وعد بعائد ولا نصيحة استثمارية.',
              style: mzt(size: 10, weight: FontWeight.w600, color: Mz.muted2, height: 1.5)),
        ],
      ),
    );
  }
}
