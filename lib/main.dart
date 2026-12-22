import 'package:flutter/material.dart';

// ABC শিক্ষা পরিবার ইউনিট-৪ — v0.2.0 (Stitch ডিজাইন, নমুনা ডেটা)
// ফন্ট: Hind Siliguri Fixed By Fahim (assets/fonts, OFL)
// হিসাব: প্রাইমারি (ক্লাস ১–৫) / হাইস্কুল (ক্লাস ৬–১২) আলাদা + সব মিলিয়ে
// আদায় ৪,৮৫,৫০০ = প্রাইমারি ৯৮,৫০০ + হাই ৩,৮৭,০০০
// বকেয়া ৬২,০০০ = প্রাইমারি ১৪,৫০০ + হাই ৪৭,৫০০
// খরচ ২,১৫,০০০ = প্রাইমারি নিজস্ব ৪২,০০০ + হাই নিজস্ব ১,১৮,০০০ + যৌথ ৫৫,০০০

const cPrimary = Color(0xFF004526);
const cPrimaryContainer = Color(0xFF0B5D34);
const cOnPrimaryContainer = Color(0xFF87C69A);
const cSecondary = Color(0xFF006B5A);
const cSecondaryContainer = Color(0xFF9CF1DB);
const cTertiary = Color(0xFF5E3700);
const cError = Color(0xFFBA1A1A);
const cErrorContainer = Color(0xFFFFDAD6);
const cBg = Color(0xFFF7FAF5);
const cSurfaceLow = Color(0xFFF1F5F0);
const cSurfaceContainer = Color(0xFFEBEFEA);
const cOnSurface = Color(0xFF181D19);
const cOnSurfaceVariant = Color(0xFF404941);
const cOutline = Color(0xFF707971);
const cOutlineVariant = Color(0xFFC0C9C0);
const cAmberBg = Color(0xFFFFF3E0);
const cAmber = Color(0xFFB26A00);

String bn(Object v) {
  const d = ['০','১','২','৩','৪','৫','৬','৭','৮','৯'];
  return v.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

String grp(int v) {
  final s = v.abs().toString();
  if (s.length <= 3) return (v < 0 ? '-' : '') + s;
  var head = s.substring(0, s.length - 3);
  final tail = s.substring(s.length - 3);
  final parts = <String>[];
  while (head.length > 2) {
    parts.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) parts.insert(0, head);
  return '${v < 0 ? '-' : ''}${parts.join(',')},$tail';
}

String tk(int v) => '৳${bn(grp(v))}';
String gradeOf(num pct) => pct >= 80 ? 'A+' : pct >= 70 ? 'A' : pct >= 60 ? 'A-' : pct >= 50 ? 'B' : pct >= 40 ? 'C' : 'F';
String posBn(int p) => bn(p) + (p == 1 ? 'ম' : p == 2 ? 'য়' : p == 3 ? 'য়' : p == 4 ? 'র্থ' : 'ম');

final tick = ValueNotifier<int>(0);
void bump() => tick.value++;
final navKey = GlobalKey<NavigatorState>();

void toast(BuildContext ctx, String msg) {
  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w700)),
    backgroundColor: cPrimaryContainer,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ));
}

class Batch {
  String name, time;
  int cls, count, admFee, monFee;
  Batch(this.name, this.cls, this.count, this.time, this.admFee, this.monFee);
  bool get primary => cls <= 5;
}

class Student {
  String name, roll, batch, phone;
  int cls, due;
  List<int> marks;
  Student(this.name, this.roll, this.batch, this.cls, this.phone, this.due, this.marks);
  bool get primary => cls <= 5;
  int get total => marks.fold(0, (a, b) => a + b);
  double get avg => total / 6;
}

class Txn {
  String name, batch, method, rcp, date;
  int amt, cls;
  Txn(this.name, this.batch, this.method, this.rcp, this.date, this.amt, this.cls);
  bool get primary => cls <= 5;
}

class Expense {
  String head, section, date; // primary / high / joint
  int amt;
  Expense(this.head, this.amt, this.section, this.date);
}

class Teacher {
  String name, subject, classes, phone;
  Teacher(this.name, this.subject, this.classes, this.phone);
}

const subjects = ['বাংলা', 'ইংরেজি', 'পদার্থ', 'রসায়ন', 'উচ্চতর গণিত', 'আইসিটি'];

class Store {
  // ব্যাচের ছাত্রসংখ্যার যোগফল = ৩৪২
  List<Batch> batches = [
    Batch('ব্যাচ ক', 10, 45, 'বিকাল ৪টা', 1000, 1200),
    Batch('ব্যাচ খ', 9, 38, 'বিকাল ৫টা', 1000, 1100),
    Batch('এসএসসি স্পেশাল', 10, 52, 'সন্ধ্যা ৬টা', 1500, 1500),
    Batch('Falcon', 8, 42, 'বিকাল ৪টা', 800, 1000),
    Batch('Nova', 9, 40, 'বিকাল ৩টা', 800, 1000),
    Batch('প্রাইমারি ক', 5, 38, 'সকাল ৮টা', 500, 700),
    Batch('প্রাইমারি খ', 3, 35, 'সকাল ৯টা', 500, 600),
    Batch('Elite', 12, 52, 'সন্ধ্যা ৭টা', 1500, 1600),
  ];

  List<Student> students = [
    Student('তাসনিমুল হাসান', 'U4-101', 'ব্যাচ ক', 10, '01712-345678', 0, [88, 86, 96, 91, 89, 88]),
    Student('নুসরাত জাহান', 'U4-102', 'ব্যাচ ক', 10, '01812-345678', 1200, [85, 84, 92, 88, 86, 85]),
    Student('তানভীর হোসেন', 'U4-103', 'ব্যাচ ক', 10, '01912-345678', 0, [82, 80, 89, 85, 84, 81]),
    Student('সাদিয়া আক্তার', 'U4-104', 'ব্যাচ ক', 10, '01612-345678', 2400, [80, 78, 85, 82, 80, 79]),
    Student('রাকিব হাসান', 'U4-105', 'ব্যাচ ক', 10, '01512-345678', 0, [78, 76, 82, 79, 77, 76]),
    Student('মাহমুদুল হক', 'U4-106', 'ব্যাচ ক', 10, '01312-345678', 1200, [74, 72, 78, 75, 73, 71]),
    Student('ফারহানা ইয়াসমিন', 'U4-201', 'এসএসসি স্পেশাল', 10, '01798-765432', 0, [90, 88, 97, 92, 90, 88]),
    Student('আরিফুল ইসলাম', 'U4-202', 'এসএসসি স্পেশাল', 10, '01898-765432', 1500, [83, 81, 90, 86, 84, 82]),
    Student('শারমিন সুলতানা', 'U4-203', 'এসএসসি স্পেশাল', 10, '01998-765432', 0, [79, 77, 84, 80, 78, 77]),
    Student('ইমরান হোসেন', 'U4-301', 'ব্যাচ খ', 9, '01711-223344', 1100, [81, 79, 86, 83, 82, 80]),
    Student('তানিয়া রহমান', 'U4-302', 'ব্যাচ খ', 9, '01811-223344', 0, [84, 82, 88, 85, 83, 82]),
    Student('সাকিব আল হাসান', 'U4-303', 'ব্যাচ খ', 9, '01911-223344', 2200, [72, 70, 76, 73, 71, 70]),
    Student('আয়েশা সিদ্দিকা', 'U4-401', 'Falcon', 8, '01611-223344', 0, [86, 84, 90, 87, 85, 84]),
    Student('হাসান মাহমুদ', 'U4-402', 'Falcon', 8, '01511-223344', 1000, [76, 74, 80, 77, 75, 73]),
    Student('রিয়া মনি', 'U4-501', 'প্রাইমারি ক', 5, '01755-667788', 700, [90, 88, 92, 89, 91, 87]),
    Student('আব্দুল্লাহ আল মামুন', 'U4-502', 'প্রাইমারি ক', 5, '01855-667788', 0, [85, 83, 87, 84, 86, 82]),
    Student('ফাতেমা খাতুন', 'U4-503', 'প্রাইমারি ক', 5, '01955-667788', 1400, [78, 76, 80, 77, 79, 75]),
    Student('ইউসুফ আলী', 'U4-601', 'প্রাইমারি খ', 3, '01655-667788', 0, [88, 90, 85, 87, 89, 86]),
    Student('মরিয়ম আক্তার', 'U4-602', 'প্রাইমারি খ', 3, '01555-667788', 600, [82, 84, 80, 81, 83, 79]),
    Student('জাহিদ হাসান', 'U4-701', 'Elite', 12, '01355-667788', 1600, [80, 78, 85, 82, 84, 79]),
  ];

  // বিষয়ভিত্তিক শিক্ষক (ব্যাচভিত্তিক নয়)
  List<Teacher> teachers = [
    Teacher('রাফি আহমেদ', 'পদার্থ', 'ক্লাস ৯–১০', '01710-111222'),
    Teacher('শাহনাজ পারভীন', 'বাংলা', 'ক্লাস ৬–১০', '01810-111222'),
    Teacher('কামরুল হাসান', 'উচ্চতর গণিত', 'ক্লাস ৯–১২', '01910-111222'),
    Teacher('নাজমুল হুদা', 'ইংরেজি', 'ক্লাস ৬–১২', '01610-111222'),
    Teacher('ফারজানা আক্তার', 'রসায়ন', 'ক্লাস ৯–১০', '01510-111222'),
    Teacher('তানভীর আহমেদ', 'আইসিটি', 'ক্লাস ৬–১২', '01310-111222'),
    Teacher('রুমানা ইয়াসমিন', 'বাংলা', 'ক্লাস ১–৫', '01710-333444'),
    Teacher('সেলিম রেজা', 'গণিত', 'ক্লাস ১–৫', '01810-333444'),
  ];

  List<Txn> txns = [
    Txn('তাসনিমুল হাসান', 'ব্যাচ ক', 'বিকাশ', 'RCP-4082', '২২ ডিসেম্বর', 1200, 10),
    Txn('রিয়া মনি', 'প্রাইমারি ক', 'নগদ', 'RCP-4081', '২২ ডিসেম্বর', 700, 5),
    Txn('ফারহানা ইয়াসমিন', 'এসএসসি স্পেশাল', 'বিকাশ', 'RCP-4080', '২১ ডিসেম্বর', 1500, 10),
    Txn('ইউসুফ আলী', 'প্রাইমারি খ', 'নগদ', 'RCP-4079', '২১ ডিসেম্বর', 600, 3),
    Txn('তানিয়া রহমান', 'ব্যাচ খ', 'নগদ অ্যাপ', 'RCP-4078', '২০ ডিসেম্বর', 1100, 9),
    Txn('আব্দুল্লাহ আল মামুন', 'প্রাইমারি ক', 'বিকাশ', 'RCP-4077', '২০ ডিসেম্বর', 700, 5),
  ];

  List<Expense> expenses = [
    Expense('বাসা ভাড়া', 45000, 'joint', '১ ডিসেম্বর'),
    Expense('বিদ্যুৎ বিল', 10000, 'joint', '৫ ডিসেম্বর'),
    Expense('শিক্ষক বেতন (হাইস্কুল)', 85000, 'high', '১০ ডিসেম্বর'),
    Expense('শিক্ষক বেতন (প্রাইমারি)', 33000, 'primary', '১০ ডিসেম্বর'),
    Expense('প্রচার ও ব্যানার', 13000, 'high', '১২ ডিসেম্বর'),
    Expense('প্রচার ও লিফলেট', 9000, 'primary', '১২ ডিসেম্বর'),
    Expense('অন্যান্য খরচ', 20000, 'high', '১৫ ডিসেম্বর'),
  ];

  List<String> notices = [
    'শীতকালীন ছুটি: ২৫–৩১ ডিসেম্বর কোচিং বন্ধ থাকবে।',
    'এসএসসি স্পেশাল ব্যাচের মডেল টেস্ট আগামী শুক্রবার সকাল ৯টায়।',
    'জানুয়ারি মাসের বেতন ১০ তারিখের মধ্যে পরিশোধ করুন।',
  ];

