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
import 'super_admin.dart';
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
      theme: _khataTheme(),
      home: const RootPage(),
    );
  }
}


/// কোচিং খাতা সাদা খাতা থিম — ফন্ট স্কেল হুবহু কোচিং খাতার মতো
/// (টাইটেল 20-21, সেকশন 17.5, লিস্ট 16, বডি 14.5, ছোট 12.5-13)
ThemeData _khataTheme() {
  const ff = 'HindSiliguri';
  OutlineInputBorder ob(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w));
  const tt = TextTheme(
    displayLarge: TextStyle(fontFamily: ff, fontSize: 28, fontWeight: FontWeight.w800, color: onSurface),
    headlineLarge: TextStyle(fontFamily: ff, fontSize: 24, fontWeight: FontWeight.w800, color: onSurface),
    headlineMedium: TextStyle(fontFamily: ff, fontSize: 21, fontWeight: FontWeight.w800, color: onSurface),
    titleLarge: TextStyle(fontFamily: ff, fontSize: 20, fontWeight: FontWeight.w800, color: onSurface),
    titleMedium: TextStyle(fontFamily: ff, fontSize: 17.5, fontWeight: FontWeight.w800, color: onSurface),
    titleSmall: TextStyle(fontFamily: ff, fontSize: 16, fontWeight: FontWeight.w700, color: onSurface),
    bodyLarge: TextStyle(fontFamily: ff, fontSize: 16, color: onSurface),
    bodyMedium: TextStyle(fontFamily: ff, fontSize: 14.5, color: onSurface),
    bodySmall: TextStyle(fontFamily: ff, fontSize: 13, color: muted),
    labelLarge: TextStyle(fontFamily: ff, fontSize: 14, fontWeight: FontWeight.w700, color: onSurface),
    labelMedium: TextStyle(fontFamily: ff, fontSize: 13, fontWeight: FontWeight.w600, color: muted),
    labelSmall: TextStyle(fontFamily: ff, fontSize: 12.5, fontWeight: FontWeight.w700, color: muted),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: ff,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
        seedColor: primary, primary: primary, surface: bg, error: errColor),
    textTheme: tt,
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      foregroundColor: onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontFamily: ff,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: onSurface),
    ),
    cardTheme: CardTheme(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: outline)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: ob(outline),
      enabledBorder: ob(outline),
      focusedBorder: ob(primary, 2),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(fontFamily: ff, color: muted, fontSize: 15),
      labelStyle: const TextStyle(
          fontFamily: ff, color: muted, fontSize: 14, fontWeight: FontWeight.w600),
      floatingLabelStyle: const TextStyle(
          fontFamily: ff, color: primary, fontSize: 14, fontWeight: FontWeight.w700),
      helperStyle: const TextStyle(fontFamily: ff, color: muted, fontSize: 13),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
            fontFamily: ff, fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        backgroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        side: const BorderSide(color: outline, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
            fontFamily: ff, fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: const TextStyle(
            fontFamily: ff, fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: primary,
      side: const BorderSide(color: outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      labelStyle: const TextStyle(
          fontFamily: ff, color: onSurface, fontSize: 14.5, fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(
          fontFamily: ff, color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
      checkmarkColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: surfaceLow,
        foregroundColor: onSurface,
        selectedBackgroundColor: primary,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: outline),
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(
            fontFamily: ff, fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: paleGreen,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((st) => TextStyle(
          fontFamily: ff,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: st.contains(WidgetState.selected) ? primaryContainer : muted)),
    ),
    listTileTheme: const ListTileThemeData(
      minTileHeight: 64,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      titleTextStyle: TextStyle(
          fontFamily: ff, fontSize: 16, fontWeight: FontWeight.w600, color: onSurface),
      subtitleTextStyle: TextStyle(fontFamily: ff, fontSize: 13, color: muted),
    ),
    dividerTheme: const DividerThemeData(color: outline, thickness: 1),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected) ? primary : const Color(0xFFD8D2C0)),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: const TextStyle(
          fontFamily: ff, fontSize: 18, fontWeight: FontWeight.w700, color: onSurface),
      contentTextStyle: const TextStyle(
          fontFamily: ff, fontSize: 15, height: 1.4, color: onSurface),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: primary,
      contentTextStyle:
          const TextStyle(fontFamily: ff, fontSize: 14, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    tabBarTheme: const TabBarTheme(
      labelColor: primary,
      unselectedLabelColor: muted,
      indicatorColor: primary,
      labelStyle: TextStyle(fontFamily: ff, fontSize: 15, fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontFamily: ff, fontSize: 15, fontWeight: FontWeight.w600),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      textStyle: TextStyle(fontFamily: ff, fontSize: 16, color: onSurface),
    ),
  );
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
    await store.loadConfig();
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
      if (sid != null && sphone != null && store.featureOn('student_portal')) {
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
  String? _lastEffRole;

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

  String get _viewLabel => switch (store.viewAs) {
        'admin' => 'পরিচালক',
        'teacher' => 'শিক্ষক',
        'staff' => 'স্টাফ',
        'student' => 'শিক্ষার্থী',
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        // রক্ষণাবেক্ষণ মোড: সুপার অ্যাডমিন (টেস্ট মোড ছাড়া) ছাড়া সবাই বন্ধ বার্তা
        if (store.config.maintenance &&
            !(store.isSuper && store.viewAs == null)) {
          return Scaffold(
            body: SafeArea(
              child: Column(children: [
                if (store.viewAs != null) _testBanner(),
                Expanded(child: _maintenanceBody()),
              ]),
            ),
          );
        }
        final role = store.effRole;
        if (role != _lastEffRole) {
          _lastEffRole = role;
          index = 0;
        }
        final List<Widget> pages;
        final List<(IconData, String)> nav;
        if (role == 'student') {
          pages = const [
            StudentHomePage(),
            StudentRoutinePage(),
            StudentResultsPage(),
            StudentProfileTab(),
          ];
          nav = const [
            (Icons.home_outlined, 'হোম'),
            (Icons.calendar_month_outlined, 'রুটিন'),
            (Icons.bar_chart_outlined, 'ফলাফল'),
            (Icons.person_outline, 'প্রোফাইল'),
          ];
        } else if (role == 'teacher') {
          pages = [
            TeacherHomePage(onTab: (i) => setState(() => index = i)),
            const ExamsPage(),
            const AttendancePage(),
            MorePage(onLogout: _logout),
          ];
          nav = const [
            (Icons.home_outlined, 'হোম'),
            (Icons.edit_note_outlined, 'ফলাফল এন্ট্রি'),
            (Icons.fact_check_outlined, 'উপস্থিতি'),
            (Icons.more_horiz, 'আরও'),
          ];
        } else if (role == 'staff') {
          pages = [
            StaffHomePage(onTab: (i) => setState(() => index = i)),
            const StudentsPage(),
            const AccountsPage(),
            MorePage(onLogout: _logout),
          ];
          nav = const [
            (Icons.home_outlined, 'হোম'),
            (Icons.groups_outlined, 'শিক্ষার্থী'),
            (Icons.account_balance_wallet_outlined, 'হিসাব'),
            (Icons.more_horiz, 'আরও'),
          ];
        } else {
          pages = [
            AdminHomePage(onTab: (i) => setState(() => index = i)),
            const StudentsPage(),
            const AttendancePage(),
            const AccountsPage(),
            MorePage(onLogout: _logout),
          ];
          nav = const [
            (Icons.home_outlined, 'হোম'),
            (Icons.groups_outlined, 'শিক্ষার্থী'),
            (Icons.fact_check_outlined, 'উপস্থিতি'),
            (Icons.account_balance_wallet_outlined, 'হিসাব'),
            (Icons.more_horiz, 'আরও'),
          ];
        }
        if (index >= pages.length) index = 0;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(children: [
              if (store.viewAs != null) _testBanner(),
              Expanded(child: IndexedStack(index: index, children: pages)),
              if (role == 'student' && index == 3 && store.viewAs == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
            ]),
          ),
          bottomNavigationBar: PillBottomNav(
            items: nav,
            index: index,
            onTap: (i) => setState(() => index = i),
          ),
        );
      },
    );
  }

  Widget _testBanner() => Material(
        color: const Color(0xFFB45309),
        child: InkWell(
          onTap: () {
            store.setViewAs(null);
            toast(context, 'সুপার অ্যাডমিন ভিউতে ফিরেছেন।');
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(children: [
              const Icon(Icons.visibility_outlined,
                  color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                    'টেস্ট মোড: $_viewLabel হিসেবে দেখছেন · আসল ডেটা',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99)),
                child: const Text('সুপার অ্যাডমিনে ফিরুন',
                    style: TextStyle(
                        color: Color(0xFFB45309),
                        fontWeight: FontWeight.w800,
                        fontSize: 13)),
              ),
            ]),
          ),
        ),
      );

  Widget _maintenanceBody() => Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/logo.png', width: 84, height: 84),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                  color: paleGreen, shape: BoxShape.circle),
              child:
                  const Icon(Icons.construction, color: primary, size: 34),
            ),
            const SizedBox(height: 16),
            const Text('রক্ষণাবেক্ষণ চলছে',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
                'ABC UNIT-4 অ্যাপে এখন রক্ষণাবেক্ষণের কাজ চলছে।\nকিছুক্ষণ পর আবার চেষ্টা করুন। ধন্যবাদ।',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.45)),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => store.loadConfig(),
              icon: const Icon(Icons.refresh),
              label: const Text('আবার চেষ্টা করুন'),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, size: 22),
              label: const Text('লগআউট'),
              style: TextButton.styleFrom(foregroundColor: errColor),
            ),
          ]),
        ),
      );
}

