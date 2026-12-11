import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import 'ui.dart';

/// Real, data-driven alerts: everything here is computed from the saved
/// transactions, bills and goals.
List<({IconData icon, String title, String sub})> mzAlerts(MzState s) {
  final out = <({IconData icon, String title, String sub})>[];
  final hide = s.flags['hideNotifs'] == true;
  String m(String v) => hide ? v.replaceAll(RegExp(r'[0-9٠-٩]'), '*') : v;
  final elapsed = (s.now.day / s.daysInMonth * 100);
  if (s.spentPct > elapsed + 5) {
    out.add((
      icon: Icons.speed_rounded,
      title: 'صرفت ${s.spentPct.round()}% من الميزانية في ${elapsed.round()}% من الشهر',
      sub: 'فاضل ${egp(s.left)} ج.م لـ${s.daysLeft} يوم، يعني ${egp(s.perDay)} ج.م في اليوم.',
    ));
  } else {
    out.add((
      icon: Icons.check_circle_outline_rounded,
      title: 'مصروفك متوافق مع الشهر',
      sub: 'صرفت ${s.spentPct.round()}% وفاضل ${egp(s.left)} ج.م لـ${s.daysLeft} يوم.',
    ));
  }
  final top = s.dashShares.isEmpty ? null : s.dashShares.first;
  if (top != null) {
    out.add((
      icon: top.icon,
      title: 'أعلى بند: ${top.name}',
      sub: '${egp(top.amount)} ج.م، ${top.pct.round()}% من مصروف الشهر.',
    ));
  }
  final due = s.bills.where((b) => !b.paid).toList()..sort((a, b) => a.due.compareTo(b.due));
  if (due.isNotEmpty) {
    final b = due.first;
    out.add((
      icon: kBillIcons[b.icon] ?? Icons.receipt_outlined,
      title: 'فاضل ${b.due.difference(DateTime.now()).inDays} يوم على ${b.name}',
      sub: '${egp(b.amount)} ج.م مستحقة ${arDateShort(b.due)}.',
    ));
  }
  final g = s.goals.isEmpty ? null : (s.goals.toList()..sort((a, b) => a.pct.compareTo(b.pct))).first;
  if (g != null) {
    out.add((
      icon: Icons.flag_outlined,
      title: 'هدف ${g.name} وصل ${(g.pct * 100).round()}%',
      sub: 'فاضل ${egp(g.remaining)} ج.م • بتدّخر ${egp(g.monthly)} ج.م شهريًا.',
    ));
  }
  return [for (final a in out) (icon: a.icon, title: m(a.title), sub: m(a.sub))];
}

Future<void> showNotifications(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Mz.page,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) {
      final s = MzScope.of(ctx);
      final alerts = mzAlerts(s);
      final hidden = s.flags['hideNotifs'] == true;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.notifications_active_outlined,
                        size: 18, color: Mz.acc),
                    const SizedBox(width: 8),
                    Text('تنبيهات ميزان', style: mzt(size: 15, weight: FontWeight.w800)),
                    const Spacer(),
                    Text('${alerts.length} تنبيه',
                        style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    key: const ValueKey('alerts-mask'),
                    onTap: () => s.setFlag('hideNotifs', !hidden),
                    borderRadius: BorderRadius.circular(9),
                    child: ChipSoft(
                      hidden ? 'المبالغ مخفية — اضغط للإظهار' : 'المبالغ ظاهرة — اضغط للإخفاء',
                      bg: hidden ? Mz.creamBg : Mz.mintBg,
                      fg: hidden ? Mz.amber : Mz.green,
                      icon: hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      height: 26,
                      size: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final a in alerts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: Mz.surface,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: Mz.line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconBox(icon: a.icon, size: 30, radius: 10, iconSize: 15),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.title,
                                    style:
                                        mzt(size: 12.5, weight: FontWeight.w800, height: 1.4)),
                                const SizedBox(height: 2),
                                Text(a.sub,
                                    style: mzt(
                                        size: 11,
                                        weight: FontWeight.w600,
                                        color: Mz.muted,
                                        height: 1.5)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Btn(
                  label: 'افتح المساعد والتقارير',
                  icon: Icons.arrow_back_rounded,
                  height: 42,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    s.go(10);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showAccountMenu(BuildContext context) {
  final s = MzScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Mz.page,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Mz.c(Color(0xFF4C7AC4)), Mz.c(Color(0xFF1E3E78))]),
                  ),
                  child: Center(
                    child: Text(s.userName.isEmpty ? 'إ' : s.userName.substring(0, 1),
                        style: mzt(size: 15, weight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.userName, style: mzt(size: 13.5, weight: FontWeight.w800)),
                      Text('حساب محلي على الجهاز',
                          style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _menuItem(ctx, Icons.edit_outlined, 'تعديل الاسم', () async {
              Navigator.of(ctx).pop();
              await _renameDialog(context);
            }),
            _menuItem(ctx, Icons.lock_outline, 'القفل والخصوصية', () {
              Navigator.of(ctx).pop();
              s.go(15);
            }),
            _menuItem(ctx, Icons.flag_outlined, 'أهداف الادخار', () {
              Navigator.of(ctx).pop();
              s.go(13);
            }),
            _menuItem(ctx, Icons.logout_rounded, 'تسجيل الخروج', () {
              Navigator.of(ctx).pop();
              s.go(0);
            }, danger: true),
          ],
        ),
      ),
    ),
  );
}