  List<Map<String, String>> smsRecent = [
    {'t': 'ফলাফল এসএমএস — ব্যাচ ক (৪৫ জন)', 'd': '২১ ডিসেম্বর'},
    {'t': 'অনুপস্থিতি এসএমএস — Falcon (৬ জন)', 'd': '২০ ডিসেম্বর'},
    {'t': 'নোটিশ এসএমএস — সকল ব্যাচ (৩৪২ জন)', 'd': '১৮ ডিসেম্বর'},
  ];

  int smsBalance = 1240;
  int smsToday = 38;
  int collectedP = 98500, collectedH = 387000;
  int dueP = 14500, dueH = 47500;
  int dueCountP = 7, dueCountH = 17;
  int todayP = 3200, todayH = 8450;
  int rcpSeq = 4083;

  int get collected => collectedP + collectedH;
  int get dueTotal => dueP + dueH;
  int get expOwnP => expenses.where((e) => e.section == 'primary').fold(0, (a, e) => a + e.amt);
  int get expOwnH => expenses.where((e) => e.section == 'high').fold(0, (a, e) => a + e.amt);
  int get expJoint => expenses.where((e) => e.section == 'joint').fold(0, (a, e) => a + e.amt);
  int get expTotal => expOwnP + expOwnH + expJoint;
  int get expP => expOwnP + expJoint ~/ 2;
  int get expH => expOwnH + (expJoint - expJoint ~/ 2);
  int get balanceP => collectedP - expP;
  int get balanceH => collectedH - expH;
  int get balance => collected - expTotal;
  int get totalStudents => batches.fold(0, (a, b) => a + b.count);

  Student get me => students.first;
  List<Student> batchStudents(String b) => students.where((s) => s.batch == b).toList();
  List<Student> classStudents(int cls) => students.where((s) => s.cls == cls).toList();

  int rankIn(Student s, List<Student> pool) {
    final sorted = [...pool]..sort((a, b) => b.total.compareTo(a.total));
    return sorted.indexWhere((e) => e.roll == s.roll) + 1;
  }
}

final store = Store();

void main() => runApp(const AbcApp());

class AbcApp extends StatelessWidget {
  const AbcApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tick,
      builder: (_, __, ___) => MaterialApp(
        title: 'ABC Unit-4',
        debugShowCheckedModeBanner: false,
        navigatorKey: navKey,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'HindSiliguri',
          scaffoldBackgroundColor: cBg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: cPrimary,
            primary: cPrimary,
            secondary: cSecondary,
            error: cError,
            surface: cBg,
          ),
          textTheme: const TextTheme().apply(bodyColor: cOnSurface, displayColor: cOnSurface, fontFamily: 'HindSiliguri'),
          appBarTheme: const AppBarTheme(
            backgroundColor: cBg,
            foregroundColor: cOnSurface,
            elevation: 0,
            scrolledUnderElevation: 0,
            titleTextStyle: TextStyle(fontFamily: 'HindSiliguri', color: cOnSurface, fontSize: 19, fontWeight: FontWeight.w800),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            hintStyle: const TextStyle(color: cOutline, fontFamily: 'HindSiliguri'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: cOutlineVariant)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: cOutlineVariant)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: cPrimaryContainer, width: 1.6)),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: cPrimaryContainer,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontFamily: 'HindSiliguri', fontSize: 16, fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFE3F0E6),
            labelTextStyle: WidgetStateProperty.all(const TextStyle(fontFamily: 'HindSiliguri', fontWeight: FontWeight.w700, fontSize: 12.5)),
          ),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}

// ---------- common widgets ----------
class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color == null ? cOutlineVariant : color!),
        ),
        child: child,
      );
}

class Pill extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const Pill(this.text, {super.key, this.bg = cSurfaceContainer, this.fg = cPrimary});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg)),
      );
}

class Avatar extends StatelessWidget {
  final String name;
  final double r;
  const Avatar(this.name, {super.key, this.r = 22});
  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: r,
        backgroundColor: const Color(0xFFE3F0E6),
        child: Text(name.characters.first,
            style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800, fontSize: r * 0.8)),
      );
}

class SecTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SecTitle(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
          if (action != null)
            InkWell(
              onTap: onAction,
              child: Text(action!, style: const TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
            ),
        ]),
      );
}

class Field extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboard;
  final bool obscure;
  final Widget? suffix;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  const Field(this.label, {super.key, this.controller, this.hint, this.keyboard, this.obscure = false, this.suffix, this.maxLines = 1, this.onChanged});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboard,
            obscureText: obscure,
            maxLines: maxLines,
            onChanged: onChanged,
            decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
          ),
        ]),
      );
}

class Drop extends StatelessWidget {
  final String label, value;
  final List<String> items;
  final ValueChanged<String> onChanged;
  const Drop(this.label, {super.key, required this.value, required this.items, required this.onChanged});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: items.contains(value) ? value : items.first,
            isExpanded: true,
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ]),
      );
}

class Seg extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  const Seg({super.key, required this.items, required this.index, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: cSurfaceContainer, borderRadius: BorderRadius.circular(13)),
        child: Row(
          children: List.generate(items.length, (i) {
            final sel = i == index;
            return Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: sel ? cPrimaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(items[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w800, color: sel ? Colors.white : cOnSurfaceVariant)),
                ),
              ),
            );
          }),
        ),
      );
}

class Chips extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  const Chips({super.key, required this.items, required this.index, required this.onChanged});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(items.length, (i) {
            final sel = i == index;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? cPrimaryContainer : Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: sel ? cPrimaryContainer : cOutlineVariant),
                  ),
                  child: Text(items[i],
                      style: TextStyle(fontWeight: FontWeight.w800, color: sel ? Colors.white : cOnSurfaceVariant)),
                ),
              ),
            );
          }),
        ),
      );
}

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 44});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.28),
        child: Image.asset('assets/logo.png', width: size, height: size, fit: BoxFit.cover),
      );
}

PreferredSizeWidget subBar(BuildContext ctx, String title, {String? sub}) {
  return AppBar(
    leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(ctx)),
    titleSpacing: 0,
    title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      if (sub != null) Text(sub, style: const TextStyle(fontSize: 12.5, color: cOnSurfaceVariant, height: 1.1)),
    ]),
    actions: const [Padding(padding: EdgeInsets.only(right: 16), child: Logo(size: 38))],
  );
}

void go(BuildContext ctx, Widget page) => Navigator.push(ctx, MaterialPageRoute(builder: (_) => page));

class StatCard extends StatelessWidget {
  final String label, value;
  final String? sub;
  final Color? subColor;
  final IconData? icon;
  final bool dark;
  const StatCard(this.label, this.value, {super.key, this.sub, this.subColor, this.icon, this.dark = false});
  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : cOnSurface;
    final muted = dark ? cOnPrimaryContainer : cOnSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: dark ? cPrimary : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? cPrimary : cOutlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(label, style: TextStyle(color: muted, fontWeight: FontWeight.w700, fontSize: 13))),
          if (icon != null) Icon(icon, size: 19, color: muted),
        ]),
        const SizedBox(height: 5),
        Text(value, style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 23)),
        if (sub != null) Text(sub!, style: TextStyle(color: subColor ?? muted, fontWeight: FontWeight.w700, fontSize: 12.5)),
      ]),
    );
  }
}

// ---------- 1. Login ----------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int role = 2; // শিক্ষার্থী / শিক্ষক / অ্যাডমিন
  bool showPass = false;
  final phone = TextEditingController();
  final pass = TextEditingController();

  void login() {
    final page = role == 0
        ? const StudentShell()
        : role == 1
            ? const TeacherShell()
            : const AdminShell();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 36, 22, 22),
          children: [
            const Center(child: Logo(size: 104)),
            const SizedBox(height: 14),
            const Center(
                child: Text('ABC UNIT-4 কোচিং',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: cPrimary))),
            const Center(
                child: Text('স্বপ্ন থেকে শ্রেষ্ঠত্বের পথে...',
                    style: TextStyle(color: cOnSurfaceVariant, fontWeight: FontWeight.w600))),
            const SizedBox(height: 26),
            CardBox(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('অ্যাকাউন্টে লগইন করুন',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                Seg(
                  items: const ['শিক্ষার্থী', 'শিক্ষক', 'অ্যাডমিন'],
                  index: role,
                  onChanged: (i) => setState(() => role = i),
                ),
                const SizedBox(height: 16),
                Field('মোবাইল নম্বর', controller: phone, hint: '01XXXXXXXXX', keyboard: TextInputType.phone),
                Field('পাসওয়ার্ড',
                    controller: pass,
                    hint: 'পাসওয়ার্ড দিন',
                    obscure: !showPass,
                    suffix: IconButton(
                      icon: Icon(showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: cOutline),
                      onPressed: () => setState(() => showPass = !showPass),
                    )),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () => toast(context, 'ডেমো: পাসওয়ার্ড ছাড়াই লগইন করুন'),
                    child: const Text('পাসওয়ার্ড ভুলে গেছেন?',
                        style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(onPressed: login, child: const Text('লগইন করুন')),
                const SizedBox(height: 10),
                const Center(
                    child: Text('ডেমো বিল্ড: যেকোনো নম্বর দিয়ে বা খালি রেখেই লগইন হবে',
                        style: TextStyle(fontSize: 12.5, color: cOutline))),
              ]),
            ),
            const SizedBox(height: 20),
            Center(
              child: InkWell(
                onTap: () => go(context, const RegisterScreen()),
                child: const Text.rich(TextSpan(children: [
                  TextSpan(text: 'অ্যাকাউন্ট নেই? ', style: TextStyle(color: cOnSurfaceVariant)),
                  TextSpan(text: 'রেজিস্ট্রেশন করুন',
                      style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
                ])),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- 2. Registration ----------
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: subBar(context, 'নতুন রেজিস্ট্রেশন', sub: 'অ্যাডমিন অ্যাকাউন্ট'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          CardBox(
            color: const Color(0xFFE3F0E6),
            child: const Row(children: [
              Icon(Icons.admin_panel_settings_outlined, color: cPrimaryContainer),
              SizedBox(width: 10),
              Expanded(
                  child: Text('শুধুমাত্র অ্যাডমিন অ্যাকাউন্ট তৈরি করতে পারবেন',
                      style: TextStyle(fontWeight: FontWeight.w800, color: cPrimary))),
            ]),
          ),
          const SizedBox(height: 16),
          const Field('পূর্ণ নাম', hint: 'আপনার নাম লিখুন'),
          const Field('মোবাইল নম্বর', hint: '01XXXXXXXXX', keyboard: TextInputType.phone),
          const Field('প্রতিষ্ঠান অনুমোদন কোড', hint: 'অনুমোদন কোড দিন'),
          const Field('পাসওয়ার্ড', hint: 'পাসওয়ার্ড দিন', obscure: true),
          const Field('পাসওয়ার্ড নিশ্চিত করুন', hint: 'আবার পাসওয়ার্ড দিন', obscure: true),
          FilledButton(
            onPressed: () {
              toast(context, 'রেজিস্ট্রেশন সম্পন্ন (ডেমো)');
              Navigator.pop(context);
            },
            child: const Text('রেজিস্ট্রেশন করুন'),
          ),
          const SizedBox(height: 16),
          Center(
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: const Text.rich(TextSpan(children: [
                TextSpan(text: 'অ্যাকাউন্ট আছে? ', style: TextStyle(color: cOnSurfaceVariant)),
                TextSpan(text: 'লগইন করুন',
                    style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
              ])),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- shells ----------
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      AdminDashboard(onTab: (i) => setState(() => tab = i)),
      const StudentListScreen(),
      const AttendanceScreen(),
      const AccountsScreen(),
    ];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'হোম'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'শিক্ষার্থী'),
          NavigationDestination(icon: Icon(Icons.fact_check_outlined), selectedIcon: Icon(Icons.fact_check), label: 'উপস্থিতি'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'হিসাব'),
        ],
      ),
    );
  }
}

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});
  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      const StudentDashboard(),
      const RoutineScreen(studentMode: true),
      const StudentResultsScreen(),
      const StudentProfileScreen(),
    ];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'হোম'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'রুটিন'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'ফলাফল'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'প্রোফাইল'),
        ],
      ),
    );
  }
}

