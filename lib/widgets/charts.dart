import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

class DonutSeg {
  const DonutSeg(this.value, this.color);
  final double value;
  final Color color;
}

/// Segmented ring used for the budget donut and the reports pie.
class Donut extends StatelessWidget {
  const Donut({
    super.key,
    required this.segments,
    this.size = 186,
    this.thickness = 18,
    this.centerTop,
    this.centerBottom,
    this.centerTopSize = 27,
    this.gapRadians = 0.045,
  });

  final List<DonutSeg> segments;
  final double size;
  final double thickness;
  final String? centerTop;
  final String? centerBottom;
  final double centerTopSize;
  final double gapRadians;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _DonutPainter(segments, thickness, gapRadians),
          ),
          if (centerTop != null)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(centerTop!,
                    style: mzt(size: centerTopSize, weight: FontWeight.w800, letterSpacing: -0.5)),
                if (centerBottom != null)
                  Text(centerBottom!,
                      style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted)),
              ],
            ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments, this.thickness, this.gap);
  final List<DonutSeg> segments;
  final double thickness;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (a, b) => a + b.value);
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - thickness) / 2,
    );
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..color = Mz.c(Color(0xFFEDF1F8));
    canvas.drawCircle(rect.center, rect.width / 2, track);
    if (total <= 0) return;

    var start = -math.pi / 2;
    for (final s in segments) {
      final sweep = (s.value / total) * 2 * math.pi;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.round
        ..color = s.color;
      final s0 = start + gap / 2;
      final sw = math.max(sweep - gap, 0.02);
      canvas.drawArc(rect, s0, sw, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.segments != segments || old.thickness != thickness;
}

/// Single-value progress ring.
class Ring extends StatelessWidget {
  const Ring({
    super.key,
    required this.pct,
    this.size = 104,
    this.thickness = 10,
    this.color,
    this.label,
  });

  final double pct;
  final double size;
  final double thickness;
  final Color? color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(pct, thickness, color ?? Mz.green2),
          ),
          Text(label ?? '${pct.round()}%',
              style: mzt(size: 18, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.pct, this.thickness, this.color);
  final double pct;
  final double thickness;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - thickness) / 2,
    );
    canvas.drawCircle(
      rect.center,
      rect.width / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..color = Mz.c(Color(0xFFEDF1F8)),
    );
    final p = (pct / 100).clamp(0.0, 1.0);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * p,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.pct != pct;
}

/// Half-circle gauge (safety index).
class Gauge extends StatelessWidget {
  const Gauge({
    super.key,
    required this.pct,
    this.width = 230,
    this.height = 132,
    this.color,
    this.valueLabel,
    this.caption,
  });

  final double pct;
  final double width;
  final double height;
  final Color? color;
  final String? valueLabel;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
              size: Size(width, height), painter: _GaugePainter(pct, color ?? Mz.green2)),
          Positioned(
            bottom: 2,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(valueLabel ?? '${pct.round()}%',
                    style: mzt(size: 26, weight: FontWeight.w800, height: 1.1)),
                if (caption != null)
                  Text(caption!,
                      style: mzt(size: 11, weight: FontWeight.w800, color: Mz.amber)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.pct, this.color);
  final double pct;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const thickness = 14.0;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height - 10),
      radius: (size.width - thickness) / 2,
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.round
        ..color = Mz.c(Color(0xFFEDF1F8)),
    );
    final p = (pct / 100).clamp(0.0, 1.0);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * p,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = thickness
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.pct != pct;
}

class BarDatum {
  const BarDatum(this.label, this.spend, this.budget);
  final String label;
  final double spend;
  final double budget;
}

/// Grouped monthly bars: spend (navy) against budget (soft blue).
class TrendBars extends StatelessWidget {
  const TrendBars({super.key, required this.data, this.height = 150});
  final List<BarDatum> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxV = data
        .map((d) => math.max(d.spend, d.budget))
        .fold<double>(1, (a, b) => math.max(a, b));
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, c) {
        // Size the bars from the height we actually got, not the requested one:
        // inside an Expanded the panel may hand us less room than [height].
        final avail = c.maxHeight.isFinite ? math.min(height, c.maxHeight) : height;
        final barSpace = math.max(avail - 34.0, 4.0);
        return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in data)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Container(
                            height: math.max((d.spend / maxV) * barSpace, 2),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Mz.navy600, Mz.navy800],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            height: math.max((d.budget / maxV) * barSpace, 2),
                            decoration: BoxDecoration(
                              color: Mz.c(Color(0xFFDCE6F7)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(d.label, style: mzt(size: 9.5, weight: FontWeight.w700, color: Mz.muted)),
                  ],
                ),
              ),
            ),
        ],
        );
      }),
    );
  }
}

/// Small weekly column chart used on the dashboard-style screens.
class MiniBars extends StatelessWidget {
  const MiniBars({super.key, required this.values, this.height = 56, this.color = Mz.navy600});
  final List<double> values;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<double>(1, (a, b) => math.max(a, b));
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, c) {
        final avail = c.maxHeight.isFinite ? math.min(height, c.maxHeight) : height;
        return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final v in values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.5),
                child: Container(
                  height: math.max((v / maxV) * avail, 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
        ],
        );
      }),
    );
  }
}
