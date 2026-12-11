import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S15Sharing extends StatelessWidget {
  const S15Sharing({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'مشاركة ميزانية البيت',
            sub: 'البيت كله يشارك، وكل واحد بصلاحيته.',
            icon: Icons.share_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(height: 340, child: _MembersPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 400, child: _ScopePanel(compact: true)),
          const SizedBox(height: 14),
          const SizedBox(height: 360, child: _ActivityPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 300, child: _PermissionsPanel()),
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
            title: 'مشاركة ميزانية البيت',
            sub: 'البيت كله يشارك، وكل واحد بصلاحيته.',
            icon: Icons.share_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          const SizedBox(
            height: 340,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 100, child: _MembersPanel()),
                SizedBox(width: 16),
                Expanded(flex: 108, child: _ScopePanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 112, child: _ActivityPanel()),
                SizedBox(width: 16),
                Expanded(flex: 92, child: _PermissionsPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MembersPanel extends StatelessWidget {
  const _MembersPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: PanelHead(title: 'أفراد البيت', icon: Icons.groups_outlined),
              ),
              Text('3 أفراد', style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          _MemberRow(
            initial: s.userName.isEmpty ? 'إ' : s.userName.substring(0, 1),
            name: '${s.userName} (أنت)',
            sub: 'مالك الحساب',
            chip: 'كل الصلاحيات',
            bg: Mz.navy800,
          ),
          const SizedBox(height: 8),
          _MemberRow(
            initial: 'أ',
            name: 'أمي',
            sub: 'بتشوف وتضيف مصاريف',
            chip: 'مشاركة',
            bg: Mz.green,
          ),
          const SizedBox(height: 8),
          _MemberRow(
            initial: 'س',
            name: 'أختي',
            sub: 'بتشوف المصاريف بس',
            chip: 'مشاهدة',
            bg: Mz.blue,
          ),
          const Spacer(),
          Btn(
            label: 'انسخ دعوة للواتساب',
            icon: Icons.chat_outlined,
            onTap: () async {
              final text = 'تعالى نتابع ميزانية البيت على ميزان. '
                  'شهر ${s.monthName}: صرفنا ${egp(s.spent)} ج.م من ${egp(s.budget)} ج.م، '
                  'وفاضل ${egp(s.left)} ج.م.';
              await Clipboard.setData(ClipboardData(text: text));
              if (!context.mounted) return;
              showMzSnack(context, 'الدعوة اتنسخت — الصقها في واتساب');
            },
          ),
          const SizedBox(height: 8),
          Text('الدعوة بتتنسخ كنص، والتطبيق مش بيبعت رسايل لوحده.',
              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2, height: 1.5)),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.initial,
    required this.name,
    required this.sub,
    required this.chip,
    required this.bg,
  });

  final String initial;
  final String name;
  final String sub;
  final String chip;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFFAFBFE)),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Mz.c(Color(0xFFEEF2F9))),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Center(
              child: Text(initial,
                  style: mzt(size: 13, weight: FontWeight.w700, color: Colors.white)),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, style: mzt(size: 12.5, weight: FontWeight.w800)),
                Text(sub, style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
              ],
            ),
          ),
          ChipSoft(chip, height: 22, size: 10),
        ],
      ),
    );
  }
}

class _ScopePanel extends StatelessWidget {
  const _ScopePanel({this.compact = false});

  final bool compact;

