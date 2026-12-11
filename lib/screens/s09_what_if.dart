import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S09WhatIf extends StatefulWidget {
  const S09WhatIf({super.key});

  @override
  State<S09WhatIf> createState() => _S09WhatIfState();
}

class _S09WhatIfState extends State<S09WhatIf> {
  final _item = TextEditingController();
  final _amount = TextEditingController();
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      final s = MzScope.of(context);
      _item.text = s.whatIfItem;
      _amount.text = s.whatIfAmount.round().toString();
      _initialised = true;
    }
  }

  @override
  void dispose() {
    _item.dispose();
    _amount.dispose();
    super.dispose();
  }

  double get _value => double.tryParse(_amount.text.replaceAll(',', '').trim()) ?? 0;

  void _save() {
    final s = MzScope.of(context);
    s.setWhatIf(_item.text.trim().isEmpty ? 'مصروف جديد' : _item.text.trim(), _value);
    showMzSnack(context, 'اتحفظ السؤال');
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final after = s.left - _value;
    final perDayAfter = after <= 0 ? 0.0 : after / s.daysLeft;
    final safetyAfter = (100 -
            ((s.spent + _value) / (s.budget <= 0 ? 1 : s.budget) * 100) / 2)
        .clamp(0, 100)
        .toDouble();
    final item = _item.text.trim().isEmpty ? 'حاجة' : _item.text.trim();
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'محاكي «ماذا لو؟»',
            sub: 'اسأل قبل ما تصرف، وشوف النتيجة على ميزانيتك.',
            icon: Icons.auto_awesome_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          SizedBox(height: 440, child: _questionPanel(s, after, perDayAfter, safetyAfter, item)),
          const SizedBox(height: 14),
          SizedBox(height: 300, child: _beforeAfter(s, after, perDayAfter, safetyAfter)),
          const SizedBox(height: 14),
          _optionsPanel(s, compact: true),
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
            title: 'محاكي «ماذا لو؟»',
            sub: 'اسأل قبل ما تصرف، وشوف النتيجة على ميزانيتك.',
            icon: Icons.auto_awesome_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          SizedBox(
            height: 420,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 106, child: _questionPanel(s, after, perDayAfter, safetyAfter, item)),
                const SizedBox(width: 16),
                Expanded(flex: 100, child: _beforeAfter(s, after, perDayAfter, safetyAfter)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: _optionsPanel(s)),
        ],
      ),
    );
  }

  Widget _questionPanel(
      MzState s, double after, double perDayAfter, double safetyAfter, String item) {
    return Panel(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PanelHead(
              title: 'سؤالك',
              icon: Icons.help_outline_rounded,
              trailing: ChipSoft('محاكاة', bg: Mz.softBlue, fg: Mz.acc, height: 24),
            ),
            MzTextField(hint: 'هتشتري إيه؟', controller: _item, onChanged: (_) => setState(() {})),
            const SizedBox(height: 8),
            MzTextField(
              hint: 'المبلغ',
              icon: Icons.payments_outlined,
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            Text('«لو اشتريت $item بـ${egp(_value)} جنيه الأسبوع ده؟»',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(egp(after), style: mzt(size: 34, weight: FontWeight.w800, letterSpacing: -1)),
                const SizedBox(width: 6),
                Text('ج.م', style: mzt(size: 14, weight: FontWeight.w700, color: Mz.muted)),
              ],
            ),
            Text('المتبقي بعد الشراء',
                style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
            const SizedBox(height: 2),
            Text('${s.daysLeft} يوم بـ${egp(perDayAfter)} ج.م في اليوم.',
                style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
            const SizedBox(height: 10),
            AlertRow(
              title: safetyAfter < 50
                  ? 'مؤشر الأمان ينزل من ${s.safety.round()}% لـ${safetyAfter.round()}%'
                  : 'مؤشر الأمان ينزل لـ${safetyAfter.round()}%',
              sub: safetyAfter < 50
                  ? 'ده يدخل في منطقة الخطر، وأي مصروف مفاجئ هيبقى صعب.'
                  : 'لسه في المنطقة المستقرة، بس المتبقي بيقل.',
              icon: safetyAfter < 50 ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Btn(
                    label: 'اسأل تاني',
                    kind: BtnKind.ghost,
                    onTap: () {
                      setState(() {
                        _item.clear();
                        _amount.clear();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Btn(label: 'احفظ السؤال', onTap: _save)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _beforeAfter(MzState s, double after, double perDayAfter, double safetyAfter) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'قبل وبعد', icon: Icons.compare_arrows_rounded),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BaCol(
                  title: 'قبل',
                  values: [
                    (value: egp(s.left), unit: 'ج.م', label: 'المتبقي'),
                    (value: '${s.safety.round()}%', unit: '', label: 'مؤشر الأمان'),
                    (value: egp(s.perDay), unit: 'ج.م', label: 'المتاح في اليوم'),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BaCol(
                  title: 'بعد',
                  after: true,
                  values: [
                    (value: egp(after), unit: 'ج.م', label: 'المتبقي'),
                    (value: '${safetyAfter.round()}%', unit: '', label: 'مؤشر الأمان'),
                    (value: egp(perDayAfter), unit: 'ج.م', label: 'المتاح في اليوم'),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Text('أثر القرار على الشهر',
                  style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
              const Spacer(),
              Text('-${egp(_value)} ج.م',
                  style: mzt(size: 13, weight: FontWeight.w800, color: Mz.red)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _optionsPanel(MzState s, {bool compact = false}) {
    final used = (_value * 0.55).roundToDouble();
    final usedSafety = (100 -
            ((s.spent + used) / (s.budget <= 0 ? 1 : s.budget) * 100) / 2)
        .clamp(0, 100)
        .toDouble();
    final monthly = _value / 4;
    final monthSafety = (100 -
            ((s.spent + monthly) / (s.budget <= 0 ? 1 : s.budget) * 100) / 2)
        .clamp(0, 100)
        .toDouble();
    final cards = [
      OptCard(
        compact: compact,
        title: 'نسخة مستعملة بحالة كويسة',
        price: '${egp(used)} ج.م',
        sub: 'المؤشر ينزل لـ${usedSafety.round()}% وتبقى مستقر',
        tagline: 'أقل خطر',
      ),
      OptCard(
        compact: compact,
        title: 'استنى 3 أسابيع واشترى جديد',
        price: '${egp(_value)} ج.م',
        sub: 'المؤشر يفضل ${s.safety.round()}% وانتظرت شوية',
        tagline: 'أنصح بيه',
        tagColor: Mz.amber,
      ),
      OptCard(
        compact: compact,
        title: 'تقسيط على 4 شهور',
        price: '${egp(monthly)} ج.م شهريًا',
        sub: 'المؤشر ${monthSafety.round()}% بس الشهر الجاي يبقى مضغوط',
        tagline: 'وسط',
        tagColor: Mz.muted,
      ),
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'بدائل ميزان بيقترحها',
            icon: Icons.lightbulb_outline_rounded,
            trailing: InkWell(
              onTap: () => showMzSnack(context,
                  'البدائل محسوبة من نفس المبلغ: مستعمل 55%، تقسيط على 4 شهور، أو تأجيل.'),
              child: LinkMore('قارن كل البدائل'),
            ),
          ),
          if (compact)
            Column(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  cards[i],
                ],
              ],
            )
          else
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: cards[i]),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 10),
          Text('الأرقام دي محاكاة على أرقام الشهر المحفوظة، مش توصية شراء.',
              style: mzt(size: 10, weight: FontWeight.w600, color: Mz.muted2)),
        ],
      ),
    );
  }
}
