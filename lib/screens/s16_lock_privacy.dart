import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/ui.dart';

class S16LockPrivacy extends StatelessWidget {
  const S16LockPrivacy({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'القفل والخصوصية',
            sub: 'فلوسك وأرقامك محفوظة، ومحدش يفتح ميزان غيرك.',
            icon: Icons.lock_outline,
            trailing: ChipSoft(
              s.flags['pinLock'] == true ? 'محمي' : 'من غير قفل',
              bg: s.flags['pinLock'] == true ? Mz.mintBg : Mz.creamBg,
              fg: s.flags['pinLock'] == true ? Mz.green : Mz.amber,
              icon: s.flags['pinLock'] == true ? Icons.lock_rounded : Icons.lock_open_rounded,
              height: 26,
              size: 10,
            ),
          ),
          const SizedBox(height: 400, child: _LockPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 420, child: _PrivacyPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 340, child: _LockedBehaviourPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 330, child: _ExportPanel()),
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
            title: 'القفل والخصوصية',
            sub: 'فلوسك وأرقامك محفوظة، ومحدش يفتح ميزان غيرك.',
            icon: Icons.lock_outline,
            trailing: ChipSoft(
              s.flags['pinLock'] == true ? 'محمي' : 'من غير قفل',
              bg: s.flags['pinLock'] == true ? Mz.mintBg : Mz.creamBg,
              fg: s.flags['pinLock'] == true ? Mz.green : Mz.amber,
              icon: s.flags['pinLock'] == true ? Icons.lock_rounded : Icons.lock_open_rounded,
              height: 26,
              size: 10,
            ),
          ),
          const SizedBox(
            height: 356,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 100, child: _LockPanel()),
                SizedBox(width: 16),
                Expanded(flex: 108, child: _PrivacyPanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 112, child: _LockedBehaviourPanel()),
                SizedBox(width: 16),
                Expanded(flex: 92, child: _ExportPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LockPanel extends StatelessWidget {
  const _LockPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final on = s.flags['pinLock'] == true;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'قفل ميزان', icon: Icons.fingerprint_rounded),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: on ? Mz.mintBg : Mz.c(Color(0xFFF7F9FD)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: on ? Mz.mintLine : Mz.line),
            ),
            child: Row(
              children: [
                Icon(on ? Icons.lock_rounded : Icons.lock_open_rounded,
                    size: 15, color: on ? Mz.green : Mz.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(on ? 'القفل مفعّل' : 'القفل مقفول',
                      style: mzt(
                          size: 12,
                          weight: FontWeight.w800,
                          color: on ? Mz.green : Mz.muted)),
                ),
                ChipSoft(on ? 'محمي' : 'مفتوح', height: 22, size: 10),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text('الكود بيتحفظ على الجهاز بس، ومفيش سيرفر بيشوفه.',
              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
          const SizedBox(height: 14),
          _SettingRow(
            icon: Icons.dialpad_rounded,
            title: 'كود سري 4 أرقام',
            sub: on ? 'الكود ${'•' * s.pin.length}' : 'شغّله عشان تقفل التطبيق',
            on: on,
            onTap: () {
              s.setFlag('pinLock', !on);
              showMzSnack(context, !on ? 'القفل اتفعّل' : 'القفل اتقفل');
            },
          ),
          const SizedBox(height: 10),
          _SettingRow(
            icon: Icons.fingerprint_rounded,
            title: 'قفل بالبصمة',
            sub: 'البصمة مش متاحة في النسخة دي',
            on: false,
            enabled: false,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Btn(
                  label: 'غيّر الكود',
                  kind: BtnKind.outline,
                  height: 40,
                  onTap: () => _changePin(context, s),
                ),
              ),
            ],
          ),
          const Spacer(),
          Btn(
            label: 'اقفل دلوقتي',
            kind: BtnKind.ghost,
            icon: Icons.lock_outline,
            height: 40,
            onTap: () {
              if (!on) {
                showMzSnack(context, 'فعّل القفل الأول', good: false);
                return;
              }
              s.lock();
            },
          ),
        ],
      ),
    );
  }
}

