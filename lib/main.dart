import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ABC শিক্ষা পরিবার ইউনিট-৪ — ডেমো বিল্ড v0.1.0
// নমুনা ডেটা, ব্যাকএন্ড নেই। সব হিসাব-রেজাল্ট ডেটা থেকে হিসাব হয়।

const kGreen = Color(0xFF0B6B3A);
const kDarkGreen = Color(0xFF083D24);
const kRed = Color(0xFFE5392E);
const kBlue = Color(0xFF1E88E5);
const kAmber = Color(0xFFF2A007);
const kGrey = Color(0xFF71837A);
const kBg = Color(0xFFF7FAF8);
const kLine = Color(0xFFE4ECE7);

const subjects = ['বাংলা', 'ইংরেজি', 'গণিত', 'বিজ্ঞান', 'বাংলাদেশ ও বিশ্বপরিচয়', 'তথ্য ও যোগাযোগ প্রযুক্তি'];

String bn(Object v) {
  const en = '0123456789';
  const b = '০১২৩৪৫৬৭৮৯';
  return v.toString().split('').map((c) {
    final i = en.indexOf(c);
    return i >= 0 ? b[i] : c;
  }).join();
}

/// লাখ-ভিত্তিক গ্রুপিং: ১,৪৪,৭০০
String money(num v) {
  final neg = v < 0;
  var s = v.abs().round().toString();
  if (s.length > 3) {
    final last = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    s = '${parts.join(',')},$last';
  }
  return '${neg ? '-' : ''}৳${bn(s)}';
}

String ordinal(int n) {
  const map = {1: '১ম', 2: '২য়', 3: '৩য়', 4: '৪র্থ', 5: '৫ম', 6: '৬ষ্ঠ', 7: '৭ম', 8: '৮ম', 9: '৯ম', 10: '১০ম'};
  return map[n] ?? '${bn(n)}তম';
}

String sectionOf(int cls) => cls <= 5 ? 'প্রাইমারি' : 'হাইস্কুল';

class Student {
  Student({
    required this.id, required this.name, required this.cls, required this.batch,
    required this.roll, this.school = '', this.guardian = '', this.phone = '',
    this.monthlyFee = 1200, this.due = 0,
  });
  final String id, name, batch, roll, school, guardian, phone;
  final int cls, monthlyFee, due;
  String get section => sectionOf(cls);
}

class Batch {
  Batch(this.name, this.cls, this.time, this.students, this.admissionFee, this.monthlyFee, this.color);
  final String name, time;
  final int cls, students, admissionFee, monthlyFee;
  final Color color;
  String get section => sectionOf(cls);
}

class Teacher {
  Teacher(this.name, this.subject, this.classes, this.phone);
  final String name, subject, classes, phone;
}

class Expense {
  Expense(this.head, this.amount, this.section, this.date, {this.sample = false});
  final String head, section, date; // section: প্রাইমারি / হাইস্কুল / যৌথ
  final int amount;
  final bool sample;
}

class Notice {
  Notice(this.title, this.body, this.date);
  final String title, body, date;
}

class Store extends ChangeNotifier {
  // সামগ্রিক নমুনা হিসাব (ডেমো বোর্ড অনুযায়ী)
  static const totalStudents = 648;
  static const primaryStudents = 248;
  static const highStudents = 400;
  static const baseTodayPrimary = 6850, baseTodayHigh = 11600;
  static const baseIncomePrimary = 142800, baseIncomeHigh = 243400;
  static const baseExpensePrimary = 88500, baseExpenseHigh = 153000;
  static const baseDuePrimary = 31200, baseDueHigh = 65100;

  final students = <Student>[
    Student(id: '4012', name: 'নুসরাত জাহান', cls: 8, batch: 'Falcon', roll: '০১', school: 'BLSC', guardian: 'মোঃ নজরুল ইসলাম', phone: '017XX-XXXXXX'),
    Student(id: '4031', name: 'তানভীর হোসেন', cls: 8, batch: 'Falcon', roll: '০৩', school: 'BMSC', guardian: 'মোঃ আব্দুল করিম', phone: '017XX-XXXXXX'),
    Student(id: '4027', name: 'মোঃ আরিফুল ইসলাম', cls: 8, batch: 'Falcon', roll: '০৫', school: 'বগুড়া জিলা স্কুল', guardian: 'মোঃ রফিকুল ইসলাম', phone: '017XX-XXXXXX', due: 1200),
    Student(id: '4044', name: 'সাদিয়া আক্তার', cls: 8, batch: 'Falcon', roll: '০৮', school: 'BLSC', guardian: 'মোঃ শাহজাহান আলী', phone: '017XX-XXXXXX'),
    Student(id: '4050', name: 'রাকিব হাসান', cls: 8, batch: 'Falcon', roll: '১১', school: 'BMSC', guardian: 'মোঃ হাসান আলী', phone: '017XX-XXXXXX', due: 2400),
    Student(id: '4108', name: 'ফারহানা ইয়াসমিন', cls: 8, batch: 'Titan', roll: '০২', school: 'BLSC', guardian: 'মোঃ ফারুক হোসেন', phone: '017XX-XXXXXX'),
    Student(id: '4115', name: 'সাকিব আল হাসান', cls: 8, batch: 'Titan', roll: '০৪', school: 'BMSC', guardian: 'মোঃ আলমগীর হোসেন', phone: '017XX-XXXXXX'),
    Student(id: '4203', name: 'মেহেদী হাসান', cls: 8, batch: 'Nova', roll: '০৬', school: 'BMSC', guardian: 'মোঃ মিজানুর রহমান', phone: '017XX-XXXXXX'),
    Student(id: '4307', name: 'রুমানা পারভীন', cls: 8, batch: 'Elite', roll: '০৩', school: 'BLSC', guardian: 'মোঃ রুহুল আমিন', phone: '017XX-XXXXXX', due: 1200),
    Student(id: '3185', name: 'তাসনিম আক্তার', cls: 10, batch: 'Titan', roll: '০৯', school: 'BLSC', guardian: 'মোঃ তাজুল ইসলাম', phone: '017XX-XXXXXX'),
    Student(id: '5102', name: 'আয়ান রহমান', cls: 5, batch: 'Scholarship', roll: '০৪', school: 'BMSC', guardian: 'মোঃ আরিফুর রহমান', phone: '017XX-XXXXXX', monthlyFee: 900),
    Student(id: '3210', name: 'মারিয়া ইসলাম', cls: 3, batch: 'Turbo', roll: '০৭', school: 'Others', guardian: 'মোঃ মাহবুব আলম', phone: '017XX-XXXXXX', monthlyFee: 900, due: 900),
  ];

  final batches = <Batch>[
    Batch('Turbo', 6, 'শনি–বৃহঃ সকাল ৭টা', 86, 1000, 1000, kRed),
    Batch('Falcon', 8, 'শনি–বৃহঃ বিকাল ৪টা', 42, 1000, 1200, kBlue),
    Batch('Titan', 10, 'শনি–বৃহঃ সন্ধ্যা ৬টা', 94, 1500, 1500, kGreen),
    Batch('Nova', 9, 'শনি–বৃহঃ বিকাল ৫টা', 71, 1200, 1300, kAmber),
    Batch('Elite', 8, 'শনি–বৃহঃ সকাল ৮টা', 38, 1000, 1200, const Color(0xFF7B1FA2)),
    Batch('Scholarship', 5, 'শুক্র–শনি সকাল ৯টা', 55, 500, 900, const Color(0xFF00838F)),
  ];

  // শিক্ষক বিষয়ভিত্তিক, ব্যাচভিত্তিক নয়
  final teachers = <Teacher>[
    Teacher('মোঃ আলী আজম', 'গণিত', 'ক্লাস ৬–১০', '017XX-XXXXXX'),
    Teacher('ফাতেমা খাতুন', 'ইংরেজি', 'ক্লাস ৬–১২', '017XX-XXXXXX'),
    Teacher('মোঃ শরিফুল ইসলাম', 'বাংলা', 'ক্লাস ১–১০', '017XX-XXXXXX'),
    Teacher('নাজমুল হুদা', 'বিজ্ঞান', 'ক্লাস ৬–১০', '017XX-XXXXXX'),
    Teacher('রেহানা পারভীন', 'বাংলাদেশ ও বিশ্বপরিচয়', 'ক্লাস ৩–৮', '017XX-XXXXXX'),
  ];

  // মাসিক পরীক্ষা — বিষয়ভিত্তিক নম্বর (মোট ৬০০)
  final marks = <String, List<int>>{
    '4012': [90, 88, 92, 89, 86, 89], // ৫৩৪
    '4031': [87, 85, 90, 86, 84, 89], // ৫২১
    '4027': [84, 79, 89, 85, 82, 88], // ৫০৭
    '4044': [84, 80, 86, 82, 80, 86], // ৪৯৮
    '4050': [82, 78, 85, 80, 79, 87], // ৪৯১
    '4108': [91, 90, 94, 90, 88, 90], // ৫৪৩
    '4115': [88, 86, 91, 87, 85, 91], // ৫২৮
    '4203': [86, 83, 89, 85, 84, 88], // ৫১৫
    '4307': [85, 82, 88, 84, 83, 89], // ৫১১
  };

  final sampleExpenses = <Expense>[
    Expense('বাসা ভাড়া', 30000, 'যৌথ', '০১/১২/২০২৬', sample: true),
    Expense('বিদ্যুৎ বিল', 6400, 'যৌথ', '০৮/১২/২০২৬', sample: true),
    Expense('শিক্ষক বেতন', 95000, 'হাইস্কুল', '০৫/১২/২০২৬', sample: true),
    Expense('প্রচার ও লিফলেট', 8000, 'প্রাইমারি', '১০/১২/২০২৬', sample: true),
  ];
  final addedExpenses = <Expense>[];
  int collectedPrimary = 0, collectedHigh = 0;

