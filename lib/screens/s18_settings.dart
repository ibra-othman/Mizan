import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/ui.dart';

/// Settings: the profile, the look, the numbers the dashboard starts from, and
/// the data controls (sample month on/off, wipe everything).
class S18Settings extends StatelessWidget {
  const S18Settings({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final header = ScreenHeader(
      title: 'الإعدادات',
      sub: 'بياناتك، مظهر التطبيق، والأرقام اللي كل حاجة بتتحسب منها.',
      icon: Icons.settings_outlined,
      trailing: ChipSoft(
        s.demoData ? 'بيانات تجريبية' : 'بياناتك',
        bg: s.demoData ? Mz.creamBg : Mz.mintBg,
        fg: s.demoData ? Mz.amber : Mz.green,
        icon: s.demoData ? Icons.science_outlined : Icons.person_outline_rounded,
        height: 26,
        size: 10,
      ),
    );

    final left = <Widget>[
      _ProfilePanel(s: s),
      const SizedBox(height: 14),
      _NumbersPanel(s: s),
    ];
    final right = <Widget>[
      _LookPanel(s: s),
      const SizedBox(height: 14),
      _DataPanel(s: s),
      const SizedBox(height: 14),
      _AboutPanel(s: s),
    ];

    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          header,
          ...left,
          const SizedBox(height: 14),
          ...right,
          const SizedBox(height: 8),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: left)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right)),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------- panels

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({required this.s});
  final MzState s;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'ملفي', icon: Icons.person_outline_rounded),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Mz.c(Color(0xFF4C7AC4)), Mz.c(Color(0xFF1E3E78))]),
                ),
                child: Center(
                  child: Text(s.userName.isEmpty ? '؟' : s.userName.substring(0, 1),
                      style: mzt(size: 17, weight: FontWeight.w800, color: Colors.white)),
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
                        style: mzt(size: 14, weight: FontWeight.w800)),
                    Text('حساب محلي على الجهاز — مفيش بريد ولا سيرفر',
                        style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Btn(
                label: 'غيّر الاسم',
                kind: BtnKind.outline,
                height: 36,
                onTap: () => _renameDialog(context, s),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LookPanel extends StatelessWidget {
  const _LookPanel({required this.s});
  final MzState s;

  @override
  Widget build(BuildContext context) {
    final dark = s.dark;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'المظهر', icon: Icons.palette_outlined),
          InkWell(
            key: const ValueKey('settings-dark-mode'),
            onTap: () {
              s.setDark(!dark);
              showMzSnack(context, !dark ? 'المظهر الغامق اتفعّل' : 'المظهر الفاتح رجع');
            },
            borderRadius: BorderRadius.circular(13),
            child: Container(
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
                        Text('الوضع الغامق',
                            style: mzt(size: 12, weight: FontWeight.w800, height: 1.4)),
                        Text(dark ? 'شغال' : 'مقفول',
                            style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                      ],
                    ),
                  ),
                  MzSwitch(on: dark, onTap: () => s.setDark(!dark)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('اختيارك بيتحفظ، والتطبيق يفتح بيه المرة الجاية.',
              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
        ],
      ),
    );
  }
}

class _NumbersPanel extends StatelessWidget {
  const _NumbersPanel({required this.s});
  final MzState s;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'أرقامي', icon: Icons.calculate_outlined),
          _NumberRow(
            label: 'الميزانية الشهرية',
            sub: 'الدخل اللي بتقسم عليه الشهر',
            value: s.budget,
            onTap: () => _numberDialog(
              context,
              title: 'الميزانية الشهرية',
              initial: s.budget,
              onSave: (v) {
                s.setBudget(v);
                showMzSnack(context, 'الميزانية بقت ${egp(v)} ج.م');
              },
            ),
          ),
          const SizedBox(height: 9),
          _NumberRow(
            label: 'فلوس معاك',
            sub: 'الكاش اللي بره خطة الشهر',
            value: s.wallet,
            onTap: () => _numberDialog(
              context,
              title: 'فلوس معاك',
              initial: s.wallet,
              onSave: (v) {
                s.setWallet(v);
                showMzSnack(context, 'الرصيد بقى ${egp(v)} ج.م');
              },
            ),
          ),
          const SizedBox(height: 9),
          _NumberRow(
            label: 'مدّخرات',
            sub: 'اللي ركنته على جنب',
            value: s.savings,
            onTap: () => _numberDialog(
              context,
              title: 'مدّخرات',
              initial: s.savings,
              onSave: (v) {
                s.setSavings(v);
                showMzSnack(context, 'المدّخرات بقت ${egp(v)} ج.م');
              },
            ),
          ),
          const SizedBox(height: 11),
          Text('المصروف والدخل بتسجّلهم من شاشة «المعاملات» — وكل رقم هنا بيتحرّك معاهم.',
              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
        ],
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({
    required this.label,
    required this.sub,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String sub;
  final double value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Mz.surfaceAlt,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Mz.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: mzt(size: 12, weight: FontWeight.w800, height: 1.4)),
                  Text(sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('${egp(value)} ج.م', style: mzt(size: 13, weight: FontWeight.w800)),
            const SizedBox(width: 7),
            Icon(Icons.edit_outlined, size: 14, color: Mz.muted2),
          ],
        ),
      ),
    );
  }
}

