import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/ui.dart';

class S03AddTransaction extends StatefulWidget {
  const S03AddTransaction({super.key});

  @override
  State<S03AddTransaction> createState() => _S03AddTransactionState();
}

class _S03AddTransactionState extends State<S03AddTransaction> {
  int _kind = 0; // 0 مصروف، 1 دخل، 2 استثمار
  String _cat = 'food';
  String _account = 'family';
  String _method = 'كاش';
  DateTime _date = DateTime.now();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  double get _value => mzAmount(_amount.text);

  void _save() {
    final s = MzScope.of(context);
    if (_value <= 0) {
      showMzSnack(context, 'اكتب مبلغ أكبر من صفر الأول', good: false);
      return;
    }
    if (_kind == 2) {
      final ok = s.invest(_value, 'fund');
      if (!ok) {
        showMzSnack(context, 'المتاح في محفظتك ${egp(s.wallet)} ج.م بس', good: false);
        return;
      }
      showMzSnack(context, 'اتحوّل ${egp(_value)} ج.م لمحفظة الاستثمار');
    } else {
      s.addTransaction(
        title: _note.text.trim().isEmpty ? catById(_cat).name : _note.text.trim(),
        catId: _cat,
        amount: _value,
        kind: _kind == 0 ? TxKind.expense : TxKind.income,
        account: _account,
        date: _date,
        method: _method,
        note: '',
      );
      showMzSnack(context,
          _kind == 0 ? 'اتسجلت معاملة ${egp(_value)} ج.م' : 'اتسجل دخل ${egp(_value)} ج.م');
    }
    _amount.clear();
    _note.clear();
    setState(() {});
    s.go(1);
  }