  final notices = <Notice>[
    Notice('ইংরেজি ভার্সনে ভর্তি চলছে', 'নতুন শিক্ষাবর্ষে ইংরেজি ভার্সন ব্যাচে ভর্তি চলছে। আসন সীমিত।', '২০/১২/২০২৬'),
    Notice('বৃত্তি পরীক্ষা', 'ক্লাস ৫ ও ৮-এর বৃত্তি পরীক্ষা আগামী শুক্রবার সকাল ১০টায়।', '১৮/১২/২০২৬'),
    Notice('মাসিক ফি পরিশোধ', 'ডিসেম্বর মাসের ফি ২৮ তারিখের মধ্যে পরিশোধের অনুরোধ করা হলো।', '১৫/১২/২০২৬'),
  ];

  // হিসাব: যোগ করা খরচ সেকশন অনুযায়ী ভাগ হয়, যৌথ অর্ধেক-অর্ধেক
  double _addedExpense(String section) {
    var sum = 0.0;
    for (final e in addedExpenses) {
      if (e.section == section) sum += e.amount;
      if (e.section == 'যৌথ') sum += e.amount / 2;
    }
    return sum;
  }

  double expensePrimary() => baseExpensePrimary + _addedExpense('প্রাইমারি');
  double expenseHigh() => baseExpenseHigh + _addedExpense('হাইস্কুল');
  double incomePrimary() => (baseIncomePrimary + collectedPrimary).toDouble();
  double incomeHigh() => (baseIncomeHigh + collectedHigh).toDouble();
  double todayPrimary() => (baseTodayPrimary + collectedPrimary).toDouble();
  double todayHigh() => (baseTodayHigh + collectedHigh).toDouble();
  double duePrimary() => (baseDuePrimary - collectedPrimary).clamp(0, 1 << 30).toDouble();
  double dueHigh() => (baseDueHigh - collectedHigh).clamp(0, 1 << 30).toDouble();

  int totalOf(String id) => (marks[id] ?? []).fold(0, (a, b) => a + b);
  double avgOf(String id) => totalOf(id) / subjects.length;

  /// একই ক্লাসের সব ছাত্রের মধ্যে অবস্থান (নমুনা ডেটায় ক্লাস ৮-এর ১৬৮ জনের মধ্যে)
  List<Student> ranked(Iterable<Student> pool) {
    final list = pool.where((s) => marks.containsKey(s.id)).toList()
      ..sort((a, b) => totalOf(b.id).compareTo(totalOf(a.id)));
    return list;
  }

  int positionIn(Student s, Iterable<Student> pool) {
    final list = ranked(pool);
    var pos = 0, prevTotal = -1;
    for (var i = 0; i < list.length; i++) {
      if (totalOf(list[i].id) != prevTotal) {
        pos = i + 1;
        prevTotal = totalOf(list[i].id);
      }
      if (list[i].id == s.id) return pos;
    }
    return 0;
  }

  void addStudent(Student s) { students.insert(0, s); notifyListeners(); }
  void addBatch(Batch b) { batches.add(b); notifyListeners(); }
  void addTeacher(Teacher t) { teachers.add(t); notifyListeners(); }
  void addExpense(Expense e) { addedExpenses.insert(0, e); notifyListeners(); }
  void addNotice(Notice n) { notices.insert(0, n); notifyListeners(); }
  void collectFee(Student s, int amount) {
    if (s.section == 'প্রাইমারি') { collectedPrimary += amount; } else { collectedHigh += amount; }
    notifyListeners();
  }
  void saveMark(String studentId, int subjectIndex, int value) {
    marks.putIfAbsent(studentId, () => List.filled(subjects.length, 0));
    marks[studentId]![subjectIndex] = value;
    notifyListeners();
  }
}

final store = Store();
const demoStudentId = '4027'; // মোঃ আরিফুল ইসলাম
const class8TotalStudents = 168;

void main() => runApp(const AbcApp());

class AbcApp extends StatelessWidget {
  const AbcApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kGreen),
      scaffoldBackgroundColor: kBg,
    );
    return MaterialApp(
      title: 'ABC Unit-4',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.hindSiliguriTextTheme(base.textTheme),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: kDarkGreen, elevation: 0),
        cardTheme: CardTheme(
          color: Colors.white, elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: kLine)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDDE7E0))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDDE7E0))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kGreen, width: 2)),
        ),
      ),
      home: const RoleSelectPage(),
    );
  }
}

// ---------- সাধারণ উইজেট ----------
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 46});
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset('assets/logo.png', width: size, height: size, fit: BoxFit.cover),
      );
}

AppBar abcAppBar(String title, String sub, {List<Widget>? actions}) => AppBar(
      titleSpacing: 12,
      title: Row(children: [
        const Logo(size: 42),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: kDarkGreen)),
          Text(sub, style: const TextStyle(fontSize: 12, color: kGrey)),
        ])),
      ]),
      actions: actions,
    );

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.right});
  final String title;
  final String? right;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700))),
          if (right != null) Text(right!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kGreen)),
        ]),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.text, this.bg, this.fg, {super.key});
  final String text;
  final Color bg, fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
      );
}

void snack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: kDarkGreen));

InputDecoration fieldDec(String label, {String? hint, String? error}) =>
    InputDecoration(labelText: label, hintText: hint, errorText: error);

// ---------- ডেমো লগিন / ভূমিকা বাছাই ----------
class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});
  @override
  Widget build(BuildContext context) {
    final roles = <(String, String, IconData, Color)>[
      ('পরিচালক', 'সবকিছু দেখা ও পরিচালনা', Icons.admin_panel_settings, kGreen),
      ('শিক্ষক', 'বিষয়ভিত্তিক — নিজের বিষয়ের নম্বর', Icons.school, kBlue),
      ('হিসাবরক্ষক', 'ফি, বকেয়া, খরচ ও রিপোর্ট', Icons.account_balance_wallet, kAmber),
      ('ছাত্র', 'নিজের রেজাল্ট, গ্রাফ ও ফি', Icons.person, kRed),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const SizedBox(height: 18),
          const Center(child: Logo(size: 120)),
          const SizedBox(height: 14),
          const Text('ABC শিক্ষা পরিবার ইউনিট-৪', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kDarkGreen)),
          const Text('স্বপ্ন থেকে শ্রেষ্ঠত্বের পথে…', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: kGrey)),
          const Text('স্নিগ্ধা আবাসিক এলাকা, উপশহর, বগুড়া • Hotline: 01710 696069',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: kGrey)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF8E6), borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3DFAE))),
            child: const Text('ডেমো বিল্ড v0.1.0 — নমুনা ডেটা দিয়ে চেক করার জন্য। পাসওয়ার্ড লাগবে না, ভূমিকা বেছে ঢুকুন।',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Color(0xFF7A5A00))),
          ),
          const SectionTitle('ডেমো লগিন — ভূমিকা বাছুন'),
          for (final r in roles)
            Card(
              margin: const EdgeInsets.only(bottom: 11),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(backgroundColor: r.$4, child: Icon(r.$3, color: Colors.white)),
                title: Text(r.$1, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                subtitle: Text(r.$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShellPage(role: r.$1))),
              ),
            ),
        ]),
      ),
    );
  }
}

// ---------- শেল (ভূমিকা অনুযায়ী নিচের মেনু) ----------
class ShellPage extends StatefulWidget {
  const ShellPage({super.key, required this.role});
  final String role;
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _index = 0;