class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key});
  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      const TeacherHome(),
      const RoutineScreen(),
      const TeacherEntryScreen(),
      const NoticesScreen(),
    ];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'হোম'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'রুটিন'),
          NavigationDestination(icon: Icon(Icons.edit_note_outlined), selectedIcon: Icon(Icons.edit_note), label: 'ফলাফল এন্ট্রি'),
          NavigationDestination(icon: Icon(Icons.campaign_outlined), selectedIcon: Icon(Icons.campaign), label: 'নোটিশ'),
        ],
      ),
    );
  }
}

Widget homeHeader(BuildContext ctx, String title, String sub, {bool bell = true}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
    child: Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: cPrimary)),
          Text(sub, style: const TextStyle(color: cOnSurfaceVariant, fontWeight: FontWeight.w600)),
        ]),
      ),
      if (bell)
        Stack(children: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: cPrimary),
            onPressed: () => go(ctx, const NoticesScreen()),
          ),
          Positioned(
            right: 10,
            top: 10,
            child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: cError, shape: BoxShape.circle)),
          ),
        ]),
      const Logo(size: 42),
    ]),
  );
}

// ---------- 3. Admin dashboard ----------
class AdminDashboard extends StatelessWidget {
  final ValueChanged<int> onTab;
  const AdminDashboard({super.key, required this.onTab});

  Widget quick(BuildContext ctx, IconData icon, String label, Color tint, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: CardBox(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: cPrimaryContainer, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          homeHeader(context, 'স্বাগতম, পরিচালক', 'ABC UNIT-4 · অ্যাডমিন প্যানেল'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            child: InkWell(
              onTap: () => go(context, const SmsScreen()),
              borderRadius: BorderRadius.circular(99),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: cSecondaryContainer, borderRadius: BorderRadius.circular(99)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.sms_outlined, size: 18, color: cPrimary),
                  const SizedBox(width: 8),
                  Text('এসএমএস ব্যালেন্স ${bn(grp(store.smsBalance))}',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: cPrimary)),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: cPrimary),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.55,
              children: [
                StatCard('মোট শিক্ষার্থী', bn(store.totalStudents), sub: '৮টি ব্যাচে', icon: Icons.groups_outlined),
                StatCard('মোট ব্যাচ', '${bn(store.batches.length)}টি', sub: 'ক্লাস ১–১২', icon: Icons.class_outlined),
                StatCard('মোট বাকি', tk(store.dueTotal),
                    sub: '${bn(store.dueCountP + store.dueCountH)} জন বকেয়া', subColor: cError, icon: Icons.pending_actions_outlined),
                StatCard('মোট উত্তোলন', tk(store.collected), sub: '+১২% গত মাসের তুলনায়', icon: Icons.trending_up, dark: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: CardBox(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Expanded(
                      child: Text('আজকের উপস্থিতি', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
                  Text('${bn('91.2')}%', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: cPrimaryContainer)),
                ]),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                      value: 0.912, minHeight: 10, backgroundColor: cSurfaceContainer, color: cPrimaryContainer),
                ),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('উপস্থিত ${bn(312)}', style: const TextStyle(fontWeight: FontWeight.w700, color: cPrimaryContainer)),
                  Text('অনুপস্থিত ${bn(24)}', style: const TextStyle(fontWeight: FontWeight.w700, color: cError)),
                  Text('ছুটি ${bn(6)}', style: const TextStyle(fontWeight: FontWeight.w700, color: cAmber)),
                  Text('মোট ${bn(342)}', style: const TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
                ]),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SecTitle('দ্রুত কার্যক্রম'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.15,
                children: [
                  quick(context, Icons.fact_check_outlined, 'উপস্থিতি নিন', const Color(0xFFE3F0E6), () => onTab(2)),
                  quick(context, Icons.person_add_alt_outlined, 'শিক্ষার্থী যোগ', const Color(0xFFE1F0FA),
                      () => go(context, const AdmissionScreen())),
                  quick(context, Icons.payments_outlined, 'ফি সংগ্রহ', const Color(0xFFFFF3E0),
                      () => go(context, const FeeDepositScreen())),
                  quick(context, Icons.calendar_month_outlined, 'রুটিন দেখুন', cSecondaryContainer,
                      () => go(context, const RoutineScreen())),
                ],
              ),
              const SecTitle('আরো সেবা'),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final (icon, label, page) in <(IconData, String, Widget)>[
                  (Icons.class_outlined, 'ব্যাচ', const BatchesScreen()),
                  (Icons.school_outlined, 'শিক্ষক (বিষয়ভিত্তিক)', const TeachersScreen()),
                  (Icons.emoji_events_outlined, 'পরীক্ষার ফলাফল', const AdminResultsScreen()),
                  (Icons.table_chart_outlined, 'ব্যাচ মার্কশিট', const BatchMarksheetScreen()),
                  (Icons.sms_outlined, 'এসএমএস সেন্টার', const SmsScreen()),
                  (Icons.campaign_outlined, 'নোটিশ', const NoticesScreen()),
                  (Icons.assignment_outlined, 'ভর্তি ফরম', const AdmissionScreen()),
                  (Icons.logout, 'লগআউট', const LoginScreen()),
                ])
                  InkWell(
                    onTap: () => label == 'লগআউট'
                        ? Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page))
                        : go(context, page),
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: cOutlineVariant),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(icon, size: 18, color: cPrimaryContainer),
                        const SizedBox(width: 7),
                        Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

// ---------- 4. Student list ----------
class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});
  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  String query = '';
  int batchChip = 0;
  int section = 0; // সব / প্রাইমারি / হাইস্কুল
  final batchFilters = ['সকল', 'ব্যাচ ক', 'ব্যাচ খ', 'এসএসসি স্পেশাল'];

  @override
  Widget build(BuildContext context) {
    var list = store.students.where((s) {
      final q = query.isEmpty || s.name.contains(query) || s.roll.contains(query);
      final b = batchChip == 0 || s.batch == batchFilters[batchChip];
      final sec = section == 0 || (section == 1 ? s.primary : !s.primary);
      return q && b && sec;
    }).toList();

    return Scaffold(
      body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          homeHeader(context, 'শিক্ষার্থী তালিকা', 'ABC UNIT-4 · মোট ${bn(store.totalStudents)} জন'),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: const InputDecoration(
                  hintText: 'নাম বা রোল দিয়ে খুঁজুন',
                  prefixIcon: Icon(Icons.search, color: cOutline),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              onPressed: () => go(context, const AdmissionScreen()),
              icon: const Icon(Icons.add),
              label: const Text('নতুন'),
            ),
          ]),
          const SizedBox(height: 12),
          Chips(items: batchFilters, index: batchChip, onChanged: (i) => setState(() => batchChip = i)),
          const SizedBox(height: 10),
          Seg(
            items: const ['সব সেকশন', 'প্রাইমারি ১–৫', 'হাইস্কুল ৬–১২'],
            index: section,
            onChanged: (i) => setState(() => section = i),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const CardBox(child: Text('কোনো শিক্ষার্থী পাওয়া যায়নি', style: TextStyle(fontWeight: FontWeight.w700))),
          for (final s in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  Row(children: [
                    Avatar(s.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        Text('রোল ${s.roll} · ${s.batch} · ক্লাস ${bn(s.cls)}',
                            style: const TextStyle(color: cOnSurfaceVariant, fontWeight: FontWeight.w600)),
                        Text(s.phone, style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                      ]),
                    ),
                    if (s.due == 0)
                      const Pill('পরিশোধিত', bg: Color(0xFFE3F0E6), fg: cPrimaryContainer)
                    else
                      Pill('বকেয়া ${tk(s.due)}', bg: cErrorContainer, fg: cError),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => go(context, const AccountsScreen()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: cPrimaryContainer,
                          side: const BorderSide(color: cOutlineVariant),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('ফি হিসাব', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                        onPressed: () => go(context, FeeDepositScreen(preselect: s)),
                        child: const Text('ফি জমা নিন'),
                      ),
                    ),
                  ]),
                ]),
              ),
            ),
        ],
      ),
      ),
    );
  }
}

// ---------- 5. Accounts (primary / high split) ----------
class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});
  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  int section = 0; // সব / প্রাইমারি / হাইস্কুল
  int tab = 0; // সাম্প্রতিক আদায় / বকেয়া তালিকা / খরচ

  bool inSection(bool primary) => section == 0 || (section == 1 ? primary : !primary);

  Widget sectionCard(String title, String sub, Color color, int today, int income, int expense, int balance, int dues) {
    return CardBox(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(children: [
            Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
            Text(sub, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              _mini('আজ আদায়', tk(today)),
              _mini('এ মাসে আয়', tk(income)),
              _mini('এ মাসে খরচ', tk(expense)),
              _mini('হাতে আছে', tk(balance)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text('বকেয়া ${tk(dues)}', style: const TextStyle(fontWeight: FontWeight.w800, color: cAmber)),
        ),
      ]),
    );
  }

  Widget _mini(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5, fontWeight: FontWeight.w700)),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      ]);

  @override
  Widget build(BuildContext context) {
    final collected = section == 0 ? store.collected : section == 1 ? store.collectedP : store.collectedH;
    final dues = section == 0 ? store.dueTotal : section == 1 ? store.dueP : store.dueH;
    final txns = store.txns.where((t) => inSection(t.primary)).toList();
    final dueStudents = store.students.where((s) => s.due > 0 && inSection(s.primary)).toList();
    final expenses = store.expenses.where((e) {
      if (section == 0) return true;
      if (section == 1) return e.section == 'primary' || e.section == 'joint';
      return e.section == 'high' || e.section == 'joint';
    }).toList();

    return Scaffold(
      body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          homeHeader(context, 'ফি হিসাব', 'ABC UNIT-4 · ডিসেম্বর ২০২৬'),
          const SizedBox(height: 10),
          Seg(
            items: const ['সব মিলিয়ে', 'প্রাইমারি ১–৫', 'হাইস্কুল ৬–১২'],
            index: section,
            onChanged: (i) => setState(() => section = i),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: StatCard('মোট আদায়', tk(collected), sub: 'এই মাসে', icon: Icons.payments_outlined, dark: true)),
            const SizedBox(width: 12),
            Expanded(
                child: StatCard('মোট বকেয়া', tk(dues),
                    sub: '${bn(section == 0 ? store.dueCountP + store.dueCountH : section == 1 ? store.dueCountP : store.dueCountH)} জন',
                    subColor: cError,
                    icon: Icons.pending_actions_outlined)),
          ]),
          const SizedBox(height: 14),
          if (section != 2) ...[
            sectionCard('প্রাইমারি সেকশন', 'ক্লাস ১–৫', const Color(0xFF1565C0), store.todayP, store.collectedP,
                store.expP, store.balanceP, store.dueP),
            const SizedBox(height: 12),
          ],
          if (section != 1) ...[
            sectionCard('হাইস্কুল সেকশন', 'ক্লাস ৬–১২', cPrimaryContainer, store.todayH, store.collectedH,
                store.expH, store.balanceH, store.dueH),
            const SizedBox(height: 12),
          ],
          if (section == 0)
            CardBox(
              color: cSurfaceLow,
              child: Text(
                  'সব মিলিয়ে হাতে আছে ${tk(store.balance)} (আয় ${tk(store.collected)} − খরচ ${tk(store.expTotal)})। যৌথ খরচ ${tk(store.expJoint)} দুই সেকশনে অর্ধেক-অর্ধেক ভাগ হয়েছে।',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
            ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => go(context, const FeeDepositScreen()),
            icon: const Icon(Icons.add),
            label: const Text('নতুন ফি জমা নিন'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => go(context, const ExpenseAddScreen()),
            style: OutlinedButton.styleFrom(
              foregroundColor: cPrimaryContainer,
              minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: cPrimaryContainer),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('খরচ যোগ করুন', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 16),
          Seg(
            items: const ['সাম্প্রতিক আদায়', 'বকেয়া তালিকা', 'খরচ'],
            index: tab,
            onChanged: (i) => setState(() => tab = i),
          ),
          const SizedBox(height: 14),
          if (tab == 0) ...[
            if (txns.isEmpty) const CardBox(child: Text('এই সেকশনে এখনো আদায় নেই')),
            for (final t in txns)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CardBox(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Avatar(t.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                        Text('${t.batch} · ${t.method} · #${t.rcp}',
                            style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                        Text(t.date, style: const TextStyle(color: cOutline, fontSize: 12.5)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('+${tk(t.amt)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: cPrimaryContainer, fontSize: 16)),
                      const SizedBox(height: 4),
                      const Pill('পরিশোধিত', bg: Color(0xFFE3F0E6), fg: cPrimaryContainer),
                    ]),
                  ]),
                ),
              ),
          ],
          if (tab == 1) ...[
            if (dueStudents.isEmpty) const CardBox(child: Text('বকেয়া নেই')),
            for (final s in dueStudents)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CardBox(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Avatar(s.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                        Text('${s.batch} · ক্লাস ${bn(s.cls)} · ${s.primary ? 'প্রাইমারি' : 'হাইস্কুল'} সেকশন',
                            style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(tk(s.due), style: const TextStyle(fontWeight: FontWeight.w800, color: cError, fontSize: 16)),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () => go(context, FeeDepositScreen(preselect: s)),
                        child: const Text('জমা নিন',
                            style: TextStyle(fontWeight: FontWeight.w800, color: cPrimaryContainer)),
                      ),
                    ]),
                  ]),
                ),
              ),
          ],
          if (tab == 2) ...[
            for (final e in expenses)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CardBox(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: cAmberBg, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.receipt_long_outlined, color: cAmber, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.head, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                        Text(e.date, style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('-${tk(e.amt)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, color: cError, fontSize: 16)),
                      const SizedBox(height: 4),
                      Pill(
                        e.section == 'joint' ? 'যৌথ' : e.section == 'primary' ? 'প্রাইমারি' : 'হাইস্কুল',
                        bg: e.section == 'joint' ? cSecondaryContainer : cSurfaceContainer,
                        fg: cPrimary,
                      ),
                    ]),
                  ]),
                ),
              ),
          ],
        ],
      ),
      ),
    );
  }
}

