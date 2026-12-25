import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef DbRow = Map<String, dynamic>;

SupabaseClient get sb => Supabase.instance.client;

const bnDigits = '০১২৩৪৫৬৭৮৯';
String bn(Object? v) => (v ?? '').toString().replaceAllMapped(
    RegExp(r'[0-9]'), (m) => bnDigits[int.parse(m.group(0)!)]);
double numv(Object? v) =>
    v == null ? 0 : (v is num ? v.toDouble() : double.tryParse('$v') ?? 0);
int intv(Object? v) => numv(v).round();
String str(Object? v) => (v ?? '').toString();
String money(Object? v) {
  final n = numv(v).round().abs();
  var s = n.toString();
  // Indian grouping like web (en-IN)
  if (s.length > 3) {
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    s = '${parts.join(',')},$last3';
  }
  return '৳${numv(v) < 0 ? '-' : ''}${bn(s)}';
}

String sectionOf(Object? cls) => intv(cls) <= 5 ? 'primary' : 'high';
String sectionName(String s) =>
    s == 'primary' ? 'প্রাইমারি' : s == 'high' ? 'হাইস্কুল ও কলেজ' : 'যৌথ';
const monthsBn = [
  'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
  'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর'
];
const daysBn = ['শনি', 'রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র'];
const subjects = [
  'বাংলা', 'ইংরেজি', 'গণিত', 'উচ্চতর গণিত', 'পদার্থবিজ্ঞান', 'রসায়ন',
  'জীববিজ্ঞান', 'বিজ্ঞান', 'বাংলাদেশ ও বিশ্বপরিচয়', 'আইসিটি', 'ধর্ম'
];
String todayStr() {
  final d = DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

String monthKey([DateTime? d]) {
  d ??= DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}';
}

String monthLabel(String mk) {
  if (mk.length < 7) return bn(mk);
  final p = mk.split('-');
  final m = int.tryParse(p[1]) ?? 1;
  return '${monthsBn[(m - 1).clamp(0, 11)]} ${bn(p[0])}';
}

int monthsInclusive(String fromMk, String toMk) {
  if (fromMk.length < 7) return 0;
  final a = fromMk.split('-'), b = toMk.split('-');
  final v = (int.parse(b[0]) - int.parse(a[0])) * 12 +
      (int.parse(b[1]) - int.parse(a[1])) + 1;
  return v < 0 ? 0 : v;
}

String gradeOf(double pct) => pct >= 80
    ? 'A+'
    : pct >= 70
        ? 'A'
        : pct >= 60
            ? 'A-'
            : pct >= 50
                ? 'B'
                : pct >= 40
                    ? 'C'
                    : pct >= 33
                        ? 'D'
                        : 'F';
double gpaOf(double pct) => pct >= 80
    ? 5
    : pct >= 70
        ? 4
        : pct >= 60
            ? 3.5
            : pct >= 50
                ? 3
                : pct >= 40
                    ? 2
                    : pct >= 33
                        ? 1
                        : 0;
String ordinal(int n) {
  const suf = {
    1: 'ম', 2: 'য়', 3: 'য়', 4: 'র্থ', 5: 'ম',
    6: 'ষ্ঠ', 7: 'ম', 8: 'ম', 9: 'ম', 10: 'ম'
  };
  return '${bn(n)}${suf[n] ?? 'তম'}';
}

String fmtDate(Object? d) {
  if (d == null || '$d'.isEmpty) return '';
  final s = '$d';
  final dt = DateTime.tryParse(s.length <= 10 ? '${s}T00:00:00' : s);
  if (dt == null) return bn(s);
  return '${bn(dt.day)} ${monthsBn[dt.month - 1]} ${bn(dt.year)}';
}

String fmtDateTime(Object? d) {
  if (d == null || '$d'.isEmpty) return '';
  final dt = DateTime.tryParse('$d')?.toLocal();
  if (dt == null) return bn(d);
  final ap = dt.hour < 12
      ? 'সকাল'
      : dt.hour < 17
          ? 'দুপুর'
          : dt.hour < 20
              ? 'বিকাল'
              : 'রাত';
  var h = dt.hour % 12;
  if (h == 0) h = 12;
  return '${fmtDate(dt.toIso8601String())} · $ap ${bn(h)}:${bn(dt.minute.toString().padLeft(2, '0'))}';
}

String normSearch(Object? v) {
  var s = str(v).toLowerCase();
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(bnDigits[i], '$i');
  }
  return s.replaceAll(RegExp(r'[^a-z0-9\u0980-\u09FF]'), '');
}

String todayDayName() =>
    ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি'][DateTime.now().weekday % 7];

class DueInfo {
  final double admissionDue, expected, paid, due;
  final int months;
  DueInfo(this.admissionDue, this.months, this.expected, this.paid, this.due);
  double get monthlyDue {
    final rest = expected - admissionDue - (paid - admissionDue).clamp(0, double.infinity);
    return rest < 0 ? 0 : rest;
  }
}

class Store extends ChangeNotifier {
  DbRow? profile;
  String? role;
  Map<String, dynamic>? portal;
  bool loading = false;
  List<DbRow> batches = [], students = [], profiles = [], payments = [],
      expenses = [], exams = [], marks = [], routine = [], notices = [],
      smsLog = [], attendance = [], sheets = [], sheetDists = [], activityLog = [];
  Map<String, String> settings = {};