  static const _shared = _ScopeCol(
    title: 'بيتشارك مع البيت',
    items: ['المصاريف اليومية', 'الفواتير والالتزامات', 'أهداف البيت', 'تقرير الشهر'],
    after: true,
  );
  static const _private = _ScopeCol(
    title: 'خاص بيك',
    items: ['حساب المشروع الصغير', 'الاستثمار والمحفظة', 'الملاحظات الشخصية', 'تفاصيل دخلك'],
  );

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'إيه اللي بيتشارك وإيه الخاص', icon: Icons.visibility_outlined),
          if (compact)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_shared, SizedBox(height: 12), _private],
            )
          else
            const Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _shared),
                  SizedBox(width: 12),
                  Expanded(child: _private),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ScopeCol extends StatelessWidget {
  const _ScopeCol({required this.title, required this.items, this.after = false});
  final String title;
  final List<String> items;
  final bool after;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: after ? Mz.c(Color(0xFFF0F8F3)) : Mz.c(Color(0xFFF7F9FD)),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: after ? Mz.c(Color(0xFFD6EBDD)) : Mz.c(Color(0xFFE9EEF7))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: mzt(size: 10.5, weight: FontWeight.w800, color: Mz.muted, letterSpacing: 0.3)),
          const SizedBox(height: 10),
          for (final it in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  Icon(
                    after ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                    size: 13,
                    color: after ? Mz.green : Mz.muted,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(it,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.ink2)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityPanel extends StatelessWidget {
  const _ActivityPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final recent = ([...s.txs]..sort((a, b) => b.date.compareTo(a.date))).take(3).toList();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'آخر نشاط في البيت', icon: Icons.history_rounded),
          for (var i = 0; i < recent.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _ActivityRow(
              initial: 'إ',
              bg: Mz.navy800,
              title: '${s.userName} ضاف ${recent[i].title}',
              sub: '${egp(recent[i].amount)} ج.م • ${relativeDay(recent[i].date)}',
              chip: 'مضافة',
            ),
          ],
          const Spacer(),
          const ImpactStrip('كل إضافة بتظهر بالاسم، وتقدر تراجعها من قائمة المعاملات.'),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.initial,
    required this.bg,
    required this.title,
    required this.sub,
    required this.chip,
  });

  final String initial;
  final Color bg;
  final String title;
  final String sub;
  final String chip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFFAFBFE)),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Mz.c(Color(0xFFEEF2F9))),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Center(
              child: Text(initial,
                  style: mzt(size: 12, weight: FontWeight.w700, color: Colors.white)),
            ),
          ),
          const SizedBox(width: 10),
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
          ChipSoft(chip, height: 22, size: 10),
        ],
      ),
    );
  }
}

class _PermissionsPanel extends StatelessWidget {
  const _PermissionsPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final momAdd = s.flags['perm_mom_add'] ?? true;
    final sisterView = s.flags['perm_sister_view'] ?? true;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'صلاحية الإضافة', icon: Icons.admin_panel_settings_outlined),
          Text('اللي عنده صلاحية إضافة يقدر يسجّل مصروف، لكن ما يقدرش يغيّر الخطة.',
              style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.7)),
          const SizedBox(height: 12),
          _permRow(context, s, 'أمي', 'بتضيف', momAdd, 'perm_mom_add'),
          _permRow(context, s, 'أختي', 'بتشوف بس', sisterView, 'perm_sister_view'),
          const Spacer(),
          Btn(
            label: 'احفظ الصلاحيات',
            kind: BtnKind.ghost,
            height: 40,
            onTap: () => showMzSnack(context, 'الصلاحيات محفوظة على الجهاز'),
          ),
        ],
      ),
    );
  }

  Widget _permRow(BuildContext context, MzState s, String name, String label, bool value, String key) {
    return InkWell(
      onTap: () {
        s.setFlag(key, !value);
        showMzSnack(context, 'اتحفظت صلاحية $name');
      },
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Expanded(
            child: Text(name,
                style: mzt(size: 12, weight: FontWeight.w700, color: Mz.ink2)),
          ),
          Text(value ? label : 'مقفول',
              style: mzt(
                  size: 12,
                  weight: FontWeight.w800,
                  color: value ? Mz.green : Mz.muted)),
          const SizedBox(width: 8),
          MzSwitch(on: value, onTap: () {
            s.setFlag(key, !value);
            showMzSnack(context, 'اتحفظت صلاحية $name');
          }),
        ],
      ),
    );
  }
}
