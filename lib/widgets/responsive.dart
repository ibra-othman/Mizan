import 'package:flutter/material.dart';

/// Layout breakpoints for the prototype.
///
/// The design was drawn for a wide desktop window; these helpers let every
/// screen fall back to a single-column phone layout instead of squeezing the
/// desktop rows into a narrow viewport.
class MzBp {
  /// A phone-sized window (360-430 logical pixels wide).
  static const double phone = 700;

  /// Narrow tablet / small laptop where rows should start stacking.
  static const double compact = 1020;
}

bool mzPhone(BuildContext context) => MediaQuery.sizeOf(context).width < MzBp.phone;

bool mzNarrow(BuildContext context) => MediaQuery.sizeOf(context).width < MzBp.compact;

/// Lays [children] out in equal-width columns while there is room, and stacks
/// them vertically on a phone.
///
/// On the wide layout the children are stretched to the height the parent
/// gives the row (the same contract the screens already used). On the phone
/// layout each child takes its natural height, or [heights] when supplied.
class MzCols extends StatelessWidget {
  const MzCols({
    super.key,
    required this.children,
    this.flex,
    this.gap = 14,
    this.heights,
    this.breakpoint = MzBp.compact,
    this.alignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final List<int>? flex;
  final double gap;

  /// Optional per-child height used only in the stacked layout.
  final List<double?>? heights;
  final double breakpoint;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.sizeOf(context).width < breakpoint;
    if (stacked) {
      final rows = <Widget>[];
      for (var i = 0; i < children.length; i++) {
        if (i > 0) rows.add(SizedBox(height: gap));
        final h = heights != null && i < heights!.length ? heights![i] : null;
        rows.add(h == null ? children[i] : SizedBox(height: h, child: children[i]));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: rows,
      );
    }
    final row = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) row.add(SizedBox(width: gap));
      row.add(Expanded(flex: flex != null && i < flex!.length ? flex![i] : 1, child: children[i]));
    }
    return Row(crossAxisAlignment: alignment, children: row);
  }
}

/// A responsive grid of small blocks (stat cards, mini panels).
///
/// Items are laid out [maxCols] per row while the width allows, otherwise they
/// stack. Children keep their natural height, so a row of equal cards lines up.
class MzGrid extends StatelessWidget {
  const MzGrid({
    super.key,
    required this.children,
    this.minItemWidth = 210,
    this.gap = 12,
    this.maxCols = 4,
    this.breakpoint = MzBp.compact,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double gap;
  final int maxCols;
  final double breakpoint;

  int _colsFor(double width) {
    if (width < breakpoint) return 1;
    final fit = ((width + gap) / (minItemWidth + gap)).floor();
    return fit.clamp(1, maxCols);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = _colsFor(c.maxWidth.isFinite ? c.maxWidth : 1200);
        if (cols <= 1) {
          final stack = <Widget>[];
          for (var i = 0; i < children.length; i++) {
            if (i > 0) stack.add(SizedBox(height: gap));
            stack.add(children[i]);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: stack,
          );
        }
        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += cols) {
          final slice = children.sublist(start, (start + cols).clamp(0, children.length));
          if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
          final cells = <Widget>[];
          for (var i = 0; i < slice.length; i++) {
            if (i > 0) cells.add(SizedBox(width: gap));
            cells.add(Expanded(child: slice[i]));
          }
          rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: rows,
        );
      },
    );
  }
}

/// A vertical scrolling body for the phone layout: the content keeps its
/// natural height instead of being forced into the viewport.
class PhoneBody extends StatelessWidget {
  const PhoneBody({super.key, required this.children, this.padding = EdgeInsets.zero});

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// A row of small stat blocks that stacks into a column on a phone, so the
/// Arabic labels keep their full width instead of being ellipsised.
class MzStatStrip extends StatelessWidget {
  const MzStatStrip({super.key, required this.children, this.gap = 10});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < MzBp.phone) {
      final stack = <Widget>[];
      for (var i = 0; i < children.length; i++) {
        if (i > 0) stack.add(SizedBox(height: gap - 2));
        stack.add(children[i]);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: stack,
      );
    }
    final row = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) row.add(SizedBox(width: gap));
      row.add(Expanded(child: children[i]));
    }
    return Row(children: row);
  }
}