  List<(String, IconData, Widget)> get _tabs {
    switch (widget.role) {
      case 'শিক্ষক':
        return [
          ('হোম', Icons.home, const TeacherHomePage()),
          ('নম্বর ইনপুট', Icons.edit_note, const MarksPage(teacherSubject: 'গণিত')),
          ('হাজিরা', Icons.fact_check, const AttendancePage()),
          ('নোটিশ', Icons.campaign, const NoticesPage()),
        ];
      case 'হিসাবরক্ষক':
        return [
          ('হিসাব', Icons.account_balance_wallet, const AccountsPage()),
          ('ছাত্র', Icons.groups, const StudentsPage()),
          ('ফি আদায়', Icons.payments, const FeeCollectPage()),
          ('নোটিশ', Icons.campaign, const NoticesPage()),
        ];
      case 'ছাত্র':
        return [
          ('আমার রেজাল্ট', Icons.bar_chart, const StudentResultPage()),
          ('হোম', Icons.home, const StudentHomePage()),
          ('নোটিশ', Icons.campaign, const NoticesPage()),
        ];
      default: // পরিচালক
        return [
          ('হোম', Icons.home, const DashboardPage()),
          ('ছাত্র', Icons.groups, const StudentsPage()),
          ('হিসাব', Icons.account_balance_wallet, const AccountsPage()),
          ('আরো', Icons.grid_view, const MorePage()),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    return Scaffold(
      body: IndexedStack(index: _index, children: [for (final t in tabs) t.$3]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [for (final t in tabs) NavigationDestination(icon: Icon(t.$2), label: t.$1)],
      ),
    );
  }
}

void openPage(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));

// ---------- পরিচালক ড্যাশবোর্ড ----------
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('ABC শিক্ষা পরিবার', 'ইউনিট-৪ • পরিচালক প্যানেল', actions: [
        IconButton(icon: const Icon(Icons.notifications_none), onPressed: () => openPage(context, const NoticesPage())),
        IconButton(icon: const Icon(Icons.swap_horiz), tooltip: 'ভূমিকা বদল', onPressed: () => Navigator.pop(context)),
      ]),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final today = store.todayPrimary() + store.todayHigh();
          final income = store.incomePrimary() + store.incomeHigh();
          final expense = store.expensePrimary() + store.expenseHigh();
          final dues = store.duePrimary() + store.dueHigh();
          return ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [kGreen, Color(0xFF0A4D2C)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('আজকের আদায়', style: TextStyle(color: Color(0xFFD2EBDC), fontSize: 13)),
                Text(money(today), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                Text('এ মাসে আয় ${money(income)} • খরচ ${money(expense)} • হাতে ${money(income - expense)}',
                    style: const TextStyle(color: Color(0xFFDCF0E4), fontSize: 13)),
                const SizedBox(height: 6),
                Text('প্রাইমারি আজ ${money(store.todayPrimary())} • হাইস্কুল আজ ${money(store.todayHigh())}',
                    style: const TextStyle(color: Color(0xFFBFE3CF), fontSize: 12.5)),
              ]),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 11, crossAxisSpacing: 11, childAspectRatio: 2.1,
              children: [
                _stat('মোট ছাত্র', '${bn(Store.totalStudents)} জন', '৮ ব্যাচ', kGreen),
                _stat('আজ উপস্থিত', '${bn(92)}%', 'অনুপস্থিত ${bn(52)}', kRed),
                _stat('মোট বকেয়া', money(dues), '${bn(118)} জন', const Color(0xFFD98A00)),
                _stat('নতুন ভর্তি (এ মাস)', '${bn(47)} জন', 'আবেদন ${bn(12)}টি', kGreen),
              ],
            ),
            const SectionTitle('দ্রুত কাজ'),
            Row(children: [
              _quick(context, Icons.person_add, 'ভর্তি', kRed, const AdmissionPage()),
              _quick(context, Icons.fact_check, 'হাজিরা', kBlue, const AttendancePage()),
              _quick(context, Icons.payments, 'ফি আদায়', kGreen, const FeeCollectPage()),
              _quick(context, Icons.bar_chart, 'রেজাল্ট', kAmber, const ResultSheetPage()),
            ]),
            const SectionTitle('আজ অনুপস্থিত', right: 'SMS পাঠান'),
            _personCard('আ', 'মোঃ আরিফুল ইসলাম', 'ক্লাস ৮ • Falcon • ID 4027',
                const Pill('অনুপস্থিত', Color(0xFFFDECEA), Color(0xFFC62828))),
            _personCard('তা', 'তাসনিম আক্তার', 'ক্লাস ১০ • Titan • ID 3185',
                const Pill('অনুপস্থিত', Color(0xFFFDECEA), Color(0xFFC62828))),
            const SectionTitle('বকেয়া সতর্কতা', right: 'তালিকা'),
            _personCard('রা', 'রাকিব হাসান', 'ক্লাস ৮ • Falcon • ২ মাস বকেয়া',
                Pill(money(2400), const Color(0xFFFFF3E0), const Color(0xFFB26A00))),
            const SizedBox(height: 8),
          ]);
        },
      ),
    );
  }

  Widget _stat(String label, String value, String note, Color noteColor) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label, style: const TextStyle(fontSize: 12.5, color: kGrey)),
            Row(children: [
              Expanded(child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
              Text(note, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: noteColor)),
            ]),
          ]),
        ),
      );

  Widget _quick(BuildContext context, IconData icon, String label, Color color, Widget page) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => openPage(context, page),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                    child: Icon(icon, color: Colors.white, size: 21),
                  ),
                  const SizedBox(height: 6),
                  Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget _personCard(String initial, String name, String sub, Widget pill) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: CircleAvatar(backgroundColor: const Color(0xFFE8F3EC),
              child: Text(initial, style: const TextStyle(color: kGreen, fontWeight: FontWeight.w800))),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          subtitle: Text(sub, style: const TextStyle(fontSize: 12.5)),
          trailing: pill,
        ),
      );
}

// ---------- আরো (পরিচালক মেনু) ----------
class MorePage extends StatelessWidget {
  const MorePage({super.key});
  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String, Widget)>[
      (Icons.person_add, 'নতুন ভর্তি', 'স্ক্রল ফর্ম, ম্যানুয়াল ID', const AdmissionPage()),
      (Icons.groups, 'ছাত্র তালিকা', 'খোঁজা ও প্রোফাইল', const StudentsPage()),
      (Icons.view_module, 'ব্যাচ ব্যবস্থাপনা', 'নতুন ব্যাচ যোগ করুন', const BatchesPage()),
      (Icons.school, 'শিক্ষক (বিষয়ভিত্তিক)', 'বিষয় ও ক্লাস অনুযায়ী', const TeachersPage()),
      (Icons.fact_check, 'হাজিরা', 'ব্যাচভিত্তিক উপস্থিতি', const AttendancePage()),
      (Icons.edit_note, 'পরীক্ষা ও নম্বর ইনপুট', 'বিষয়ভিত্তিক বড় ঘর', const MarksPage()),
      (Icons.leaderboard, 'রেজাল্ট শীট', 'ব্যাচ ও সম্পূর্ণ ক্লাস', const ResultSheetPage()),
      (Icons.account_balance_wallet, 'হিসাব', 'প্রাইমারি / হাইস্কুল আলাদা', const AccountsPage()),
      (Icons.campaign, 'নোটিশ', 'নোটিশ যোগ ও দেখা', const NoticesPage()),
    ];
    return Scaffold(
      appBar: abcAppBar('সব সেবা', 'ABC শিক্ষা পরিবার ইউনিট-৪'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final it in items)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFFE8F3EC), child: Icon(it.$1, color: kGreen)),
              title: Text(it.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(it.$3),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openPage(context, it.$4),
            ),
          ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.swap_horiz),
          label: const Text('ভূমিকা বদল (ডেমো লগিন)'),
        ),
      ]),
    );
  }
}

// ---------- ভর্তি ফর্ম (স্ক্রল, বড় ঘর, ৩ ধাপ) ----------
class AdmissionPage extends StatefulWidget {
  const AdmissionPage({super.key});
  @override
  State<AdmissionPage> createState() => _AdmissionPageState();
}

class _AdmissionPageState extends State<AdmissionPage> {
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _roll = TextEditingController();
  final _schoolOther = TextEditingController();
  final _dob = TextEditingController();
  final _religion = TextEditingController(text: 'ইসলাম');
  final _blood = TextEditingController();
  final _whatsapp = TextEditingController();
  final _address = TextEditingController();
  final _guardian = TextEditingController();
  final _fatherMob = TextEditingController();
  final _motherMob = TextEditingController();
  final _refer = TextEditingController();
  final _admissionFee = TextEditingController(text: '1000');
  final _monthlyFee = TextEditingController(text: '1200');
  final _admissionDate = TextEditingController(text: '২৩/১২/২০২৬');
  final _course = TextEditingController(text: '2200');
  final _firstPayment = TextEditingController(text: '1500');
  final _totalFee = TextEditingController(text: '2200');
  final _downPayment = TextEditingController(text: '1500');

  String _batch = 'Falcon';
  int _cls = 8;
  String _school = 'BMSC';
  String _gender = 'M';
  bool _gift = false;
  bool _consent = false;
  int _step = 0;

  int _num(TextEditingController c) => int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  bool get _duplicateId => _id.text.trim().isNotEmpty && store.students.any((s) => s.id == _id.text.trim());

