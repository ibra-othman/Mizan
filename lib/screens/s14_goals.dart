import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/charts.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class S14Goals extends StatelessWidget {
  const S14Goals({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final goals = s.goals;
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'أهداف الادخار',
            sub: 'كل هدف لوحده، وتقدمه باين قدامك.',
            icon: Icons.flag_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          for (final g in goals) ...[
            SizedBox(height: 320, child: _GoalCard(goal: g)),
            const SizedBox(height: 14),
          ],
          if (goals.isEmpty)
            Panel(
              child: Text('مفيش أهداف لسه — اضغط «أضف هدف» وابدأ.',
                  style: mzt(size: 12, weight: FontWeight.w600, color: Mz.muted)),
            ),
          const SizedBox(height: 320, child: _PlanPanel()),
          const SizedBox(height: 14),
          const SizedBox(height: 300, child: _NewGoalPanel()),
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
            title: 'أهداف الادخار',
            sub: 'كل هدف لوحده، وتقدمه باين قدامك.',
            icon: Icons.flag_outlined,
            trailing: MonthPill(s.monthName,
                onTap: () => showMonthSummarySheet(context, month: s.monthStart)),
          ),
          SizedBox(
            height: 330,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  Expanded(
                    child: i < goals.length
                        ? _GoalCard(goal: goals[i])
                        : _EmptyGoalCard(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 112, child: _PlanPanel()),
                SizedBox(width: 16),
                Expanded(flex: 92, child: _NewGoalPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyGoalCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Center(
        child: Text('مكان هدف جديد',
            style: mzt(size: 12, weight: FontWeight.w600, color: Mz.muted2)),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final MzGoal goal;

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final late = goal.saved < goal.monthly * (12 - goal.monthsLeft).clamp(0, 12);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Ring(pct: goal.pct * 100, size: 84, thickness: 9, color: late ? Mz.amber2 : Mz.green2),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: mzt(size: 13.5, weight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text('${egp(goal.saved)} من ${egp(goal.target)} ج.م',
                        style: mzt(size: 11, weight: FontWeight.w700, color: Mz.muted)),
                    const SizedBox(height: 2),
                    Text('${egp(goal.monthly)} ج.م شهريًا • ${monthLabel(goal.due)}',
                        style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CmpRow(label: 'فاضل', value: '${egp(goal.remaining)} ج.م'),
          CmpRow(label: 'بتدّخر', value: '${egp(goal.monthly)} ج.م شهريًا'),
          CmpRow(label: 'الحالة', value: late ? 'متأخر شهر' : 'على الخطة', up: !late, border: false),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Btn(
                  label: 'زوّد للهدف',
                  kind: BtnKind.ghost,
                  height: 40,
                  onTap: () => _deposit(context, s, goal),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _goalMenu(context, s, goal),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Mz.c(Color(0xFFFAFBFE)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Mz.line),
                  ),
                  child: Icon(Icons.more_horiz_rounded, size: 18, color: Mz.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanPanel extends StatelessWidget {
  const _PlanPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final nearest = s.goals.isEmpty
        ? null
        : (s.goals.toList()..sort((a, b) => a.monthsLeft.compareTo(b.monthsLeft))).first;
    final lateGoals = s.goals.where((g) => g.pct < 0.3).toList();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'خطة الوصول',
            icon: Icons.route_outlined,
            trailing: InkWell(
              onTap: () => s.go(16),
              child: LinkMore('عدّل الخطة'),
            ),
          ),
          CmpRow(label: 'إجمالي اللي بتدخره شهريًا', value: '${egp(s.goalsMonthly)} ج.م'),
          CmpRow(
            label: 'أقرب هدف يخلص',
            value: nearest == null
                ? 'مفيش أهداف'
                : '${nearest.name} — ${nearest.monthsLeft} شهور',
            up: nearest != null,
          ),
          CmpRow(
            label: 'أهداف متأخرة عن خطتها',
            value: lateGoals.isEmpty ? 'مفيش' : lateGoals.first.name,
            up: lateGoals.isEmpty,
          ),
          CmpRow(
            label: 'إجمالي المتوفر في الأهداف',
            value: '${egp(s.goalsSaved)} ج.م',
            border: false,
          ),
          const Spacer(),
          ImpactStrip(
            'لو حوّلت 200 ج.م من بند الترفيه، أقرب هدف يخلص قبل ميعاده بشهرين.',
            icon: Icons.savings_outlined,
          ),
        ],
      ),
    );
  }
}

class _NewGoalPanel extends StatelessWidget {
  const _NewGoalPanel();

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'هدف جديد', icon: Icons.add_task_rounded),
          Text('سمّي الهدف، حدد المبلغ والمدة، وميزان يحسبلك المبلغ الشهري المطلوب.',
              style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted, height: 1.7)),
          const SizedBox(height: 14),
          MzStatStrip(
            children: [
              MiniStat(k: 'أهداف نشطة', v: '${s.goals.length}'),
              MiniStat(k: 'اتوفر لحد دلوقتي', v: egp(s.goalsSaved), unit: 'ج.م'),
            ],
          ),
          const Spacer(),
          Btn(
            label: 'أضف هدف',
            icon: Icons.add_rounded,
            onTap: () => _addGoal(context, s),
          ),
        ],
      ),
    );
  }
}