void _push(BuildContext context, Widget p) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => p));

Widget _quickRow(List<Widget> tiles) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: tiles[i]),
          ],
        ],
      ),
    );

/* ---------------- অ্যাডমিন হোম (Design B) ---------------- */
class AdminHomePage extends StatelessWidget {
  final ValueChanged<int> onTab;
  const AdminHomePage({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final acc = store.sectionAccounts('all');
        final active = store.activeStudents;
        final primaryCount =
            active.where((s) => sectionOf(s['class_level']) == 'primary').length;
        final highCount = active.length - primaryCount;
        final dueStudents =
            active.where((s) => store.studentDue(s).due > 0).length;
        final todayAtt =
            store.attendance.where((a) => a['date'] == todayStr()).toList();
        final present = todayAtt.where((a) => a['status'] == 'present').length;
        final absent = todayAtt.where((a) => a['status'] == 'absent').length;
        final leave = todayAtt.where((a) => a['status'] == 'leave').length;
        final attPct =
            todayAtt.isEmpty ? 0.0 : present / todayAtt.length * 100;
        final recent = store.payments.take(5).toList();
        return RefreshIndicator(
          onRefresh: store.loadAll,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            CurveHeader(
                title: 'ABC UNIT-4',
                titleSize: 20,
                subtitle: 'কোচিং ব্যবস্থাপনা',
                leading: headerLogo(),
                bottomPad: 6,
                actions: [
                  if (store.isSuper && store.viewAs == null)
                    headerIconBtn(Icons.shield_outlined,
                        () => _push(context, const SuperAdminPage()),
                        tooltip: 'সুপার অ্যাডমিন প্যানেল'),
                  if (store.featureOn('sms')) ...[
                    const SizedBox(width: 8),
                    smsPill(() => _push(context, const SmsPage())),
                  ],
                  headerIconBtn(
                    Icons.notifications_outlined,
                    () => store.featureOn('notice')
                        ? _push(context, const NoticesPage())
                        : toast(context, 'নোটিশ এখন বন্ধ আছে।', error: true),
                    dot: store.notices.isNotEmpty,
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'স্বাগতম, ${store.isSuper && store.viewAs == null ? 'সুপার অ্যাডমিন' : 'পরিচালক'}',
                        style: const TextStyle(
                            fontSize: 21, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                        '${fmtDate(todayStr())} · আজকের সারসংক্ষেপ${str(store.profile?['name']).isEmpty ? '' : ' · ${str(store.profile?['name'])}'}',
                        style: const TextStyle(color: muted, fontSize: 13)),
                  ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      child: statCard(
                          'মোট শিক্ষার্থী',
                          '${bn(active.length)} জন',
                          Icons.groups_outlined,
                          primary,
                          sub:
                              'প্রাইমারি ${bn(primaryCount)}\nহাইস্কুল ও কলেজ ${bn(highCount)}')),
                  const SizedBox(width: 14),
                  Expanded(
                      child: statCard('এ মাসে আদায়',
                          money(acc['monthIncome']),
                          Icons.payments_outlined, primary,
                          sub: monthLabel(monthKey()))),
                ]),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      child: statCard('মোট বকেয়া', money(acc['dues']),
                          Icons.hourglass_bottom, errColor,
                          sub: '${bn(dueStudents)} জন শিক্ষার্থীর কাছে')),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: cardBorder,
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                  width: 4,
                                  decoration: BoxDecoration(
                                      color: primary,
                                      borderRadius:
                                          BorderRadius.circular(99))),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Row(children: [
                                        Icon(Icons.fact_check_outlined,
                                            size: 20, color: primary),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text('আজকের উপস্থিতি',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  color: muted,
                                                  fontSize: 13,
                                                  fontWeight:
                                                      FontWeight.w600)),
                                        ),
                                      ]),
                                      const SizedBox(height: 6),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                            todayAtt.isEmpty
                                                ? '—'
                                                : '${bn(attPct.toStringAsFixed(1))}%',
                                            maxLines: 1,
                                            style: const TextStyle(
                                                fontSize: 26,
                                                height: 1.1,
                                                fontWeight: FontWeight.w800)),
                                      ),
                                      const SizedBox(height: 8),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(99),
                                        child: LinearProgressIndicator(
                                          value: (attPct / 100).clamp(0, 1),
                                          minHeight: 7,
                                          backgroundColor: surfaceLow,
                                          color: primary,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                          todayAtt.isEmpty
                                              ? 'আজ এখনো হাজিরা নেওয়া হয়নি'
                                              : '✓ উপস্থিত ${bn(present)} · ✕ অনুপস্থিত ${bn(absent)} · ছুটি ${bn(leave)}',
                                          style: const TextStyle(
                                              color: muted, fontSize: 13)),
                                    ]),
                              ),
                            ]),
                      ),
                    ),
                  ),
                ]),
              ]),
            ),
            announcementBanner(),
            if (store.isSuper && store.viewAs == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => _push(context, const SuperAdminPage()),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.shield,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('সুপার অ্যাডমিন প্যানেল',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16)),
                                SizedBox(height: 2),
                                Text('ফিচার টগল · আপডেট · টেস্ট মোড · ব্যবহারকারী',
                                    style: TextStyle(
                                        color: Color(0xFFDCF2E2),
                                        fontSize: 13)),
                              ]),
                        ),
                        const Icon(Icons.chevron_right,
                            color: Colors.white, size: 28),
                      ]),
                    ),
                  ),
                ),
              ),
            sectionTitle('দ্রুত কাজ'),
            _quickRow([
              if (store.featureOn('attendance'))
                circleTile(Icons.fact_check_outlined, 'উপস্থিতি',
                    () => onTab(2)),
              circleTile(Icons.person_add_alt, 'ভর্তি',
                  () => _push(context, const AdmissionPage())),
              if (store.featureOn('fee'))
                circleTile(Icons.payments_outlined, 'ফি সংগ্রহ',
                    () => _push(context, const FeeCollectPage())),
              circleTile(Icons.calendar_month_outlined, 'রুটিন',
                  () => _push(context, const RoutinePage())),
            ]),
            sectionTitle('সাম্প্রতিক জমা'),
            if (recent.isEmpty)
              emptyState('এখনো কোনো জমা নেই')
            else
              card(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: [
                  for (var i = 0; i < recent.length; i++) ...[
                    Builder(builder: (_) {
                      final pay = recent[i];
                      final st = store.studentById(pay['student_id']);
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(children: [
                          avatarOf(str(st?['name']), r: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(str(st?['name']),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14)),
                                  Text(
                                      'ক্লাস ${bn(st?['class_level'])} · রোল ${bn(st?['roll'])}${str(pay['collected_by_name']).isEmpty ? '' : ' · গ্রহণকারী: ${str(pay['collected_by_name'])}'}',
                                      style: const TextStyle(
                                          color: muted, fontSize: 13)),
                                ]),
                          ),
                          pill('+${money(pay['amount'])}', primaryContainer),
                        ]),
                      );
                    }),
                    if (i != recent.length - 1)
                      const Divider(height: 1, indent: 84),
                  ],
                ]),
              ),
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
        final p = store.effProfile;
        final classes =
            ((p?['classes'] as List?) ?? []).map((x) => bn(x)).join(', ');
        final today = store.routine
            .where((r) =>
                r['day'] == todayDayName() &&
                (r['teacher_id'] == p?['id'] || r['subject'] == p?['subject']))
            .toList()
          ..sort(
              (a, b) => str(a['start_time']).compareTo(str(b['start_time'])));
        return RefreshIndicator(
          onRefresh: store.loadAll,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            CurveHeader(
              title: 'স্বাগতম, ${str(p?['name'])}',
              subtitle:
                  '${str(p?['subject'])} শিক্ষক · ক্লাস $classes · ${fmtDate(todayStr())}',
              leading: headerLogo(),
              actions: [
                headerIconBtn(
                  Icons.notifications_outlined,
                  () => store.featureOn('notice')
                      ? _push(context, const NoticesPage())
                      : toast(context, 'নোটিশ এখন বন্ধ আছে।', error: true),
                  dot: store.notices.isNotEmpty,
                ),
              ],
            ),
            announcementBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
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
            sectionTitle('আজকের আমার ক্লাস', todayDayName()),
            if (today.isEmpty) emptyState('আজ আপনার কোনো ক্লাস নেই'),
            for (final r in today)
              card(
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                        color: paleGreen, shape: BoxShape.circle),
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
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(
                              '${bn(r['start_time'])} – ${bn(r['end_time'])}${str(r['room']).isNotEmpty ? ' · রুম ${bn(r['room'])}' : ''}',
                              style: const TextStyle(
                                  color: muted, fontSize: 13)),
                        ]),
                  ),
                ]),
              ),
            sectionTitle('দ্রুত কাজ'),
            _quickRow([
              if (store.featureOn('results'))
                circleTile(Icons.edit_note, 'নম্বর এন্ট্রি', () => onTab(1)),
              if (store.featureOn('attendance'))
                circleTile(
                    Icons.fact_check_outlined, 'উপস্থিতি', () => onTab(2)),
              if (store.featureOn('sheet'))
                circleTile(Icons.description_outlined, 'শীট প্রদান',
                    () => _push(context, const SheetsPage())),
              circleTile(Icons.calendar_month_outlined, 'রুটিন',
                  () => _push(context, const RoutinePage())),
            ]),
          ]),
        );
      },
    );
  }
}

