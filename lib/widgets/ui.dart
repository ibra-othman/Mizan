import 'package:flutter/material.dart';
import '../theme.dart';
import 'responsive.dart';

/// A white card with the reference's border, radius and shadow.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    this.color,
    this.radius = Mz.radiusLg,
    this.gradient,
    this.borderColor,
    this.gap = 0,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final double radius;
  final Gradient? gradient;
  final Color? borderColor;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Mz.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Mz.line),
        boxShadow: Mz.shadow,
      ),
      child: child,
    );
  }
}

class PanelHead extends StatelessWidget {
  const PanelHead({super.key, required this.title, this.icon, this.trailing, this.sub});

  final String title;
  final IconData? icon;
  final Widget? trailing;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final titleRow = Row(
      children: [
        if (icon != null) ...[
          Icon(icon!, size: 17, color: Mz.acc),
          SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: mzt(size: 14.5, weight: FontWeight.w800, color: Mz.ink, height: 1.35),
          ),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: titleRow),
              if (trailing != null) trailing!,
            ],
          ),
          if (sub != null)
            Padding(
              padding: EdgeInsets.only(top: 3),
              child: Text(sub!, style: mzt(size: 11.5, color: Mz.muted)),
            ),
        ],
      ),
    );
  }
}

class LinkMore extends StatelessWidget {
  const LinkMore(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.acc)),
        SizedBox(width: 5),
        Icon(Icons.arrow_back_rounded, size: 13, color: Mz.acc),
      ],
    );
  }
}

class IconBox extends StatelessWidget {
  const IconBox({
    super.key,
    required this.icon,
    this.size = 42,
    this.radius = 12,
    this.bg,
    this.color,
    this.iconSize = 20,
  });

  final IconData icon;
  final double size;
  final double radius;
  final Color? bg;
  final Color? color;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: bg ?? Mz.softBlue, borderRadius: BorderRadius.circular(radius)),
      child: Icon(icon, size: iconSize, color: color ?? Mz.acc),
    );
  }
}

enum StatKind { navy, mint, cream }

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.kind,
    required this.label,
    required this.value,
    required this.icon,
    this.unit = 'ج.م',
    this.sub,
    this.onTap,
    this.tapHint,
  });

  final StatKind kind;
  final String label;
  final String value;
  final IconData icon;
  final String unit;
  final String? sub;

  /// When set the whole card is a button that opens the matching detail.
  final VoidCallback? onTap;

  /// Semantics label for the card's tap action.
  final String? tapHint;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    Color? border;
    late final Color labelColor;
    late final Color valueColor;
    late final Color subColor;
    late final Color iconBg;
    late final Color iconColor;
    Gradient? gradient;

    switch (kind) {
      case StatKind.navy:
        gradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Mz.c(Color(0xFF122E63)), Mz.navy800, Mz.navy800],
        );
        labelColor = Colors.white.withValues(alpha: 0.72);
        valueColor = Colors.white;
        subColor = Colors.white.withValues(alpha: 0.6);
        iconBg = Mz.amber2.withValues(alpha: 0.18);
        iconColor = Mz.amber2;
        bg = Mz.navy800;
        break;
      case StatKind.mint:
        bg = Mz.mintBg;
        border = Mz.mintLine;
        labelColor = Mz.c(Color(0xFF3C7A5B));
        valueColor = Mz.ink;
        subColor = Mz.green;
        iconBg = Mz.surface;
        iconColor = Mz.green;
        break;
      case StatKind.cream:
        bg = Mz.creamBg;
        border = Mz.creamLine;
        labelColor = Mz.c(Color(0xFF8C6420));
        valueColor = Mz.ink;
        subColor = Mz.amber;
        iconBg = Mz.surface;
        iconColor = Mz.amber;
        break;
    }

    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: gradient == null ? bg : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(Mz.radiusMd),
        border: border == null ? null : Border.all(color: border),
        boxShadow: kind == StatKind.navy
            ? const [BoxShadow(color: Color(0x470A1B3F), blurRadius: 26, offset: Offset(0, 12))]
            : null,
      ),
      child: Row(
        children: [
          IconBox(icon: icon, bg: iconBg, color: iconColor),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 11.5, weight: FontWeight.w600, color: labelColor)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(value,
                            maxLines: 1,
                            style: mzt(
                                size: 22,
                                weight: FontWeight.w800,
                                color: valueColor,
                                letterSpacing: -0.3)),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(unit,
                        maxLines: 1,
                        style: mzt(size: 12, weight: FontWeight.w700, color: valueColor)),
                  ],
                ),
                if (sub != null)
                  Text(sub!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mzt(size: 11, weight: FontWeight.w600, color: subColor)),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: tapHint,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Mz.radiusMd),
          child: card,
        ),
      ),
    );
  }
}