  @override
  void dispose() {
    for (final c in [_name, _id, _roll, _schoolOther, _dob, _religion, _blood, _whatsapp, _address,
      _guardian, _fatherMob, _motherMob, _refer, _admissionFee, _monthlyFee, _admissionDate,
      _course, _firstPayment, _totalFee, _downPayment]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(TextEditingController c, String label, {TextInputType? keyboard, String? hint, bool highlight = false, String? error}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        style: TextStyle(fontSize: 16, fontWeight: highlight ? FontWeight.w800 : FontWeight.w400,
            color: highlight ? kGreen : Colors.black87),
        decoration: fieldDec(label, hint: hint, error: error).copyWith(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          fillColor: highlight ? const Color(0xFFF0F8F3) : Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: highlight ? kGreen : const Color(0xFFDDE7E0), width: highlight ? 2 : 1),
          ),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _chips(List<String> options, String selected, ValueChanged<String> onPick) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(spacing: 8, children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o, style: const TextStyle(fontSize: 15)),
            selected: o == selected,
            selectedColor: kGreen,
            labelStyle: TextStyle(color: o == selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w700),
            onSelected: (_) => setState(() => onPick(o)),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseDue = _num(_course) - _num(_firstPayment);
    final totalDue = _num(_totalFee) - _num(_downPayment);
    return Scaffold(
      appBar: abcAppBar('ছাত্র ভর্তি ফর্ম', 'STUDENT ADMISSION FORM'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                child: InkWell(
                  onTap: () => setState(() => _step = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _step == i ? kGreen : const Color(0xFFE7EFEA),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(['১. ছাত্রের তথ্য', '২. অভিভাবক', '৩. পেমেন্ট'][i],
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700,
                            color: _step == i ? Colors.white : kGrey)),
                  ),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 18),
        if (_step == 0) ...[
          Row(children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: DropdownButtonFormField<String>(
                  value: _batch,
                  decoration: fieldDec('Batch'),
                  items: [for (final b in store.batches) DropdownMenuItem(value: b.name, child: Text(b.name))],
                  onChanged: (v) => setState(() => _batch = v ?? _batch),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _field(_roll, 'Roll', keyboard: TextInputType.number)),
          ]),
          const Text('Class (১–১২)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF44554C))),
          const SizedBox(height: 8),
          Wrap(spacing: 7, runSpacing: 7, children: [
            for (var c = 1; c <= 12; c++)
              InkWell(
                onTap: () => setState(() => _cls = c),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: _cls == c ? kGreen : const Color(0xFFE7EFEA),
                  child: Text(bn(c), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: _cls == c ? Colors.white : const Color(0xFF44554C))),
                ),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 14),
            child: Text('ক্লাস ${bn(_cls)} — ${sectionOf(_cls)} সেকশন',
                style: const TextStyle(fontSize: 12.5, color: kGrey)),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _field(_id, 'St. ID (ম্যানুয়ালি লিখুন)', keyboard: TextInputType.number,
                highlight: true, error: _duplicateId ? 'এই ID আগে আছে!' : null, hint: 'অফিসের খাতার আইডি')),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: InkWell(
                  onTap: () => snack(context, 'ডেমোতে ছবি যোগ করা যাবে না, ফাইনালে হবে'),
                  child: Container(
                    height: 58,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFDDE7E0))),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.add_a_photo_outlined, color: kGrey, size: 20),
                      SizedBox(width: 6),
                      Text('ছবি যোগ করুন', style: TextStyle(color: kGrey)),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
          _field(_name, 'Name (Bangla)', hint: 'ছাত্রের নাম বাংলায়'),
          const Text('School', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF44554C))),
          const SizedBox(height: 8),
          _chips(['BMSC', 'BLSC', 'Others'], _school, (v) => _school = v),
          if (_school == 'Others') _field(_schoolOther, 'স্কুলের নাম লিখুন', hint: 'যেমন: বগুড়া জিলা স্কুল'),
          Row(children: [
            Expanded(child: _field(_dob, 'Date of Birth', hint: 'DD/MM/YYYY')),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Gender', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF44554C))),
              const SizedBox(height: 8),
              _chips(['M', 'F'], _gender, (v) => _gender = v),
            ])),
          ]),
          Row(children: [
            Expanded(child: _field(_religion, 'Religion')),
            const SizedBox(width: 12),
            Expanded(child: _field(_blood, 'Blood Group', hint: 'যেমন: B+')),
          ]),
          _field(_whatsapp, "What's app No.", keyboard: TextInputType.phone),
          _field(_address, 'Present Address', hint: 'বাসা/গ্রাম, এলাকা, বগুড়া'),
        ],
        if (_step == 1) ...[
          const SectionTitle('Guardian Information'),
          _field(_guardian, 'Guardian Name'),
          _field(_fatherMob, "Father's Mob.", keyboard: TextInputType.phone),
          _field(_motherMob, "Mother's Mob.", keyboard: TextInputType.phone),
          _field(_refer, 'Refer By', hint: 'কার মাধ্যমে এসেছে'),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF8E6), borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3DFAE))),
            child: const Text('বাবা বা মা — অন্তত একজনের নম্বর দিতে হবে। SMS ওই নম্বরেই যাবে।',
                style: TextStyle(fontSize: 13, color: Color(0xFF7A5A00))),
          ),
        ],
        if (_step == 2) ...[
          const SectionTitle('Payment Information'),
          Row(children: [
            Expanded(child: _field(_admissionFee, 'Admission Fee', keyboard: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: _field(_monthlyFee, 'Monthly Tuition Fee', keyboard: TextInputType.number)),
          ]),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _gift,
            onChanged: (v) => setState(() => _gift = v ?? false),
            title: const Text('Gift দেওয়া হয়েছে'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          _field(_admissionDate, 'Admission Date'),
          Row(children: [
            Expanded(child: _field(_course, 'Course (tk)', keyboard: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: _field(_firstPayment, '1st Payment', keyboard: TextInputType.number)),
          ]),
          _dueBox('Due (Course)', courseDue),
          Row(children: [
            Expanded(child: _field(_totalFee, 'Total fee', keyboard: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: _field(_downPayment, 'Down payment', keyboard: TextInputType.number)),
          ]),
          _dueBox('Due (Total)', totalDue),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kLine)),
            child: const Text(
              'শর্তাবলী\n'
              '• নোট ফি ও মাসিক ফি জমা দেওয়ার পর অফেরতযোগ্য।\n'
              '• নির্ধারিত সময়ের মধ্যে মাসিক ফি পরিশোধ করতে হবে।\n'
              '• একাধিক মাসের বেতন বকেয়া থাকলে কোচিং-এর সকল সুবিধা স্থগিত করা হবে।\n'
              '• ভর্তির পর যেকোনো কারণে অনুপস্থিত থাকলেও প্রতি মাসের নির্ধারিত বেতন পরিশোধ করতে হবে।\n'
              '• প্রতিষ্ঠানের নিয়ম-কানুন মেনে চলতে হবে এবং শৃঙ্খলা বজায় রাখতে হবে।\n'
              'বেতন অগ্রিম পরিশোধ করতে হয়।',
              style: TextStyle(fontSize: 13, height: 1.6, color: Color(0xFF44554C)),
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _consent,
            onChanged: (v) => setState(() => _consent = v ?? false),
            title: const Text('আমি সত্য তথ্য প্রদান করেছি ও শর্তে সম্মত', style: TextStyle(fontWeight: FontWeight.w700)),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
        const SizedBox(height: 10),
        Row(children: [
          if (_step > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _step--),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                child: const Text('আগের ধাপ'),
              ),
            ),
          if (_step > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: _step < 2 ? () => setState(() => _step++) : _submit,
              style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
              child: Text(_step < 2 ? 'পরের ধাপ' : 'ভর্তি সম্পন্ন করুন',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _dueBox(String label, int due) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(color: const Color(0xFFF0F8F3), borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kGreen, width: 1.5)),
          child: Row(children: [
            Text(label, style: const TextStyle(color: kGrey, fontSize: 13)),
            const Spacer(),
            Text(money(due), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kGreen)),
          ]),
        ),
      );

  void _submit() {
    if (_name.text.trim().isEmpty) { snack(context, 'ছাত্রের নাম লিখুন'); setState(() => _step = 0); return; }
    if (_id.text.trim().isEmpty) { snack(context, 'St. ID ম্যানুয়ালি লিখুন'); setState(() => _step = 0); return; }
    if (_duplicateId) { snack(context, 'এই ID আগে আছে, অন্য ID দিন'); setState(() => _step = 0); return; }
    if (_fatherMob.text.trim().isEmpty && _motherMob.text.trim().isEmpty) {
      snack(context, 'বাবা বা মায়ের নম্বর অন্তত একটা দিন'); setState(() => _step = 1); return;
    }
    if (!_consent) { snack(context, 'শর্তে সম্মতির টিক দিন'); return; }
    final s = Student(
      id: _id.text.trim(), name: _name.text.trim(), cls: _cls, batch: _batch,
      roll: _roll.text.trim().isEmpty ? '—' : bn(_roll.text.trim()),
      school: _school == 'Others' ? _schoolOther.text.trim() : _school,
      guardian: _guardian.text.trim(),
      phone: _fatherMob.text.trim().isNotEmpty ? _fatherMob.text.trim() : _motherMob.text.trim(),
      monthlyFee: _num(_monthlyFee),
      due: _num(_totalFee) - _num(_downPayment),
    );
    store.addStudent(s);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: kGreen, size: 48),
        title: const Text('ভর্তি সম্পন্ন হয়েছে'),
        content: Text('${s.name}\nID ${s.id} • ক্লাস ${bn(s.cls)} • ${s.batch} ব্যাচ\n${s.section} সেকশন • বকেয়া ${money(s.due)}'),
        actions: [
          FilledButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            style: FilledButton.styleFrom(backgroundColor: kGreen),
            child: const Text('ঠিক আছে'),
          ),
        ],
      ),
    );
  }
}

// ---------- ছাত্র তালিকা ও প্রোফাইল ----------
class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});
  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  String _query = '';
  String _section = 'সব';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('ছাত্র তালিকা', 'মোট ${bn(Store.totalStudents)} জন (নমুনা তালিকা দেখানো হচ্ছে)'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGreen, foregroundColor: Colors.white,
        onPressed: () => openPage(context, const AdmissionPage()),
        icon: const Icon(Icons.person_add), label: const Text('ভর্তি'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final list = store.students.where((s) {
            final q = _query.trim();
            final matchQ = q.isEmpty || s.name.contains(q) || s.id.contains(q) || s.batch.toLowerCase().contains(q.toLowerCase());
            final matchS = _section == 'সব' || s.section == _section;
            return matchQ && matchS;
          }).toList();
          return ListView(padding: const EdgeInsets.all(16), children: [
            TextField(
              decoration: fieldDec('খুঁজুন', hint: 'নাম, ID বা ব্যাচ').copyWith(prefixIcon: const Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              for (final s in ['সব', 'প্রাইমারি', 'হাইস্কুল'])
                ChoiceChip(
                  label: Text(s == 'সব' ? 'সব সেকশন' : '$s সেকশন'),
                  selected: _section == s, selectedColor: kGreen,
                  labelStyle: TextStyle(color: _section == s ? Colors.white : Colors.black87, fontWeight: FontWeight.w700),
                  onSelected: (_) => setState(() => _section = s),
                ),
            ]),
            const SizedBox(height: 14),
            if (list.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('কোনো ছাত্র পাওয়া যায়নি', textAlign: TextAlign.center)),
            for (final s in list)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: const Color(0xFFE8F3EC),
                      child: Text(s.name.substring(0, 1), style: const TextStyle(color: kGreen, fontWeight: FontWeight.w800))),
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('ID ${s.id} • ক্লাস ${bn(s.cls)} • ${s.batch} • ${s.section} সেকশন'),
                  trailing: s.due > 0
                      ? Pill('বকেয়া ${money(s.due)}', const Color(0xFFFFF3E0), const Color(0xFFB26A00))
                      : const Pill('পরিশোধিত', Color(0xFFE6F4EC), kGreen),
                  onTap: () => openPage(context, StudentProfilePage(student: s)),
                ),
              ),
            const SizedBox(height: 70),
          ]);
        },
      ),
    );
  }
}

