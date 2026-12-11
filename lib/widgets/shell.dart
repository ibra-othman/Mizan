import 'package:flutter/material.dart';
import '../theme.dart';
import 'responsive.dart';
import 'actions.dart';
import '../state.dart';
import 'ui.dart';
import '../navigation.dart';

class NavEntry {
  const NavEntry(this.label, this.icon, this.index);
  final String label;
  final IconData icon;
  final int index;
}

/// The six primary destinations, matching the reference sidebar.
const List<NavEntry> primaryNav = [
  NavEntry('لوحة التحكم', Icons.home_outlined, MzIdx.dashboard),
  NavEntry('المعاملات', Icons.receipt_long_outlined, MzIdx.transactions),
  NavEntry('خطة الميزانية', Icons.pie_chart_outline, MzIdx.budget),
  NavEntry('الاستثمار والادخار', Icons.trending_up_rounded, MzIdx.investment),
  NavEntry('التقارير', Icons.bar_chart_rounded, MzIdx.reports),
  NavEntry('الإعدادات', Icons.settings_outlined, MzIdx.settings),
];

/// Every screen in the prototype, used for the secondary nav list. The
/// numbers come from [MzIdx] so this list cannot drift out of step with
/// `mzScreens`.
const List<NavEntry> allNav = [
  NavEntry('تسجيل الدخول', Icons.login_rounded, MzIdx.login),
  NavEntry('لوحة التحكم', Icons.home_outlined, MzIdx.dashboard),
  NavEntry('إضافة معاملة', Icons.add_circle_outline, MzIdx.transactions),
  NavEntry('خطة الميزانية', Icons.pie_chart_outline, MzIdx.budget),
  NavEntry('التقارير', Icons.bar_chart_rounded, MzIdx.reports),
  NavEntry('الاستثمار والادخار', Icons.trending_up_rounded, MzIdx.investment),
  NavEntry('ميزانية الأسرة', Icons.groups_outlined, MzIdx.family),
  NavEntry('الإدخال بالصوت', Icons.mic_none_rounded, MzIdx.voice),
  NavEntry('محاكي «ماذا لو؟»', Icons.auto_awesome_outlined, MzIdx.whatIf),
  NavEntry('إدارة المشروع الصغير', Icons.storefront_outlined, MzIdx.business),
  NavEntry('المساعد والتقارير', Icons.smart_toy_outlined, MzIdx.assistant),
  NavEntry('وضع واحد، حسابين منفصلين', Icons.account_balance_wallet_outlined, MzIdx.twoAccounts),
  NavEntry('الفواتير والالتزامات', Icons.receipt_outlined, MzIdx.bills),
  NavEntry('أهداف الادخار', Icons.flag_outlined, MzIdx.goals),
  NavEntry('مشاركة ميزانية البيت', Icons.share_outlined, MzIdx.sharing),
  NavEntry('القفل والخصوصية', Icons.lock_outline, MzIdx.privacy),
  NavEntry('تحويل للادخار والاستثمار', Icons.swap_horiz_rounded, MzIdx.transfer),
  NavEntry('الإعدادات', Icons.settings_outlined, MzIdx.settings),
];

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.index,
    required this.onSelect,
    required this.child,
    this.fullBleed = false,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final Widget child;
  final bool fullBleed;

  @override
  Widget build(BuildContext context) {
    if (fullBleed) {
      // A full-bleed screen (login) still needs a Material ancestor, otherwise
      // Flutter draws text with its fallback "missing style" underline. The
      // Scaffold is there so a snackbar has somewhere to land: without it the
      // «دخول» button hit an assertion instead of greeting the person.
      return Scaffold(backgroundColor: Mz.page, body: child);
    }

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 1180;
        final showRail = c.maxWidth >= 820;
        return Scaffold(
          backgroundColor: Mz.page,
          drawer: showRail
              ? null
              : Drawer(
                  width: 260,
                  child: SidebarBody(index: index, onSelect: onSelect, wide: true),
                ),
          body: Row(
            children: [
              if (showRail)
                SizedBox(
                  width: wide ? Mz.sidebarWidth : Mz.railWidth,
                  child: SidebarBody(index: index, onSelect: onSelect, wide: wide),
                ),
              Expanded(
                child: Column(
                  children: [
                    TopBar(showMenu: !showRail),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                            c.maxWidth < MzBp.phone ? 14 : 26, 0, c.maxWidth < MzBp.phone ? 14 : 26, 18),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SidebarBody extends StatelessWidget {
  const SidebarBody({super.key, required this.index, required this.onSelect, this.wide = true});

  final int index;
  final ValueChanged<int> onSelect;
  final bool wide;

  /// The screens that are not in the six primary destinations.
  List<NavEntry> get _rest => [
        for (final e in allNav.skip(1))
          if (!primaryNav.any((p) => p.index == e.index)) e,
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: Mz.sidebarGradient),
      padding: EdgeInsets.fromLTRB(wide ? 16 : 10, 26, wide ? 16 : 10, 20),
      child: LayoutBuilder(
        builder: (context, c) {
          // The six primary items always stay visible; the full screen list
          // scrolls in its own bounded area so nothing is ever clipped by the
          // sidebar edge or hidden behind the logout row.
          final tight = c.maxHeight < 600;
          final primary = [for (final e in primaryNav) _item(context, e, wide)];
          final rest = [for (final e in _rest) _item(context, e, wide)];

          if (tight) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _brand(wide),
                        const SizedBox(height: 22),
                        ...primary,
                        if (wide) _sectionLabel('كل الشاشات'),
                        ...rest,
                      ],
                    ),
                  ),
                ),
                _logout(context, wide),
              ],
            );
          }

          return Column(
            children: [
              _brand(wide),
              const SizedBox(height: 22),
              ...primary,
              const SizedBox(height: 10),
              if (wide) _sectionLabel('كل الشاشات'),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: SingleChildScrollView(child: Column(children: rest)),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 16,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x00081633), Mz.c(Color(0xFF081633))],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Container(height: 1, color: const Color(0x1AFFFFFF)),
              _logout(context, wide),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 12, bottom: 6, top: 4),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(text,
            style: mzt(size: 10, weight: FontWeight.w800, color: Mz.c(Color(0xFF6C82A8)))),
      ),
    );
  }

  Widget _brand(bool wide) {
    if (!wide) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Mz.c(Color(0xFFFBEBC4)), Mz.c(Color(0xFFCFA65C))]),
        ),
        child: Center(child: Text('م', style: kufi(size: 18, color: Mz.navy800))),
      );
    }
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Mz.c(Color(0xFFFBEBC4)), Mz.c(Color(0xFFE7C583)), Mz.c(Color(0xFFCFA65C)), Mz.c(Color(0xFFA9803A))],
            ),
            boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 16, offset: Offset(0, 8))],
          ),
          child: Center(
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.3, -0.4),
                  colors: [Mz.c(Color(0xFFFFF6DD)), Mz.c(Color(0xFFEBCE95)), Mz.c(Color(0xFFC9A05A))],
                ),
                border: Border.all(color: const Color(0x73966E2D), width: 1.1),
              ),
              child: Center(child: Text('م', style: kufi(size: 22, color: Mz.navy800))),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('ميزان', style: kufi(size: 25, letterSpacing: 0.5)),
        const SizedBox(height: 4),
        Text('مستشارك المالي الذكي',
            style: mzt(size: 10.5, weight: FontWeight.w500, color: Mz.c(Color(0xFF8FA6CC)))),
      ],
    );
  }

  Widget _item(BuildContext context, NavEntry e, bool wide) {
    final active = e.index == index;
    final row = Container(
      height: 42,
      padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 0),
      decoration: BoxDecoration(
        color: active ? Mz.c(Color(0xFFE9EFFB)) : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        boxShadow: active
            ? const [BoxShadow(color: Color(0x2E000000), blurRadius: 16, offset: Offset(0, 6))]
            : null,
      ),
      child: Row(
        mainAxisAlignment: wide ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
          Icon(e.icon, size: 18, color: active ? Mz.acc : Mz.c(Color(0xFF9FB2D1))),
          if (wide) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                e.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mzt(
                  size: 13.5,
                  weight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? Mz.accStrong : Mz.c(Color(0xFFA9BAD6)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: InkWell(
        onTap: () => _pick(context, e.index),
        borderRadius: BorderRadius.circular(11),
        child: row,
      ),
    );
  }

  /// Moving from the phone drawer has to close it first, otherwise it stays on
  /// top of the screen the person just picked. On the wide layout there is no
  /// drawer and closing is a no-op.
  void _pick(BuildContext context, int index) {
    Scaffold.maybeOf(context)?.closeDrawer();
    onSelect(index);
  }

  Widget _logout(BuildContext context, bool wide) {
    return InkWell(
      onTap: () => _pick(context, MzIdx.login),
      borderRadius: BorderRadius.circular(11),
      child: Container(
        height: 42,
        padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 0),
        child: Row(
          mainAxisAlignment: wide ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, size: 18, color: Mz.c(Color(0xFF93A6C6))),
            if (wide) ...[
              const SizedBox(width: 10),
              Text('تسجيل الخروج',
                  style: mzt(size: 13.5, weight: FontWeight.w500, color: Mz.c(Color(0xFF93A6C6)))),
            ],
          ],
        ),
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  const TopBar({super.key, this.showMenu = false});

  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final phone = MediaQuery.sizeOf(context).width < MzBp.phone;
    return Padding(
      padding: EdgeInsets.fromLTRB(phone ? 14 : 26, phone ? 14 : 20, phone ? 14 : 26, phone ? 10 : 14),
      child: Row(
        children: [
          if (s.canGoBack) ...[
            _roundButton(Icons.arrow_forward_rounded, 'رجوع', s.back),
            SizedBox(width: phone ? 8 : 10),
          ],
          if (showMenu) ...[
            Builder(
              builder: (ctx) => InkWell(
                onTap: () => Scaffold.of(ctx).openDrawer(),
                child: Icon(Icons.menu_rounded, color: Mz.ink2),
              ),
            ),
            SizedBox(width: phone ? 10 : 12),
          ],
          if (phone)
            Expanded(
              child: Text('ميزان',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kufi(size: 19, color: Mz.accStrong)),
            )
          else
            Flexible(
              child: InkWell(
                key: const ValueKey('topbar-search-field'),
                onTap: () => showSearchDialog(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 40,
                  constraints: const BoxConstraints(maxWidth: 330),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: Mz.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Mz.line),
                    boxShadow: Mz.shadowSm,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, size: 16, color: Mz.muted2),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text('ابحث عن معاملة أو فئة...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: mzt(size: 12.5, weight: FontWeight.w500, color: Mz.muted2)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const Spacer(),
          if (phone) ...[
            _iconButton(
              Icons.search_rounded,
              key: const ValueKey('topbar-search'),
              onTap: () => showSearchDialog(context),
              tooltip: 'ابحث في معاملاتك',
            ),
            const SizedBox(width: 8),
          ],
          _iconButton(
            Icons.notifications_none_rounded,
            key: const ValueKey('topbar-bell'),
            badge: mzAlerts(s).isNotEmpty,
            onTap: () => showNotifications(context),
            tooltip: 'التنبيهات',
          ),
          SizedBox(width: phone ? 8 : 12),
          InkWell(
            onTap: () => showAccountMenu(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 40,
              padding: EdgeInsets.fromLTRB(8, 5, phone ? 8 : 12, 5),
              decoration: BoxDecoration(
                color: Mz.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Mz.line),
                boxShadow: Mz.shadowSm,
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [Mz.c(Color(0xFF4C7AC4)), Mz.c(Color(0xFF1E3E78))]),
                    ),
                    child: Center(
                      child: Text(
                          s.userName.isEmpty ? 'إ' : s.userName.substring(0, 1),
                          style: mzt(size: 12.5, weight: FontWeight.w700, color: Colors.white)),
                    ),
                  ),
                  if (!phone) ...[
                    const SizedBox(width: 9),
                    Text(s.userName, style: mzt(size: 12.5, weight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Mz.muted2),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Mz.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Mz.line),
            boxShadow: Mz.shadowSm,
          ),
          child: Center(child: Icon(icon, size: 18, color: Mz.ink2)),
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon,
      {Key? key, bool badge = false, VoidCallback? onTap, String? tooltip}) {
    final box = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Mz.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Mz.line),
        boxShadow: Mz.shadowSm,
      ),
      child: Stack(
        children: [
          Center(child: Icon(icon, size: 18, color: Mz.ink2)),
          if (badge)
            Positioned(
              top: 9,
              left: 11,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: Mz.c(Color(0xFFE2574C)),
                  shape: BoxShape.circle,
                  border: Border.all(color: Mz.surface, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
    final tappable = InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: box,
    );
    return tooltip == null ? tappable : Tooltip(message: tooltip, child: tappable);
  }
}

/// Standard page header used by every inner screen.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    required this.sub,
    this.icon,
    this.trailing,
  });

  final String title;
  final String sub;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: PageHead(title: title, sub: sub, icon: icon, trailing: trailing),
    );
  }
}