/* ---------------- স্টাফ হোম (টেস্ট মোড / সীমিত রোল) ---------------- */
class StaffHomePage extends StatelessWidget {
  final ValueChanged<int> onTab;
  const StaffHomePage({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final acc = store.sectionAccounts('all');
        final todayIncome = store.payments
            .where((p) => str(p['created_at']).startsWith(todayStr()))
            .fold(0.0, (a, p) => a + numv(p['amount']));
        return RefreshIndicator(
          onRefresh: store.loadAll,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            CurveHeader(
              title: 'স্বাগতম, স্টাফ',
              subtitle: 'ABC UNIT-4 · ${fmtDate(todayStr())}',
              leading: headerLogo(),
              actions: [
                if (store.featureOn('sms')) ...[
                  smsPill(() => _push(context, const SmsPage())),
                  const SizedBox(width: 4),
                ],
                headerIconBtn(
                  Icons.notifications_outlined,
                  () => store.featureOn('notice')
                      ? _push(context, const NoticesPage())
                      : toast(context, 'নোটিশ এখন বন্ধ আছে।', error: true),
                  dot: store.notices.isNotEmpty,
                ),
              ],
            ),
            announcementBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(children: [
                Expanded(
                    child: statCard(
                        'মোট শিক্ষার্থী',
                        '${bn(store.activeStudents.length)} জন',
                        Icons.groups_outlined,
                        primaryContainer)),
                const SizedBox(width: 10),
                Expanded(
                    child: statCard('আজকের আদায়', money(todayIncome),
                        Icons.payments_outlined, secondary)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: statCard('মোট বকেয়া', money(acc['dues']),
                  Icons.hourglass_bottom, errColor),
            ),
            sectionTitle('দ্রুত কাজ'),
            _quickRow([
              if (store.featureOn('fee'))
                circleTile(Icons.payments_outlined, 'ফি সংগ্রহ',
                    () => _push(context, const FeeCollectPage())),
              if (store.featureOn('attendance'))
                circleTile(Icons.fact_check_outlined, 'উপস্থিতি',
                    () => _push(context, const AttendancePage())),
              if (store.featureOn('sheet'))
                circleTile(Icons.description_outlined, 'শীট প্রদান',
                    () => _push(context, const SheetsPage())),
              if (store.featureOn('notice'))
                circleTile(Icons.campaign_outlined, 'নোটিশ',
                    () => _push(context, const NoticesPage())),
            ]),
          ]),
        );
      },
    );
  }
}

