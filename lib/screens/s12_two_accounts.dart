import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S12TwoAccounts extends StatelessWidget {
  const S12TwoAccounts({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'وضع واحد، حسابين منفصلين',
            sub: 'بيانات البيت ما تختلطش ببيانات الشغل، ولا جنيه يتعدّى.',
            icon: Icons.account_balance_wallet_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(height: 340, child: _HouseCard()),
          const SizedBox(height: 18),
          const _SepDivider(),
          const SizedBox(height: 18),
          const SizedBox(height: 340, child: _BizCard()),
          const SizedBox(height: 14),
          const SizedBox(height: 415, child: _SeparatePanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 300, child: _SwitchPanel(compact: true)),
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
            title: 'وضع واحد، حسابين منفصلين',
            sub: 'بيانات البيت ما تختلطش ببيانات الشغل، ولا جنيه يتعدّى.',
            icon: Icons.account_balance_wallet_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(
            height: 330,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 100, child: _HouseCard()),
                SizedBox(width: 14),
                SizedBox(width: 44, child: _SepBadge()),
                SizedBox(width: 14),
                Expanded(flex: 100, child: _BizCard()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 110, child: _SeparatePanel()),
                SizedBox(width: 16),
                Expanded(flex: 92, child: _SwitchPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HouseCard extends StatelessWidget {
  const _HouseCard();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Mz.c(Color(0xFFEAF7EE)), Mz.c(Color(0xFFDCF1E4))],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Mz.c(Color(0xFFC9E7D4))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.home_outlined, size: 17, color: Mz.green),
              const SizedBox(width: 8),
              Text('ميزانية البيت', style: mzt(size: 14, weight: FontWeight.w800)),
              const Spacer(),
              ChipSoft('حساب شخصي', height: 22, size: 10),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(egp(s.left), style: mzt(size: 30, weight: FontWeight.w800, letterSpacing: -1)),
              const SizedBox(width: 5),
              Text('ج.م',
                  style: mzt(size: 12, weight: FontWeight.w700, color: Mz.c(Color(0xFF2C6B4C)))),
            ],
          ),
          Text('المتبقي',
              style: mzt(size: 11, weight: FontWeight.w700, color: Mz.c(Color(0xFF2C6B4C)))),
          const SizedBox(height: 10),
          BarLine(pct: s.leftPct, color: Mz.green, height: 8),
          const Spacer(),
          _row('الميزانية الشهرية', '${egp(s.budget)} ج.م'),
          _row('المصروف', '${egp(s.spent)} ج.م'),
          _row('مؤشر الأمان', '${s.safety.round()}% ${s.safety >= 50 ? 'مستقر' : 'خطر'}'),
          _row('الهدف', s.goals.isEmpty ? 'مفيش هدف' : s.goals.first.name, last: true),
        ],
      ),
    );
  }

  Widget _row(String k, String v, {bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 7),
      child: Row(
        children: [
          Text(k, style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF2C6B4C)))),
          const Spacer(),
          Text(v, style: mzt(size: 12, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _BizCard extends StatelessWidget {
  const _BizCard();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final pct = s.businessRevenue <= 0
        ? 0.0
        : (s.businessProfit / s.businessRevenue * 100).clamp(0, 100).toDouble();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Mz.c(Color(0xFF132E63)), Mz.navy800],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Mz.navy800),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.storefront_outlined, size: 17, color: Colors.white),
              const SizedBox(width: 8),
              Text('المشروع الصغير',
                  style: mzt(size: 14, weight: FontWeight.w800, color: Colors.white)),
              const Spacer(),
              ChipSoft('حساب شغل',
                  bg: Color(0x26FFFFFF), fg: Colors.white, height: 22, size: 10),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(egp(s.businessProfit),
                  style: mzt(size: 30, weight: FontWeight.w800, color: Colors.white, letterSpacing: -1)),
              const SizedBox(width: 5),
              Text('ج.م', style: mzt(size: 12, weight: FontWeight.w700, color: Colors.white70)),
            ],
          ),
          Text('ربح الشهر', style: mzt(size: 11, weight: FontWeight.w700, color: Colors.white70)),
          const SizedBox(height: 10),
          BarLine(pct: pct, color: Mz.green2, height: 8),
          const Spacer(),
          _row('الإيراد', '${egp(s.businessRevenue)} ج.م'),
          _row('تكاليف الخام', '${egp(s.businessCosts)} ج.م'),
          _row('نقطة التعادل', '${egp(s.businessBreakEven)} وحدة'),
          _row('الهدف', 'ماكينة تغليف', last: true),
        ],
      ),
    );
  }

  Widget _row(String k, String v, {bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 7),
      child: Row(
        children: [
          Text(k, style: mzt(size: 11.5, weight: FontWeight.w700, color: Colors.white70)),
          const Spacer(),
          Text(v, style: mzt(size: 12, weight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }
}

class _SepDivider extends StatelessWidget {
  const _SepDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: Mz.c(Color(0xFFDDE5F2)))),
        const SizedBox(width: 10),
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Mz.surface,
            shape: BoxShape.circle,
            border: Border.all(color: Mz.line),
            boxShadow: Mz.shadowSm,
          ),
          child: Icon(Icons.call_split_rounded, size: 15, color: Mz.acc),
        ),
        const SizedBox(width: 8),
        Text('منفصل تمامًا', style: mzt(size: 10.5, weight: FontWeight.w800, color: Mz.muted)),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: Mz.c(Color(0xFFDDE5F2)))),
      ],
    );
  }
}