// ---------- expense add ----------
class ExpenseAddScreen extends StatefulWidget {
  const ExpenseAddScreen({super.key});
  @override
  State<ExpenseAddScreen> createState() => _ExpenseAddScreenState();
}

class _ExpenseAddScreenState extends State<ExpenseAddScreen> {
  String head = 'বাসা ভাড়া';
  int section = 2; // প্রাইমারি / হাইস্কুল / যৌথ
  final amt = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: subBar(context, 'খরচ যোগ করুন', sub: 'ABC UNIT-4 · হিসাব'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Drop('খরচের খাত',
              value: head,
              items: const ['বাসা ভাড়া', 'বিদ্যুৎ বিল', 'শিক্ষক বেতন', 'প্রচার', 'অন্যান্য'],
              onChanged: (v) => setState(() => head = v)),
          Field('পরিমাণ (টাকা)', controller: amt, hint: 'যেমন: ১০০০০', keyboard: TextInputType.number),
          const Text('সেকশন সিলেক্ট করুন',
              style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
          const SizedBox(height: 8),
          Seg(
            items: const ['প্রাইমারি', 'হাইস্কুল', 'যৌথ'],
            index: section,
            onChanged: (i) => setState(() => section = i),
          ),
          const SizedBox(height: 12),
          CardBox(
            color: cSurfaceLow,
            child: Text(
              section == 2
                  ? 'যৌথ খরচ দুই সেকশনে অর্ধেক-অর্ধেক ভাগ হবে, সব মিলিয়ে মোটে পুরো টাকা থাকবে।'
                  : section == 0
                      ? 'এই খরচ শুধু প্রাইমারি সেকশনের হিসাবে যাবে।'
                      : 'এই খরচ শুধু হাইস্কুল সেকশনের হিসাবে যাবে।',
              style: const TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(amt.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
              if (v <= 0) {
                toast(context, 'সঠিক পরিমাণ দিন');
                return;
              }
              store.expenses.insert(
                  0,
                  Expense(head, v,
                      section == 0 ? 'primary' : section == 1 ? 'high' : 'joint', 'আজ'));
              bump();
              toast(context, 'খরচ যোগ হয়েছে: $head ${tk(v)}');
              Navigator.pop(context);
            },
            child: const Text('খরচ সংরক্ষণ করুন'),
          ),
        ],
      ),
    );
  }
}

// ---------- 6. Fee deposit ----------
class FeeDepositScreen extends StatefulWidget {
  final Student? preselect;
  const FeeDepositScreen({super.key, this.preselect});
  @override
  State<FeeDepositScreen> createState() => _FeeDepositScreenState();
}

class _FeeDepositScreenState extends State<FeeDepositScreen> {
  late String batch;
  late Student student;
  String month = 'ডিসেম্বর ২০২৬';
  int method = 0;
  final amt = TextEditingController();
  final note = TextEditingController();

  @override
  void initState() {
    super.initState();
    student = widget.preselect ?? store.students.firstWhere((s) => s.due > 0);
    batch = student.batch;
    amt.text = student.due > 0 ? student.due.toString() : '';
  }

  @override
  Widget build(BuildContext context) {
    final batchStudents = store.batchStudents(batch);
    return Scaffold(
      appBar: subBar(context, 'ফি জমা', sub: 'ABC UNIT-4 · হিসাব'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Drop('ব্যাচ',
              value: batch,
              items: store.batches.map((b) => b.name).toList(),
              onChanged: (v) => setState(() {
                    batch = v;
                    final list = store.batchStudents(v);
                    if (list.isNotEmpty) {
                      student = list.first;
                      amt.text = student.due > 0 ? student.due.toString() : '';
                    }
                  })),
          if (batchStudents.isNotEmpty)
            Drop('শিক্ষার্থী',
                value: '${student.name} (${student.roll})',
                items: batchStudents.map((s) => '${s.name} (${s.roll})').toList(),
                onChanged: (v) => setState(() {
                      student = batchStudents.firstWhere((s) => '${s.name} (${s.roll})' == v);
                      amt.text = student.due > 0 ? student.due.toString() : '';
                    })),
          CardBox(
            color: cErrorContainer,
            child: Row(children: [
              const Icon(Icons.info_outline, color: cError),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  student.due > 0
                      ? 'বর্তমান বকেয়া ${tk(student.due)} · ${student.primary ? 'প্রাইমারি' : 'হাইস্কুল'} সেকশন (ক্লাস ${bn(student.cls)})'
                      : 'এই শিক্ষার্থীর বকেয়া নেই · ${student.primary ? 'প্রাইমারি' : 'হাইস্কুল'} সেকশন',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: cError),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Drop('মাস',
              value: month,
              items: const ['ডিসেম্বর ২০২৬', 'জানুয়ারি ২০২৭', 'ফেব্রুয়ারি ২০২৭'],
              onChanged: (v) => setState(() => month = v)),
          Field('জমার পরিমাণ (টাকা)', controller: amt, hint: 'পরিমাণ লিখুন', keyboard: TextInputType.number),
          const Text('পেমেন্ট মাধ্যম',
              style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
          const SizedBox(height: 8),
          Seg(
            items: const ['নগদ', 'বিকাশ', 'নগদ অ্যাপ'],
            index: method,
            onChanged: (i) => setState(() => method = i),
          ),
          const SizedBox(height: 16),
          Field('মন্তব্য (ঐচ্ছিক)', controller: note, hint: 'কিছু লিখতে চাইলে লিখুন'),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(amt.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
              if (v <= 0) {
                toast(context, 'সঠিক পরিমাণ দিন');
                return;
              }
              final paid = v > student.due && student.due > 0 ? student.due : v;
              student.due -= paid;
              if (student.due < 0) student.due = 0;
              if (student.primary) {
                store.collectedP += v;
                store.todayP += v;
                store.dueP = (store.dueP - paid).clamp(0, 1 << 30);
              } else {
                store.collectedH += v;
                store.todayH += v;
                store.dueH = (store.dueH - paid).clamp(0, 1 << 30);
              }
              store.txns.insert(
                  0,
                  Txn(student.name, student.batch,
                      ['নগদ', 'বিকাশ', 'নগদ অ্যাপ'][method],
                      'RCP-${store.rcpSeq++}', 'আজ', v, student.cls));
              bump();
              toast(context, 'ফি জমা হয়েছে: ${student.name} ${tk(v)}');
              Navigator.pop(context);
            },
            child: const Text('ফি জমা নিশ্চিত করুন'),
          ),
        ],
      ),
    );
  }
}

// ---------- 7. Attendance ----------
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String batch = 'ব্যাচ ক';
  final Map<String, int> status = {}; // 0 উপস্থিত 1 অনুপস্থিত 2 ছুটি

  @override
  Widget build(BuildContext context) {
    final list = store.batchStudents(batch);
    int count(int v) => list.where((s) => (status[s.roll] ?? 0) == v).length;

    return Scaffold(
      body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          homeHeader(context, 'দৈনিক উপস্থিতি', 'ABC UNIT-4 · বুধবার, ২৩ ডিসেম্বর ২০২৬'),
          const SizedBox(height: 10),
          Drop('ক্লাস ও ব্যাচ',
              value: batch,
              items: store.batches.map((b) => b.name).toList(),
              onChanged: (v) => setState(() => batch = v)),
          Row(children: [
            Expanded(child: StatCard('উপস্থিত', bn(count(0)), subColor: cPrimaryContainer)),
            const SizedBox(width: 10),
            Expanded(child: StatCard('অনুপস্থিত', bn(count(1)), subColor: cError)),
            const SizedBox(width: 10),
            Expanded(child: StatCard('ছুটি', bn(count(2)), subColor: cAmber)),
          ]),
          const SizedBox(height: 14),
          if (list.isEmpty) const CardBox(child: Text('এই ব্যাচে নমুনা শিক্ষার্থী নেই, অন্য ব্যাচ বাছুন')),
          for (final s in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  Row(children: [
                    Avatar(s.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                        Text('রোল ${s.roll} · ক্লাস ${bn(s.cls)}',
                            style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(3, (i) {
                      final labels = ['উপস্থিত', 'অনুপস্থিত', 'ছুটি'];
                      final colors = [cPrimaryContainer, cError, cAmber];
                      final sel = (status[s.roll] ?? 0) == i;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                          child: InkWell(
                            onTap: () => setState(() => status[s.roll] = i),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: sel ? colors[i] : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: sel ? colors[i] : cOutlineVariant),
                              ),
                              child: Text(labels[i],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: sel ? Colors.white : cOnSurfaceVariant)),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ]),
              ),
            ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: () => toast(context,
                'উপস্থিতি সংরক্ষণ হয়েছে: উপস্থিত ${bn(count(0))}, অনুপস্থিত ${bn(count(1))}, ছুটি ${bn(count(2))} (অফলাইনে থাকলে পরে সিঙ্ক হবে)'),
            child: const Text('উপস্থিতি সংরক্ষণ করুন'),
          ),
        ],
      ),
      ),
    );
  }
}

// ---------- 8. Routine ----------
class RoutineScreen extends StatefulWidget {
  final bool studentMode;
  const RoutineScreen({super.key, this.studentMode = false});
  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  int day = 3; // বুধবার
  int batchChip = 0;
  final days = ['শনি', 'রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ'];
  final batchNames = ['ব্যাচ ক', 'ব্যাচ খ', 'এসএসসি স্পেশাল', 'Falcon', 'প্রাইমারি ক'];