/* ---------------- আরও (Design B গ্রিড) ---------------- */
class MorePage extends StatelessWidget {
  final VoidCallback onLogout;
  const MorePage({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final admin = store.isAdmin;
        final staff = store.isStaff;
        // (আইকন, শিরোনাম, বিবরণ, ফিচার-কী বা null, onTap, badge)
        final items =
            <(IconData, String, String, String?, VoidCallback, String?)>[
          if (admin)
            (Icons.person_add_alt, 'ভর্তি ফরম', 'নতুন শিক্ষার্থী', null,
                () => _push(context, const AdmissionPage()), null),
          if (admin || staff)
            (Icons.payments_outlined, 'ফি সংগ্রহ', 'বকেয়া ও রসিদ', 'fee',
                () => _push(context, const FeeCollectPage()), null),
          if (staff)
            (Icons.fact_check_outlined, 'উপস্থিতি', 'দৈনিক হাজিরা',
                'attendance', () => _push(context, const AttendancePage()),
                null),
          (Icons.description_outlined, 'শীট প্রদান', 'ব্যাচভিত্তিক', 'sheet',
              () => _push(context, const SheetsPage()), null),
          if (admin)
            (Icons.layers_outlined, 'ব্যাচ', 'সময়সূচি ও ফি', null,
                () => _push(context, const BatchesPage()), null),
          if (!staff)
            (Icons.school_outlined, 'শিক্ষক', 'বিষয়ভিত্তিক', null,
                () => _push(context, const TeachersPage()), null),
          (Icons.calendar_month_outlined, 'রুটিন', 'সাপ্তাহিক', null,
              () => _push(context, const RoutinePage()), null),
          if (!staff)
            (Icons.assignment_outlined, 'পরীক্ষা ও ফলাফল', 'মার্কশিট',
                'results', () => _push(context, const ExamsPage()), null),
          (Icons.sms_outlined, 'এসএমএস সেন্টার', 'বার্তা পাঠান', 'sms',
              () => _push(context, const SmsPage()),
              'ব্যালেন্স ${bn(store.smsBalance)}'),
          (Icons.campaign_outlined, 'নোটিশ', 'সবার জন্য', 'notice',
              () => _push(context, const NoticesPage()), null),
          if (admin)
            (Icons.history, 'কার্যক্রম লগ', 'কে কী করেছেন', null,
                () => _push(context, const ActivityLogPage()), null),
          if (!staff)
            (Icons.settings_outlined, 'সেটিংস', 'প্রতিষ্ঠান ও অ্যাপ', null,
                () => _push(context, SettingsPage(onLogout: onLogout)), null),
        ].where((it) => it.$4 == null || store.featureOn(it.$4!)).toList();
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            CurveHeader(
              title: 'আরও',
              subtitle:
                  '${str(store.effProfile?['name'])} · ${store.roleLabel} · সব সেবা এক জায়গায়',
              leading: headerLogo(),
              actions: [
                if (store.featureOn('sms')) smsPill(() => _push(context, const SmsPage())),
              ],
            ),
            announcementBanner(),
            if (store.isSuper && store.viewAs == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => _push(context, const SuperAdminPage()),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .16),
                              shape: BoxShape.circle),
                          child:
                              const Icon(Icons.shield, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('সুপার অ্যাডমিন প্যানেল',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16)),
                                Text('টগল · আপডেট · টেস্ট মোড · ব্যবহারকারী',
                                    style: TextStyle(
                                        color: Color(0xFFDCF2E2),
                                        fontSize: 13)),
                              ]),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white, size: 24),
                      ]),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.25,
                children: [
                  for (final (icon, title, sub, _, onTap, badge) in items)
                    menuCard(icon, title, sub, onTap, badge: badge),
                ],
              ),
            ),
            if (store.viewAs == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Material(
                  color: const Color(0xFFFDECEC),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: onLogout,
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout, color: errColor, size: 20),
                            SizedBox(width: 8),
                            Text('লগআউট',
                                style: TextStyle(
                                    color: errColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16)),
                          ]),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text('ABC শিক্ষা পরিবার ইউনিট-৪ · v${bn(appVersionName)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, fontSize: 13)),
            ),
          ],
        );
      },
    );
  }
}
