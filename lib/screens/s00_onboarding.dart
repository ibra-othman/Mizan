import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/ui.dart';

/// First-run registration. A brand-new install has no name and no numbers, so
/// this screen asks for them once and then hands over to the dashboard.
///
/// The last step lets the person load the sample month (useful when the app is
/// shown to someone) or start with a completely empty book.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  final _name = TextEditingController();
  final _budget = TextEditingController();
  final _cash = TextEditingController();
  final _saving = TextEditingController();
  bool _demo = false;
  bool? _darkChoice;

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    _cash.dispose();
    _saving.dispose();
    super.dispose();
  }

  double get _budgetValue => mzAmount(_budget.text);
  double get _cashValue => mzAmount(_cash.text);
  double get _savingValue => mzAmount(_saving.text);

  void _next() {
    if (_step == 1 && _name.text.trim().length < 2) {
      showMzSnack(context, 'اكتب اسمك الأول (حرفين على الأقل)', good: false);
      return;
    }
    if (_step < 2) {
      setState(() => _step += 1);
      return;
    }
    _finish();
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step -= 1);
  }

  void _finish() {
    final s = MzScope.of(context);
    s.setDark(_darkChoice ?? s.dark);
    s.completeOnboarding(
      name: _name.text,
      monthlyBudget: _budgetValue,
      cash: _cashValue,
      saving: _savingValue,
      demo: _demo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final dark = _darkChoice ?? s.dark;

    final card = Container(
      width: 470,
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 26),
      decoration: BoxDecoration(
        color: Mz.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Mz.line),
        boxShadow: Mz.shadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (_step > 0)
                InkWell(
                  key: const ValueKey('onboarding-back'),
                  onTap: _back,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(Icons.arrow_forward_rounded, size: 18, color: Mz.ink2),
                  ),
                ),
              const Spacer(),
              _dots(),
            ],
          ),
          const SizedBox(height: 6),
          if (_step == 0) _welcome(dark) else if (_step == 1) _profile() else _ready(dark),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Mz.page,
      body: wide
          ? Row(
              children: [
                const SizedBox(width: 420, child: _BrandColumn()),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: card,
                    ),
                  ),
                ),
              ],
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const MzLogo(size: 40),
                        const SizedBox(width: 10),
                        Text('ميزان', style: kufi(size: 24, color: Mz.accStrong)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    card,
                  ],
                ),
              ),
            ),
    );
  }

  Widget _dots() {
    return Row(
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: i == _step ? 22 : 8,
            height: 8,
            margin: const EdgeInsets.only(left: 5),
            decoration: BoxDecoration(
              color: i == _step ? Mz.navy600 : Mz.line,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------------- step one
  Widget _welcome(bool dark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: MzLogo(size: 74)),
        const SizedBox(height: 14),
        Text('أهلاً بيك في ميزان',
            textAlign: TextAlign.center,
            style: mzt(size: 23, weight: FontWeight.w800, letterSpacing: -0.3)),
        const SizedBox(height: 6),
        Text('مستشارك المالي للبيت والمشروع الصغير. هنسجّل بياناتك مرة واحدة، وبعدها كل حاجة بتتحسب لوحدها.',
            textAlign: TextAlign.center,
            style: mzt(size: 12.5, weight: FontWeight.w600, color: Mz.muted, height: 1.7)),
        const SizedBox(height: 20),
        const _Point(icon: Icons.smartphone_rounded, text: 'بياناتك بتتحفظ على جهازك بس'),
        const SizedBox(height: 9),
        const _Point(icon: Icons.cloud_off_rounded, text: 'مفيش سيرفر ولا حساب على الإنترنت'),
        const SizedBox(height: 9),
        const _Point(icon: Icons.delete_outline_rounded, text: 'تقدر تمسح كل حاجة في أي وقت'),
        const SizedBox(height: 20),
        _ThemeRow(dark: dark, onChanged: (v) => setState(() => _darkChoice = v)),
        const SizedBox(height: 18),
        Btn(label: 'يلا نبدأ', icon: Icons.arrow_back_rounded, height: 48, onTap: _next),
      ],
    );
  }

  // ------------------------------------------------------------- step two
  Widget _profile() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('عرّفنا بنفسك',
            style: mzt(size: 22, weight: FontWeight.w800, letterSpacing: -0.3)),
        const SizedBox(height: 5),
        Text('الأرقام دي هي اللي الداشبورد والتقارير هيتحسبوا عليها، وتقدر تعدّلها بعدين من الإعدادات.',
            style: mzt(size: 12, weight: FontWeight.w600, color: Mz.muted, height: 1.7)),
        const SizedBox(height: 18),
        Field(
          label: 'اسمك',
          labelSize: 11.5,
          child: MzTextField(
            hint: 'اكتب اسمك',
            icon: Icons.person_outline_rounded,
            height: 46,
            controller: _name,
          ),
        ),
        const SizedBox(height: 13),
        Field(
          label: 'دخلك أو ميزانيتك الشهرية',
          labelSize: 11.5,
          child: MzTextField(
            hint: 'مثال: 15000',
            icon: Icons.account_balance_wallet_outlined,
            height: 46,
            controller: _budget,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: Field(
                label: 'فلوس معاك دلوقتي',
                labelSize: 11.5,
                child: MzTextField(
                  hint: 'كاش',
                  icon: Icons.payments_outlined,
                  height: 46,
                  controller: _cash,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Field(
                label: 'مدّخرات',
                labelSize: 11.5,
                child: MzTextField(
                  hint: 'اختياري',
                  icon: Icons.savings_outlined,
                  height: 46,
                  controller: _saving,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('لو مش عارف الأرقام دلوقتي، سيبها فاضية وابدأ — تقدر تدخلها في أي وقت.',
            style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2, height: 1.6)),
        const SizedBox(height: 18),
        Btn(label: 'كمّل', icon: Icons.arrow_back_rounded, height: 48, onTap: _next),
      ],
    );
  }

  // ----------------------------------------------------------- step three
  Widget _ready(bool dark) {
    final name = _name.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('آخر خطوة',
            style: mzt(size: 22, weight: FontWeight.w800, letterSpacing: -0.3)),
        const SizedBox(height: 5),
        Text('تحب تبدأ بدفتر فاضي، ولا تحمّل شهر تجريبي تشوف بيه التطبيق شغال؟',
            style: mzt(size: 12, weight: FontWeight.w600, color: Mz.muted, height: 1.7)),
        const SizedBox(height: 16),
        _Choice(
          selected: !_demo,
          icon: Icons.edit_note_rounded,
          title: 'أبدأ فاضي',
          sub: 'مفيش ولا معاملة — انت اللي هتسجّل كل حاجة بإيدك.',
          onTap: () => setState(() => _demo = false),
        ),
        const SizedBox(height: 10),
        _Choice(
          selected: _demo,
          icon: Icons.auto_awesome_outlined,
          title: 'حمّل بيانات تجريبية',
          sub: 'شهر كامل بمعاملات وفواتير وأهداف عشان تشوف كل الشاشات مليانة. تقدر تمسحها في أي وقت من الإعدادات.',
          onTap: () => setState(() => _demo = true),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: Mz.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Mz.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name.isEmpty ? 'من غير اسم' : name,
                  style: mzt(size: 12.5, weight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                'ميزانية ${egp(_budgetValue)} ج.م • كاش ${egp(_cashValue)} ج.م • مدّخرات ${egp(_savingValue)} ج.م',
                style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _ThemeRow(dark: dark, onChanged: (v) => setState(() => _darkChoice = v)),
        const SizedBox(height: 16),
        Btn(label: 'ابدأ استخدام ميزان', icon: Icons.check_rounded, height: 48, onTap: _next),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBox(icon: icon, size: 30, radius: 9, iconSize: 15),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: mzt(size: 12, weight: FontWeight.w600, color: Mz.ink2))),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.selected,
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Mz.softBlue : Mz.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? Mz.navy600 : Mz.line, width: selected ? 1.6 : 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBox(icon: icon, size: 34, radius: 10, iconSize: 17),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: mzt(size: 13, weight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(sub,
                      style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 19, color: selected ? Mz.navy600 : Mz.muted2),
          ],
        ),
      ),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({required this.dark, required this.onChanged});
  final bool dark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Mz.surfaceAlt,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Mz.line),
      ),
      child: Row(
        children: [
          IconBox(
            icon: dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            size: 32,
            radius: 10,
            iconSize: 15,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('المظهر الغامق',
                    style: mzt(size: 12, weight: FontWeight.w800, height: 1.4)),
                Text(dark ? 'شغال' : 'مقفول',
                    style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
              ],
            ),
          ),
          MzSwitch(on: dark, onTap: () => onChanged(!dark)),
        ],
      ),
    );
  }
}

class _BrandColumn extends StatelessWidget {
  const _BrandColumn();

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
            width: 290,
            child: Text(
              'مستشارك المالي الذكي للبيت والمشروع الصغير. ميزانية أوضح، وقرارات أذكى كل شهر.',
              textAlign: TextAlign.center,
              style: mzt(
                  size: 13.5, weight: FontWeight.w500, color: Mz.c(Color(0xFFA9BAD6)), height: 1.9),
            ),
          ),
        ],
      ),
    );
  }
}
