import 'package:flutter/material.dart';
import '../data.dart';
import '../navigation.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/ui.dart';

/// The way back into a profile that already exists on this device.
///
/// There is no email and no password: the app keeps everything locally, so the
/// only thing that guards it is the 4-digit PIN the person set. With no PIN set
/// the screen just says so and lets them in.
class S01Login extends StatelessWidget {
  const S01Login({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1000) {
          return Container(
            color: Mz.page,
            alignment: Alignment.center,
            child: const SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: SignInCard(),
            ),
          );
        }
        return Row(
          children: [
            SizedBox(width: 430, child: BrandPanel()),
            Expanded(
              child: ColoredBox(
                color: Mz.page,
                child: Center(child: SignInCard()),
              ),
            ),
            SizedBox(width: 430, child: ArtPanel()),
          ],
        );
      },
    );
  }
}

class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Mz.c(Color(0xFF0C2454)), Mz.c(Color(0xFF0A1B3F)), Mz.c(Color(0xFF06122B))],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _PatternPainter()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const MzLogo(size: 104),
                const SizedBox(height: 18),
                Text('ميزان', style: kufi(size: 44, letterSpacing: 1)),
                const SizedBox(height: 6),
                Text('خطّط • ادّخر • استثمر',
                    style: mzt(
                        size: 15,
                        weight: FontWeight.w600,
                        color: Mz.c(Color(0xFFD9C79B)),
                        letterSpacing: 3)),
                const SizedBox(height: 14),
                Container(
                  width: 44,
                  height: 2,
                  decoration: BoxDecoration(
                    color: Mz.c(Color(0xFFD8B368)),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 280,
                  child: Text(
                    'مستشارك المالي الذكي للبيت والمشروع الصغير. ميزانية أوضح، وقرارات أذكى كل شهر.',
                    textAlign: TextAlign.center,
                    style: mzt(
                        size: 13.5,
                        weight: FontWeight.w500,
                        color: Mz.c(Color(0xFFA9BAD6)),
                        height: 1.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Mz.c(Color(0xFFD8B368)).withValues(alpha: 0.16);
    final c = Offset(size.width / 2, size.height / 2);
    for (final r in [150.0, 230.0, 310.0]) {
      canvas.drawCircle(c, r, paint);
    }
    canvas.drawLine(Offset(-20, size.height * 0.33), Offset(size.width + 20, size.height * 0.69), paint);
    canvas.drawLine(Offset(-20, size.height * 0.69), Offset(size.width + 20, size.height * 0.33), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SignInCard extends StatefulWidget {
  const SignInCard({super.key});

  @override
  State<SignInCard> createState() => _SignInCardState();
}

class _SignInCardState extends State<SignInCard> {
  final _pin = TextEditingController();

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _enter() {
    final s = MzScope.of(context);
    if (s.pin.isEmpty) {
      s.go(1);
      showMzSnack(context, 'أهلاً بيك يا ${s.userName}');
      return;
    }
    if (s.unlock(_pin.text.trim())) {
      s.go(1);
      showMzSnack(context, 'أهلاً بيك يا ${s.userName}');
    } else {
      _pin.clear();
      showMzSnack(context, 'الكود مش صح', good: false);
    }
  }

  Future<void> _startOver() async {
    final s = MzScope.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('تبدأ من جديد؟', style: mzt(size: 15, weight: FontWeight.w800)),
        content: SizedBox(
          width: 320,
          child: Text(
            'هيتشال الاسم وكل المعاملات والأهداف والفواتير من على الجهاز، وترجع لشاشة التسجيل.',
            style: mzt(size: 12, weight: FontWeight.w600, color: Mz.ink2, height: 1.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('خلاص لا', style: mzt(size: 12.5, weight: FontWeight.w700, color: Mz.muted)),
          ),
          TextButton(
            key: const ValueKey('signin-start-over'),
            onPressed: () {
              Navigator.of(ctx).pop();
              s.clearAll();
            },
            child: Text('امسح وابدأ من جديد',
                style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final hasPin = s.pin.isNotEmpty;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 28),
      decoration: BoxDecoration(
        color: Mz.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Mz.line),
        boxShadow: Mz.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Mz.c(Color(0xFF4C7AC4)), Mz.c(Color(0xFF1E3E78))]),
                ),
                child: Center(
                  child: Text(
                    s.userName.isEmpty ? '؟' : s.userName.substring(0, 1),
                    style: mzt(size: 18, weight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.userName.isEmpty ? 'من غير اسم' : s.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: mzt(size: 15, weight: FontWeight.w800)),
                    Text('حساب محلي على الجهاز',
                        style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('تسجيل الدخول',
              style: mzt(size: 22, weight: FontWeight.w800, letterSpacing: -0.3)),
          const SizedBox(height: 4),
          Text(
            hasPin
                ? 'اكتب الكود السري بتاعك عشان تفتح ميزانيتك.'
                : 'مفيش كود سري متظبط على الجهاز ده — تقدر تظبطه من «القفل والخصوصية».',
            style: mzt(size: 12, weight: FontWeight.w600, color: Mz.muted, height: 1.7),
          ),
          const SizedBox(height: 20),
          if (hasPin) ...[
            Field(
              label: 'الكود السري',
              labelSize: 11.5,
              child: MzTextField(
                hint: '••••',
                icon: Icons.lock_outline_rounded,
                height: 46,
                controller: _pin,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(height: 18),
          ],
          Btn(label: 'دخول', height: 48, onTap: _enter),
          const SizedBox(height: 14),
          Center(
            child: InkWell(
              onTap: () {
                final s2 = MzScope.of(context);
                s2.go(MzIdx.settings);
              },
              child: Text('الإعدادات والقفل والخصوصية',
                  style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.acc)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Divider(color: Mz.line)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('أو', style: mzt(size: 11.5, color: Mz.muted2)),
              ),
              Expanded(child: Divider(color: Mz.line)),
            ],
          ),
          const SizedBox(height: 16),
          Btn(
            label: 'مش انت؟ ابدأ من جديد',
            kind: BtnKind.outline,
            icon: Icons.restart_alt_rounded,
            height: 46,
            onTap: _startOver,
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'كل حاجة على الجهاز: مفيش سيرفر، مفيش بريد، ومفيش حساب سحابي.',
              textAlign: TextAlign.center,
              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2, height: 1.7),
            ),
          ),
        ],
      ),
    );
  }
}

class ArtPanel extends StatelessWidget {
  const ArtPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final goal = s.goals.isEmpty ? null : s.goals.first;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Mz.c(Color(0xFF12305F)), Mz.c(Color(0xFF0E2549)), Mz.c(Color(0xFF0A1B3F))],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.4, -0.5),
                  radius: 0.9,
                  colors: [Mz.amber2.withValues(alpha: 0.18), Colors.transparent],
                ),
              ),
            ),
          ),
          const Center(child: PhoneMockup()),
          Positioned(
            top: 120,
            right: 36,
            child: FloatCard(
              cap: 'وفّرت الشهر ده',
              big: egp(s.savings),
              unit: 'ج.م',
              cap2:
                  '${s.budget <= 0 ? 0 : (s.savings / s.budget * 100).round()}% من ميزانيتك راحت للادخار',
              barPct: s.budget <= 0 ? 0 : (s.savings / s.budget * 100),
              width: 238,
            ),
          ),
          Positioned(
            bottom: 130,
            left: 34,
            child: FloatCard(
              cap: 'هدف الادخار',
              big: goal == null ? '0' : egp(goal.saved),
              unit: goal == null ? 'من غير هدف' : 'من ${egp(goal.target)} ج.م',
              cap2: goal == null ? 'ابدأ هدف جديد' : '${(goal.pct * 100).round()}% خلصت',
              barPct: goal == null ? 0 : goal.pct * 100,
              width: 214,
            ),
          ),
        ],
      ),
    );
  }
}

