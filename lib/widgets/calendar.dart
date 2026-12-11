import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import 'ui.dart';

/// Month calendar with working month arrows: the grid, the per-day figures and
/// the totals are all recomputed from the selected month's data.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    this.initialMonth,
    this.month,
    this.onMonthChanged,
    this.onDayTap,
    this.income = 15000,
    this.compact = true,
  });

  final DateTime? initialMonth;

  /// The month to show. When it is set the widget is controlled: the arrows
  /// ask [onMonthChanged] to move it and the parent owns the value.
  final DateTime? month;
  final ValueChanged<DateTime>? onMonthChanged;

  /// Called with the tapped day, so the owner can open that day's detail.
  final ValueChanged<DateTime>? onDayTap;

  final double income;
  final bool compact;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _internal = widget.initialMonth ?? DateTime.now();
  DateTime get _month => widget.month ?? _internal;
  DateTime get _today => DateTime.now();

  void _shift(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    setState(() {
      _internal = next;
    });
    widget.onMonthChanged?.call(next);
  }

  /// Spends and due bills for the month being shown, straight from the store.
  _MonthData _data(MzState s) {
    final spends = <int, double>{};
    for (final t in s.txs) {
      if (t.account != 'family' || t.kind != TxKind.expense) continue;
      if (t.date.year != _month.year || t.date.month != _month.month) continue;
      spends[t.date.day] = (spends[t.date.day] ?? 0) + t.amount;
    }
    final bills = <int, double>{};
    for (final b in s.bills) {
      if (b.paid || b.due.year != _month.year || b.due.month != _month.month) continue;
      bills[b.due.day] = (bills[b.due.day] ?? 0) + b.amount;
    }
    return _MonthData(spends: spends, bills: bills);
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final data = _data(s);
    final income = s.budget;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final isCurrent = _month.year == _today.year && _month.month == _today.month;
    final isPast = _month.isBefore(DateTime(_today.year, _today.month));
    final spent = data.spends.values.fold<double>(0, (a, b) => a + b);
    final left = math.max(income - spent, 0.0);
    final daysLeft = isPast ? 0 : (isCurrent ? days - _today.day : days);
    final perDay = daysLeft > 0 ? left / daysLeft : left / days;
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7;
    final rows = ((firstWeekday + days) / 7).ceil();
    final cellH = widget.compact ? (rows >= 6 ? 23.0 : 29.0) : 34.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('تقويم الشهر',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Mz.ink)),
            ),
            _Arrow(
              key: const ValueKey('cal-next'),
              icon: Icons.chevron_right_rounded,
              onTap: () => _shift(1),
            ),
            const SizedBox(width: 7),
            Text('${monthNamesAr[_month.month - 1]} ${_month.year}',
                style: mzt(size: 11.5, weight: FontWeight.w800)),
            const SizedBox(width: 7),
            _Arrow(
              key: const ValueKey('cal-prev'),
              icon: Icons.chevron_left_rounded,
              onTap: () => _shift(-1),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Mz.c(Color(0xFFF7F9FE)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Mz.c(Color(0xFFEDF1F8))),
          ),
          child: Row(
            children: [
              _fig('دخل', income),
              _op('−'),
              _fig('مصروف', spent),
              _op('='),
              _fig('متبقي', left, color: Mz.green),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text('متوسط المتبقي في اليوم',
                  style: mzt(size: 9.5, weight: FontWeight.w700, color: Mz.c(Color(0xFF5A6880)))),
            ),
            Text('${egp(perDay)} ج.م',
                style: mzt(size: 11, weight: FontWeight.w800)),
            const SizedBox(width: 8),
            ChipSoft(
              daysLeft > 0 ? 'فاضل $daysLeft يوم' : 'الشهر خلص',
              height: 20,
              size: 9.5,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final d in const ['أحد', 'إتنين', 'تلات', 'أربع', 'خميس', 'جمعة', 'سبت'])
              Expanded(
                child: Center(
                  child: Text(d,
                      style: mzt(size: 9, weight: FontWeight.w800, color: Mz.c(Color(0xFF93A1B7)))),
                ),
              ),
          ],
        ),
        const SizedBox(height: 3),
        for (var r = 0; r < rows; r++)
          Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                for (var c = 0; c < 7; c++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: _cell(r * 7 + c - firstWeekday + 1, days, data, cellH, isCurrent),
                    ),
                  ),
              ],
            ),
          ),
        Spacer(),
        Padding(
          padding: EdgeInsets.only(top: 2),
          child: Row(
            children: [
              _LegendDot(color: Mz.amber, label: 'التزام مستحق'),
              SizedBox(width: 12),
              _LegendBox(color: Mz.c(Color(0xFFEDF3FD)), label: 'يوم فيه مصروف'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fig(String label, double value, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: mzt(size: 9, weight: FontWeight.w800, color: Mz.muted2)),
          Text(egp(value),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: mzt(size: 12, weight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _op(String s) => Padding(
        padding: EdgeInsets.only(left: 6, right: 6, bottom: 4),
        child: Text(s, style: mzt(size: 12, weight: FontWeight.w800, color: Mz.c(Color(0xFFB3C0D4)))),
      );

  Widget _cell(int day, int daysInMonth, _MonthData data, double height, bool isCurrent) {
    if (day < 1 || day > daysInMonth) return SizedBox(height: height);
    final spend = data.spends[day];
    final bill = data.bills[day];
    final isToday = isCurrent && day == _today.day;
    final bg = isToday
        ? Mz.accStrong
        : bill != null
            ? Mz.c(Color(0xFFFCF1E0))
            : spend != null
                ? Mz.c(Color(0xFFF1F5FD))
                : Colors.transparent;
    final fg = isToday ? Colors.white : Mz.c(Color(0xFF33415C));

    final cell = Container(
      height: height,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$day',
                    style: mzt(size: 9.5, weight: FontWeight.w800, color: fg, height: 1.05)),
                if (spend != null)
                  Text(egp(spend),
                      style: mzt(
                          size: 7.5,
                          weight: FontWeight.w700,
                          color: isToday ? Mz.c(Color(0xFFBFD3EE)) : Mz.c(Color(0xFF5A6880)),
                          height: 1.05)),
                if (bill != null && spend == null)
                  Text(egp(bill),
                      style: mzt(
                          size: 7.5,
                          weight: FontWeight.w700,
                          color: isToday ? Mz.c(Color(0xFFBFD3EE)) : Mz.amber,
                          height: 1.05)),
              ],
            ),
          ),
          if (bill != null)
            Positioned(
              top: 3,
              left: 4,
              child: Container(
                width: 3.5,
                height: 3.5,
                decoration: BoxDecoration(
                  color: isToday ? Mz.amber2 : Mz.amber,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
    if (widget.onDayTap == null) return cell;
    return InkWell(
      key: ValueKey('cal-day-$day'),
      onTap: () => widget.onDayTap!(DateTime(_month.year, _month.month, day)),
      borderRadius: BorderRadius.circular(8),
      child: cell,
    );
  }
}

class _MonthData {
  _MonthData({required this.spends, required this.bills});
  final Map<int, double> spends;
  final Map<int, double> bills;
}

class _Arrow extends StatelessWidget {
  const _Arrow({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: Mz.surface,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: Mz.line),
        ),
        child: Icon(icon, size: 13, color: Mz.c(Color(0xFF7E8CA3))),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: mzt(size: 8.5, weight: FontWeight.w800, color: Mz.c(Color(0xFF93A1B7)))),
      ],
    );
  }
}

class _LegendBox extends StatelessWidget {
  const _LegendBox({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 5),
        Text(label, style: mzt(size: 8.5, weight: FontWeight.w800, color: Mz.c(Color(0xFF93A1B7)))),
      ],
    );
  }
}