class _PrivacyPanel extends StatelessWidget {
  const _PrivacyPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'الخصوصية', icon: Icons.visibility_off_outlined),
          _SettingRow(
            icon: Icons.blur_on_rounded,
            title: 'إخفاء المبالغ في التنبيهات',
            sub: 'التنبيه يقول النوع من غير أرقام',
            on: s.flags['hideNotifs'] == true,
            onTap: () {
              s.setFlag('hideNotifs', !(s.flags['hideNotifs'] ?? false));
              showMzSnack(context,
                  s.flags['hideNotifs'] == true ? 'المبالغ اتخفت من التنبيهات' : 'المبالغ بانت في التنبيهات');
            },
          ),
          const SizedBox(height: 10),
          _SettingRow(
            icon: Icons.picture_as_pdf_outlined,
            title: 'تصدير محمي',
            sub: 'التقرير المنسوخ يطلع بأرقام مخفية',
            on: s.flags['protectedExport'] == true,
            onTap: () {
              s.setFlag('protectedExport', !(s.flags['protectedExport'] ?? false));
              showMzSnack(context,
                  s.flags['protectedExport'] == true ? 'التصدير بقى مخفي' : 'التصدير بيسيب الأرقام');
            },
          ),
          const SizedBox(height: 10),
          _SettingRow(
            icon: Icons.notifications_off_outlined,
            title: 'تذكيرات الالتزامات',
            sub: 'تنبيه قبل ميعاد الفاتورة 3 أيام',
            on: s.flags['reminders'] == true,
            onTap: () {
              s.setFlag('reminders', !(s.flags['reminders'] ?? true));
              showMzSnack(context, 'اتحفظ');
            },
          ),
          const Spacer(),
          Btn(
            label: 'انسخ تقرير الشهر',
            icon: Icons.download_rounded,
            height: 40,
            onTap: () => _export(context, s),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.sub,
    required this.on,
    this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String sub;
  final bool on;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: Mz.c(Color(0xFFFAFBFE)),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Mz.c(Color(0xFFEEF2F9))),
          ),
          child: Row(
            children: [
              IconBox(icon: icon, size: 32, radius: 10, bg: Mz.softBlue, color: Mz.acc, iconSize: 15),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: mzt(size: 12, weight: FontWeight.w800, height: 1.4)),
                    Text(sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                  ],
                ),
              ),
              MzSwitch(on: on, onTap: onTap, enabled: enabled),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockedBehaviourPanel extends StatelessWidget {
  const _LockedBehaviourPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'إيه اللي بيحصل لما تقفل', icon: Icons.shield_outlined),
          const CheckRow(title: 'التطبيق يطلب الكود', sub: 'محدش يفتح ميزان من غير الكود.'),
          const SizedBox(height: 10),
          const CheckRow(title: 'التنبيهات تبقى عامة', sub: 'مفيش مبلغ ولا اسم تاجر.'),
          const SizedBox(height: 10),
          const CheckRow(title: 'التصدير محمي', sub: 'التقرير المنسوخ أرقامه مخفية.'),
          const SizedBox(height: 10),
          const CheckRow(title: 'البيانات على الجهاز', sub: 'مفيش سيرفر ولا حساب سحابي.'),
          const Spacer(),
          ImpactStrip(
            s.flags['pinLock'] == true
                ? 'القفل شغال دلوقتي. لو نسيت الكود، بيتغيّر من هنا طول ما انت فاتح.'
                : 'القفل مقفول — فعّله من «قفل ميزان» فوق.',
          ),
        ],
      ),
    );
  }
}

class _ExportPanel extends StatelessWidget {
  const _ExportPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'تصدير ومشاركة', icon: Icons.ios_share_rounded),
          MiniStat(k: 'تقرير الشهر', v: 'جاهز'),
          const SizedBox(height: 10),
          MiniStat(k: 'تقرير المشروع', v: '${egp(s.businessProfit)} ج.م ربح'),
          const SizedBox(height: 10),
          MiniStat(
              k: 'شكل التصدير',
              v: s.flags['protectedExport'] == true ? 'أرقام مخفية' : 'أرقام كاملة'),
          const Spacer(),
          Text('التقرير بيتنسخ كنص وتقدر تلصقه في واتساب أو إيميل.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
          const SizedBox(height: 8),
          Btn(
            label: 'انسخ التقرير',
            icon: Icons.copy_rounded,
            height: 38,
            onTap: () => _export(context, s),
          ),
        ],
      ),
    );
  }
}

Future<void> _export(BuildContext context, MzState s) async {
  await Clipboard.setData(
      ClipboardData(text: s.reportText(hideAmounts: s.flags['protectedExport'] == true)));
  if (!context.mounted) return;
  showMzSnack(context, 'التقرير اتنسخ');
}

Future<void> _changePin(BuildContext context, MzState s) async {
  final controller = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('كود سري جديد', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('4 أرقام، وبيتحفظ على الجهاز بس.',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 10),
            MzTextField(
              hint: '••••',
              controller: controller,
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
            final v = controller.text.trim();
            Navigator.of(ctx).pop();
            if (v.length != 4 || int.tryParse(v) == null) {
              showMzSnack(context, 'الكود لازم يكون 4 أرقام', good: false);
              return;
            }
            s.setPin(v);
            showMzSnack(context, 'الكود اتغير');
          },
          child: Text('حفظ', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}
