import 'package:flutter/material.dart';

/// Models, seed data and formatting helpers for the Mizan prototype.
///
/// Nothing here is static on screen: the screens read [MzState] (state.dart),
/// which is built from these models and persisted on the device.

enum TxKind { expense, income }

class MzCat {
  MzCat(this.id, this.name, this.color, this.icon);
  final String id;
  final String name;
  final Color color;
  final IconData icon;
}

List<MzCat> kCats = [
  MzCat('housing', 'سكن وفواتير', Color(0xFF3F72BE), Icons.bolt_outlined),
  MzCat('food', 'أكل وشرب', Color(0xFF57BE8A), Icons.restaurant_outlined),
  MzCat('transport', 'مواصلات', Color(0xFFF2B455), Icons.directions_car_outlined),
  MzCat('education', 'تعليم', Color(0xFF8E7CD8), Icons.school_outlined),
  MzCat('fun', 'ترفيه وأخرى', Color(0xFFB9C6DA), Icons.more_horiz_rounded),
  MzCat('health', 'صحة', Color(0xFFE58F7A), Icons.favorite_border_rounded),
  MzCat('shopping', 'تسوق', Color(0xFFC79A6B), Icons.shopping_bag_outlined),
];

MzCat catById(String id) =>
    kCats.firstWhere((c) => c.id == id, orElse: () => kCats.last);

class MzTx {
  MzTx({
    required this.id,
    required this.title,
    required this.catId,
    required this.amount,
    required this.kind,
    required this.account,
    required this.date,
    this.method = 'كاش',
    this.note = '',
  });

  final String id;
  String title;
  String catId;
  double amount;
  TxKind kind;

  /// 'family' or 'business'
  String account;
  DateTime date;
  String method;
  String note;

  bool get isIn => kind == TxKind.income;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'cat': catId,
        'amount': amount,
        'kind': kind.name,
        'account': account,
        'date': date.toIso8601String(),
        'method': method,
        'note': note,
      };

  factory MzTx.fromJson(Map<String, dynamic> j) => MzTx(
        id: j['id'] as String,
        title: j['title'] as String,
        catId: j['cat'] as String? ?? 'fun',
        amount: (j['amount'] as num).toDouble(),
        kind: TxKind.values.firstWhere((k) => k.name == j['kind'],
            orElse: () => TxKind.expense),
        account: j['account'] as String? ?? 'family',
        date: DateTime.parse(j['date'] as String),
        method: j['method'] as String? ?? 'كاش',
        note: j['note'] as String? ?? '',
      );
}

class MzGoal {
  MzGoal({
    required this.id,
    required this.name,
    required this.target,
    required this.saved,
    required this.monthly,
    required this.due,
  });

  final String id;
  String name;
  double target;
  double saved;
  double monthly;
  DateTime due;

  double get pct => target <= 0 ? 0 : (saved / target).clamp(0.0, 1.0);
  double get remaining => (target - saved).clamp(0.0, double.infinity);
  int get monthsLeft =>
      ((due.year - DateTime.now().year) * 12 + due.month - DateTime.now().month)
          .clamp(1, 600);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'target': target,
        'saved': saved,
        'monthly': monthly,
        'due': due.toIso8601String(),
      };

  factory MzGoal.fromJson(Map<String, dynamic> j) => MzGoal(
        id: j['id'] as String,
        name: j['name'] as String,
        target: (j['target'] as num).toDouble(),
        saved: (j['saved'] as num).toDouble(),
        monthly: (j['monthly'] as num).toDouble(),
        due: DateTime.parse(j['due'] as String),
      );
}

class MzBill {
  MzBill({
    required this.id,
    required this.name,
    required this.amount,
    required this.due,
    required this.icon,
    this.paid = false,
  });

  final String id;
  String name;
  double amount;
  DateTime due;
  String icon;
  bool paid;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'due': due.toIso8601String(),
        'icon': icon,
        'paid': paid,
      };

  factory MzBill.fromJson(Map<String, dynamic> j) => MzBill(
        id: j['id'] as String,
        name: j['name'] as String,
        amount: (j['amount'] as num).toDouble(),
        due: DateTime.parse(j['due'] as String),
        icon: j['icon'] as String? ?? 'bolt',
        paid: j['paid'] as bool? ?? false,
      );
}

const Map<String, IconData> kBillIcons = {
  'bolt': Icons.bolt_outlined,
  'wifi': Icons.wifi_rounded,
  'phone': Icons.phone_iphone_rounded,
  'home': Icons.home_work_outlined,
  'water': Icons.water_drop_outlined,
};

const monthNamesAr = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String egp(num v) {
  final neg = v < 0;
  final s = v.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '${neg ? '-' : ''}$buf';
}

String monthLabel(DateTime d) => '${monthNamesAr[d.month - 1]} ${d.year}';

String arDate(DateTime d) => '${d.day} ${monthNamesAr[d.month - 1]} ${d.year}';

String arDateShort(DateTime d) => '${d.day} ${monthNamesAr[d.month - 1]}';

String arTime(DateTime d) {
  final h24 = d.hour;
  final h = h24 % 12 == 0 ? 12 : h24 % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${h24 < 12 ? 'ص' : 'م'}';
}

/// "النهارده 2:30 م" / "إمبارح" / "5 ديسمبر".
String relativeDay(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'النهارده ${arTime(d)}';
  if (diff == 1) return 'إمبارح';
  return arDateShort(d);
}