class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key, required this.student});
  final Student student;
  @override
  Widget build(BuildContext context) {
    final s = student;
    final rows = <(String, String)>[
      ('St. ID', s.id), ('ক্লাস', '${bn(s.cls)} (${s.section} সেকশন)'), ('ব্যাচ', s.batch), ('রোল', s.roll),
      ('স্কুল', s.school.isEmpty ? '—' : s.school), ('অভিভাবক', s.guardian.isEmpty ? '—' : s.guardian),
      ('মোবাইল', s.phone.isEmpty ? '—' : s.phone), ('মাসিক বেতন', money(s.monthlyFee)), ('বকেয়া', money(s.due)),
    ];
    return Scaffold(
      appBar: abcAppBar(s.name, 'ID ${s.id} • ক্লাস ${bn(s.cls)} • ${s.batch}'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const CircleAvatar(radius: 34, backgroundColor: Color(0xFFE8F3EC),
                child: Icon(Icons.person, size: 36, color: kGreen)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              Text('${s.section} সেকশন • ${s.batch} ব্যাচ', style: const TextStyle(color: kGrey)),
            ])),
          ]),
        )),
        const SizedBox(height: 12),
        Card(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(children: [
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(children: [
                  SizedBox(width: 130, child: Text(r.$1, style: const TextStyle(color: kGrey, fontSize: 13.5))),
                  Expanded(child: Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                ]),
              ),
          ]),
        )),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => openPage(context, const FeeCollectPage()),
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 14)),
          icon: const Icon(Icons.payments), label: const Text('ফি আদায় করুন'),
        ),
      ]),
    );
  }
}

// ---------- ব্যাচ ব্যবস্থাপনা (অ্যাডমিন ব্যাচ যোগ) ----------
class BatchesPage extends StatelessWidget {
  const BatchesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('ব্যাচ ব্যবস্থাপনা', 'অ্যাডমিন • ব্যাচ যোগ করা যাবে'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGreen, foregroundColor: Colors.white,
        onPressed: () => openPage(context, const AddBatchPage()),
        icon: const Icon(Icons.add), label: const Text('নতুন ব্যাচ'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
          FilledButton.icon(
            onPressed: () => openPage(context, const AddBatchPage()),
            style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
            icon: const Icon(Icons.add), label: const Text('নতুন ব্যাচ যোগ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          const SectionTitle('চলমান ব্যাচ'),
          for (final b in store.batches)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                leading: Container(
                  width: 54, height: 54, alignment: Alignment.center,
                  decoration: BoxDecoration(color: b.color, borderRadius: BorderRadius.circular(14)),
                  child: Text(b.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                ),
                title: Text('${b.name} — ক্লাস ${bn(b.cls)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                subtitle: Text('${b.time} • ${bn(b.students)} জন ছাত্র\n${b.section} সেকশন • ভর্তি ফি ${money(b.admissionFee)} • মাসিক ${money(b.monthlyFee)}'),
                isThreeLine: true,
                trailing: const Pill('চলমান', Color(0xFFE6F4EC), kGreen),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF8E6), borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3DFAE))),
            child: const Text('শিক্ষক ব্যাচভিত্তিক নয়, বিষয়ভিত্তিক — তাই ব্যাচে শিক্ষক বসানো হয় না। শিক্ষক পেজে বিষয় ও ক্লাস দেখুন।',
                style: TextStyle(fontSize: 13, color: Color(0xFF7A5A00))),
          ),
          const SizedBox(height: 70),
        ]),
      ),
    );
  }
}

class AddBatchPage extends StatefulWidget {
  const AddBatchPage({super.key});
  @override
  State<AddBatchPage> createState() => _AddBatchPageState();
}

class _AddBatchPageState extends State<AddBatchPage> {
  final _name = TextEditingController();
  final _time = TextEditingController();
  final _admissionFee = TextEditingController();
  final _monthlyFee = TextEditingController();
  int _cls = 8;
  int _num(TextEditingController c) => int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('নতুন ব্যাচ যোগ করুন', 'অ্যাডমিন'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _name, decoration: fieldDec('ব্যাচের নাম', hint: 'যেমন: Falcon')),
        const SizedBox(height: 14),
        const Text('ক্লাস (১–১২)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF44554C))),
        const SizedBox(height: 8),
        Wrap(spacing: 7, runSpacing: 7, children: [
          for (var c = 1; c <= 12; c++)
            InkWell(
              onTap: () => setState(() => _cls = c),
              child: CircleAvatar(radius: 19, backgroundColor: _cls == c ? kGreen : const Color(0xFFE7EFEA),
                  child: Text(bn(c), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: _cls == c ? Colors.white : const Color(0xFF44554C)))),
            ),
        ]),
        Padding(padding: const EdgeInsets.only(top: 8, bottom: 14),
            child: Text('ক্লাস ${bn(_cls)} — ${sectionOf(_cls)} সেকশনে হিসাব যাবে',
                style: const TextStyle(fontSize: 12.5, color: kGrey))),
        TextField(controller: _time, decoration: fieldDec('সময় ও দিন', hint: 'যেমন: শনি–বৃহঃ, বিকাল ৪টা')),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: TextField(controller: _admissionFee, keyboardType: TextInputType.number,
              decoration: fieldDec('ভর্তি ফি (টাকা)'))),
          const SizedBox(width: 12),
          Expanded(child: TextField(controller: _monthlyFee, keyboardType: TextInputType.number,
              decoration: fieldDec('মাসিক বেতন (টাকা)'))),
        ]),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (_name.text.trim().isEmpty) { snack(context, 'ব্যাচের নাম লিখুন'); return; }
            store.addBatch(Batch(_name.text.trim(), _cls,
                _time.text.trim().isEmpty ? 'সময় ঠিক করা হয়নি' : _time.text.trim(),
                0, _num(_admissionFee), _num(_monthlyFee), kBlue));
            snack(context, '${_name.text.trim()} ব্যাচ যোগ হয়েছে');
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
          child: const Text('ব্যাচ যোগ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

// ---------- শিক্ষক: বিষয়ভিত্তিক ----------
class TeachersPage extends StatelessWidget {
  const TeachersPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('শিক্ষক', 'বিষয়ভিত্তিক — ব্যাচভিত্তিক নয়'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGreen, foregroundColor: Colors.white,
        onPressed: () => openPage(context, const AddTeacherPage()),
        icon: const Icon(Icons.add), label: const Text('শিক্ষক যোগ'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
          for (final t in store.teachers)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: const Color(0xFFE3F0FC),
                    child: Text(t.name.substring(0, 1), style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.w800))),
                title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${t.subject} • ${t.classes}'),
                trailing: Pill(t.subject, const Color(0xFFE3F0FC), const Color(0xFF1565C0)),
              ),
            ),
          const SizedBox(height: 70),
        ]),
      ),
    );
  }
}

class AddTeacherPage extends StatefulWidget {
  const AddTeacherPage({super.key});
  @override
  State<AddTeacherPage> createState() => _AddTeacherPageState();
}

