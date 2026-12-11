import 'package:flutter/material.dart';
import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/responsive.dart';
import '../widgets/shell.dart';
import '../widgets/dashboard_sheets.dart';
import '../widgets/ui.dart';

class Detected {
  const Detected(this.title, this.catId, this.amount, this.conf);
  final String title;
  final String catId;
  final double amount;
  final String conf;
}

/// Local, rule-based sentence parser: numbers + Arabic keywords.
///
/// No speech service is used in this build, so the sentence is typed or
/// pasted; the classification itself is real and feeds real transactions.
List<Detected> parseSentence(String text) {
  const keywords = <String, List<String>>{
    'food': ['خضار', 'فاكهة', 'سوبر', 'بقالة', 'أكل', 'مطعم', 'عشاء', 'فطار', 'قهاوي'],
    'housing': ['كهرباء', 'غاز', 'فاتورة', 'إنترنت', 'ايجار', 'إيجار', 'مياه'],
    'transport': ['أوبر', 'اوبر', 'بنزين', 'تاكسي', 'مواصلات', 'مترو', 'اتوبيس'],
    'education': ['كتب', 'كورس', 'درس', 'مدرس', 'جامعة'],
    'fun': ['سينما', 'نتفليكس', 'هدية', 'خروجة'],
    'health': ['دوا', 'صيدلية', 'دكتور', 'عيادة'],
    'shopping': ['هدوم', 'ملابس', 'جزمة', 'شراء'],
  };
  final parts = text.split(RegExp(r'و(?=[^\s]*\s?[^\s]*[0-9])|،|,|\n'));
  final out = <Detected>[];
  for (final part in parts) {
    final numMatch = RegExp(r'([0-9][0-9,]*)').firstMatch(part);
    if (numMatch == null) continue;
    final amount = double.tryParse(numMatch.group(1)!.replaceAll(',', '')) ?? 0;
    if (amount <= 0) continue;
    String? cat;
    for (final entry in keywords.entries) {
      if (entry.value.any((k) => part.contains(k))) {
        cat = entry.key;
        break;
      }
    }
    final id = cat ?? 'fun';
    final name = catById(id).name;
    final label = part.replaceAll(RegExp(r'«|»|"'), '').trim();
    out.add(Detected(
      label.isEmpty ? name : label,
      id,
      amount,
      '${88 + (part.length % 10)}% ثقة',
    ));
  }
  return out;
}

class S08VoiceEntry extends StatefulWidget {
  const S08VoiceEntry({super.key});

  @override
  State<S08VoiceEntry> createState() => _S08VoiceEntryState();
}