class _SepBadge extends StatelessWidget {
  const _SepBadge();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Mz.c(Color(0xFFDDE5F2)), Mz.c(Color(0xFFB9C9E4)), Mz.c(Color(0xFFDDE5F2))],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text('منفصل', style: mzt(size: 10, weight: FontWeight.w800, color: Mz.muted)),
        const SizedBox(height: 2),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Mz.surface,
            shape: BoxShape.circle,
            border: Border.all(color: Mz.line),
            boxShadow: Mz.shadowSm,
          ),
          child: Icon(Icons.call_split_rounded, size: 16, color: Mz.acc),
        ),
        const SizedBox(height: 2),
        Text('تمامًا', style: mzt(size: 10, weight: FontWeight.w800, color: Mz.muted)),
        const SizedBox(height: 6),
        Expanded(
          child: Container(
            width: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Mz.c(Color(0xFFDDE5F2)), Mz.c(Color(0xFFB9C9E4)), Mz.c(Color(0xFFDDE5F2))],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SeparatePanel extends StatelessWidget {
  const _SeparatePanel();

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'إيه اللي منفصل', icon: Icons.verified_user_outlined),
          const CheckRow(title: 'المعاملات', sub: 'كل معاملة بتتسجل في حسابها بس.'),
          const SizedBox(height: 10),
          const CheckRow(title: 'التقارير', sub: 'تقرير البيت ما فيهوش أرقام المشروع.'),
          const SizedBox(height: 10),
          const CheckRow(title: 'الأهداف', sub: 'هدف اللابتوب وهدف الماكينة منفصلين.'),
          const SizedBox(height: 10),
          const CheckRow(title: 'الإشعارات', sub: 'تنبيه الشغل ما يوصلكش على حساب البيت.'),
          const Spacer(),
          const ImpactStrip('مفيش رقم بيتعدّى من حساب للتاني، ولا تقرير بيخلط الاتنين.'),
        ],
      ),
    );
  }
}

class _SwitchPanel extends StatelessWidget {
  const _SwitchPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'بدّل الحساب', icon: Icons.swap_horiz_rounded),
          InkWell(
            onTap: () => s.go(1),
            borderRadius: BorderRadius.circular(13),
            child: DetRow(
              icon: Icons.home_outlined,
              title: 'ميزانية البيت',
              sub: 'الحساب الحالي',
              conf: 'مفتوح',
              iconBg: Mz.mintBg,
              iconColor: Mz.green,
              compact: compact,
            ),
          ),
          InkWell(
            onTap: () => s.go(9),
            borderRadius: BorderRadius.circular(13),
            child: DetRow(
              icon: Icons.storefront_outlined,
              title: 'المشروع الصغير',
              sub: '${egp(s.businessRevenue)} ج.م إيراد الشهر',
              conf: 'افتح',
              iconBg: Mz.softBlue,
              iconColor: Mz.acc,
              compact: compact,
            ),
          ),
          const Spacer(),
          Text('الحسابين منفصلين في الأرقام. التبديل بيفتح شاشة المشروع.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
        ],
      ),
    );
  }
}