class _AddTeacherPageState extends State<AddTeacherPage> {
  final _name = TextEditingController();
  final _classes = TextEditingController();
  final _phone = TextEditingController();
  String _subject = 'গণিত';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('শিক্ষক যোগ করুন', 'বিষয় ও ক্লাস অনুযায়ী'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _name, decoration: fieldDec('শিক্ষকের নাম')),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _subject,
          decoration: fieldDec('বিষয়'),
          items: [for (final s in [...subjects, 'অন্যান্য']) DropdownMenuItem(value: s, child: Text(s))],
          onChanged: (v) => setState(() => _subject = v ?? _subject),
        ),
        const SizedBox(height: 14),
        TextField(controller: _classes, decoration: fieldDec('কোন কোন ক্লাসে পড়ান', hint: 'যেমন: ক্লাস ৬–১০')),
        const SizedBox(height: 14),
        TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: fieldDec('মোবাইল নম্বর')),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (_name.text.trim().isEmpty) { snack(context, 'শিক্ষকের নাম লিখুন'); return; }
            store.addTeacher(Teacher(_name.text.trim(), _subject,
                _classes.text.trim().isEmpty ? 'ক্লাস ঠিক করা হয়নি' : _classes.text.trim(), _phone.text.trim()));
            snack(context, 'শিক্ষক যোগ হয়েছে');
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
          child: const Text('যোগ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

// ---------- শিক্ষক হোম ----------
class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('শিক্ষক প্যানেল', 'মোঃ আলী আজম • গণিত', actions: [
        IconButton(icon: const Icon(Icons.swap_horiz), tooltip: 'ভূমিকা বদল', onPressed: () => Navigator.pop(context)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [kBlue, Color(0xFF1565C0)]),
              borderRadius: BorderRadius.circular(20)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('আমার বিষয়', style: TextStyle(color: Color(0xFFD6EAFB), fontSize: 13)),
            Text('গণিত', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
            Text('ক্লাস ৬–১০ • শুধু গণিতের নম্বর ইনপুট করা যাবে', style: TextStyle(color: Color(0xFFD6EAFB), fontSize: 13)),
          ]),
        ),
        const SectionTitle('আজকের রুটিন'),
        for (final r in [('বিকাল ৪টা', 'ক্লাস ৮ — Falcon ও Elite ব্যাচ'), ('বিকাল ৫টা', 'ক্লাস ৯ — Nova ব্যাচ'), ('সন্ধ্যা ৬টা', 'ক্লাস ১০ — Titan ব্যাচ')])
          Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
            leading: const Icon(Icons.schedule, color: kBlue),
            title: Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${r.$1} • গণিত'),
          )),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => openPage(context, const MarksPage(teacherSubject: 'গণিত')),
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
          icon: const Icon(Icons.edit_note), label: const Text('গণিতের নম্বর ইনপুট করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

// ---------- হাজিরা ----------
class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});
  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String _batch = 'Falcon';
  final _status = <String, String>{}; // উপস্থিত / অনুপস্থিত / দেরি
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final list = store.students.where((s) => s.batch == _batch).toList();
    final absent = list.where((s) => (_status[s.id] ?? 'উপস্থিত') == 'অনুপস্থিত').toList();
    final present = list.length - absent.length;
    return Scaffold(
      appBar: abcAppBar('হাজিরা', 'আজ • ইন্টারনেট না থাকলেও চলবে, পরে সিঙ্ক হবে'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: _batch,
          decoration: fieldDec('ব্যাচ বাছুন'),
          items: [for (final b in store.batches) DropdownMenuItem(value: b.name, child: Text('${b.name} — ক্লাস ${bn(b.cls)}'))],
          onChanged: (v) => setState(() { _batch = v ?? _batch; _saved = false; }),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const Padding(padding: EdgeInsets.all(24),
              child: Text('এই ব্যাচে নমুনা ছাত্র নেই। Falcon ব্যাচে দেখুন।', textAlign: TextAlign.center)),
        for (final s in list)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                Text('ID ${s.id} • রোল ${s.roll}', style: const TextStyle(fontSize: 12.5, color: kGrey)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'উপস্থিত', label: Text('উপস্থিত')),
                    ButtonSegment(value: 'অনুপস্থিত', label: Text('অনুপস্থিত')),
                    ButtonSegment(value: 'দেরি', label: Text('দেরি')),
                  ],
                  selected: {_status[s.id] ?? 'উপস্থিত'},
                  onSelectionChanged: (v) => setState(() { _status[s.id] = v.first; _saved = false; }),
                  style: const ButtonStyle(visualDensity: VisualDensity.compact),
                ),
              ]),
            ),
          ),
        if (list.isNotEmpty) ...[
          const SizedBox(height: 6),
          FilledButton(
            onPressed: () => setState(() => _saved = true),
            style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
            child: const Text('হাজিরা সংরক্ষণ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          if (_saved)
            Container(
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFE6F4EC), borderRadius: BorderRadius.circular(14)),
              child: Text(
                'সংরক্ষণ হয়েছে: উপস্থিত ${bn(present)} জন, অনুপস্থিত ${bn(absent.length)} জন।'
                '${absent.isEmpty ? '' : '\nঅনুপস্থিত: ${absent.map((s) => s.name).join(', ')} — অভিভাবককে SMS পাঠানো যাবে।'}'
                '\nইন্টারনেট না থাকলে অফলাইন কিউতে থাকবে, সংযোগ পেলেই সিঙ্ক হবে।',
                style: const TextStyle(fontSize: 13.5, height: 1.55),
              ),
            ),
        ],
        const SizedBox(height: 20),
      ]),
    );
  }
}

// ---------- পরীক্ষা ও নম্বর ইনপুট ----------
class MarksPage extends StatefulWidget {
  const MarksPage({super.key, this.teacherSubject});
  final String? teacherSubject; // শিক্ষক হলে শুধু নিজের বিষয়
  @override
  State<MarksPage> createState() => _MarksPageState();
}

class _MarksPageState extends State<MarksPage> {
  String _exam = 'মাসিক পরীক্ষা — ডিসেম্বর ২০২৬';
  late String _subject = widget.teacherSubject ?? 'গণিত';
  final _controllers = <String, TextEditingController>{};

  TextEditingController _ctrl(Student s) {
    final idx = subjects.indexOf(_subject);
    final key = '${s.id}-$idx';
    return _controllers.putIfAbsent(key, () {
      final v = store.marks[s.id]?[idx];
      return TextEditingController(text: v == null ? '' : v.toString());
    });
  }

  @override
  void dispose() {
    for (final c in _controllers.values) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = store.students.where((s) => s.cls == 8).toList();
    final entered = list.where((s) => _ctrl(s).text.trim().isNotEmpty).length;
    return Scaffold(
      appBar: abcAppBar('নম্বর ইনপুট', widget.teacherSubject == null ? 'পরীক্ষা ও বিষয় বেছে নম্বর দিন' : 'শিক্ষক — শুধু ${widget.teacherSubject}'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: _exam,
          decoration: fieldDec('পরীক্ষা'),
          items: const [
            DropdownMenuItem(value: 'মাসিক পরীক্ষা — ডিসেম্বর ২০২৬', child: Text('মাসিক পরীক্ষা — ডিসেম্বর ২০২৬')),
            DropdownMenuItem(value: 'অর্ধবার্ষিক পরীক্ষা', child: Text('অর্ধবার্ষিক পরীক্ষা')),
            DropdownMenuItem(value: 'বার্ষিক পরীক্ষা', child: Text('বার্ষিক পরীক্ষা')),
          ],
          onChanged: (v) => setState(() => _exam = v ?? _exam),
        ),
        const SizedBox(height: 14),
        if (widget.teacherSubject == null)
          DropdownButtonFormField<String>(
            value: _subject,
            decoration: fieldDec('বিষয়'),
            items: [for (final s in subjects) DropdownMenuItem(value: s, child: Text(s))],
            onChanged: (v) => setState(() => _subject = v ?? _subject),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFE3F0FC), borderRadius: BorderRadius.circular(14)),
            child: Text('বিষয়: $_subject (শিক্ষক শুধু নিজের বিষয়ের নম্বর দিতে পারবেন)',
                style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1565C0))),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text('ক্লাস ৮ • পূর্ণমান ${bn(100)} • নম্বর দেওয়া হয়েছে ${bn(entered)}/${bn(list.length)} জনের',
              style: const TextStyle(color: kGrey, fontSize: 13)),
        ),
        for (final s in list)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                  Text('ID ${s.id} • ${s.batch} ব্যাচ', style: const TextStyle(fontSize: 12.5, color: kGrey)),
                ])),
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: _ctrl(s),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    decoration: const InputDecoration(hintText: '০', contentPadding: EdgeInsets.symmetric(vertical: 12)),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 6),
        FilledButton(
          onPressed: () {
            final idx = subjects.indexOf(_subject);
            var saved = 0;
            for (final s in list) {
              final v = int.tryParse(_ctrl(s).text.trim());
              if (v != null && v >= 0 && v <= 100) { store.saveMark(s.id, idx, v); saved++; }
            }
            snack(context, '$_subject বিষয়ে ${bn(saved)} জনের নম্বর সংরক্ষণ হয়েছে। রেজাল্ট শীটে দেখুন।');
          },
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
          child: const Text('নম্বর সংরক্ষণ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 20),
      ]),
    );
  }
}

// ---------- রেজাল্ট শীট: ব্যাচ ও সম্পূর্ণ ক্লাস ----------
class ResultSheetPage extends StatefulWidget {
  const ResultSheetPage({super.key});
  @override
  State<ResultSheetPage> createState() => _ResultSheetPageState();
}

class _ResultSheetPageState extends State<ResultSheetPage> {
  bool _batchWise = true;
  String _batch = 'Falcon';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('রেজাল্ট শীট', 'মাসিক পরীক্ষা • ডিসেম্বর ২০২৬'),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final classPool = store.students.where((s) => s.cls == 8);
          final pool = _batchWise ? classPool.where((s) => s.batch == _batch) : classPool;
          final ranked = store.ranked(pool);
          return ListView(padding: const EdgeInsets.all(16), children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('ব্যাচ অনুযায়ী')),
                ButtonSegment(value: false, label: Text('সম্পূর্ণ ক্লাস অনুযায়ী')),
              ],
              selected: {_batchWise},
              onSelectionChanged: (v) => setState(() => _batchWise = v.first),
            ),
            const SizedBox(height: 14),
            if (_batchWise)
              DropdownButtonFormField<String>(
                value: _batch,
                decoration: fieldDec('ব্যাচ'),
                items: [for (final b in store.batches.where((b) => b.cls == 8))
                  DropdownMenuItem(value: b.name, child: Text('${b.name} ব্যাচ — ক্লাস ৮'))],
                onChanged: (v) => setState(() => _batch = v ?? _batch),
              ),
            SectionTitle(
              _batchWise ? '$_batch ব্যাচ — ক্লাস ৮' : 'সম্পূর্ণ ক্লাস ৮ — সব ব্যাচ মিলিয়ে',
              right: _batchWise ? '${bn(42)} জন' : '${bn(class8TotalStudents)} জন',
            ),
            for (final s in ranked) _meritCard(s, classPool),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFFF8E6), borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF3DFAE))),
              child: const Text('প্রতিটি ছাত্রের দুই অবস্থানই দেখায় — ব্যাচে কততম এবং সম্পূর্ণ ক্লাসে কততম। '
                  'ডেমোতে নমুনা ছাত্রদের তালিকা, ফাইনালে সব ছাত্র আসবে। শীট PNG/PDF শেয়ার ফাইনালে হবে।',
                  style: TextStyle(fontSize: 13, color: Color(0xFF7A5A00), height: 1.5)),
            ),
            const SizedBox(height: 20),
          ]);
        },
      ),
    );
  }

  Widget _meritCard(Student s, Iterable<Student> classPool) {
    final batchPos = store.positionIn(s, store.students.where((x) => x.batch == s.batch && x.cls == s.cls));
    final classPos = store.positionIn(s, classPool);
    final shownPos = _batchWise ? batchPos : classPos;
    final me = s.id == demoStudentId;
    final posColor = shownPos == 1 ? kAmber : shownPos == 2 ? const Color(0xFFCFD8DC) : shownPos == 3 ? const Color(0xFFE8B08A) : const Color(0xFFEEF3F0);
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      color: me ? const Color(0xFFFFFAF0) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: me ? kAmber : kLine, width: me ? 2 : 1)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: posColor,
            child: Text(ordinal(shownPos), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF37474F)))),
        title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('ID ${s.id} • ${s.batch} ব্যাচ • ব্যাচে ${ordinal(batchPos)} • ক্লাসে ${ordinal(classPos)}'),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(bn(store.totalOf(s.id)), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          Text('গড় ${bn(store.avgOf(s.id).toStringAsFixed(1))}', style: const TextStyle(fontSize: 12, color: kGrey)),
        ]),
      ),
    );
  }
}