Future<void> _deposit(BuildContext context, MzState s, MzGoal goal) async {
  final controller = TextEditingController(text: '500');
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('زوّد في ${goal.name}', style: mzt(size: 15, weight: FontWeight.w800)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('المتاح في محفظتك ${egp(s.wallet)} ج.م',
              style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
          const SizedBox(height: 10),
          MzTextField(
            hint: 'المبلغ',
            icon: Icons.payments_outlined,
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('إلغاء', style: mzt(size: 12.5, weight: FontWeight.w700, color: Mz.muted)),
        ),
        TextButton(
          onPressed: () {
            final v = double.tryParse(controller.text.trim()) ?? 0;
            Navigator.of(ctx).pop();
            if (v <= 0) {
              showMzSnack(context, 'اكتب مبلغ صحيح', good: false);
              return;
            }
            if (v > s.wallet) {
              showMzSnack(context, 'المتاح في محفظتك ${egp(s.wallet)} ج.م بس', good: false);
              return;
            }
            s.transfer(amount: v, target: 'goal:${goal.id}');
            showMzSnack(context, 'اتحوّل ${egp(v)} ج.م لهدف ${goal.name}');
          },
          child: Text('حوّل', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}

Future<void> _goalMenu(BuildContext context, MzState s, MzGoal goal) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Mz.page,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(goal.name, style: mzt(size: 14, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${egp(goal.saved)} من ${egp(goal.target)} ج.م • ${monthLabel(goal.due)}',
                style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
            const SizedBox(height: 14),
            Btn(
              label: 'زوّد للهدف',
              icon: Icons.add_rounded,
              onTap: () {
                Navigator.of(ctx).pop();
                _deposit(context, s, goal);
              },
            ),
            const SizedBox(height: 8),
            Btn(
              label: 'احذف الهدف',
              kind: BtnKind.ghost,
              icon: Icons.delete_outline_rounded,
              onTap: () {
                Navigator.of(ctx).pop();
                s.deleteGoal(goal.id);
                showMzSnack(context, 'اتحذف هدف ${goal.name}');
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _addGoal(BuildContext context, MzState s) async {
  final name = TextEditingController();
  final target = TextEditingController();
  final months = TextEditingController(text: '6');
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Mz.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text('هدف جديد', style: mzt(size: 15, weight: FontWeight.w800)),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MzTextField(hint: 'اسم الهدف', controller: name),
            const SizedBox(height: 10),
            MzTextField(
              hint: 'المبلغ المطلوب',
              controller: target,
              icon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 10),
            MzTextField(
              hint: 'المدة بالشهور',
              controller: months,
              icon: Icons.schedule_rounded,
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
            final t = double.tryParse(target.text.trim()) ?? 0;
            final m = int.tryParse(months.text.trim()) ?? 0;
            Navigator.of(ctx).pop();
            if (name.text.trim().isEmpty || t <= 0 || m <= 0) {
              showMzSnack(context, 'كمّل اسم الهدف والمبلغ والمدة', good: false);
              return;
            }
            final due = DateTime(DateTime.now().year, DateTime.now().month + m);
            s.addGoal(name: name.text.trim(), target: t, monthly: t / m, due: due);
            showMzSnack(context, 'اتضاف هدف ${name.text.trim()}');
          },
          child: Text('أضف', style: mzt(size: 12.5, weight: FontWeight.w800, color: Mz.acc)),
        ),
      ],
    ),
  );
}