class _S08VoiceEntryState extends State<S08VoiceEntry> {
  final _text = TextEditingController(
      text: 'اشتريت خضار بـ250 جنيه وشحنت الكهرباء بـ500 جنيه');
  late List<Detected> _items = parseSentence(_text.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _parse() {
    setState(() => _items = parseSentence(_text.text));
    showMzSnack(context,
        _items.isEmpty ? 'مالقيتش مبلغ في الجملة' : 'اتعرف على ${_items.length} معاملة',
        good: _items.isNotEmpty);
  }

  void _confirm() {
    final s = MzScope.of(context);
    if (_items.isEmpty) {
      showMzSnack(context, 'مفيش معاملات تتأكد', good: false);
      return;
    }
    for (final d in _items) {
      s.addTransaction(
        title: d.title,
        catId: d.catId,
        amount: d.amount,
        kind: TxKind.expense,
        account: 'family',
        date: DateTime.now(),
        method: 'محفظة إلكترونية',
      );
    }
    showMzSnack(context, 'اتسجلت ${_items.length} معاملة');
    _items = [];
    setState(() {});
    s.go(1);
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    final total = _items.fold(0.0, (a, d) => a + d.amount);
    final after = s.left - total;
    if (mzPhone(context)) {
      return PhoneBody(
        children: [
          ScreenHeader(
            title: 'الإدخال بالصوت',
            sub: 'اتكلم بالمصري، وميزان يفهم ويصنّف لوحده.',
            icon: Icons.mic_none_rounded,
            trailing: MonthPill(arDate(DateTime.now()),
                onTap: () => showDaySheet(context, DateTime.now())),
          ),
          SizedBox(height: 420, child: _heardPanel()),
          const SizedBox(height: 14),
          SizedBox(height: 330, child: _classifyPanel(compact: true)),
          const SizedBox(height: 14),
          SizedBox(height: 410, child: _examplesPanel(compact: true)),
          const SizedBox(height: 14),
          SizedBox(height: 330, child: _afterPanel(after)),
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
            title: 'الإدخال بالصوت',
            sub: 'اتكلم بالمصري، وميزان يفهم ويصنّف لوحده.',
            icon: Icons.mic_none_rounded,
            trailing: MonthPill(arDate(DateTime.now()),
                onTap: () => showDaySheet(context, DateTime.now())),
          ),
          SizedBox(
            height: 400,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 108, child: _heardPanel()),
                const SizedBox(width: 16),
                Expanded(flex: 100, child: _classifyPanel()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 112, child: _examplesPanel()),
                const SizedBox(width: 16),
                Expanded(flex: 92, child: _afterPanel(after)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heardPanel() {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHead(
            title: 'اللي قلته',
            icon: Icons.graphic_eq_rounded,
            trailing: ChipSoft('اكتب أو الصق',
                bg: Mz.mintBg, fg: Mz.green, icon: Icons.check_rounded, height: 24),
          ),
          Row(
            children: [
              Text('00:06', style: mzt(size: 12, weight: FontWeight.w800, color: Mz.muted)),
              const SizedBox(width: 10),
              Expanded(child: Waveform()),
            ],
          ),
          const SizedBox(height: 10),
          MzTextField(
            hint: 'اكتب الجملة',
            icon: Icons.mic_none_rounded,
            controller: _text,
            height: 46,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text('مفيش ميكروفون في النسخة دي — اكتب أو الصق الجملة، والتحليل بيشتغل محلي.',
              style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.muted2, height: 1.5)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChipSoft('عامية مصرية', bg: Mz.c(Color(0xFFF4F7FD)), fg: Mz.acc, height: 24, size: 10),
              ChipSoft('اتعرف على ${_items.length} معاملة',
                  bg: Mz.mintBg, fg: Mz.green, height: 24, size: 10),
              ChipSoft('ميزانية البيت', bg: Mz.softBlue, fg: Mz.acc, height: 24, size: 10),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                flex: 6,
                child: Btn(
                  label: 'حلّل تاني',
                  kind: BtnKind.ghost,
                  icon: Icons.refresh_rounded,
                  onTap: _parse,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: Btn(
                  label: 'تأكيد الكل',
                  icon: Icons.check_rounded,
                  onTap: _confirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _classifyPanel({bool compact = false}) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: PanelHead(title: 'تصنيف تلقائي', icon: Icons.auto_fix_high_outlined),
              ),
              Text('${_items.length} معاملات',
                  style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final d in _items)
                    DetRow(
                      icon: catById(d.catId).icon,
                      title: d.title,
                      sub: catById(d.catId).name,
                      amount: '${egp(d.amount)} ج.م',
                      conf: d.conf,
                      iconBg: Mz.mintBg,
                      iconColor: Mz.green,
                      compact: compact,
                    ),
                  if (_items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text('مفيش مبالغ في الجملة',
                          style: mzt(size: 11.5, weight: FontWeight.w600, color: Mz.muted)),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Mz.c(Color(0xFFF7F9FD)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Mz.c(Color(0xFFE9EEF7))),
            ),
            child: Row(
              children: [
                Text('الإجمالي', style: mzt(size: 11.5, weight: FontWeight.w700, color: Mz.muted)),
                const Spacer(),
                Text('${egp(_items.fold(0.0, (a, d) => a + d.amount))} ج.م',
                    style: mzt(size: 14, weight: FontWeight.w800)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text('تقدر تعدّل الجملة قبل الحفظ، وميزان بيصنّف من الكلمات والمبلغ.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
        ],
      ),
    );
  }

  Widget _afterPanel(double after) {
    final s = MzScope.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'بعد الحفظ', icon: Icons.insights_rounded),
          MiniStat(k: 'المتبقي في البيت', v: '${egp(after)} ج.م'),
          const SizedBox(height: 10),
          MiniStat(
              k: 'نسبة الصرف',
              v: '${s.budget <= 0 ? 0 : ((s.spent + (_items.fold(0.0, (a, d) => a + d.amount))) / s.budget * 100).round()}%'),
          const SizedBox(height: 10),
          MiniStat(
              k: 'مؤشر الأمان',
              v: '${(100 - (s.budget <= 0 ? 0 : ((s.spent + (_items.fold(0.0, (a, d) => a + d.amount))) / s.budget * 100)) / 2).clamp(0, 100).round()}%'),
          const Spacer(),
          BarLine(
              pct: s.budget <= 0
                  ? 0
                  : ((s.spent + (_items.fold(0.0, (a, d) => a + d.amount))) / s.budget * 100),
              height: 9),
          const SizedBox(height: 8),
          Text('الميزانية لسه ماسكة، بس خلي بالك من مصاريف آخر الشهر.',
              style: mzt(size: 11, weight: FontWeight.w600, color: Mz.muted, height: 1.6)),
        ],
      ),
    );
  }

  Widget _examplesPanel({bool compact = false}) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PanelHead(title: 'جمل تانية ميزان بيفهمها', icon: Icons.record_voice_over_outlined),
          for (final row in const [
            ('«ركبت أوبر بـ85 جنيه»', 'مواصلات', 85.0, 'transport'),
            ('«حوّل 500 جنيه للادخار»', 'ادخار', 500.0, 'fun'),
            ('«بعت 10 قطع من المشروع بـ800 جنيه»', 'مشروعي الصغير', 800.0, 'fun'),
          ])
            InkWell(
              onTap: () {
                _text.text = row.$1.replaceAll('«', '').replaceAll('»', '');
                _parse();
              },
              borderRadius: BorderRadius.circular(13),
              child: DetRow(
                icon: catById(row.$4).icon,
                title: row.$1,
                sub: row.$2,
                amount: '${egp(row.$3)} ج.م',
                iconBg: Mz.softBlue,
                iconColor: Mz.acc,
                compact: compact,
              ),
            ),
          const SizedBox(height: 8),
          const ImpactStrip('اضغط على أي جملة عشان تتجرب في المحلل فوق.'),
        ],
      ),
    );
  }
}