// ---------- ছাত্র: আমার রেজাল্ট ও গ্রাফ ----------
class StudentResultPage extends StatelessWidget {
  const StudentResultPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('আমার রেজাল্ট', 'মোঃ আরিফুল ইসলাম • ID $demoStudentId', actions: [
        IconButton(icon: const Icon(Icons.swap_horiz), tooltip: 'ভূমিকা বদল', onPressed: () => Navigator.pop(context)),
      ]),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final me = store.students.firstWhere((s) => s.id == demoStudentId);
          final marks = store.marks[me.id] ?? List.filled(subjects.length, 0);
          final classPool = store.students.where((s) => s.cls == me.cls);
          final batchPool = classPool.where((s) => s.batch == me.batch);
          final batchPos = store.positionIn(me, batchPool);
          final classPos = store.positionIn(me, classPool);
          final batchFirstAvg = store.avgOf(store.ranked(batchPool).first.id);
          final classFirstAvg = store.avgOf(store.ranked(classPool).first.id);
          final myAvg = store.avgOf(me.id);
          final batchGap = batchFirstAvg - myAvg;
          final classGap = classFirstAvg - myAvg;
          var weakest = 0;
          for (var i = 1; i < marks.length; i++) { if (marks[i] < marks[weakest]) weakest = i; }
          final needInWeakest = ((batchGap * subjects.length)).ceil();
          final colors = [kRed, kAmber, kBlue, kGreen, const Color(0xFF7B1FA2), const Color(0xFF00838F)];
          return ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [kGreen, Color(0xFF0A4D2C)]),
                  borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('মাসিক পরীক্ষা • ডিসেম্বর ২০২৬ • ক্লাস ৮, Falcon ব্যাচ',
                    style: TextStyle(color: Color(0xFFD2EBDC), fontSize: 12.5)),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(bn(store.totalOf(me.id)), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
                  const Text('/৬০০', style: TextStyle(color: Color(0xFFD2EBDC), fontSize: 16)),
                  const Spacer(),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('ব্যাচে ${ordinal(batchPos)} / ${bn(42)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                    Text('ক্লাসে ${ordinal(classPos)} / ${bn(class8TotalStudents)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  ]),
                ]),
                Text('গড় ${bn(myAvg.toStringAsFixed(1))} • গ্রেড A', style: const TextStyle(color: Color(0xFFDCF0E4), fontSize: 13)),
              ]),
            ),
            const SectionTitle('বিষয়ভিত্তিক নম্বর', right: 'গ্রাফ'),
            Card(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Column(children: [
                for (var i = 0; i < subjects.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(subjects[i], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5))),
                        Text(bn(marks[i]), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                      ]),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: marks[i] / 100, minHeight: 11,
                          backgroundColor: const Color(0xFFE7EFEA),
                          valueColor: AlwaysStoppedAnimation(colors[i % colors.length]),
                        ),
                      ),
                    ]),
                  ),
              ]),
            )),
            const SectionTitle('১ম হতে আর কত বাকি?'),
            Row(children: [
              Expanded(child: _gapCard('ব্যাচে ১ম হতে গড়ে আরো', batchGap, batchFirstAvg, myAvg, const Color(0xFF1565C0))),
              const SizedBox(width: 11),
              Expanded(child: _gapCard('ক্লাসে ১ম হতে গড়ে আরো', classGap, classFirstAvg, myAvg, kDarkGreen)),
            ]),
            Container(
              margin: const EdgeInsets.only(top: 13),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFFF8E6), borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF3DFAE))),
              child: Text('সবচেয়ে কম ${subjects[weakest]}-এ (${bn(marks[weakest])}) — এই বিষয়ে ${bn(needInWeakest)} নম্বর বেশি পেলেই ব্যাচে ১ম হতে পারতে।',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF7A5A00), height: 1.5)),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => snack(context, 'ডেমোতে PDF হবে না, ফাইনালে রিপোর্ট কার্ড PDF হবে'),
              style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
              icon: const Icon(Icons.download), label: const Text('রিপোর্ট কার্ড ডাউনলোড (PDF)'),
            ),
            const SizedBox(height: 20),
          ]);
        },
      ),
    );
  }

  Widget _gapCard(String title, double gap, double firstAvg, double myAvg, Color color) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text('+${bn(gap.toStringAsFixed(1))}',
              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
          Text('প্রতি বিষয়ে বেশি পেলেই হতো\n(১ম-এর গড় ${bn(firstAvg.toStringAsFixed(1))}, তোমার ${bn(myAvg.toStringAsFixed(1))})',
              style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.45)),
        ]),
      );
}

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final me = store.students.firstWhere((s) => s.id == demoStudentId);
    return Scaffold(
      appBar: abcAppBar('ABC শিক্ষা পরিবার', 'ইউনিট-৪ • ছাত্র প্যানেল'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: ListTile(
          leading: const CircleAvatar(radius: 28, backgroundColor: Color(0xFFE8F3EC),
              child: Icon(Icons.person, color: kGreen, size: 30)),
          title: Text(me.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          subtitle: Text('ID ${me.id} • ক্লাস ${bn(me.cls)} • ${me.batch} ব্যাচ • রোল ${me.roll}'),
        )),
        const SectionTitle('আজকের রুটিন'),
        for (final r in [('বিকাল ৪টা', 'গণিত — মোঃ আলী আজম'), ('বিকাল ৫টা', 'ইংরেজি — ফাতেমা খাতুন'), ('সন্ধ্যা ৬টা', 'বিজ্ঞান — নাজমুল হুদা')])
          Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
            leading: const Icon(Icons.schedule, color: kGreen),
            title: Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(r.$1),
          )),
        const SectionTitle('ফি'),
        Card(child: ListTile(
          leading: const Icon(Icons.payments, color: kGreen),
          title: Text('মাসিক বেতন ${money(me.monthlyFee)}', style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(me.due > 0 ? 'বকেয়া ${money(me.due)}' : 'কোনো বকেয়া নেই'),
          trailing: me.due > 0
              ? Pill('বকেয়া', const Color(0xFFFFF3E0), const Color(0xFFB26A00))
              : const Pill('পরিশোধিত', Color(0xFFE6F4EC), kGreen),
        )),
        const SectionTitle('হাজিরা'),
        const Card(child: ListTile(
          leading: Icon(Icons.fact_check, color: kGreen),
          title: Text('এ মাসে উপস্থিত ২২ দিন', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('অনুপস্থিত ২ দিন • উপস্থিতির হার ৯২%'),
        )),
      ]),
    );
  }
}