  @override
  Widget build(BuildContext context) {
    final batch = batchNames[batchChip];
    final lessons = <(String, String, String, String)>[
      ('বাংলা', 'শাহনাজ পারভীন', 'রুম ১০১', 'বিকাল ৪:০০–৪:৪৫'),
      ('পদার্থ', 'রাফি আহমেদ', 'রুম ১০২', 'বিকাল ৪:৫০–৫:৩৫'),
      ('উচ্চতর গণিত', 'কামরুল হাসান', 'রুম ১০১', 'বিকাল ৫:৪০–৬:২৫'),
      ('ইংরেজি', 'নাজমুল হুদা', 'রুম ১০৩', 'সন্ধ্যা ৬:৩০–৭:১৫'),
    ];
    // দিন বদলালে বিষয়ের ক্রম ঘুরে যাবে (নমুনা)
    final rotated = [...lessons.sublist(day % lessons.length), ...lessons.sublist(0, day % lessons.length)];

    final body = ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
      children: [
        if (widget.studentMode)
          homeHeader(context, 'ক্লাস রুটিন', 'ABC UNIT-4 · ব্যাচ ক')
        else
          homeHeader(context, 'ক্লাস রুটিন', 'ABC UNIT-4 · বিষয়ভিত্তিক শিক্ষক'),
        const SizedBox(height: 10),
        Chips(items: days, index: day, onChanged: (i) => setState(() => day = i)),
        const SizedBox(height: 10),
        Chips(items: batchNames, index: batchChip, onChanged: (i) => setState(() => batchChip = i)),
        const SizedBox(height: 16),
        for (int i = 0; i < rotated.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: i == 1 ? cPrimaryContainer : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: cPrimaryContainer, width: 2),
                  ),
                ),
                if (i != rotated.length - 1)
                  Container(width: 2, height: 86, color: cOutlineVariant),
              ]),
              const SizedBox(width: 12),
              Expanded(
                child: CardBox(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                          child: Text('${rotated[i].$1} — $batch',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
                      Pill(
                        i == 0 ? 'সম্পন্ন' : i == 1 ? 'চলমান' : 'আসন্ন',
                        bg: i == 0 ? cSurfaceContainer : i == 1 ? const Color(0xFFE3F0E6) : cAmberBg,
                        fg: i == 0 ? cOnSurfaceVariant : i == 1 ? cPrimaryContainer : cAmber,
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text('${bn(rotated[i].$4)} · ${rotated[i].$2} (${rotated[i].$1} শিক্ষক) · ${rotated[i].$3}',
                        style: const TextStyle(color: cOnSurfaceVariant, fontWeight: FontWeight.w600)),
                    if (i == 1 && !widget.studentMode)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: InkWell(
                          onTap: () => go(context, const AttendanceScreen()),
                          child: const Text('উপস্থিতি নিন ›',
                              style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ]),
                ),
              ),
            ]),
          ),
      ],
    );
    return widget.studentMode ? SafeArea(child: body) : Scaffold(body: SafeArea(child: body));
  }
}

// ---------- 9. Admin results ----------
class AdminResultsScreen extends StatefulWidget {
  const AdminResultsScreen({super.key});
  @override
  State<AdminResultsScreen> createState() => _AdminResultsScreenState();
}

class _AdminResultsScreenState extends State<AdminResultsScreen> {
  String exam = 'মাসিক পরীক্ষা — ডিসেম্বর';
  String batch = 'ব্যাচ ক';
  int mode = 0; // ব্যাচ / সম্পূর্ণ ক্লাস

