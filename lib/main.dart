import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth.dart';
import 'config.dart';
import 'data.dart';
import 'ota.dart';
import 'pages_accounts.dart';
import 'pages_more.dart';
import 'pages_results.dart';
import 'pages_student.dart';
import 'pages_students.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const AbcApp());
}

class AbcApp extends StatelessWidget {
  const AbcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ABC Unit-4',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'HindSiliguri',
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
            seedColor: primary, primary: primary, surface: bg),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: onSurface,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
              fontFamily: 'HindSiliguri',
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: onSurface),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: primary.withValues(alpha: .13),
          labelTextStyle: WidgetStateProperty.resolveWith((states) =>
              TextStyle(
                fontFamily: 'HindSiliguri',
                fontSize: 12,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w700
                    : FontWeight.w500,
                color:
                    states.contains(WidgetState.selected) ? primary : muted,
              )),
        ),
      ),
      home: const RootPage(),
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool checking = true;
  bool loggedIn = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final user = sb.auth.currentUser;
      if (user != null) {
        final profile = await loadProfile(user);
        if (profile != null && profile['active'] != false) {
          store.profile = profile;
          store.role = str(profile['role']);
          await store.loadAll();
          if (mounted) {
            setState(() {
              loggedIn = true;
              checking = false;
            });
          }
          return;
        }
        await sb.auth.signOut();
      }
      final prefs = await SharedPreferences.getInstance();
      final sid = prefs.getString('abc_student_id');
      final sphone = prefs.getString('abc_student_phone');
      if (sid != null && sphone != null) {
        final portal = await fetchPortal(sid, sphone);
        if (portal != null) {
          store.portal = portal;
          store.role = 'student';
          if (mounted) {
            setState(() {
              loggedIn = true;
              checking = false;
            });
          }
          return;
        }
      }
    } catch (_) {
      // নেটওয়ার্ক/সেশন সমস্যা হলে লগইন পেজেই যাবে
    }
    if (mounted) setState(() => checking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/logo.png', width: 96, height: 96),
            const SizedBox(height: 18),
            const CircularProgressIndicator(color: primary),
            const SizedBox(height: 12),
            const Text('ABC UNIT-4 লোড হচ্ছে…',
                style: TextStyle(color: muted, fontWeight: FontWeight.w600)),
          ]),
        ),
      );
    }
    if (!loggedIn) {
      return LoginPage(onDone: () => setState(() => loggedIn = true));
    }
    return ShellPage(onLogout: () => setState(() => loggedIn = false));
  }
}

class ShellPage extends StatefulWidget {
  final VoidCallback onLogout;
  const ShellPage({super.key, required this.onLogout});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int index = 0;
  bool otaChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!otaChecked && mounted) {
        otaChecked = true;
        checkForUpdate(context);
      }
    });
  }

  Future<void> _logout() async {
    if (!await confirmDlg(context, 'লগআউট করবেন?', 'আবার লগইন করতে হবে।')) {
      return;
    }
    await doLogout();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final role = store.role;
    final List<Widget> pages;
    final List<NavigationDestination> dests;
    if (role == 'student') {
      pages = const [
        StudentHomePage(),
        StudentRoutinePage(),
        StudentResultsPage(),
        StudentProfileTab(),
      ];
      dests = const [
        NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'হোম'),
        NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'রুটিন'),
        NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'ফলাফল'),
        NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'প্রোফাইল'),
      ];
    } else if (role == 'teacher') {
      pages = [
        TeacherHomePage(onTab: (i) => setState(() => index = i)),
        const ExamsPage(),
        const AttendancePage(),
        MorePage(onLogout: _logout),
      ];
      dests = const [
        NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'হোম'),
        NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'ফলাফল এন্ট্রি'),
        NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'উপস্থিতি'),
        NavigationDestination(
            icon: Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'আরও'),
      ];
    } else {
      pages = [
        AdminHomePage(onTab: (i) => setState(() => index = i)),
        const StudentsPage(),
        const AttendancePage(),
        const AccountsPage(),
        MorePage(onLogout: _logout),
      ];
      dests = const [
        NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'হোম'),
        NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'শিক্ষার্থী'),
        NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'উপস্থিতি'),
        NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'হিসাব'),
        NavigationDestination(
            icon: Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'আরও'),
      ];
    }
    if (index >= pages.length) index = 0;
    return Scaffold(
      body: SafeArea(
        child: role == 'student'
            ? Column(children: [
                Expanded(child: IndexedStack(index: index, children: pages)),
                if (index == 3)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        label: const Text('লগআউট'),
                        style:
                            OutlinedButton.styleFrom(foregroundColor: errColor),
                      ),
                    ),
                  ),
              ])
            : IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: dests,
      ),
    );
  }
}