const monthNamesShortAr = monthNamesAr;

/// Seed data for the current month. Values match the original design; the
/// dates are generated relative to today so the prototype never looks empty.
List<MzTx> seedTransactions(DateTime now) {
  final y = now.year;
  final m = now.month;
  final maxDay = now.day < 2 ? 2 : now.day;
  DateTime d(int day) => DateTime(y, m, day.clamp(1, maxDay), 11, 30);

  var n = 0;
  MzTx t(String title, String cat, double amount, int day,
          {String account = 'family',
          TxKind kind = TxKind.expense,
          String method = 'كاش',
          String note = ''}) =>
      MzTx(
        id: 'seed-${n++}',
        title: title,
        catId: cat,
        amount: amount,
        kind: kind,
        account: account,
        date: d(day),
        method: method,
        note: note,
      );

  return [
    // سكن وفواتير = 3,400
    t('إيجار ديسمبر', 'housing', 2000, 1, method: 'كاش'),
    t('فاتورة الغاز', 'housing', 380, 8, method: 'فيزا'),
    t('إنترنت البيت', 'housing', 320, 3, method: 'محفظة إلكترونية'),
    t('صيانة السخان', 'housing', 700, 5),
    // أكل وشرب = 2,600
    t('سوبر ماركت', 'food', 420, 8, method: 'فيزا'),
    t('مشتريات الأسبوع', 'food', 900, 4),
    t('خضار وفاكهة', 'food', 260, 6),
    t('عشاء برّه', 'food', 520, 2, method: 'محفظة إلكترونية'),
    t('بقالة', 'food', 500, 7),
    // مواصلات = 1,100
    t('بنزين', 'transport', 450, 2),
    t('مواصلات يومية', 'transport', 350, 5, method: 'محفظة إلكترونية'),
    t('صيانة عربية', 'transport', 300, 7),
    // تعليم = 900
    t('كورس برمجة', 'education', 600, 3, method: 'فيزا'),
    t('كتب دراسية', 'education', 300, 6),
    // ترفيه وأخرى = 600
    t('سينما', 'fun', 250, 4),
    t('اشتراك نتفليكس', 'fun', 200, 1, method: 'فيزا'),
    t('هدية', 'fun', 150, 7),
    // حساب المشروع الصغير: إيراد 12,400 وتكاليف 7,100
    t('مبيعات أونلاين', 'fun', 4200, 3, account: 'business', kind: TxKind.income),
    t('مبيعات معرض', 'fun', 6400, 6, account: 'business', kind: TxKind.income),
    t('طلبات واتساب', 'fun', 1800, 8, account: 'business', kind: TxKind.income),
    t('مواد خام', 'fun', 1200, 7, account: 'business'),
    t('تغليف', 'fun', 350, 5, account: 'business'),
    t('شحن', 'fun', 900, 4, account: 'business'),
    t('إيجار الورشة', 'fun', 2000, 1, account: 'business'),
    t('كهرباء الورشة', 'fun', 650, 2, account: 'business'),
    t('تسويق', 'fun', 2000, 6, account: 'business'),
  ];
}

List<MzGoal> seedGoals(DateTime now) => [
      MzGoal(
        id: 'g1',
        name: 'لابتوب للدراسة',
        target: 10000,
        saved: 6500,
        monthly: 500,
        due: DateTime(now.year + 1, 3),
      ),
      MzGoal(
        id: 'g2',
        name: 'رحلة الصيف',
        target: 6000,
        saved: 2000,
        monthly: 350,
        due: DateTime(now.year + 1, 7),
      ),
      MzGoal(
        id: 'g3',
        name: 'صندوق الطوارئ',
        target: 15000,
        saved: 4000,
        monthly: 900,
        due: DateTime(now.year + 1, 12),
      ),
    ];

List<MzBill> seedBills(DateTime now) => [
      MzBill(
        id: 'b1',
        name: 'كهرباء',
        amount: 780,
        due: DateTime(now.year, now.month, 12),
        icon: 'bolt',
      ),
      MzBill(
        id: 'b2',
        name: 'إنترنت البيت',
        amount: 350,
        due: DateTime(now.year, now.month, 18),
        icon: 'wifi',
      ),
      MzBill(
        id: 'b3',
        name: 'قسط الموبايل',
        amount: 1100,
        due: DateTime(now.year, now.month, 20),
        icon: 'phone',
      ),
      MzBill(
        id: 'b4',
        name: 'إيجار الشقة',
        amount: 3000,
        due: DateTime(now.year, now.month + 1, 1),
        icon: 'home',
      ),
    ];

/// Reads an amount the person typed. Accepts Arabic-Indic digits (٠-٩), the
/// Persian ones, spaces and thousands separators, so "١٥٬٠٠٠" and "15,000"
/// both work.
double mzAmount(String raw) {
  final buf = StringBuffer();
  for (final ch in raw.trim().split('')) {
    final c = ch.codeUnitAt(0);
    if (c >= 0x0660 && c <= 0x0669) {
      buf.write(c - 0x0660); // ٠-٩
    } else if (c >= 0x06F0 && c <= 0x06F9) {
      buf.write(c - 0x06F0); // ۰-۹
    } else if (c >= 0x30 && c <= 0x39) {
      buf.write(ch);
    } else if (ch == '.' || ch == '٫') {
      buf.write('.');
    }
  }
  final v = double.tryParse(buf.toString());
  return (v == null || v.isNaN || v.isInfinite) ? 0 : v;
}