  void _cancel() {
    _amount.clear();
    _note.clear();
    MzScope.of(context).back();
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'إضافة معاملة',
            sub: 'سجّل مصروفك في ثانية، وميزان يظبّط الباقي.',
            icon: Icons.add_circle_outline,
            trailing: MonthPill(arDate(_date), onTap: _pickDate),
          ),
          _form(s, compact: true),
          const SizedBox(height: 14),
          _side(s, compact: true),
        ],
      );
    }
    return FillBody(
      minHeight: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: 'إضافة معاملة',
            sub: 'سجّل مصروفك في ثانية، وميزان يظبّط الباقي.',
            icon: Icons.add_circle_outline,
            trailing: MonthPill(arDate(_date), onTap: _pickDate),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 138, child: _form(s)),
                const SizedBox(width: 16),
                Expanded(flex: 100, child: _side(s)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _form(MzState s, {bool compact = false}) {
    final after = s.left - (_kind == 0 ? _value : 0);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Mz.c(Color(0xFFF1F4FA)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _tab('مصروف', Icons.south_west_rounded, 0),
              _tab('دخل', Icons.north_east_rounded, 1),
              _tab('استثمار', Icons.trending_up_rounded, 2),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            InkWell(
              onTap: () => MzScope.of(context).go(7),
              borderRadius: BorderRadius.circular(8),
              child: ChipSoft('سجّل بالصوت',
                  bg: Mz.c(Color(0xFFF4F7FD)),
                  fg: Mz.acc,
                  icon: Icons.mic_none_rounded,
                  height: 34,
                  size: 11.5),
            ),
            InkWell(
              onTap: () => showMzSnack(context,
                  'تصوير الفاتورة محتاج كاميرا الجهاز — استخدم الإدخال اليدوي دلوقتي.'),
              borderRadius: BorderRadius.circular(8),
              child: ChipSoft('صوّر الفاتورة',
                  bg: Mz.c(Color(0xFFF4F7FD)),
                  fg: Mz.acc,
                  icon: Icons.photo_camera_outlined,
                  height: 34,
                  size: 11.5),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Field(
          label: 'الفئة',
          child: Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final c in kCats)
                InkWell(
                  onTap: () => setState(() => _cat = c.id),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    decoration: BoxDecoration(
                      color: _cat == c.id ? Mz.softBlue : Mz.c(Color(0xFFFAFBFE)),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: _cat == c.id ? Mz.c(Color(0xFFC9D8F2)) : Mz.line),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(c.icon,
                            size: 14, color: _cat == c.id ? Mz.acc : Mz.muted),
                        const SizedBox(width: 6),
                        Text(c.name,
                            style: mzt(
                                size: 11.5,
                                weight: FontWeight.w700,
                                color: _cat == c.id ? Mz.accStrong : Mz.ink2)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        if (compact) ...[
          Field(
            label: 'المبلغ',
            child: MzTextField(
              hint: 'اكتب المبلغ بالجنيه',
              icon: Icons.payments_outlined,
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 13),
          Field(label: 'التاريخ', child: _dateBox()),
        ] else
          Row(
            children: [
              Expanded(
                child: Field(
                  label: 'المبلغ',
                  child: MzTextField(
                    hint: 'اكتب المبلغ بالجنيه',
                    icon: Icons.payments_outlined,
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Field(label: 'التاريخ', child: _dateBox())),
            ],
          ),
        const SizedBox(height: 13),
        Field(
          label: 'الحساب',
          child: Row(
            children: [
              Expanded(child: _payChip('ميزانية البيت', Icons.home_outlined, 'family')),
              const SizedBox(width: 8),
              Expanded(child: _payChip('المشروع الصغير', Icons.storefront_outlined, 'business')),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Field(
          label: 'طريقة الدفع',
          child: compact
              ? Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _methodChip('كاش', Icons.payments_outlined, false),
                    _methodChip('فيزا', Icons.credit_card_rounded, false),
                    _methodChip('محفظة إلكترونية', Icons.account_balance_wallet_outlined, false),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _methodChip('كاش', Icons.payments_outlined, true)),
                    const SizedBox(width: 8),
                    Expanded(child: _methodChip('فيزا', Icons.credit_card_rounded, true)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _methodChip(
                            'محفظة إلكترونية', Icons.account_balance_wallet_outlined, true)),
                  ],
                ),
        ),
        const SizedBox(height: 13),
        Field(
          label: 'الوصف (اختياري)',
          child: MzTextField(
            hint: 'مثال: سوبر ماركت',
            controller: _note,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 14),
        ImpactStrip(
          _kind == 2
              ? 'بعد التحويل: المتاح في محفظتك يبقى ${egp(s.wallet - _value)} ج.م، والمحفظة الاستثمارية ${egp(s.investments + _value)} ج.م.'
              : _kind == 1
                  ? 'بعد الحفظ: ميزانية البيت تزيد ${egp(_value)} ج.م، والمتبقي يبقى ${egp(s.left + _value)} ج.م.'
                  : 'بعد الحفظ: المتبقي في ميزانية البيت يبقى ${egp(after)} ج.م، و${after >= 0 ? 'تفضل على المسار الآمن' : 'ده يعدّي الميزانية'}.',
          icon: Icons.shield_outlined,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Btn(label: 'إلغاء', kind: BtnKind.ghost, onTap: _cancel),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: Btn(
                label: _kind == 2 ? 'حوّل للاستثمار' : 'إضافة المعاملة',
                icon: Icons.check_rounded,
                onTap: _save,
              ),
            ),
          ],
        ),
      ],
    );
    return Panel(
      child: compact ? body : SingleChildScrollView(child: body),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(DateTime.now().year - 2),
      lastDate: DateTime(DateTime.now().year + 2),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Widget _dateBox() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(11),
      child: InputBox(
        text: arDate(_date),
        icon: Icons.calendar_today_rounded,
        trailing: Icons.keyboard_arrow_down_rounded,
        muted: false,
      ),
    );
  }

  Widget _tab(String label, IconData icon, int i) {
    final on = _kind == i;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _kind = i),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: on ? Mz.navy800 : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: on
                ? const [BoxShadow(color: Color(0x330A1B3F), blurRadius: 14, offset: Offset(0, 6))]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: on ? Colors.white : Mz.muted),
              const SizedBox(width: 7),
              Text(label,
                  style: mzt(
                      size: 12.5, weight: FontWeight.w700, color: on ? Colors.white : Mz.muted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _payChip(String label, IconData icon, String account) {
    final on = _account == account;
    return InkWell(
      onTap: () => setState(() => _account = account),
      borderRadius: BorderRadius.circular(11),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: on ? Mz.softBlue : Mz.c(Color(0xFFFAFBFE)),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: on ? Mz.c(Color(0xFFC9D8F2)) : Mz.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: on ? Mz.acc : Mz.muted),
            const SizedBox(width: 7),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mzt(
                      size: 12, weight: FontWeight.w700, color: on ? Mz.accStrong : Mz.ink2)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _methodChip(String label, IconData icon, bool expand) {
    final on = _method == label;
    return InkWell(
      onTap: () => setState(() => _method = label),
      borderRadius: BorderRadius.circular(11),
      child: Container(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: expand ? 6 : 12),
        decoration: BoxDecoration(
          color: on ? Mz.softBlue : Mz.c(Color(0xFFFAFBFE)),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: on ? Mz.c(Color(0xFFC9D8F2)) : Mz.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: on ? Mz.acc : Mz.muted),
            const SizedBox(width: 7),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mzt(
                      size: 12, weight: FontWeight.w700, color: on ? Mz.accStrong : Mz.ink2)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _side(MzState s, {bool compact = false}) {
    final quick = Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(
              title: 'فئات سريعة', icon: Icons.grid_view_rounded, sub: 'اختار فئة، والباقي ميزان يكمّله'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in kCats.take(6))
                InkWell(
                  onTap: () => setState(() => _cat = c.id),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _cat == c.id ? Mz.softBlue : Mz.c(Color(0xFFFAFBFE)),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _cat == c.id ? Mz.c(Color(0xFFC9D8F2)) : Mz.line),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconBox(icon: c.icon, size: 30, radius: 10, bg: Mz.mintBg, color: Mz.green, iconSize: 15),
                        const SizedBox(width: 8),
                        Text(c.name,
                            style: mzt(size: 11, weight: FontWeight.w700, color: Mz.ink2)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    final recent = Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'آخر المعاملات',
            icon: Icons.history_rounded,
            trailing: InkWell(
              onTap: () => s.go(1),
              child: LinkMore('لوحة التحكم'),
            ),
          ),
          for (final t in ([...s.txs]..sort((a, b) => b.date.compareTo(a.date))).take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TxRow(
                icon: catById(t.catId).icon,
                title: t.title,
                sub: '${t.account == 'family' ? 'البيت' : 'المشروع'} • ${relativeDay(t.date)}',
                amount: '${t.isIn ? '+' : '-'}${egp(t.amount)} ج.م',
                isIn: t.isIn,
                iconBg: t.isIn ? Mz.mintBg : Mz.softBlue,
                iconColor: t.isIn ? Mz.green : Mz.acc,
              ),
            ),
        ],
      ),
    );

    final note = Panel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        'كل معاملة بتتحفظ على الجهاز فورًا، والأرقام في الداشبورد والتقارير بتتحدّث معاها.',
        style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6),
      ),
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          quick,
          const SizedBox(height: 14),
          recent,
          const SizedBox(height: 14),
          note,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 3, child: SingleChildScrollView(child: quick)),
        const SizedBox(height: 16),
        Expanded(flex: 3, child: SingleChildScrollView(child: recent)),
        const SizedBox(height: 16),
        note,
      ],
    );
  }
}