class MiniStat extends StatelessWidget {
  const MiniStat({super.key, required this.k, required this.v, this.unit});
  final String k;
  final String v;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFF7F9FD)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Mz.c(Color(0xFFE9EEF7))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(k, style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.muted)),
          SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(v,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 14, weight: FontWeight.w800)),
              ),
              if (unit != null) ...[
                SizedBox(width: 3),
                Text(unit!, style: mzt(size: 10, weight: FontWeight.w700, color: Mz.muted)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class BarLine extends StatelessWidget {
  const BarLine({super.key, required this.pct, this.color, this.height = 9});
  final double pct;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = (pct / 100).clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFEDF1F8)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: v,
          child: Container(
            height: height,
            decoration: BoxDecoration(
                color: color ?? Mz.green2, borderRadius: BorderRadius.circular(99)),
          ),
        ),
      ),
    );
  }
}

class ChipSoft extends StatelessWidget {
  const ChipSoft(
    this.text, {
    super.key,
    this.bg,
    this.fg,
    this.icon,
    this.height = 26,
    this.size = 10.5,
  });

  final String text;
  final Color? bg;
  final Color? fg;
  final IconData? icon;
  final double height;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
          color: bg ?? Mz.mintBg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg ?? Mz.green),
            SizedBox(width: 6),
          ],
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mzt(size: size, weight: FontWeight.w800, color: fg ?? Mz.green)),
          ),
        ],
      ),
    );
  }
}

class TxRow extends StatelessWidget {
  const TxRow({
    super.key,
    required this.icon,
    required this.title,
    required this.sub,
    required this.amount,
    this.isIn = false,
    this.neutral = false,
    this.iconBg,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String sub;
  final String amount;
  final bool isIn;
  final bool neutral;
  final Color? iconBg;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFFAFBFE)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Mz.c(Color(0xFFEEF2F9))),
      ),
      child: Row(
        children: [
          IconBox(icon: icon, size: 30, radius: 10, bg: iconBg, color: iconColor, iconSize: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 12, weight: FontWeight.w700, height: 1.35)),
                Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 10, weight: FontWeight.w600, color: Mz.muted, height: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(amount,
              style: mzt(
                  size: 12.5,
                  weight: FontWeight.w800,
                  color: neutral ? Mz.ink : (isIn ? Mz.green : Mz.red))),
        ],
      ),
    );
  }
}

enum BtnKind { primary, ghost, amber, dark, outline }

class Btn extends StatelessWidget {
  const Btn({super.key, required this.label, this.kind = BtnKind.primary, this.icon, this.onTap, this.height = 44});

  final String label;
  final BtnKind kind;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    Border? border;
    List<BoxShadow>? shadow;

    switch (kind) {
      case BtnKind.primary:
        bg = Mz.navy800;
        fg = Colors.white;
        shadow = const [BoxShadow(color: Color(0x3D0A1B3F), blurRadius: 22, offset: Offset(0, 10))];
        break;
      case BtnKind.amber:
        bg = Mz.amber2;
        fg = Mz.c(Color(0xFF3D2A08));
        shadow = const [BoxShadow(color: Color(0x47B8802A), blurRadius: 22, offset: Offset(0, 10))];
        break;
      case BtnKind.dark:
        bg = Mz.navy800;
        fg = Colors.white;
        shadow = const [BoxShadow(color: Color(0x400A1B3F), blurRadius: 18, offset: Offset(0, 8))];
        break;
      case BtnKind.ghost:
        bg = Mz.surface;
        fg = Mz.ink2;
        border = Border.all(color: Mz.line);
        break;
      case BtnKind.outline:
        bg = Mz.surface;
        fg = Mz.accStrong;
        border = Border.all(color: Mz.c(Color(0xFFD5DEEE)));
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(11),
          border: border,
          boxShadow: shadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(
              fit: FlexFit.loose,
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mzt(size: 13, weight: FontWeight.w700, color: fg)),
            ),
          ],
        ),
      ),
    );
  }
}