class _DataPanel extends StatelessWidget {
  const _DataPanel({required this.s});
  final MzState s;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'البيانات', icon: Icons.storage_outlined),
          Row(
            children: [
              Expanded(child: MiniStat(k: 'معاملات', v: '${s.txs.length}')),
              const SizedBox(width: 8),
              Expanded(child: MiniStat(k: 'التزامات', v: '${s.bills.length}')),
              const SizedBox(width: 8),
              Expanded(child: MiniStat(k: 'أهداف', v: '${s.goals.length}')),
            ],
          ),
          const SizedBox(height: 11),
          if (s.demoData) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Mz.creamBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Mz.creamLine),
              ),
              child: Row(
                children: [
                  Icon(Icons.science_outlined, size: 15, color: Mz.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('الشهر اللي على الشاشة بيانات تجريبية مش بياناتك.',
                        style: mzt(size: 11, weight: FontWeight.w700, color: Mz.amber, height: 1.5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Btn(
              label: 'امسح البيانات التجريبية',
              kind: BtnKind.outline,
              icon: Icons.cleaning_services_outlined,
              height: 40,
              onTap: () {
                s.clearDemo();
                showMzSnack(context, 'البيانات التجريبية اتشالت');
              },
            ),
          ] else
            Btn(
              label: 'حمّل شهر تجريبي',
              kind: BtnKind.outline,
              icon: Icons.auto_awesome_outlined,
              height: 40,
              onTap: () {
                s.seedDemo();
                showMzSnack(context, 'الشهر التجريبي اتحمّل');
              },
            ),
          const SizedBox(height: 14),
          Container(height: 1, color: Mz.line),
          const SizedBox(height: 12),
          Text('مسح كل البيانات',
              style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.red)),
          const SizedBox(height: 3),
          Text('بيرجّع التطبيق زي أول مرة تنزّله: الاسم، الأرقام، المعاملات، الأهداف، والفواتير.',
              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
          const SizedBox(height: 9),
          Btn(
            label: 'امسح كل البيانات',
            kind: BtnKind.outline,
            icon: Icons.delete_forever_outlined,
            height: 40,
            onTap: () => _clearAllDialog(context, s),
          ),
        ],
      ),
    );
  }
}

class _AboutPanel extends StatelessWidget {
  const _AboutPanel({required this.s});
  final MzState s;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'عن ميزان', icon: Icons.info_outline_rounded),
          MiniStat(k: 'الإصدار', v: '1.1.0'),
          const SizedBox(height: 9),
          MiniStat(k: 'التخزين', v: 'على الجهاز'),
          const SizedBox(height: 11),
          ImpactStrip(
            'كل حاجة هنا بتتحسب من الأرقام اللي انت مسجّلها. مفيش سيرفر، ومفيش ربط بنك — عشان كده الشغل كله يشتغل من غير إنترنت.',
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- dialogs

Future<void> _renameDialog(BuildContext context, MzState s) async {
  final controller = TextEditingController(text: s.userName);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('اسمك', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 300,
        child: MzTextField(hint: 'اكتب اسمك', controller: controller, icon: Icons.person_outline_rounded),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('إلغاء', style: mzt(size: 12.5, weight: FontWeight.w700, color: Mz.muted)),
        ),
        TextButton(
          onPressed: () {
            final v = controller.text.trim();
            if (v.length < 2) {
              showMzSnack(context, 'اكتب اسم من حرفين على الأقل', good: false);
              return;
            }
            Navigator.of(ctx).pop();
            s.renameUser(v);
            showMzSnack(context, 'الاسم اتغيّر');
          },
          child: Text('حفظ', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}

Future<void> _numberDialog(
  BuildContext context, {
  required String title,
  required double initial,
  required ValueChanged<double> onSave,
}) async {
  final controller = TextEditingController(text: initial <= 0 ? '' : initial.round().toString());
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(title, style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('اكتب المبلغ بالجنيه.',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 10),
            MzTextField(
              hint: '0',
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
            Navigator.of(ctx).pop();
            onSave(mzAmount(controller.text));
          },
          child: Text('حفظ', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}

Future<void> _clearAllDialog(BuildContext context, MzState s) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('امسح كل البيانات؟', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('هيتشال كل حاجة: ${s.txs.length} معاملة، ${s.bills.length} التزام، ${s.goals.length} هدف، والاسم والأرقام.',
                style: mzt(size: 12, weight: FontWeight.w600, color: Mz.ink2, height: 1.7)),
            const SizedBox(height: 8),
            Text('مش ممكن نرجّعها تاني، والتطبيق هيرجع لشاشة التسجيل من الأول.',
                style: mzt(size: 11, weight: FontWeight.w600, color: Mz.red, height: 1.6)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('خلاص لا', style: mzt(size: 12.5, weight: FontWeight.w700, color: Mz.muted)),
        ),
        TextButton(
          key: const ValueKey('confirm-clear-all'),
          onPressed: () {
            Navigator.of(ctx).pop();
            s.clearAll();
          },
          child: Text('امسح كل حاجة', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.red)),
        ),
      ],
    ),
  );
}