Widget _menuItem(BuildContext ctx, IconData icon, String label, VoidCallback onTap,
    {bool danger = false}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Mz.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Mz.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: danger ? Mz.red : Mz.acc),
          const SizedBox(width: 10),
          Text(label,
              style: mzt(
                  size: 12.5,
                  weight: FontWeight.w700,
                  color: danger ? Mz.red : Mz.ink2)),
        ],
      ),
    ),
  );
}

Future<void> _renameDialog(BuildContext context) async {
  final s = MzScope.of(context);
  final controller = TextEditingController(text: s.userName);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('اسمك في ميزان', style: mzt(size: 15, weight: FontWeight.w800)),
      content: MzTextField(hint: 'اكتب اسمك', controller: controller),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('إلغاء', style: mzt(size: 12.5, weight: FontWeight.w700, color: Mz.muted)),
        ),
        TextButton(
          onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) s.renameUser(name);
            Navigator.of(ctx).pop();
            showMzSnack(context, 'تم حفظ الاسم');
          },
          child: Text('حفظ', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}

Future<void> showSearchDialog(BuildContext context) {
  final s = MzScope.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => _SearchDialog(state: s),
  );
}

class _SearchDialog extends StatefulWidget {
  const _SearchDialog({required this.state});
  final MzState state;

  @override
  State<_SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<_SearchDialog> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final all = [...widget.state.txs]..sort((a, b) => b.date.compareTo(a.date));
    final hits = _q.isEmpty
        ? all.take(6).toList()
        : all
            .where((t) =>
                t.title.contains(_q) ||
                catById(t.catId).name.contains(_q) ||
                t.amount.toString().contains(_q))
            .take(12)
            .toList();
    return AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      title: Text('ابحث في معاملاتك', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MzTextField(
              hint: 'اسم المعاملة أو الفئة أو المبلغ',
              icon: Icons.search_rounded,
              height: 44,
              onChanged: (v) => setState(() => _q = v.trim()),
            ),
            const SizedBox(height: 12),
            if (hits.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Text('مفيش معاملة بالكلمة دي',
                    style: mzt(size: 12, weight: FontWeight.w600, color: Mz.muted)),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final t in hits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: TxRow(
                            icon: catById(t.catId).icon,
                            title: t.title,
                            sub:
                                '${catById(t.catId).name} • ${relativeDay(t.date)} • ${t.account == 'family' ? 'البيت' : 'المشروع'}',
                            amount: '${t.isIn ? '+' : '-'}${egp(t.amount)} ج.م',
                            isIn: t.isIn,
                            iconBg: t.isIn ? Mz.mintBg : Mz.softBlue,
                            iconColor: t.isIn ? Mz.green : Mz.acc,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            widget.state.go(2);
          },
          child: Text('كل المعاملات',
              style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    );
  }
}