class Field extends StatelessWidget {
  const Field({super.key, required this.label, required this.child, this.labelSize = 12});
  final String label;
  final Widget child;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: mzt(size: labelSize, weight: FontWeight.w700, color: Mz.ink2)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

/// Static, non-editable input that mirrors the design's filled field look.
class InputBox extends StatelessWidget {
  const InputBox({
    super.key,
    this.text = '',
    this.icon,
    this.trailing,
    this.height = 42,
    this.muted = true,
  });

  final String text;
  final IconData? icon;
  final IconData? trailing;
  final double height;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFFAFBFE)),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Mz.line),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: Mz.muted2),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mzt(
                    size: 12.5,
                    weight: muted ? FontWeight.w500 : FontWeight.w600,
                    color: muted ? Mz.muted2 : Mz.ink)),
          ),
          if (trailing != null) Icon(trailing!, size: 12, color: Mz.muted2),
        ],
      ),
    );
  }
}

/// Real editable field with the same look (used on the add-transaction screen).
class MzTextField extends StatelessWidget {
  const MzTextField({
    super.key,
    this.hint = '',
    this.icon,
    this.controller,
    this.height = 42,
    this.textAlign = TextAlign.right,
    this.keyboardType,
    this.onChanged,
  });

  final String hint;
  final IconData? icon;
  final TextEditingController? controller;
  final double height;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFFAFBFE)),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Mz.line),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: Mz.muted2),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              onChanged: onChanged,
              textAlign: textAlign,
              style: mzt(size: 12.5, weight: FontWeight.w600),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: mzt(size: 12.5, weight: FontWeight.w500, color: Mz.muted2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PageHead extends StatelessWidget {
  const PageHead({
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
    final narrow = MediaQuery.sizeOf(context).width < MzBp.phone;
    final heading = Row(
      children: [
        if (icon != null) ...[
          IconBox(icon: icon!, size: 44, radius: 13, bg: Mz.softBlue, color: Mz.acc, iconSize: 21),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  maxLines: narrow ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: mzt(size: narrow ? 19 : 22, weight: FontWeight.w800, letterSpacing: -0.2)),
              const SizedBox(height: 1),
              Text(sub,
                  maxLines: narrow ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: mzt(size: 12, color: Mz.muted)),
            ],
          ),
        ),
        if (!narrow && trailing != null) ...[
          const SizedBox(width: 16),
          trailing!,
        ],
      ],
    );
    if (!narrow || trailing == null) return heading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        heading,
        const SizedBox(height: 10),
        Align(alignment: AlignmentDirectional.centerStart, child: trailing!),
      ],
    );
  }
}

class MonthPill extends StatelessWidget {
  const MonthPill(this.text, {super.key, this.onTap});

  final String text;

  /// When set the chip is a button; the dashboard uses it to pick the month
  /// the calendar is showing.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tappable = onTap != null;
    final pill = Container(
      height: 38,
      padding: EdgeInsets.symmetric(horizontal: tappable ? 14 : 0),
      decoration: tappable
          ? BoxDecoration(
              color: Mz.surface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Mz.line),
              boxShadow: Mz.shadowSm,
            )
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 14, color: tappable ? Mz.muted : Mz.muted2),
          const SizedBox(width: 8),
          Text(text, style: mzt(size: 12.5, weight: FontWeight.w600, color: Mz.ink2)),
          if (tappable) ...[
            const SizedBox(width: 3),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Mz.muted2),
          ],
        ],
      ),
    );
    if (!tappable) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: pill,
    );
  }
}

class Segmented extends StatelessWidget {
  const Segmented({super.key, required this.items, required this.index, this.onChanged});
  final List<String> items;
  final int index;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Mz.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Mz.line),
        boxShadow: Mz.shadowSm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(right: i == 0 ? 0 : 4),
              child: GestureDetector(
                onTap: onChanged == null ? null : () => onChanged!(i),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: i == index ? Mz.navy800 : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: i == index
                        ? const [BoxShadow(color: Color(0x380A1B3F), blurRadius: 14, offset: Offset(0, 6))]
                        : null,
                  ),
                  child: Center(
                    child: Text(items[i],
                        maxLines: 1,
                        style: mzt(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: i == index ? Colors.white : Mz.muted)),
                  ),
                ),
              ),
            ),
        ],
        ),
      ),
    );
  }
}