class FloatCard extends StatelessWidget {
  const FloatCard({
    super.key,
    required this.cap,
    required this.big,
    required this.unit,
    required this.cap2,
    required this.barPct,
    required this.width,
  });

  final String cap;
  final String big;
  final String unit;
  final String cap2;
  final double barPct;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Mz.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x66030C1E), blurRadius: 40, offset: Offset(0, 18))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(cap, style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.muted)),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(big, style: mzt(size: 21, weight: FontWeight.w800)),
              const SizedBox(width: 4),
              Text(unit, style: mzt(size: 11, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          const SizedBox(height: 9),
          BarLine(pct: barPct, height: 7),
          const SizedBox(height: 7),
          Text(cap2, style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.green)),
        ],
      ),
    );
  }
}

class PhoneMockup extends StatelessWidget {
  const PhoneMockup({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Transform.rotate(
      angle: -0.035,
      child: Container(
        width: 232,
        height: 500,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Mz.c(Color(0xFF1B3A73)), Mz.c(Color(0xFF0A1B3F))],
          ),
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          boxShadow: const [BoxShadow(color: Color(0x8C030A1A), blurRadius: 60, offset: Offset(0, 30))],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Mz.page,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('ميزان', style: kufi(size: 13, color: Mz.accStrong)),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Mz.surface,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(Icons.notifications_none_rounded, size: 12, color: Mz.ink2),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Mz.c(Color(0xFF16376E)), Mz.navy800],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الميزانية المتبقية',
                        style: mzt(size: 9, weight: FontWeight.w700, color: Colors.white70)),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(egp(s.left),
                            style: mzt(size: 17, weight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(width: 3),
                        Text('ج.م',
                            style: mzt(size: 9, weight: FontWeight.w700, color: Colors.white70)),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FractionallySizedBox(
                          widthFactor: (s.leftPct / 100).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Mz.green2,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text('من ${egp(s.budget)} ج.م • فاضل ${s.daysLeft} يوم',
                        style: mzt(size: 8, weight: FontWeight.w600, color: Colors.white60)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Mz.surface, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    SizedBox(
                      width: 62,
                      height: 62,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size.square(62),
                            painter: _MiniDonut((s.spentPct / 100).clamp(0.0, 1.0)),
                          ),
                          Text('${s.spentPct.round()}%', style: mzt(size: 12, weight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('مصروف الشهر',
                            style: mzt(size: 8.5, weight: FontWeight.w600, color: Mz.muted)),
                        Text('${egp(s.spent)} ج.م', style: mzt(size: 11, weight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              for (final t in ([...s.familyTxs]..sort((a, b) => b.date.compareTo(a.date))).take(3)) ...[
                _phoneRow(
                  catById(t.catId).icon,
                  t.title,
                  catById(t.catId).name,
                  '${t.isIn ? '+' : '-'}${egp(t.amount)} ج.م',
                  t.isIn ? Mz.mintBg : Mz.softBlue,
                  t.isIn ? Mz.green : Mz.acc,
                ),
                const SizedBox(height: 8),
              ],
              if (s.familyTxs.isEmpty)
                Text('مفيش معاملات لسه — سجّل أول مصروف.',
                    style: mzt(size: 9, weight: FontWeight.w600, color: Mz.muted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _phoneRow(IconData icon, String title, String sub, String amount, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: Mz.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 13, color: fg),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 9.5, weight: FontWeight.w700)),
                Text(sub, style: mzt(size: 8, weight: FontWeight.w600, color: Mz.muted)),
              ],
            ),
          ),
          Text(amount, style: mzt(size: 9.5, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _MiniDonut extends CustomPainter {
  _MiniDonut(this.pct);
  final double pct;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - 9) / 2,
    );
    canvas.drawCircle(
      rect.center,
      rect.width / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = Mz.c(Mz.c(Color(0xFFEDF1F8))),
    );
    canvas.drawArc(
      rect,
      -1.5708,
      6.2832 * pct,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = Mz.navy600,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniDonut old) => old.pct != pct;
}