// ---------- হিসাব: প্রাইমারি / হাইস্কুল / সব মিলিয়ে ----------
class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});
  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  String _tab = 'সব মিলিয়ে';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('হিসাব', 'ডিসেম্বর ২০২৬ • পরিচালক সব দেখবেন'),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final income = store.incomePrimary() + store.incomeHigh();
          final expense = store.expensePrimary() + store.expenseHigh();
          return ListView(padding: const EdgeInsets.all(16), children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'সব মিলিয়ে', label: Text('সব মিলিয়ে')),
                ButtonSegment(value: 'প্রাইমারি', label: Text('প্রাইমারি ১–৫')),
                ButtonSegment(value: 'হাইস্কুল', label: Text('হাইস্কুল ৬–১২')),
              ],
              selected: {_tab},
              onSelectionChanged: (v) => setState(() => _tab = v.first),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kDarkGreen, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('সব মিলিয়ে এ মাসে হাতে আছে', style: TextStyle(color: Color(0xFFCDEBD8), fontSize: 13)),
                  Text(money(income - expense),
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('আয় ${money(income)}', style: const TextStyle(color: Color(0xFFDCF0E4), fontSize: 13)),
                  Text('খরচ ${money(expense)}', style: const TextStyle(color: Color(0xFFDCF0E4), fontSize: 13)),
                  Text('আজ আদায় ${money(store.todayPrimary() + store.todayHigh())}',
                      style: const TextStyle(color: Color(0xFFBFE3CF), fontSize: 12.5)),
                ]),
              ]),
            ),
            const SizedBox(height: 14),
            if (_tab != 'হাইস্কুল')
              _sectionCard('প্রাইমারি সেকশন', 'ক্লাস ১–৫ • ${bn(Store.primaryStudents)} জন', kBlue,
                  store.todayPrimary(), store.incomePrimary(), store.expensePrimary(), store.duePrimary()),
            if (_tab != 'প্রাইমারি')
              _sectionCard('হাইস্কুল সেকশন', 'ক্লাস ৬–১২ • ${bn(Store.highStudents)} জন', kGreen,
                  store.todayHigh(), store.incomeHigh(), store.expenseHigh(), store.dueHigh()),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () => openPage(context, const AddExpensePage()),
                icon: const Icon(Icons.add), label: const Text('খরচ যোগ'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 13), foregroundColor: kGreen),
              )),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton.icon(
                onPressed: () => openPage(context, const FeeCollectPage()),
                icon: const Icon(Icons.payments), label: const Text('ফি আদায়'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 13), foregroundColor: kGreen),
              )),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton.icon(
                onPressed: () => snack(context, 'ডেমোতে PDF হবে না, ফাইনালে সেকশনভিত্তিক মাসিক রিপোর্ট PDF হবে'),
                icon: const Icon(Icons.picture_as_pdf), label: const Text('রিপোর্ট PDF'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 13), foregroundColor: kGreen),
              )),
            ]),
            const SectionTitle('চলতি মাসের খরচ'),
            for (final e in [...store.addedExpenses, ...store.sampleExpenses])
              Card(
                margin: const EdgeInsets.only(bottom: 9),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFFDECEA),
                      child: Icon(Icons.receipt_long, color: Color(0xFFC62828), size: 20)),
                  title: Text(e.head, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${e.date}${e.sample ? ' • নমুনা' : ''}'),
                  trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(money(e.amount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 3),
                    Pill(e.section,
                        e.section == 'যৌথ' ? const Color(0xFFFFF3E0) : e.section == 'প্রাইমারি' ? const Color(0xFFE3F0FC) : const Color(0xFFE6F4EC),
                        e.section == 'যৌথ' ? const Color(0xFFB26A00) : e.section == 'প্রাইমারি' ? const Color(0xFF1565C0) : kGreen),
                  ]),
                ),
              ),
            const SizedBox(height: 20),
          ]);
        },
      ),
    );
  }

  Widget _sectionCard(String title, String sub, Color color, double today, double income, double expense, double due) {
    final cells = <(String, String)>[
      ('আজ আদায়', money(today)), ('এ মাসে আয়', money(income)),
      ('এ মাসে খরচ', money(expense)), ('হাতে আছে', money(income - expense)),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Container(
          width: double.infinity, color: color,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800))),
            Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 2.6,
              children: [
                for (final c in cells)
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.$1, style: const TextStyle(fontSize: 12, color: kGrey)),
                    Text(c.$2, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ]),
              ],
            ),
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft,
                child: Text('বকেয়া ${money(due)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFFB26A00)))),
          ]),
        ),
      ]),
    );
  }
}

// ---------- খরচ যোগ: সেকশন সিলেক্ট প্রাইমারি / হাইস্কুল / যৌথ ----------
class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});
  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  String _head = 'বাসা ভাড়া';
  String _section = 'যৌথ';
  final _amount = TextEditingController();
  final _date = TextEditingController(text: '২৩/১২/২০২৬');
  int get _amt => int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('খরচ যোগ করুন', 'সেকশন বেছে দিন'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: _head,
          decoration: fieldDec('খরচের খাত'),
          items: const [
            DropdownMenuItem(value: 'বাসা ভাড়া', child: Text('বাসা ভাড়া')),
            DropdownMenuItem(value: 'বিদ্যুৎ বিল', child: Text('বিদ্যুৎ বিল')),
            DropdownMenuItem(value: 'শিক্ষক বেতন', child: Text('শিক্ষক বেতন')),
            DropdownMenuItem(value: 'প্রচার ও লিফলেট', child: Text('প্রচার ও লিফলেট')),
            DropdownMenuItem(value: 'অন্যান্য', child: Text('অন্যান্য')),
          ],
          onChanged: (v) => setState(() => _head = v ?? _head),
        ),
        const SizedBox(height: 14),
        TextField(controller: _amount, keyboardType: TextInputType.number,
            decoration: fieldDec('পরিমাণ (টাকা)', hint: 'যেমন: 10000'),
            onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        TextField(controller: _date, decoration: fieldDec('তারিখ')),
        const SizedBox(height: 18),
        const Text('কোন সেকশনের খরচ?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        for (final s in ['প্রাইমারি', 'হাইস্কুল', 'যৌথ'])
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: _section == s ? const Color(0xFFF0F8F3) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: _section == s ? kGreen : kLine, width: _section == s ? 2 : 1)),
            child: RadioListTile<String>(
              value: s, groupValue: _section,
              onChanged: (v) => setState(() => _section = v ?? _section),
              title: Text(s == 'যৌথ' ? 'যৌথ (দুই সেকশনেই)' : '$s সেকশন',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(s == 'প্রাইমারি' ? 'ক্লাস ১–৫-এর খরচে যোগ হবে'
                  : s == 'হাইস্কুল' ? 'ক্লাস ৬–১২-এর খরচে যোগ হবে'
                  : 'অর্ধেক প্রাইমারি, অর্ধেক হাইস্কুলে ভাগ হবে'),
            ),
          ),
        if (_amt > 0)
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: const Color(0xFFE6F4EC), borderRadius: BorderRadius.circular(14)),
            child: Text(
              _section == 'যৌথ'
                  ? '${money(_amt)} যৌথ খরচ: প্রাইমারিতে ${money(_amt / 2)}, হাইস্কুলে ${money(_amt / 2)} যোগ হবে। সব মিলিয়ে খরচ বাড়বে ${money(_amt)}।'
                  : '${money(_amt)} শুধু $_section সেকশনের খরচে যোগ হবে।',
              style: const TextStyle(fontSize: 13.5, height: 1.5),
            ),
          ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () {
            if (_amt <= 0) { snack(context, 'খরচের পরিমাণ লিখুন'); return; }
            store.addExpense(Expense(_head, _amt, _section, _date.text.trim()));
            snack(context, '$_head ${money(_amt)} ($_section) যোগ হয়েছে, হিসাব আপডেট হয়েছে');
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
          child: const Text('খরচ যোগ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

// ---------- ফি আদায় (সেকশন অটো) ----------
class FeeCollectPage extends StatefulWidget {
  const FeeCollectPage({super.key});
  @override
  State<FeeCollectPage> createState() => _FeeCollectPageState();
}

class _FeeCollectPageState extends State<FeeCollectPage> {
  String? _studentId;
  final _amount = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final student = _studentId == null ? null : store.students.firstWhere((s) => s.id == _studentId);
    return Scaffold(
      appBar: abcAppBar('ফি আদায়', 'ছাত্রের ক্লাস অনুযায়ী সেকশন অটো'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: _studentId,
          decoration: fieldDec('ছাত্র বাছুন'),
          items: [for (final s in store.students)
            DropdownMenuItem(value: s.id, child: Text('${s.name} — ID ${s.id}, ক্লাস ${bn(s.cls)}'))],
          onChanged: (v) => setState(() {
            _studentId = v;
            final s = store.students.firstWhere((x) => x.id == v);
            _amount.text = (s.due > 0 ? s.due : s.monthlyFee).toString();
          }),
        ),
        if (student != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: const Color(0xFFE6F4EC), borderRadius: BorderRadius.circular(14)),
              child: Text('${student.name} ক্লাস ${bn(student.cls)} — এই আদায় ${student.section} সেকশনের হিসাবে যাবে। '
                  'মাসিক বেতন ${money(student.monthlyFee)}, বকেয়া ${money(student.due)}।',
                  style: const TextStyle(fontSize: 13.5, height: 1.5)),
            ),
          ),
        const SizedBox(height: 14),
        TextField(controller: _amount, keyboardType: TextInputType.number,
            decoration: fieldDec('আদায়ের পরিমাণ (টাকা)')),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () {
            final amt = int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
            if (student == null) { snack(context, 'আগে ছাত্র বাছুন'); return; }
            if (amt <= 0) { snack(context, 'পরিমাণ লিখুন'); return; }
            store.collectFee(student, amt);
            snack(context, '${student.name}-এর ${money(amt)} আদায় হয়েছে (${student.section} সেকশন)');
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
          child: const Text('আদায় সংরক্ষণ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

// ---------- নোটিশ ----------
class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('নোটিশ', 'ABC শিক্ষা পরিবার ইউনিট-৪'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGreen, foregroundColor: Colors.white,
        onPressed: () => openPage(context, const AddNoticePage()),
        icon: const Icon(Icons.add), label: const Text('নোটিশ যোগ'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
          for (final n in store.notices)
            Card(
              margin: const EdgeInsets.only(bottom: 11),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.campaign, color: kGreen, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(n.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
                    Text(n.date, style: const TextStyle(fontSize: 12, color: kGrey)),
                  ]),
                  const SizedBox(height: 7),
                  Text(n.body, style: const TextStyle(fontSize: 14, height: 1.55, color: Color(0xFF44554C))),
                ]),
              ),
            ),
          const SizedBox(height: 70),
        ]),
      ),
    );
  }
}

class AddNoticePage extends StatefulWidget {
  const AddNoticePage({super.key});
  @override
  State<AddNoticePage> createState() => _AddNoticePageState();
}

class _AddNoticePageState extends State<AddNoticePage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: abcAppBar('নোটিশ যোগ করুন', 'ABC শিক্ষা পরিবার ইউনিট-৪'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _title, decoration: fieldDec('নোটিশের শিরোনাম')),
        const SizedBox(height: 14),
        TextField(controller: _body, maxLines: 5, decoration: fieldDec('বিস্তারিত')),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () {
            if (_title.text.trim().isEmpty) { snack(context, 'শিরোনাম লিখুন'); return; }
            store.addNotice(Notice(_title.text.trim(), _body.text.trim(), '২৩/১২/২০২৬'));
            snack(context, 'নোটিশ প্রকাশ হয়েছে');
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 15)),
          child: const Text('প্রকাশ করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}