class MzSwitch extends StatelessWidget {
  const MzSwitch({super.key, this.on = false, this.onTap, this.enabled = true});
  final bool on;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: _build(context),
    );
  }

  Widget _build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
      width: 40,
      height: 23,
      decoration: BoxDecoration(
        color: on ? Mz.green : Mz.c(Color(0xFFDCE3F0)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Align(
        alignment: on ? Alignment.centerLeft : Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Container(
            width: 17,
            height: 17,
            decoration: BoxDecoration(
              color: Mz.surface,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x380F1B33), blurRadius: 3, offset: Offset(0, 1))],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.title, required this.sub});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: Mz.mintBg, shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, size: 12, color: Mz.green),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: mzt(size: 12, weight: FontWeight.w800, height: 1.5)),
              Text(sub, style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
            ],
          ),
        ),
      ],
    );
  }
}

class AiItem extends StatelessWidget {
  const AiItem(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(color: Mz.surface, shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, size: 11, color: Mz.green),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: mzt(
                  size: 11.5, weight: FontWeight.w600, color: Mz.c(Color(0xFF6A5220)), height: 1.6)),
        ),
      ],
    );
  }
}

class CmpRow extends StatelessWidget {
  const CmpRow({super.key, required this.label, required this.value, this.up, this.border = true});
  final String label;
  final String value;
  final bool? up;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: border
            ? Border(bottom: BorderSide(color: Mz.c(Color(0xFFE9EEF7)), width: 1))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mzt(size: 12, weight: FontWeight.w700, color: Mz.ink2)),
          ),
          Text(value,
              style: mzt(
                  size: 12,
                  weight: FontWeight.w800,
                  color: up == null
                      ? Mz.ink2
                      : up!
                          ? Mz.green
                          : Mz.red)),
        ],
      ),
    );
  }
}

class AlertRow extends StatelessWidget {
  const AlertRow({super.key, required this.title, required this.sub, this.icon = Icons.warning_amber_rounded});
  final String title;
  final String sub;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: Mz.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Mz.c(Color(0xFFF3E3C6))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(icon: icon, size: 26, radius: 9, bg: Mz.surface, color: Mz.amber, iconSize: 14),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: mzt(size: 12, weight: FontWeight.w800, color: Mz.c(Color(0xFF3D2A08)))),
                Text(sub, style: mzt(size: 11, weight: FontWeight.w600, color: Mz.c(Color(0xFF7A5F28)), height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ImpactStrip extends StatelessWidget {
  const ImpactStrip(this.text, {super.key, this.icon = Icons.trending_up_rounded});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Mz.c(Color(0xFFF3F8F5)), Mz.c(Color(0xFFEAF6EE))]),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Mz.c(Color(0xFFD6EBDD))),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Mz.green),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF2C6B4C)), height: 1.5)),
          ),
        ],
      ),
    );
  }
}

/// A body that fills the viewport height but never shrinks below [minHeight],
/// so the layout stays sane on short windows and small screens.
class FillBody extends StatelessWidget {
  const FillBody({super.key, required this.child, this.minHeight = 700});
  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight.isFinite ? c.maxHeight : minHeight;
        return SingleChildScrollView(
          child: SizedBox(
            width: c.maxWidth,
            height: h < minHeight ? minHeight : h,
            child: child,
          ),
        );
      },
    );
  }
}


/// Small, consistent feedback for actions that only touch local state.
void showMzSnack(BuildContext context, String text, {bool good = true}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text,
            style: mzt(size: 12.5, weight: FontWeight.w700, color: Colors.white)),
        backgroundColor: good ? Mz.navy800 : Mz.c(Color(0xFF8C3B33)),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
}

/// The gold coin logo. Lives here so every entry point (onboarding, sign-in,
/// sidebar) draws the same mark.
class MzLogo extends StatelessWidget {
  const MzLogo({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Mz.c(Color(0xFFFBEBC4)), Mz.c(Color(0xFFE7C583)), Mz.c(Color(0xFFCFA65C)), Mz.c(Color(0xFFA9803A))],
        ),
        boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 28, offset: Offset(0, 14))],
      ),
      child: Center(
        child: Container(
          width: size * 0.84,
          height: size * 0.84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [Mz.c(Color(0xFFFFF6DD)), Mz.c(Color(0xFFEBCE95)), Mz.c(Color(0xFFC9A05A))],
            ),
            border: Border.all(color: const Color(0x73966E2D), width: 1.1),
          ),
          child: Center(
            child: Text('م', style: kufi(size: size * 0.4, color: Mz.navy800)),
          ),
        ),
      ),
    );
  }
}
