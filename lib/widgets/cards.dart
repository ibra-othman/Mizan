import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';
import 'ui.dart';

/// Detected / suggested item row with an icon, title, subtitle and amount.
class DetRow extends StatelessWidget {
  const DetRow({
    super.key,
    required this.icon,
    required this.title,
    required this.sub,
    this.amount,
    this.conf,
    this.iconBg,
    this.iconColor,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String sub;
  final String? amount;
  final String? conf;
  final Color? iconBg;
  final Color? iconColor;

  /// On a phone the amount and confidence chip move under the title so the
  /// Arabic text keeps its full width instead of being ellipsised.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badge = conf == null
        ? null
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Mz.mintBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(conf!, style: mzt(size: 9.5, weight: FontWeight.w800, color: Mz.green)),
          );
    final amountText =
        amount == null ? null : Text(amount!, style: mzt(size: 13, weight: FontWeight.w800));

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFFAFBFE)),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Mz.c(Color(0xFFEEF2F9))),
      ),
      child: Row(
        children: [
          IconBox(icon: icon, size: 34, radius: 11, bg: iconBg, color: iconColor, iconSize: 16),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 12.5, weight: FontWeight.w800, height: 1.4)),
                Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
                if (compact && (badge != null || amountText != null)) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (amountText != null) amountText,
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        badge,
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (!compact && badge != null) ...[badge, const SizedBox(width: 8)],
          if (!compact && amountText != null) amountText,
        ],
      ),
    );
  }
}

/// Before / after column used by the what-if simulator.
class BaCol extends StatelessWidget {
  const BaCol({super.key, required this.title, required this.values, this.after = false});

  final String title;
  final List<({String value, String unit, String label})> values;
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
          SizedBox(height: 8),
          for (final v in values) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(v.value, style: mzt(size: 17, weight: FontWeight.w800)),
                if (v.unit.isNotEmpty) ...[
                  SizedBox(width: 3),
                  Text(v.unit, style: mzt(size: 10, weight: FontWeight.w700, color: Mz.muted)),
                ],
              ],
            ),
            Text(v.label, style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.muted)),
            SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Option card used by the what-if alternatives.
class OptCard extends StatelessWidget {
  const OptCard({
    super.key,
    required this.title,
    required this.price,
    required this.sub,
    required this.tagline,
    this.tagColor,
    this.compact = false,
  });

  final String title;
  final String price;
  final String sub;
  final String tagline;
  final Color? tagColor;

  /// In the stacked phone layout the card sizes to its content, so the
  /// flexible spacer is replaced by a fixed gap.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFFAFBFE)),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Mz.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              maxLines: 2,
              style: mzt(size: 12.5, weight: FontWeight.w800, height: 1.4)),
          const SizedBox(height: 4),
          Text(price, style: mzt(size: 15, weight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(sub,
              maxLines: 2,
              style: mzt(size: 10.5, weight: FontWeight.w700, color: Mz.muted, height: 1.5)),
          if (compact) const SizedBox(height: 8) else const Spacer(),
          Row(
            children: [
              Icon(Icons.check_circle_outline_rounded, size: 12, color: tagColor),
              SizedBox(width: 5),
              Flexible(
                child: Text(tagline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mzt(size: 10.5, weight: FontWeight.w800, color: tagColor)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Speech bubble with highlighted amounts.
class Bubble extends StatelessWidget {
  const Bubble({super.key, required this.spans});
  final List<({String text, bool highlight})> spans;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Mz.c(Color(0xFFF1F5FD)),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Mz.c(Color(0xFFDCE6F7))),
      ),
      child: Text.rich(
        TextSpan(
          style: mzt(size: 14.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF16233D)), height: 1.95),
          children: [
            for (final s in spans)
              TextSpan(
                text: s.text,
                style: s.highlight
                    ? TextStyle(color: Mz.blue, fontWeight: FontWeight.w800)
                    : null,
              ),
          ],
        ),
        textDirection: TextDirection.rtl,
      ),
    );
  }
}

/// Deterministic waveform for the voice screen.
class Waveform extends StatelessWidget {
  const Waveform({super.key, this.bars = 46, this.height = 34, this.color});

  final int bars;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // The bar count follows the available width so the waveform never spills
    // out of a narrow card.
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, c) {
          const step = 6.5;
          final count = c.maxWidth.isFinite
              ? (c.maxWidth / step).floor().clamp(4, bars)
              : bars;
          final rnd = math.Random(7);
          return Row(
            children: [
              for (var i = 0; i < count; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: Container(
                    width: 3.5,
                    height: 6 + rnd.nextDouble() * (height - 6),
                    decoration: BoxDecoration(
                      color: (color ?? Mz.blue)
                          .withValues(alpha: 0.45 + rnd.nextDouble() * 0.55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Break-even chart: revenue line against total-cost line, crossing at [units].
class BreakEvenChart extends StatelessWidget {
  const BreakEvenChart({
    super.key,
    required this.units,
    required this.unitPrice,
    required this.unitCost,
    required this.fixedCosts,
    this.height = 170,
  });

  final int units;
  final double unitPrice;
  final double unitCost;
  final double fixedCosts;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BreakEvenPainter(units, unitPrice, unitCost, fixedCosts),
      ),
    );
  }
}

class _BreakEvenPainter extends CustomPainter {
  _BreakEvenPainter(this.units, this.price, this.cost, this.fixed);
  final int units;
  final double price;
  final double cost;
  final double fixed;

  @override
  void paint(Canvas canvas, Size size) {
    final maxUnits = units * 1.8;
    final maxValue = math.max(price, cost) * maxUnits;
    double x(double u) => size.width - (u / maxUnits) * size.width;
    double y(double v) => size.height - (v / maxValue) * size.height;

    final grid = Paint()
      ..color = Mz.c(Color(0xFFEDF1F8))
      ..strokeWidth = 1;
    for (var i = 1; i <= 4; i++) {
      final yy = size.height - (i / 5) * size.height;
      canvas.drawLine(Offset(0, yy), Offset(size.width, yy), grid);
    }

    final revPath = Path()
      ..moveTo(x(0), y(0))
      ..lineTo(x(maxUnits), y(price * maxUnits));
    final costPath = Path()
      ..moveTo(x(0), y(fixed))
      ..lineTo(x(maxUnits), y(fixed + cost * maxUnits));

    canvas.drawPath(
      revPath,
      Paint()
        ..color = Mz.green2
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      costPath,
      Paint()
        ..color = Mz.amber
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );

    final cross = Offset(x(units.toDouble()), y(price * units));
    canvas.drawCircle(cross, 5, Paint()..color = Mz.navy800);
    canvas.drawCircle(
      cross,
      5,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _BreakEvenPainter old) => old.units != units;
}