Widget quickTile(IconData icon, String label, Color tint, VoidCallback onTap) =>
    Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE1E8E0)),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: tint.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: tint, size: 24),
            ),
            const SizedBox(height: 7),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
          ]),
        ),
      ),
    );

Widget quickGrid(List<Widget> tiles) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: .82,
        children: tiles,
      ),
    );

/* ---------------- অ্যাডমিন হোম (পরিষ্কার) ---------------- */
class AdminHomePage extends StatelessWidget {
  final ValueChanged<int> onTab;
  const AdminHomePage({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final acc = store.sectionAccounts('all');
        final todayAtt =
            store.attendance.where((a) => a['date'] == todayStr()).toList();
        final present = todayAtt.where((a) => a['status'] == 'present').length;
        final absent = todayAtt.where((a) => a['status'] == 'absent').length;
        final leave = todayAtt.where((a) => a['status'] == 'leave').length;
        final attPct =
            todayAtt.isEmpty ? 0.0 : present / todayAtt.length * 100;
        void push(Widget p) =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => p));
        return RefreshIndicator(
          onRefresh: store.loadAll,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            pageHead(
              'স্বাগতম, পরিচালক',
              'ABC UNIT-4 · ${str(store.profile?['name'])}',
              IconButton(
                icon: Badge(
                  isLabelVisible: store.notices.isNotEmpty,
                  child: const Icon(Icons.notifications_outlined),
                ),
                onPressed: () => push(const NoticesPage()),
              ),
            ),
            smsHeroCard(context, onTap: () => push(const SmsPage())),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.85,
                children: [
                  statCard('মোট শিক্ষার্থী',
                      '${bn(store.activeStudents.length)} জন',
                      Icons.groups_outlined, primaryContainer),
                  statCard(
                      'মোট ব্যাচ',
                      '${bn(store.batches.where((b) => b['active'] == true).length)}টি',
                      Icons.layers_outlined,
                      secondary),
                  statCard('মোট বকেয়া', money(acc['dues']),
                      Icons.hourglass_bottom, const Color(0xFFB45309)),
                  statCard('এ মাসের আদায়', money(acc['monthIncome']),
                      Icons.trending_up, primary),
                ],
              ),
            ),
            card(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Expanded(
                        child: Text('আজকের উপস্থিতি',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                      Text('${bn(attPct.toStringAsFixed(1))}%',
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: primary)),
                    ]),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: (attPct / 100).clamp(0, 1),
                        minHeight: 9,
                        backgroundColor: surfaceLow,
                        color: primaryContainer,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, children: [
                      pill('উপস্থিত ${bn(present)}', primaryContainer),
                      pill('অনুপস্থিত ${bn(absent)}', errColor),
                      pill('ছুটি ${bn(leave)}', const Color(0xFFB45309)),
                      if (todayAtt.isEmpty)
                        const Text('আজ এখনো হাজিরা নেওয়া হয়নি',
                            style: TextStyle(color: muted, fontSize: 12.5)),
                    ]),
                  ]),
            ),
            pageHead('দ্রুত কাজ'),
            quickGrid([
              quickTile(Icons.fact_check_outlined, 'উপস্থিতি',
                  primaryContainer, () => onTab(2)),
              quickTile(Icons.person_add_alt, 'ভর্তি', secondary,
                  () => push(const AdmissionPage())),
              quickTile(Icons.payments_outlined, 'ফি সংগ্রহ',
                  const Color(0xFFB45309), () => push(const FeeCollectPage())),
              quickTile(Icons.calendar_month_outlined, 'রুটিন',
                  const Color(0xFF5E3700), () => push(const RoutinePage())),
            ]),
          ]),
        );
      },
    );
  }
}