  bool get isAdmin => role == 'admin';
  bool get isTeacher => role == 'teacher';
  int get smsBalance => intv(settings['sms_balance']);
  List<DbRow> get activeStudents =>
      students.where((s) => s['status'] == 'active').toList();
  List<DbRow> get teachers => profiles.where((p) => p['role'] == 'teacher').toList();
  DbRow? batchById(Object? id) {
    for (final b in batches) {
      if (b['id'] == id) return b;
    }
    return null;
  }

  DbRow? studentById(Object? id) {
    for (final s in students) {
      if (s['id'] == id) return s;
    }
    return null;
  }

  Future<List<DbRow>> _q(String table, [String? order, bool asc = false]) async {
    final base = sb.from(table).select();
    final data = order != null
        ? await base.order(order, ascending: asc).limit(2000)
        : await base.limit(2000);
    return (data as List).map((e) => DbRow.from(e as Map)).toList();
  }

  Future<void> loadAll() async {
    final results = await Future.wait([
      _q('batches', 'class_level', true),
      _q('students', 'created_at', true),
      _q('profiles', 'created_at', true),
      _q('settings'),
      _q('fee_payments', 'created_at'),
      _q('expenses', 'date'),
      _q('exams', 'created_at'),
      _q('marks'),
      _q('routine', 'start_time', true),
      _q('notices', 'created_at'),
      _q('sms_log', 'created_at'),
      _q('attendance', 'date'),
    ]);
    batches = results[0];
    students = results[1];
    profiles = results[2];
    settings = {for (final r in results[3]) str(r['key']): str(r['value'])};
    payments = results[4];
    expenses = results[5];
    exams = results[6];
    marks = results[7];
    routine = results[8];
    notices = results[9];
    smsLog = results[10];
    attendance = results[11];
    Future<List<DbRow>> opt(String t, String o) async {
      try {
        return await _q(t, o);
      } catch (_) {
        return [];
      }
    }

    final extra = await Future.wait([
      opt('sheets', 'created_at'),
      opt('sheet_distributions', 'updated_at'),
      opt('activity_log', 'created_at'),
    ]);
    sheets = extra[0];
    sheetDists = extra[1];
    activityLog = extra[2];
    notifyListeners();
  }

  DueInfo studentDue(DbRow st) {
    final admissionDue = numv(st['total_fee']) > 0
        ? (numv(st['total_fee']) - numv(st['down_payment'])).clamp(0, double.infinity)
        : (numv(st['admission_fee']) - numv(st['first_payment']))
            .clamp(0, double.infinity);
    var from = str(st['fee_start_month']);
    if (from.isEmpty) {
      final ad = str(st['admission_date']);
      from = ad.length >= 7 ? ad.substring(0, 7) : monthKey();
    }
    final months = monthsInclusive(from, monthKey());
    final expected = admissionDue + months * numv(st['monthly_fee']);
    final paid = payments
        .where((p) => p['student_id'] == st['id'])
        .fold(0.0, (a, p) => a + numv(p['amount']));
    final due = (expected - paid).clamp(0, double.infinity);
    return DueInfo(admissionDue.toDouble(), months, expected, paid, due.toDouble());
  }

  Map<String, double> sectionAccounts(String sec) {
    bool inSec(DbRow s) => sec == 'all' || sectionOf(s['class_level']) == sec;
    final mk = monthKey();
    final pays = payments.where((p) => sec == 'all' || p['section'] == sec);
    double sum(Iterable<DbRow> it, String k) =>
        it.fold(0.0, (a, p) => a + numv(p[k]));
    final monthIncome =
        sum(pays.where((p) => str(p['created_at']).startsWith(mk)), 'amount');
    final totalIncome = sum(pays, 'amount');
    double expShare(DbRow e) => sec == 'all'
        ? numv(e['amount'])
        : e['section'] == sec
            ? numv(e['amount'])
            : e['section'] == 'joint'
                ? numv(e['amount']) / 2
                : 0;
    final monthExpense = expenses
        .where((e) => str(e['date']).startsWith(mk))
        .fold(0.0, (a, e) => a + expShare(e));
    final totalExpense = expenses.fold(0.0, (a, e) => a + expShare(e));
    final dues = activeStudents
        .where(inSec)
        .fold(0.0, (a, s) => a + studentDue(s).due);
    return {
      'monthIncome': monthIncome,
      'totalIncome': totalIncome,
      'monthExpense': monthExpense,
      'totalExpense': totalExpense,
      'balance': totalIncome - totalExpense,
      'dues': dues,
    };
  }

  Future<void> logActivity(String action, [String details = '']) async {
    if (profile == null) return;
    final row = {
      'actor_id': profile!['id'],
      'actor_name': str(profile!['name']),
      'actor_role': role ?? str(profile!['role']),
      'action': action,
      'details': details,
    };
    activityLog = [
      {...row, 'id': 'local-${DateTime.now().microsecondsSinceEpoch}',
       'created_at': DateTime.now().toIso8601String()},
      ...activityLog
    ];
    try {
      await sb.from('activity_log').insert(row);
    } catch (_) {/* log never blocks main work */}
  }

  int smsSentSince(String prefix) => smsLog
      .where((l) => str(l['created_at']).startsWith(prefix))
      .fold(0, (a, l) => a + intv(l['recipient_count']));
}

final store = Store();
