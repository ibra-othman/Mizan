import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S06Investment extends StatelessWidget {
  const S06Investment({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'الاستثمار والادخار',
            sub: 'خلّي فلوسك تنمو بأمان، على قد ميزانيتك.',
            icon: Icons.trending_up_rounded,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          _OpportunitiesCard(compact: true, scroll: false),
          const SizedBox(height: 14),
          _AdviceCard(scroll: false),
        ],
      );
    }
    return FillBody(
      minHeight: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: 'الاستثمار والادخار',
            sub: 'خلّي فلوسك تنمو بأمان، على قد ميزانيتك.',
            icon: Icons.trending_up_rounded,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 138, child: _OpportunitiesCard()),
                SizedBox(width: 16),
                Expanded(flex: 100, child: _AdviceCard()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OpportunitiesCard extends StatelessWidget {
  const _OpportunitiesCard({this.compact = false, this.scroll = true});

  final bool compact;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final opps = [
      _Opp(
        icon: Icons.account_balance_outlined,
        title: 'شهادة ادخار',
        tag: 'عائد ثابت ومضمون',
        ret: '~12%',
        from: 'يبدأ من 1,000 ج.م',
        bg: Mz.softBlue,
        fg: Mz.acc,
        onTap: () => _investDialog(context, s, 'certificate', 'شهادة ادخار', 1000),
      ),
      _Opp(
        icon: Icons.pie_chart_outline,
        title: 'صناديق استثمار',
        tag: 'نمو متوازن',
        ret: '~15%',
        from: 'يبدأ من 500 ج.م',
        bg: Mz.mintBg,
        fg: Mz.green,
        onTap: () => _investDialog(context, s, 'fund', 'صندوق نمو متوازن', 500),
      ),
      _Opp(
        icon: Icons.candlestick_chart_outlined,
        title: 'البورصة',
        tag: 'نمو طويل المدى',
        ret: '~18%+',
        from: 'يبدأ من 1,000 ج.م',
        bg: Mz.creamBg,
        fg: Mz.amber,
        onTap: () => _investDialog(context, s, 'stocks', 'أسهم البورصة', 1000),
      ),
    ];
    return Panel(
      child: _wrap(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PanelHead(
              title: 'فرص تناسب ميزانيتك',
              icon: Icons.explore_outlined,
              sub: 'ابدأ بمبلغ صغير، وتقدر تسحب في أي وقت',
            ),
            if (compact)
              Column(
                children: [
                  for (var i = 0; i < opps.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    opps[i],
                  ],
                ],
              )
            else
              Row(
                children: [
                  for (var i = 0; i < opps.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: opps[i]),
                  ],
                ],
              ),
            const SizedBox(height: 18),
            PanelHead(
              title: 'محفظتي',
              icon: Icons.account_balance_wallet_outlined,
              trailing: InkWell(
                onTap: () => s.go(16),
                child: LinkMore('حوّل فلوس'),
              ),
            ),
            TxRow(
              icon: Icons.account_balance_outlined,
              title: 'شهادة ادخار',
              sub: '12% سنويًا • أرصدة محفوظة على الجهاز',
              amount: '${egp(s.savings)} ج.م',
              neutral: true,
              iconBg: Mz.softBlue,
              iconColor: Mz.acc,
            ),
            const SizedBox(height: 7),
            TxRow(
              icon: Icons.pie_chart_outline,
              title: 'صندوق نمو متوازن',
              sub: '15% سنويًا • تقديري',
              amount: '${egp(s.fund)} ج.م',
              neutral: true,
              iconBg: Mz.mintBg,
              iconColor: Mz.green,
            ),
            const SizedBox(height: 7),
            TxRow(
              icon: Icons.candlestick_chart_outlined,
              title: 'أسهم البورصة',
              sub: 'طويل المدى • متغير',
              amount: '${egp(s.stocks)} ج.م',
              neutral: true,
              iconBg: Mz.creamBg,
              iconColor: Mz.amber,
            ),
            const SizedBox(height: 7),
            TxRow(
              icon: Icons.savings_outlined,
              title: 'متاح للاستثمار',
              sub: 'نقدي جاهز في المحفظة',
              amount: '${egp(s.wallet)} ج.م',
              neutral: true,
              iconBg: Mz.c(Color(0xFFF1F4FA)),
              iconColor: Mz.muted,
            ),
            const SizedBox(height: 14),
            const ImpactStrip(
              'المبلغ اللي بتحوّله بيتنقل من محفظتك للمحفظة الاستثمارية، والأرقام بتتحفظ على الجهاز.',
              icon: Icons.shield_outlined,
            ),
            const SizedBox(height: 10),
            Text(
              'الأرقام دي للعرض التوضيحي في النسخة التجريبية، ومش نصيحة استثمارية.',
              style: mzt(size: 10, weight: FontWeight.w600, color: Mz.muted2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wrap(Widget child) => scroll ? SingleChildScrollView(child: child) : child;
}

class _Opp extends StatelessWidget {
  const _Opp({
    required this.icon,
    required this.title,
    required this.tag,
    required this.ret,
    required this.from,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String tag;
  final String ret;
  final String from;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Mz.c(Color(0xFFFAFBFE)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Mz.line),
        ),
        child: Column(
          children: [
            IconBox(icon: icon, size: 46, radius: 14, bg: bg, color: fg, iconSize: 22),
            const SizedBox(height: 8),
            Text(title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mzt(size: 12.5, weight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(tag,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 6),
            Text(ret, style: mzt(size: 15, weight: FontWeight.w800, color: Mz.green)),
            Text('سنويًا', style: mzt(size: 10, weight: FontWeight.w700, color: Mz.muted)),
            const SizedBox(height: 6),
            Text(from,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.ink2)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('حوّل مبلغ',
                    style: mzt(size: 10.5, weight: FontWeight.w800, color: Mz.acc)),
                const SizedBox(width: 4),
                Icon(Icons.arrow_back_rounded, size: 11, color: Mz.acc),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AdviceCard extends StatelessWidget {
  const _AdviceCard({this.scroll = true});

  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final yearly = s.investments * 0.12;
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
                Text('نصايح ميزان',
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Mz.ink)),
              ],
            ),
            const SizedBox(height: 6),
            Text('شوية عادات صغيرة بتفرق كتير آخر الشهر.',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.c(Color(0xFF6A5220)))),
            const SizedBox(height: 14),
            for (final t in const [
              'بلاش مشتريات مش محتاجها.',
              'استغل العروض والخصومات.',
              'ادّخر مبلغ صغير كل شهر.',
              'خلي 10% للاستثمار على الأقل.',
              'افهم المخاطر قبل أي مبلغ.',
              'ما تحطش كل مدخراتك في استثمار واحد.',
              'راجع محفظتك كل 3 شهور.',
            ]) ...[
              AiItem(t),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 6),
            Text('محفظتك دلوقتي',
                style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF6A5220)))),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(egp(s.savingsTotal), style: mzt(size: 26, weight: FontWeight.w800)),
                const SizedBox(width: 5),
                Text('ج.م', style: mzt(size: 12, weight: FontWeight.w700, color: Mz.muted)),
              ],
            ),
            Text('منها ${egp(s.savings)} ج.م عائد ثابت',
                style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 14),
            Text('عائد تقديري في السنة',
                style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF6A5220)))),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(egp(yearly), style: mzt(size: 22, weight: FontWeight.w800)),
                const SizedBox(width: 5),
                Text('ج.م في السنة',
                    style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
              ],
            ),
            const SizedBox(height: 14),
            Btn(
              label: 'نصايح أكتر',
              kind: BtnKind.dark,
              height: 40,
              onTap: () => showMzSnack(context,
                  'النصايح دي ثابتة في النسخة دي، والتطبيق مش بيقدم توصيات استثمارية.'),
            ),
          ]),
        ),
    );
  }

  Widget _wrap(Widget child) => scroll ? SingleChildScrollView(child: child) : child;
}

Future<void> _investDialog(
    BuildContext context, MzState s, String product, String label, double min) async {
  final controller = TextEditingController(text: min.round().toString());
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('تحويل لـ$label', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('المتاح في محفظتك ${egp(s.wallet)} ج.م • أقل مبلغ ${egp(min)} ج.م',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 10),
            MzTextField(
              hint: 'المبلغ',
              controller: controller,
              icon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            final v = double.tryParse(controller.text.trim()) ?? 0;
            Navigator.of(ctx).pop();
            if (v < min) {
              showMzSnack(context, 'أقل مبلغ ${egp(min)} ج.م', good: false);
              return;
            }
            final ok = s.invest(v, product);
            showMzSnack(
                context,
                ok
                    ? 'اتحوّل ${egp(v)} ج.م لـ$label'
                    : 'المتاح في محفظتك ${egp(s.wallet)} ج.م بس',
                good: ok);
          },
          child: Text('حوّل', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}