/* ---------------- শিক্ষক হোম ---------------- */
class TeacherHomePage extends StatelessWidget {
  final ValueChanged<int> onTab;
  const TeacherHomePage({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final p = store.profile;
        final classes =
            ((p?['classes'] as List?) ?? []).map((x) => bn(x)).join(', ');
        final today = store.routine
            .where((r) =>
                r['day'] == todayDayName() &&
                (r['teacher_id'] == p?['id'] || r['subject'] == p?['subject']))
            .toList()
          ..sort(
              (a, b) => str(a['start_time']).compareTo(str(b['start_time'])));
        void push(Widget page) =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        return RefreshIndicator(
          onRefresh: store.loadAll,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            pageHead('স্বাগতম, ${str(p?['name'])}',
                '${str(p?['subject'])} শিক্ষক · ক্লাস $classes'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Expanded(
                    child: statCard('আমার বিষয়', str(p?['subject']),
                        Icons.menu_book_outlined, primaryContainer)),
                const SizedBox(width: 10),
                Expanded(
                    child: statCard('আজকের ক্লাস', '${bn(today.length)}টি',
                        Icons.schedule, secondary)),
              ]),
            ),
            pageHead('আজকের আমার ক্লাস', todayDayName()),
            if (today.isEmpty) emptyState('আজ আপনার কোনো ক্লাস নেই'),
            for (final r in today)
              card(
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: primary.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.schedule, color: primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              '${str(r['subject'])} · ${str(store.batchById(r['batch_id'])?['name'])}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15.5)),
                          Text(
                              '${bn(r['start_time'])} – ${bn(r['end_time'])}${str(r['room']).isNotEmpty ? ' · রুম ${bn(r['room'])}' : ''}',
                              style: const TextStyle(
                                  color: muted, fontSize: 12.5)),
                        ]),
                  ),
                ]),
              ),
            pageHead('দ্রুত কাজ'),
            quickGrid([
              quickTile(Icons.edit_note, 'নম্বর এন্ট্রি', primaryContainer,
                  () => onTab(1)),
              quickTile(Icons.fact_check_outlined, 'উপস্থিতি', secondary,
                  () => onTab(2)),
              quickTile(Icons.description_outlined, 'শীট প্রদান',
                  const Color(0xFF5E3700), () => push(const SheetsPage())),
              quickTile(Icons.calendar_month_outlined, 'রুটিন',
                  const Color(0xFFB45309), () => push(const RoutinePage())),
            ]),
          ]),
        );
      },
    );
  }
}

/* ---------------- আরও ---------------- */
class MorePage extends StatelessWidget {
  final VoidCallback onLogout;
  const MorePage({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    void push(Widget p) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => p));
    final admin = store.isAdmin;
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final items = <(IconData, String, String, Color, VoidCallback)>[
          if (admin)
            (Icons.person_add_alt, 'ভর্তি ফরম', 'নতুন শিক্ষার্থী ভর্তি',
                primaryContainer, () => push(const AdmissionPage())),
          if (admin)
            (Icons.payments_outlined, 'ফি সংগ্রহ', 'রোল/আইডি দিয়ে ফি নিন',
                const Color(0xFFB45309), () => push(const FeeCollectPage())),
          (Icons.description_outlined, 'শীট প্রদান',
              'ব্যাচভিত্তিক লেকচার শীট বিতরণ', const Color(0xFF5E3700),
              () => push(const SheetsPage())),
          if (admin)
            (Icons.layers_outlined, 'ব্যাচ', 'ব্যাচ যোগ ও সম্পাদনা', secondary,
                () => push(const BatchesPage())),
          (Icons.school_outlined, 'শিক্ষক', 'বিষয়ভিত্তিক শিক্ষক তালিকা',
              primaryContainer, () => push(const TeachersPage())),
          (Icons.calendar_month_outlined, 'রুটিন', 'ক্লাস রুটিন', secondary,
              () => push(const RoutinePage())),
          (Icons.assignment_outlined, 'পরীক্ষা ও ফলাফল',
              'নম্বর এন্ট্রি, মেধাক্রম, মার্কশিট', primary,
              () => push(const ExamsPage())),
          (Icons.sms_outlined, 'এসএমএস সেন্টার',
              'ব্যালেন্স ${bn(store.smsBalance)}টি · বার্তা পাঠান',
              primaryContainer, () => push(const SmsPage())),
          (Icons.campaign_outlined, 'নোটিশ', 'নোটিশ প্রকাশ ও তালিকা',
              const Color(0xFFB45309), () => push(const NoticesPage())),
          if (admin)
            (Icons.history, 'কার্যক্রম লগ', 'কে কী করেছেন দেখুন', muted,
                () => push(const ActivityLogPage())),
          (Icons.system_update_alt, 'অ্যাপ আপডেট',
              'বর্তমান v${bn(appVersionName)} · আপডেট চেক', secondary,
              () => push(const UpdatePage())),
          (Icons.settings_outlined, 'সেটিংস', 'কোড, SMS ব্যালেন্স, ব্যাকাপ',
              muted, () => push(const SettingsPage())),
        ];
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            pageHead('আরও',
                '${str(store.profile?['name'])} · ${admin ? 'অ্যাডমিন' : 'শিক্ষক'}'),
            for (final (icon, title, sub, tint, onTap) in items)
              card(
                onTap: onTap,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: tint.withValues(alpha: .13),
                        borderRadius: BorderRadius.circular(12)),
                    child: Icon(icon, color: tint, size: 22),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15.5)),
                          Text(sub,
                              style: const TextStyle(
                                  color: muted, fontSize: 12.5)),
                        ]),
                  ),
                  const Icon(Icons.chevron_right, color: muted),
                ]),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                label: const Text('লগআউট'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: errColor,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text('ABC শিক্ষা পরিবার ইউনিট-৪ · v${bn(appVersionName)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, fontSize: 12)),
            ),
          ],
        );
      },
    );
  }
}