  @override
  Widget build(BuildContext context) {
    final batchObj = store.batches.firstWhere((b) => b.name == batch);
    final pool = mode == 0 ? store.batchStudents(batch) : store.classStudents(batchObj.cls);
    final sorted = [...pool]..sort((a, b) => b.total.compareTo(a.total));
    final examinees = mode == 0
        ? batchObj.count
        : store.batches.where((b) => b.cls == batchObj.cls).fold(0, (a, b) => a + b.count);
    final highest = sorted.isEmpty ? 0 : sorted.first.total;
    final avg = sorted.isEmpty ? 0 : sorted.fold(0, (a, s) => a + s.total) ~/ sorted.length;

    return Scaffold(
      appBar: subBar(context, 'পরীক্ষার ফলাফল', sub: 'ABC UNIT-4 · অ্যাডমিন'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Drop('পরীক্ষা',
              value: exam,
              items: const ['মাসিক পরীক্ষা — ডিসেম্বর', 'মডেল টেস্ট — ১', 'অর্ধবার্ষিক পরীক্ষা'],
              onChanged: (v) => setState(() => exam = v)),
          Drop('ব্যাচ',
              value: batch,
              items: store.batches.map((b) => b.name).toList(),
              onChanged: (v) => setState(() => batch = v)),
          Seg(
            items: const ['ব্যাচ অনুযায়ী', 'সম্পূর্ণ ক্লাস অনুযায়ী'],
            index: mode,
            onChanged: (i) => setState(() => mode = i),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: StatCard('পরীক্ষার্থী', bn(examinees))),
            const SizedBox(width: 10),
            Expanded(child: StatCard('সর্বোচ্চ', bn(highest))),
            const SizedBox(width: 10),
            Expanded(child: StatCard('গড় নম্বর', bn(avg))),
          ]),
          SecTitle(mode == 0 ? 'মেধাক্রম তালিকা — $batch' : 'মেধাক্রম — সম্পূর্ণ ক্লাস ${bn(batchObj.cls)}',
              action: 'প্রকাশিত'),
          if (sorted.isEmpty) const CardBox(child: Text('এই ব্যাচে নমুনা ফলাফল নেই')),
          for (int i = 0; i < sorted.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: i == 0 ? cPrimaryContainer : cSurfaceContainer,
                    child: Text(bn(i + 1),
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: i == 0 ? Colors.white : cOnSurfaceVariant)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(sorted[i].name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      Text(
                          'রোল ${sorted[i].roll} · ${sorted[i].batch} · ব্যাচে ${posBn(store.rankIn(sorted[i], store.batchStudents(sorted[i].batch)))} · ক্লাসে ${posBn(store.rankIn(sorted[i], store.classStudents(sorted[i].cls)))}',
                          style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(bn(sorted[i].total),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: cPrimary)),
                    Pill(gradeOf(sorted[i].avg), bg: const Color(0xFFE3F0E6), fg: cPrimaryContainer),
                  ]),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- 10. Student dashboard ----------
class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final me = store.me;
    final batchRank = store.rankIn(me, store.batchStudents(me.batch));
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          homeHeader(context, 'স্বাগতম, তাসনিমুল', 'রোল ${me.roll} · ${me.batch} · ABC UNIT-4'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: CardBox(
              color: cPrimary,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('ডিসেম্বর ২০২৬ · আমার অগ্রগতি',
                    style: TextStyle(color: cOnPrimaryContainer, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('ব্যাচে ${posBn(batchRank)} স্থান · মোট ${bn(me.total)}/${bn(600)}',
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('সিলেবাস সম্পন্ন', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                  Text('${bn(78)}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                      value: 0.78, minHeight: 9, backgroundColor: Color(0xFF2E6B45), color: cSecondaryContainer),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.55,
              children: [
                StatCard('মেধাক্রম', posBn(batchRank), sub: 'ব্যাচ ক-তে', icon: Icons.emoji_events_outlined),
                StatCard('উপস্থিতি', '${bn(94)}%', sub: 'এই মাসে', icon: Icons.fact_check_outlined),
                StatCard('শেষ পরীক্ষা', '${bn(96)}/${bn(100)}', sub: 'পদার্থ · A+', icon: Icons.assignment_outlined),
                StatCard('গড় নম্বর', bn(me.avg.toStringAsFixed(1)), sub: gradeOf(me.avg), icon: Icons.trending_up),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SecTitle('ফি অবস্থা'),
              CardBox(
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: const Color(0xFFE3F0E6), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.payments_outlined, color: cPrimaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(me.due == 0 ? 'ডিসেম্বর মাসের বেতন পরিশোধিত' : 'বকেয়া ${tk(me.due)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      const Text('রসিদ #RCP-4082 · বিকাশ', style: TextStyle(color: cOnSurfaceVariant)),
                    ]),
                  ),
                  InkWell(
                    onTap: () => toast(context, 'রসিদ ডাউনলোড হচ্ছে (ডেমো)'),
                    child: const Text('রসিদ', style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
                  ),
                ]),
              ),
              const SecTitle('আজকের ক্লাস'),
              for (final (sub, time, teacher) in [
                ('বাংলা', 'বিকাল ৪:০০', 'শাহনাজ পারভীন'),
                ('পদার্থ', 'বিকাল ৪:৫০', 'রাফি আহমেদ'),
                ('উচ্চতর গণিত', 'বিকাল ৫:৪০', 'কামরুল হাসান'),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CardBox(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: cSurfaceLow, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.menu_book_outlined, color: cPrimaryContainer, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(sub, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                          Text('$teacher · ${bn(time)}', style: const TextStyle(color: cOnSurfaceVariant)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              const SecTitle('ফলাফল ও নোটিশ'),
              Row(children: [
                Expanded(
                  child: InkWell(
                    onTap: () => go(context, const MarksheetScreen()),
                    child: const CardBox(
                      child: Column(children: [
                        Icon(Icons.description_outlined, color: cPrimaryContainer, size: 26),
                        SizedBox(height: 8),
                        Text('মার্কশিট', style: TextStyle(fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => go(context, const NoticesScreen()),
                    child: const CardBox(
                      child: Column(children: [
                        Icon(Icons.campaign_outlined, color: cPrimaryContainer, size: 26),
                        SizedBox(height: 8),
                        Text('নোটিশ', style: TextStyle(fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

// ---------- 11. Student all results ----------
class StudentResultsScreen extends StatefulWidget {
  const StudentResultsScreen({super.key});
  @override
  State<StudentResultsScreen> createState() => _StudentResultsScreenState();
}

class _StudentResultsScreenState extends State<StudentResultsScreen> {
  int chip = 0;
  final filters = ['সব পরীক্ষা', 'মাসিক', 'মডেল টেস্ট', 'অর্ধবার্ষিক'];
  final results = <(String, String, int, int, int, String)>[
    // নাম, তারিখ, প্রাপ্ত, পূর্ণমান, মেধাক্রম, ধরন
    ('মাসিক পরীক্ষা — ডিসেম্বর', '২০ ডিসেম্বর ২০২৬', 538, 600, 1, 'মাসিক'),
    ('মডেল টেস্ট — ১', '১২ ডিসেম্বর ২০২৬', 512, 600, 2, 'মডেল টেস্ট'),
    ('মাসিক পরীক্ষা — নভেম্বর', '২২ নভেম্বর ২০২৬', 521, 600, 1, 'মাসিক'),
    ('অর্ধবার্ষিক পরীক্ষা', '১৫ অক্টোবর ২০২৬', 1045, 1200, 3, 'অর্ধবার্ষিক'),
    ('মাসিক পরীক্ষা — সেপ্টেম্বর', '২০ সেপ্টেম্বর ২০২৬', 498, 600, 4, 'মাসিক'),
  ];

  @override
  Widget build(BuildContext context) {
    final list = chip == 0 ? results : results.where((r) => r.$6 == filters[chip]).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          homeHeader(context, 'আমার সকল ফলাফল', 'ABC UNIT-4 · তাসনিমুল হাসান'),
          const SizedBox(height: 10),
          CardBox(
            color: cPrimary,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _darkStat('গড়', '${bn('90.5')}% A+'),
              _darkStat('মোট পরীক্ষা', bn(12)),
              _darkStat('সেরা স্কোর', bn(96)),
              _darkStat('সেরা স্থান', posBn(1)),
            ]),
          ),
          const SizedBox(height: 14),
          Chips(items: filters, index: chip, onChanged: (i) => setState(() => chip = i)),
          const SizedBox(height: 14),
          for (final r in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => go(context, const MarksheetScreen()),
                child: CardBox(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: r.$5 == 1 ? cPrimaryContainer : cSurfaceContainer,
                      child: Text(bn(r.$5),
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: r.$5 == 1 ? Colors.white : cOnSurfaceVariant)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                        Text('${bn(r.$2)} · মেধাক্রম ${posBn(r.$5)}',
                            style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('${bn(r.$3)}/${bn(r.$4)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: cPrimary)),
                      Pill(gradeOf(r.$3 / r.$4 * 100), bg: const Color(0xFFE3F0E6), fg: cPrimaryContainer),
                    ]),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _darkStat(String label, String value) => Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
        Text(label, style: const TextStyle(color: cOnPrimaryContainer, fontSize: 12, fontWeight: FontWeight.w700)),
      ]);
}

// ---------- 13. Student marksheet ----------
class MarksheetScreen extends StatelessWidget {
  const MarksheetScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final me = store.me;
    final batchPool = store.batchStudents(me.batch);
    final classPool = store.classStudents(me.cls);
    final batchRank = store.rankIn(me, batchPool);
    final classRank = store.rankIn(me, classPool);
    final batchTop = ([...batchPool]..sort((a, b) => b.total.compareTo(a.total))).first;
    final classTop = ([...classPool]..sort((a, b) => b.total.compareTo(a.total))).first;
    final batchGap = batchTop.avg - me.avg;
    final classGap = classTop.avg - me.avg;
    final pct = me.total / 600 * 100;

    return Scaffold(
      appBar: subBar(context, 'সমন্বিত মার্কশিট', sub: 'ABC UNIT-4 · মাসিক পরীক্ষা ডিসেম্বর'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          CardBox(
            color: cPrimary,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${me.name} · রোল ${me.roll}',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${bn(me.total)}/${bn(600)}',
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                Text('${bn(pct.toStringAsFixed(1))}% · GPA ${bn('5.00')} · A+',
                    style: const TextStyle(color: cSecondaryContainer, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 6),
              Text('ব্যাচে মেধাক্রম ${posBn(batchRank)} · সম্পূর্ণ ক্লাসে ${posBn(classRank)}',
                  style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
            ]),
          ),
          const SizedBox(height: 14),
          CardBox(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < subjects.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(children: [
                      Expanded(child: Text(subjects[i], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5))),
                      Text(bn(me.marks[i]), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(width: 10),
                      Pill(gradeOf(me.marks[i]), bg: const Color(0xFFE3F0E6), fg: cPrimaryContainer),
                    ]),
                  ),
                  if (i != subjects.length - 1) const Divider(height: 1, color: cSurfaceContainer),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: const BoxDecoration(
                    color: cSurfaceLow,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                  ),
                  child: Row(children: [
                    const Expanded(child: Text('সর্বমোট', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                    Text('${bn(me.total)}/${bn(600)}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: cPrimary)),
                  ]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: CardBox(
                color: const Color(0xFFE1F0FA),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('ব্যাচে ১ম হতে', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
                  Text(batchGap <= 0 ? 'অভিনন্দন! তুমিই ১ম' : 'গড়ে +${bn(batchGap.toStringAsFixed(1))} বেশি',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1565C0))),
                  Text(batchGap <= 0 ? 'ব্যাচ ক-তে সবার ওপরে' : 'প্রতি বিষয়ে পেলেই হতে',
                      style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                ]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CardBox(
                color: const Color(0xFFE3F0E6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('ক্লাসে ১ম হতে', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
                  Text(classGap <= 0 ? 'অভিনন্দন! তুমিই ১ম' : 'গড়ে +${bn(classGap.toStringAsFixed(1))} বেশি',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: cPrimaryContainer)),
                  Text(classGap <= 0 ? 'সম্পূর্ণ ক্লাসে সবার ওপরে' : 'প্রতি বিষয়ে পেলেই হতে (${classTop.batch}-এর ${classTop.name} এগিয়ে)',
                      style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                ]),
              ),
            ),
          ]),
          const SecTitle('শ্রেণি শিক্ষকের মন্তব্য'),
          const CardBox(
            child: Text('খুব ভালো ফলাফল। পদার্থে অসাধারণ। ইংরেজিতে আরেকটু মনোযোগ দিলে সম্পূর্ণ ক্লাসেও ১ম হওয়া সম্ভব।',
                style: TextStyle(fontWeight: FontWeight.w600, height: 1.5)),
          ),
        ],
      ),
    );
  }
}

// ---------- 14. Batch marksheet ----------
class BatchMarksheetScreen extends StatefulWidget {
  const BatchMarksheetScreen({super.key});
  @override
  State<BatchMarksheetScreen> createState() => _BatchMarksheetScreenState();
}

class _BatchMarksheetScreenState extends State<BatchMarksheetScreen> {
  int chip = 0;
  int view = 1; // কার্ড / টেবিল
  String query = '';
  final batchNames = ['ব্যাচ ক', 'ব্যাচ খ', 'এসএসসি স্পেশাল'];

  @override
  Widget build(BuildContext context) {
    final batch = batchNames[chip];
    final batchObj = store.batches.firstWhere((b) => b.name == batch);
    var list = store.batchStudents(batch).where((s) => query.isEmpty || s.name.contains(query) || s.roll.contains(query)).toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    final highest = list.isEmpty ? 0 : list.first.total;

    return Scaffold(
      appBar: subBar(context, 'ব্যাচভিত্তিক মার্কশিট', sub: 'ABC UNIT-4 · মাসিক পরীক্ষা ডিসেম্বর'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Chips(
            items: ['ব্যাচ ক (${bn(45)})', 'ব্যাচ খ (${bn(38)})', 'এসএসসি স্পেশাল (${bn(52)})'],
            index: chip,
            onChanged: (i) => setState(() => chip = i),
          ),
          const SizedBox(height: 14),
          CardBox(
            color: cPrimary,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _d('সর্বোচ্চ', '${bn(highest)}/${bn(600)}'),
              _d('পাসের হার', '${bn('95.6')}%'),
              _d('গড় GPA', bn('4.62')),
              _d('A+ পেয়েছে', '${bn(14)} জন'),
            ]),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: const InputDecoration(
              hintText: 'নাম বা রোল দিয়ে খুঁজুন',
              prefixIcon: Icon(Icons.search, color: cOutline),
            ),
          ),
          const SizedBox(height: 12),
          Seg(items: const ['কার্ড ভিউ', 'টেবিল ভিউ'], index: view, onChanged: (i) => setState(() => view = i)),
          const SizedBox(height: 14),
          if (list.isEmpty) const CardBox(child: Text('কোনো শিক্ষার্থী পাওয়া যায়নি')),
          if (view == 0)
            for (int i = 0; i < list.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CardBox(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: i == 0 ? cPrimaryContainer : cSurfaceContainer,
                      child: Text(bn(i + 1),
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: i == 0 ? Colors.white : cOnSurfaceVariant)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(list[i].name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                        Text('রোল ${list[i].roll} · $batch · ক্লাস ${bn(batchObj.cls)}',
                            style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                      ]),
                    ),
                    Text(bn(list[i].total),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: cPrimary)),
                  ]),
                ),
              ),
          if (view == 1)
            CardBox(
              padding: EdgeInsets.zero,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(cSurfaceLow),
                  columns: [
                    const DataColumn(label: Text('রোল ও নাম', style: TextStyle(fontWeight: FontWeight.w800))),
                    for (final s in ['বাংলা', 'ইংরেজি', 'পদার্থ', 'রসায়ন', 'গণিত', 'আইসিটি'])
                      DataColumn(label: Text(s, style: const TextStyle(fontWeight: FontWeight.w800)), numeric: true),
                    const DataColumn(label: Text('মোট', style: TextStyle(fontWeight: FontWeight.w800)), numeric: true),
                  ],
                  rows: [
                    for (int i = 0; i < list.length; i++)
                      DataRow(cells: [
                        DataCell(Text('${bn(i + 1)}. ${list[i].name}\n${list[i].roll}')),
                        for (final m in list[i].marks) DataCell(Text(bn(m))),
                        DataCell(Text(bn(list[i].total),
                            style: const TextStyle(fontWeight: FontWeight.w800, color: cPrimary))),
                      ]),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _d(String label, String value) => Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
        Text(label, style: const TextStyle(color: cOnPrimaryContainer, fontSize: 12, fontWeight: FontWeight.w700)),
      ]);
}

// ---------- teacher home + 12. result entry ----------
class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          homeHeader(context, 'স্বাগতম, রাফি আহমেদ', 'ABC UNIT-4 · শিক্ষক প্যানেল · পদার্থ শিক্ষক'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CardBox(
                color: cPrimary,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('আমার বিষয়', style: TextStyle(color: cOnPrimaryContainer, fontWeight: FontWeight.w700)),
                  const Text('পদার্থ · ক্লাস ৯–১০',
                      style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('বিষয়ভিত্তিক শিক্ষক — সব ব্যাচে পদার্থ পড়ান, শুধু পদার্থের নম্বর এন্ট্রি করতে পারবেন',
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                ]),
              ),
              const SecTitle('আজকের ক্লাস'),
              for (final (batch, time) in [('ব্যাচ ক', 'বিকাল ৪:৫০'), ('এসএসসি স্পেশাল', 'সন্ধ্যা ৬:০০'), ('ব্যাচ খ', 'বিকাল ৫:৪০')])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CardBox(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: cSurfaceLow, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.science_outlined, color: cPrimaryContainer, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('পদার্থ — $batch', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                          Text(bn(time), style: const TextStyle(color: cOnSurfaceVariant)),
                        ]),
                      ),
                      InkWell(
                        onTap: () => go(context, const AttendanceScreen()),
                        child: const Text('উপস্থিতি নিন',
                            style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
                      ),
                    ]),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => go(context, const TeacherEntryScreen()),
                icon: const Icon(Icons.edit_note_outlined),
                label: const Text('ফলাফল এন্ট্রি করুন'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class TeacherEntryScreen extends StatefulWidget {
  const TeacherEntryScreen({super.key});
  @override
  State<TeacherEntryScreen> createState() => _TeacherEntryScreenState();
}

class _TeacherEntryScreenState extends State<TeacherEntryScreen> {
  String batch = 'ব্যাচ ক';
  final subject = 'পদার্থ'; // শিক্ষকের নিজের বিষয়
  final exam = TextEditingController(text: 'মাসিক পরীক্ষা — ডিসেম্বর');
  final full = TextEditingController(text: '100');
  final Map<String, TextEditingController> ctrls = {};

  @override
  Widget build(BuildContext context) {
    final list = store.batchStudents(batch);
    final subjIdx = subjects.indexOf(subject);
    for (final s in list) {
      ctrls.putIfAbsent('${s.roll}-$batch', () => TextEditingController(text: s.marks[subjIdx].toString()));
    }
    final done = list.where((s) => (ctrls['${s.roll}-$batch']?.text.trim().isNotEmpty ?? false)).length;

    return Scaffold(
      appBar: subBar(context, 'শিক্ষকের ফলাফল এন্ট্রি', sub: 'শিক্ষক প্যানেল · রাফি আহমেদ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Drop('ব্যাচ',
              value: batch,
              items: store.batches.map((b) => b.name).toList(),
              onChanged: (v) => setState(() => batch = v)),
          Drop('বিষয় (আপনার বিষয়)', value: subject, items: [subject], onChanged: (_) {}),
          Field('পরীক্ষার নাম', controller: exam),
          Field('পূর্ণমান', controller: full, keyboard: TextInputType.number),
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(
                    child: Text('এন্ট্রি সম্পন্ন', style: TextStyle(fontWeight: FontWeight.w800))),
                Text('${bn(done)}/${bn(list.length)}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: cPrimaryContainer)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: list.isEmpty ? 0 : done / list.length,
                  minHeight: 9,
                  backgroundColor: cSurfaceContainer,
                  color: cPrimaryContainer,
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty) const CardBox(child: Text('এই ব্যাচে নমুনা শিক্ষার্থী নেই')),
          for (final s in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Avatar(s.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      Text('রোল ${s.roll}', style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                    ]),
                  ),
                  SizedBox(
                    width: 84,
                    child: TextField(
                      controller: ctrls['${s.roll}-$batch'],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(hintText: 'নম্বর'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Builder(builder: (_) {
                    final v = int.tryParse(ctrls['${s.roll}-$batch']?.text.trim() ?? '');
                    if (v == null) return const Pill('বাকি', bg: cAmberBg, fg: cAmber);
                    return Pill(gradeOf(v), bg: const Color(0xFFE3F0E6), fg: cPrimaryContainer);
                  }),
                ]),
              ),
            ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => toast(context, 'খসড়া রাখা হয়েছে'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: cPrimaryContainer,
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: cPrimaryContainer),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('খসড়া রাখুন', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  for (final s in list) {
                    final v = int.tryParse(ctrls['${s.roll}-$batch']?.text.trim() ?? '');
                    if (v != null) s.marks[subjIdx] = v.clamp(0, 100);
                  }
                  bump();
                  toast(context, 'ফলাফল প্রকাশিত হয়েছে — রেজাল্ট শীটে দেখা যাবে');
                },
                child: const Text('প্রকাশ করুন'),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

// ---------- 15. SMS center ----------
class SmsScreen extends StatefulWidget {
  const SmsScreen({super.key});
  @override
  State<SmsScreen> createState() => _SmsScreenState();
}

class _SmsScreenState extends State<SmsScreen> {
  int cat = 0;
  String batch = 'ব্যাচ ক';
  int target = 0;
  final msg = TextEditingController(
      text: 'প্রিয় অভিভাবক, {নাম} মাসিক পরীক্ষায় {নম্বর} পেয়েছে। জিপিএ {জিপিএ}। — ABC UNIT-4');

  @override
  Widget build(BuildContext context) {
    final batchObj = store.batches.firstWhere((b) => b.name == batch);
    final chars = msg.text.length;
    final smsCount = chars == 0 ? 0 : (chars / 70).ceil();
    return Scaffold(
      appBar: subBar(context, 'এসএমএস সেন্টার', sub: 'ABC UNIT-4 · অ্যাডমিন'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          CardBox(
            color: cPrimary,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('এসএমএস ব্যালেন্স', style: TextStyle(color: cOnPrimaryContainer, fontWeight: FontWeight.w700)),
                Text(bn(grp(store.smsBalance)),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('আজ পাঠানো', style: TextStyle(color: cOnPrimaryContainer, fontWeight: FontWeight.w700)),
                Text(bn(store.smsToday),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          Seg(items: const ['ফলাফল', 'অনুপস্থিতি', 'নোটিশ'], index: cat, onChanged: (i) => setState(() => cat = i)),
          const SizedBox(height: 16),
          Drop('প্রাপক / ব্যাচ',
              value: batch,
              items: store.batches.map((b) => b.name).toList(),
              onChanged: (v) => setState(() => batch = v)),
          const Text('কোন নম্বরে যাবে',
              style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
          const SizedBox(height: 8),
          Seg(items: const ['অভিভাবক', 'শিক্ষার্থী', 'উভয়'], index: target, onChanged: (i) => setState(() => target = i)),
          const SizedBox(height: 16),
          Field('বার্তা',
              controller: msg,
              maxLines: 4,
              onChanged: (_) => setState(() {})),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${bn(chars)} অক্ষর · ${bn(smsCount)}টি এসএমএস',
                style: const TextStyle(color: cOnSurfaceVariant, fontWeight: FontWeight.w700)),
            const Text('{নাম} {নম্বর} {জিপিএ}',
                style: TextStyle(color: cPrimaryContainer, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              final n = batchObj.count * (target == 2 ? 2 : 1);
              if (store.smsBalance < n) {
                toast(context, 'ব্যালেন্স যথেষ্ট নয়');
                return;
              }
              store.smsBalance -= n;
              store.smsToday += n;
              store.smsRecent.insert(0, {
                't': '${['ফলাফল', 'অনুপস্থিতি', 'নোটিশ'][cat]} এসএমএস — $batch (${bn(n)} জন)',
                'd': 'আজ',
              });
              bump();
              toast(context, '${bn(n)} জনকে এসএমএস পাঠানো হয়েছে (ডেমো)');
              setState(() {});
            },
            icon: const Icon(Icons.send_outlined),
            label: Text('${bn(batchObj.count * (target == 2 ? 2 : 1))} জনকে এসএমএস পাঠান'),
          ),
          const SecTitle('সাম্প্রতিক পাঠানো'),
          for (final r in store.smsRecent)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: cSurfaceLow, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.sms_outlined, color: cPrimaryContainer, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r['t']!, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(bn(r['d']!), style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                    ]),
                  ),
                  const Pill('সফল', bg: Color(0xFFE3F0E6), fg: cPrimaryContainer),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- 16. Admission form (long scroll) ----------
class AdmissionScreen extends StatefulWidget {
  const AdmissionScreen({super.key});
  @override
  State<AdmissionScreen> createState() => _AdmissionScreenState();
}

class _AdmissionScreenState extends State<AdmissionScreen> {
  String batch = 'ব্যাচ ক';
  int cls = 10;
  int school = 0; // BMSC / BLSC / অন্যান্য
  int gender = 0;
  String blood = 'B';
  String bloodSign = '+';
  bool gift = false;
  bool agree = false;
  final idCtrl = TextEditingController();
  final rollCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final schoolCtrl = TextEditingController();
  final dobCtrl = TextEditingController();
  String religion = 'ইসলাম';
  final whatsapp = TextEditingController();
  final address = TextEditingController();
  final guardian = TextEditingController();
  final fatherMob = TextEditingController();
  final motherMob = TextEditingController();
  final refer = TextEditingController();
  final admFee = TextEditingController(text: '1000');
  final monFee = TextEditingController(text: '1200');
  final admDate = TextEditingController(text: '২৩/১২/২০২৬');
  final downPay = TextEditingController(text: '1500');

  int _num(TextEditingController c) => int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  bool get dupId =>
      idCtrl.text.trim().isNotEmpty &&
      store.students.any((s) => s.roll.toLowerCase() == idCtrl.text.trim().toLowerCase());

  Widget sectionCard(String title, IconData icon, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CardBox(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: cPrimaryContainer, size: 20),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: cPrimary)),
          ]),
          const SizedBox(height: 14),
          ...children,
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalFee = _num(admFee) + _num(monFee);
    final due = totalFee - _num(downPay);
    return Scaffold(
      appBar: subBar(context, 'শিক্ষার্থী ভর্তি ফরম', sub: 'ABC UNIT-4 · STUDENT ADMISSION FORM'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          sectionCard('প্রাতিষ্ঠানিক তথ্য', Icons.business_outlined, [
            InkWell(
              onTap: () => toast(context, 'ছবি যোগ করা ডেমোতে বন্ধ আছে'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22),
                decoration: BoxDecoration(
                  color: cSurfaceLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cOutlineVariant),
                ),
                child: const Column(children: [
                  Icon(Icons.add_a_photo_outlined, color: cPrimaryContainer, size: 30),
                  SizedBox(height: 6),
                  Text('ছবি দিন', style: TextStyle(fontWeight: FontWeight.w800)),
                  Text('পাসপোর্ট সাইজের রঙিন ছবি', style: TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Drop('ব্যাচ',
                value: batch,
                items: store.batches.map((b) => b.name).toList(),
                onChanged: (v) => setState(() {
                      batch = v;
                      cls = store.batches.firstWhere((b) => b.name == v).cls;
                    })),
            const Text('শ্রেণি (১–১২)', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(12, (i) {
                final sel = cls == i + 1;
                return InkWell(
                  onTap: () => setState(() => cls = i + 1),
                  borderRadius: BorderRadius.circular(99),
                  child: CircleAvatar(
                    radius: 19,
                    backgroundColor: sel ? cPrimaryContainer : cSurfaceContainer,
                    child: Text(bn(i + 1),
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: sel ? Colors.white : cOnSurfaceVariant)),
                  ),
                );
              }),
            ),
            const SizedBox(height: 6),
            Text(cls <= 5 ? 'সেকশন: প্রাইমারি (ক্লাস ১–৫)' : 'সেকশন: হাইস্কুল (ক্লাস ৬–১২)',
                style: const TextStyle(fontWeight: FontWeight.w800, color: cPrimaryContainer)),
            const SizedBox(height: 14),
            Field('শিক্ষার্থী আইডি (ম্যানুয়ালি লিখুন)',
                controller: idCtrl, hint: 'যেমন: U4-107', onChanged: (_) => setState(() {})),
            if (dupId)
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Row(children: [
                  Icon(Icons.warning_amber_outlined, color: cError, size: 18),
                  SizedBox(width: 6),
                  Expanded(
                      child: Text('এই আইডি আগেই আছে, অন্য আইডি দিন',
                          style: TextStyle(color: cError, fontWeight: FontWeight.w800))),
                ]),
              ),
            Field('রোল', controller: rollCtrl, hint: 'রোল নম্বর', keyboard: TextInputType.number),
          ]),
          sectionCard('শিক্ষার্থীর তথ্য', Icons.person_outline, [
            Field('নাম (বাংলা) *', controller: nameCtrl, hint: 'শিক্ষার্থীর পূর্ণ নাম'),
            const Text('স্কুল', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
            const SizedBox(height: 8),
            Seg(items: const ['BMSC', 'BLSC', 'অন্যান্য'], index: school, onChanged: (i) => setState(() => school = i)),
            const SizedBox(height: 14),
            if (school == 2)
              Field('স্কুলের নাম লিখুন', controller: schoolCtrl, hint: 'যেমন: বগুড়া জিলা স্কুল'),
            Field('জন্ম তারিখ', controller: dobCtrl, hint: 'দিন/মাস/বছর'),
            Drop('ধর্ম',
                value: religion,
                items: const ['ইসলাম', 'হিন্দু', 'খ্রিস্টান', 'বৌদ্ধ', 'অন্যান্য'],
                onChanged: (v) => setState(() => religion = v)),
            const Text('লিঙ্গ', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
            const SizedBox(height: 8),
            Seg(items: const ['ছেলে', 'মেয়ে'], index: gender, onChanged: (i) => setState(() => gender = i)),
            const SizedBox(height: 14),
            const Text('রক্তের গ্রুপ', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
            const SizedBox(height: 8),
            Row(children: [
              for (final g in ['A', 'B', 'AB', 'O'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => blood = g),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 48,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: blood == g ? cPrimaryContainer : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: blood == g ? cPrimaryContainer : cOutlineVariant),
                      ),
                      child: Text(g,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: blood == g ? Colors.white : cOnSurfaceVariant)),
                    ),
                  ),
                ),
              for (final sgn in ['+', '-'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => bloodSign = sgn),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 42,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: bloodSign == sgn ? cPrimaryContainer : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: bloodSign == sgn ? cPrimaryContainer : cOutlineVariant),
                      ),
                      child: Text(sgn,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: bloodSign == sgn ? Colors.white : cOnSurfaceVariant)),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 14),
            Field('হোয়াটসঅ্যাপ নম্বর', controller: whatsapp, hint: '01XXXXXXXXX', keyboard: TextInputType.phone),
            Field('বর্তমান ঠিকানা', controller: address, hint: 'বাসা/গ্রাম, এলাকা, বগুড়া', maxLines: 2),
          ]),
          sectionCard('অভিভাবকের তথ্য', Icons.family_restroom_outlined, [
            Field('অভিভাবকের নাম', controller: guardian, hint: 'অভিভাবকের পূর্ণ নাম'),
            Field('পিতার মোবাইল *', controller: fatherMob, hint: '01XXXXXXXXX', keyboard: TextInputType.phone),
            Field('মাতার মোবাইল', controller: motherMob, hint: '01XXXXXXXXX', keyboard: TextInputType.phone),
            Field('রেফার করেছেন', controller: refer, hint: 'কার মাধ্যমে এসেছেন'),
          ]),
          sectionCard('পেমেন্ট তথ্য', Icons.payments_outlined, [
            CardBox(
              color: cAmberBg,
              padding: const EdgeInsets.all(12),
              child: const Row(children: [
                Icon(Icons.info_outline, color: cAmber, size: 19),
                SizedBox(width: 8),
                Expanded(
                    child: Text('বেতন অগ্রিম পরিশোধযোগ্য',
                        style: TextStyle(fontWeight: FontWeight.w800, color: cTertiary))),
              ]),
            ),
            const SizedBox(height: 14),
            Field('ভর্তি ফি (টাকা)',
                controller: admFee, keyboard: TextInputType.number, onChanged: (_) => setState(() {})),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: cPrimaryContainer,
              value: gift,
              onChanged: (v) => setState(() => gift = v ?? false),
              title: const Text('গিফট দেওয়া হয়েছে', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            Field('মাসিক বেতন (টাকা)',
                controller: monFee, keyboard: TextInputType.number, onChanged: (_) => setState(() {})),
            Field('ভর্তির তারিখ', controller: admDate, hint: 'দিন/মাস/বছর'),
            Field('ডাউন পেমেন্ট (টাকা)',
                controller: downPay, keyboard: TextInputType.number, onChanged: (_) => setState(() {})),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('মোট ফি', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
              Text(tk(totalFee), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ]),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('বাকি (Due)', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
              Text(tk(due < 0 ? 0 : due),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: cError)),
            ]),
          ]),
          sectionCard('শর্তাবলী', Icons.gavel_outlined, [
            for (final t in [
              'নোট ফি ও মাসিক ফি জমা দেওয়ার পর অফেরতযোগ্য।',
              'নির্ধারিত সময়ের মধ্যে মাসিক ফি পরিশোধ করতে হবে।',
              'একাধিক মাসের বেতন বকেয়া থাকলে কোচিংয়ের সকল সুবিধা স্থগিত করা হবে।',
              'ভর্তির পর যেকোনো কারণে অনুপস্থিত থাকলেও প্রতি মাসের নির্ধারিত বেতন পরিশোধ করতে হবে।',
              'প্রতিষ্ঠানের নিয়ম-কানুন মেনে চলতে হবে এবং শৃঙ্খলা বজায় রাখতে হবে।',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 7),
                    child: CircleAvatar(radius: 3.5, backgroundColor: cPrimaryContainer),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.45))),
                ]),
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: cPrimaryContainer,
              value: agree,
              onChanged: (v) => setState(() => agree = v ?? false),
              title: const Text('আমি সত্য তথ্য প্রদান করেছি ও শর্তে সম্মত',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ]),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) {
                toast(context, 'শিক্ষার্থীর নাম দিন');
                return;
              }
              if (idCtrl.text.trim().isEmpty) {
                toast(context, 'শিক্ষার্থী আইডি ম্যানুয়ালি লিখুন');
                return;
              }
              if (dupId) {
                toast(context, 'এই আইডি আগেই আছে, অন্য আইডি দিন');
                return;
              }
              if (!agree) {
                toast(context, 'শর্তাবলীতে সম্মতির টিক দিন');
                return;
              }
              final dueAmt = due < 0 ? 0 : due;
              store.students.insert(
                0,
                Student(nameCtrl.text.trim(), idCtrl.text.trim(), batch, cls,
                    whatsapp.text.trim().isEmpty ? fatherMob.text.trim() : whatsapp.text.trim(),
                    dueAmt, [0, 0, 0, 0, 0, 0]),
              );
              final b = store.batches.firstWhere((e) => e.name == batch);
              b.count++;
              if (dueAmt > 0) {
                if (cls <= 5) {
                  store.dueP += dueAmt;
                  store.dueCountP++;
                } else {
                  store.dueH += dueAmt;
                  store.dueCountH++;
                }
              }
              bump();
              toast(context, 'ভর্তি সম্পন্ন: ${nameCtrl.text.trim()} (${cls <= 5 ? 'প্রাইমারি' : 'হাইস্কুল'} সেকশন)');
              Navigator.pop(context);
            },
            child: const Text('ভর্তি সম্পন্ন করুন'),
          ),
        ],
      ),
    );
  }
}

// ---------- batches (admin add) ----------
class BatchesScreen extends StatefulWidget {
  const BatchesScreen({super.key});
  @override
  State<BatchesScreen> createState() => _BatchesScreenState();
}

class _BatchesScreenState extends State<BatchesScreen> {
  final name = TextEditingController();
  int cls = 8;
  final time = TextEditingController();
  final admFee = TextEditingController();
  final monFee = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: subBar(context, 'ব্যাচ ব্যবস্থাপনা', sub: 'ABC UNIT-4 · মোট ${bn(store.batches.length)}টি ব্যাচ'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          CardBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('নতুন ব্যাচ যোগ করুন', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: cPrimary)),
              const SizedBox(height: 14),
              Field('ব্যাচের নাম', controller: name, hint: 'যেমন: Falcon'),
              const Text('ক্লাস (১–১২)', style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(12, (i) {
                  final sel = cls == i + 1;
                  return InkWell(
                    onTap: () => setState(() => cls = i + 1),
                    child: CircleAvatar(
                      radius: 19,
                      backgroundColor: sel ? cPrimaryContainer : cSurfaceContainer,
                      child: Text(bn(i + 1),
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: sel ? Colors.white : cOnSurfaceVariant)),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              Field('সময় ও দিন', controller: time, hint: 'যেমন: শনি–বৃহঃ, বিকাল ৪টা'),
              Row(children: [
                Expanded(child: Field('ভর্তি ফি', controller: admFee, keyboard: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: Field('মাসিক বেতন', controller: monFee, keyboard: TextInputType.number)),
              ]),
              FilledButton.icon(
                onPressed: () {
                  if (name.text.trim().isEmpty) {
                    toast(context, 'ব্যাচের নাম দিন');
                    return;
                  }
                  store.batches.add(Batch(
                    name.text.trim(),
                    cls,
                    0,
                    time.text.trim().isEmpty ? 'সময় পরে ঠিক হবে' : time.text.trim(),
                    int.tryParse(admFee.text) ?? 0,
                    int.tryParse(monFee.text) ?? 0,
                  ));
                  bump();
                  toast(context, 'ব্যাচ যোগ হয়েছে: ${name.text.trim()}');
                  setState(() => name.clear());
                },
                icon: const Icon(Icons.add),
                label: const Text('ব্যাচ যোগ করুন'),
              ),
            ]),
          ),
          const SecTitle('চলমান ব্যাচ'),
          for (final b in store.batches)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: b.primary ? const Color(0xFFE1F0FA) : const Color(0xFFE3F0E6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.class_outlined,
                        color: b.primary ? const Color(0xFF1565C0) : cPrimaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${b.name} — ক্লাস ${bn(b.cls)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      Text('${bn(b.time)} · ${bn(b.count)} জন · মাসিক ${tk(b.monFee)}',
                          style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                    ]),
                  ),
                  Pill(b.primary ? 'প্রাইমারি' : 'হাইস্কুল',
                      bg: b.primary ? const Color(0xFFE1F0FA) : const Color(0xFFE3F0E6),
                      fg: b.primary ? const Color(0xFF1565C0) : cPrimaryContainer),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- teachers (subject-based) ----------
class TeachersScreen extends StatefulWidget {
  const TeachersScreen({super.key});
  @override
  State<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends State<TeachersScreen> {
  final name = TextEditingController();
  String subject = 'পদার্থ';
  final classes = TextEditingController();
  final phone = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: subBar(context, 'শিক্ষক তালিকা', sub: 'ABC UNIT-4 · বিষয়ভিত্তিক শিক্ষক'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          CardBox(
            color: cSurfaceLow,
            child: const Text('শিক্ষক ব্যাচভিত্তিক নন — প্রত্যেকে নিজের বিষয় পড়ান নির্দিষ্ট ক্লাসে, নম্বর এন্ট্রিও শুধু নিজের বিষয়ের।',
                style: TextStyle(fontWeight: FontWeight.w700, color: cOnSurfaceVariant)),
          ),
          const SecTitle('শিক্ষকগণ'),
          for (final t in store.teachers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Avatar(t.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      Text('${t.subject} শিক্ষক · ${bn(t.classes)}',
                          style: const TextStyle(color: cOnSurfaceVariant, fontSize: 12.5)),
                      Text(t.phone, style: const TextStyle(color: cOutline, fontSize: 12.5)),
                    ]),
                  ),
                  Pill(t.subject, bg: cSecondaryContainer, fg: cPrimary),
                ]),
              ),
            ),
          const SecTitle('নতুন শিক্ষক যোগ করুন'),
          CardBox(
            child: Column(children: [
              Field('শিক্ষকের নাম', controller: name, hint: 'পূর্ণ নাম'),
              Drop('বিষয়',
                  value: subject,
                  items: const ['বাংলা', 'ইংরেজি', 'পদার্থ', 'রসায়ন', 'উচ্চতর গণিত', 'গণিত', 'আইসিটি', 'জীববিজ্ঞান'],
                  onChanged: (v) => setState(() => subject = v)),
              Field('কোন ক্লাসে পড়াবেন', controller: classes, hint: 'যেমন: ক্লাস ৯–১০'),
              Field('মোবাইল নম্বর', controller: phone, hint: '01XXXXXXXXX', keyboard: TextInputType.phone),
              FilledButton.icon(
                onPressed: () {
                  if (name.text.trim().isEmpty) {
                    toast(context, 'শিক্ষকের নাম দিন');
                    return;
                  }
                  store.teachers.add(Teacher(name.text.trim(), subject,
                      classes.text.trim().isEmpty ? 'ক্লাস পরে ঠিক হবে' : classes.text.trim(),
                      phone.text.trim()));
                  bump();
                  toast(context, 'শিক্ষক যোগ হয়েছে: ${name.text.trim()} ($subject)');
                  setState(() => name.clear());
                },
                icon: const Icon(Icons.add),
                label: const Text('শিক্ষক যোগ করুন'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// ---------- notices ----------
class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});
  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  final ctrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: subBar(context, 'নোটিশ', sub: 'ABC UNIT-4'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          for (final n in store.notices)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: cAmberBg, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.campaign_outlined, color: cAmber, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(n, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.45))),
                ]),
              ),
            ),
          const SecTitle('নতুন নোটিশ'),
          CardBox(
            child: Column(children: [
              Field('নোটিশ লিখুন', controller: ctrl, hint: 'নোটিশের লেখা', maxLines: 3),
              FilledButton.icon(
                onPressed: () {
                  if (ctrl.text.trim().isEmpty) {
                    toast(context, 'নোটিশ লিখুন');
                    return;
                  }
                  store.notices.insert(0, ctrl.text.trim());
                  bump();
                  toast(context, 'নোটিশ প্রকাশিত হয়েছে');
                  setState(() => ctrl.clear());
                },
                icon: const Icon(Icons.campaign_outlined),
                label: const Text('নোটিশ প্রকাশ করুন'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// ---------- student profile ----------
class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final me = store.me;
    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(children: [
            Expanded(child: Text(k, style: const TextStyle(color: cOnSurfaceVariant, fontWeight: FontWeight.w700))),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
        );
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: [
          homeHeader(context, 'প্রোফাইল', 'ABC UNIT-4 · শিক্ষার্থী'),
          const SizedBox(height: 12),
          CardBox(
            child: Column(children: [
              const Logo(size: 72),
              const SizedBox(height: 10),
              Text(me.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text('রোল ${me.roll} · ${me.batch} · ক্লাস ${bn(me.cls)}',
                  style: const TextStyle(color: cOnSurfaceVariant, fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(height: 14),
          CardBox(
            child: Column(children: [
              row('মোবাইল', me.phone),
              row('সেকশন', me.primary ? 'প্রাইমারি' : 'হাইস্কুল'),
              row('বকেয়া', me.due == 0 ? 'নেই' : tk(me.due)),
              row('ব্যাচে মেধাক্রম', posBn(store.rankIn(me, store.batchStudents(me.batch)))),
              row('ক্লাসে মেধাক্রম', posBn(store.rankIn(me, store.classStudents(me.cls)))),
            ]),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => go(context, const MarksheetScreen()),
            icon: const Icon(Icons.description_outlined),
            label: const Text('আমার মার্কশিট দেখুন'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const LoginScreen())),
            style: OutlinedButton.styleFrom(
              foregroundColor: cError,
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: cErrorContainer),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('লগআউট', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
