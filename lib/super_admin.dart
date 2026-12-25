import 'package:flutter/material.dart';
import 'config.dart';
import 'data.dart';
import 'ota.dart';
import 'pages_more.dart';
import 'widgets.dart';

/* ================= সুপার অ্যাডমিন প্যানেল =================
   শুধু role == 'super_admin' আইডিতে খোলে। সাধারণ সেটিংসে
   OTA অপশন নেই — আপডেট প্রকাশ শুধু এখান থেকে। */

class SuperAdminPage extends StatefulWidget {
  const SuperAdminPage({super.key});
  @override
  State<SuperAdminPage> createState() => _SuperAdminPageState();
}

class _SuperAdminPageState extends State<SuperAdminPage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    if (!store.isSuper) {
      return Scaffold(
        appBar: AppBar(title: const Text('সুপার অ্যাডমিন')),
        body: featureOffBody('সুপার অ্যাডমিন প্যানেল'),
      );
    }
    final pages = [
      _SuperDashboard(onTab: (i) => setState(() => tab = i)),
      const _SuperToggles(),
      const _SuperUpdate(),
      const _SuperUsers(),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: PillBottomNav(
        index: tab,
        onTap: (i) => setState(() => tab = i),
        items: const [
          (Icons.shield_outlined, 'ড্যাশবোর্ড'),
          (Icons.toggle_on_outlined, 'টগল'),
          (Icons.system_update_alt, 'আপডেট'),
          (Icons.people_outline, 'ব্যবহারকারী'),
        ],
      ),
    );
  }
}

Widget _superHeader(String title, String sub) => CurveHeader(
      title: title,
      subtitle: sub,
      leading: headerLogo(),
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              color: paleGreen, borderRadius: BorderRadius.circular(99)),
          child: const Text('SUPER ADMIN',
              style: TextStyle(
                  color: primary, fontSize: 12.5, fontWeight: FontWeight.w800)),
        ),
      ],
    );

/* ---------- ১. ড্যাশবোর্ড + টেস্ট মোড ---------- */
class _SuperDashboard extends StatelessWidget {
  final ValueChanged<int> onTab;
  const _SuperDashboard({required this.onTab});

  void _viewAs(BuildContext context, String? mode, String label) {
    if (!store.setViewAs(mode)) {
      toast(context,
          'টেস্ট করার মতো কোনো সক্রিয় শিক্ষার্থী নেই — আগে একজন শিক্ষার্থী ভর্তি করুন।',
          error: true);
      return;
    }
    store.logActivity('টেস্ট মোড চালু করেছেন', '$label হিসেবে দেখছেন');
    Navigator.popUntil(context, (r) => r.isFirst);
    if (mode != null) {
      toast(context, 'টেস্ট মোড: $label হিসেবে দেখছেন (আসল ডেটা)');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final staffCount = store.profiles
            .where((p) => p['role'] == 'admin' || p['role'] == 'teacher')
            .length;
        final onCount =
            AppConfig.featureKeys.where((k) => store.config.on(k)).length;
        return RefreshIndicator(
          onRefresh: store.loadAll,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            _superHeader('সুপার অ্যাডমিন', 'প্ল্যাটফর্ম কন্ট্রোল · ABC UNIT-4'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: floatingCard(
                child: Column(children: [
                  Row(children: [
                    Expanded(
                        child: _miniStat('মোট শিক্ষার্থী',
                            '${bn(store.activeStudents.length)} জন',
                            'প্রাইমারি ${bn(store.activeStudents.where((s) => sectionOf(s['class_level']) == 'primary').length)} · হাইস্কুল ও কলেজ ${bn(store.activeStudents.where((s) => sectionOf(s['class_level']) == 'high').length)}')),
                    Expanded(
                        child: _miniStat('অ্যাডমিন ও শিক্ষক',
                            '${bn(staffCount)} জন', 'সুপার অ্যাডমিন ছাড়া')),
                  ]),
                  const Divider(height: 26),
                  Row(children: [
                    Expanded(
                        child: _miniStat('SMS ব্যালেন্স',
                            '${bn(store.smsBalance)}টি',
                            'এ মাসে পাঠানো ${bn(store.smsSentSince(monthKey()))}টি')),
                    Expanded(
                        child: _miniStat('অ্যাপ ভার্সন',
                            'v${bn(appVersionName)}',
                            'বিল্ড ${bn(appVersionCode)} · ফিচার চালু ${bn(onCount)}/${bn(AppConfig.featureKeys.length)}')),
                  ]),
                ]),
              ),
            ),
            if (store.config.maintenance)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                    color: const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(18)),
                child: const Row(children: [
                  Icon(Icons.construction, color: errColor, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          'রক্ষণাবেক্ষণ মোড চালু আছে — আপনি ছাড়া সবাই বন্ধ বার্তা দেখছে।',
                          style: TextStyle(
                              color: errColor, fontWeight: FontWeight.w700))),
                ]),
              ),
            sectionTitle('কুইক কন্ট্রোল'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  menuCard(Icons.toggle_on_outlined, 'ফিচার টগল',
                      '${bn(onCount)}টি অপশন চালু', () => onTab(1)),
                  menuCard(Icons.system_update_alt, 'অ্যাপ আপডেট প্রকাশ',
                      'নতুন ভার্সন ছাড়ুন', () => onTab(2)),
                  menuCard(Icons.campaign_outlined, 'ঘোষণা পাঠান',
                      'হোমে ব্যানার দেখাবে', () => onTab(2)),
                  menuCard(Icons.people_outline, 'ব্যবহারকারী নিয়ন্ত্রণ',
                      'সক্রিয় / নিষ্ক্রিয় করুন', () => onTab(3)),
                ],
              ),
            ),
            sectionTitle('টেস্ট মোড — ভিউ বদলান',
                'সুপার অ্যাডমিন থেকেই সব রোল টেস্ট করুন। আসল ডেটাই দেখাবে, ডাটাবেজে আপনার রোল বদলাবে না।'),
            card(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                _viewRow(context, Icons.shield, 'সুপার অ্যাডমিন',
                    'আসল প্যানেল (এখন এখানেই আছেন)', null,
                    active: store.viewAs == null),
                const Divider(height: 1, indent: 84),
                _viewRow(context, Icons.admin_panel_settings_outlined,
                    'পরিচালক', 'সাধারণ অ্যাডমিনের হোম ও সব পেজ', 'admin'),
                const Divider(height: 1, indent: 84),
                _viewRow(context, Icons.school_outlined, 'শিক্ষক',
                    'শিক্ষকের হোম, নম্বর এন্ট্রি, উপস্থিতি', 'teacher'),
                const Divider(height: 1, indent: 84),
                _viewRow(context, Icons.badge_outlined, 'স্টাফ',
                    'সীমিত পেজ: ফি, উপস্থিতি, শীট, নোটিশ', 'staff'),
                const Divider(height: 1, indent: 84),
                _viewRow(context, Icons.person_outline, 'শিক্ষার্থী',
                    'প্রথম সক্রিয় শিক্ষার্থীর পোর্টাল', 'student'),
              ]),
            ),
            sectionTitle('সাম্প্রতিক কার্যক্রম'),
            if (store.activityLog.isEmpty)
              emptyState('কোনো কার্যক্রম নেই')
            else
              card(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: [
                  for (final l in store.activityLog.take(4))
                    ListTile(
                      leading: avatarOf(str(l['actor_name']), r: 19),
                      title: Text(
                          '${str(l['actor_name'])} ${str(l['action'])}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(
                          '${str(l['details'])} · ${fmtDateTime(l['created_at'])}',
                          style: const TextStyle(fontSize: 13)),
                    ),
                ]),
              ),
            sectionTitle('ডেঞ্জার জোন'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: errColor.withValues(alpha: .45)),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _demoDeleteFlow(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                            color: errColor.withValues(alpha: .1),
                            borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.delete_forever_outlined,
                            color: errColor, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ডেমো ডেটা মুছুন',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: errColor)),
                              Text(
                                  'সিড ডেমো শিক্ষার্থী, ফি, খরচ, রেজাল্ট, রুটিন, নোটিশ স্থায়ীভাবে মুছবে',
                                  style:
                                      TextStyle(color: muted, fontSize: 13)),
                            ]),
                      ),
                      const Icon(Icons.chevron_right, color: muted, size: 24),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ]),
        );
      },
    );
  }

  Widget _miniStat(String label, String value, String sub) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 13)),
        const SizedBox(height: 3),
        Text(value,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        Text(sub, style: const TextStyle(color: muted, fontSize: 13)),
      ]);

  Widget _viewRow(BuildContext context, IconData icon, String label,
          String sub, String? mode,
          {bool active = false}) =>
      settingRow(icon, label, sub,
          trailing: active
              ? pill('চালু আছে', primaryContainer)
              : const Icon(Icons.chevron_right, color: muted),
          onTap: active ? null : () => _viewAs(context, mode, label));
}

/* ---------- ২. ফিচার টগল ---------- */
class _SuperToggles extends StatelessWidget {
  const _SuperToggles();

  static const _meta = <String, (IconData, String)>{
    'sms': (Icons.sms_outlined, 'অভিভাবকদের SMS পাঠানো'),
    'notice': (Icons.campaign_outlined, 'নোটিশ প্রকাশ ও দেখা'),
    'sheet': (Icons.description_outlined, 'ব্যাচভিত্তিক লেকচার শীট'),
    'results': (Icons.assignment_outlined, 'মার্কশিট ও মেধা তালিকা'),
    'attendance': (Icons.fact_check_outlined, 'দৈনিক হাজিরা নেওয়া'),
    'fee': (Icons.payments_outlined, 'বেতন আদায় ও রসিদ'),
    'backup': (Icons.backup_outlined, 'ডেটা JSON ব্যাকাপ নেওয়া'),
    'registration': (Icons.person_add_alt, 'নতুন অ্যাডমিন/শিক্ষক যোগ'),
    'student_portal': (Icons.person_outline, 'আইডি দিয়ে শিক্ষার্থী লগইন'),
  };

  Future<void> _set(BuildContext context, String key, bool v) async {
    final old = store.config.features[key];
    store.config.features[key] = v;
    store.refresh();
    try {
      await store.saveConfig();
      await store.logActivity(
          'ফিচার ${v ? 'চালু' : 'বন্ধ'} করেছেন',
          AppConfig.featureNames[key] ?? key);
      if (context.mounted) {
        toast(context,
            '${AppConfig.featureNames[key]} ${v ? 'চালু' : 'বন্ধ'} হয়েছে — সবার অ্যাপে কার্যকর।');
      }
    } catch (e) {
      store.config.features[key] = old ?? true;
      await store.loadConfig();
      if (context.mounted) {
        toast(context,
            'সংরক্ষণ হয়নি। Supabase-এ upgrade_superadmin.sql Run করা আছে কিনা দেখুন।',
            error: true);
      }
    }
  }

  Future<void> _maintenance(BuildContext context, bool v) async {
    if (v &&
        !await confirmDlg(context, 'রক্ষণাবেক্ষণ মোড চালু করবেন?',
            'আপনি (সুপার অ্যাডমিন) ছাড়া সবাই অ্যাপে "রক্ষণাবেক্ষণ চলছে" বার্তা দেখবে, কোনো পেজ খুলবে না।')) {
      return;
    }
    store.config.maintenance = v;
    store.refresh();
    try {
      await store.saveConfig();
      await store.logActivity(
          'রক্ষণাবেক্ষণ মোড ${v ? 'চালু' : 'বন্ধ'} করেছেন');
      if (context.mounted) {
        toast(context, 'রক্ষণাবেক্ষণ মোড ${v ? 'চালু' : 'বন্ধ'} হয়েছে।');
      }
    } catch (e) {
      store.config.maintenance = !v;
      await store.loadConfig();
      if (context.mounted) {
        toast(context,
            'সংরক্ষণ হয়নি। Supabase-এ upgrade_superadmin.sql Run করা আছে কিনা দেখুন।',
            error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _superHeader(
                'ফিচার টগল', 'অ্যাপ বিল্ড ছাড়াই অন/অফ — সবার অ্যাপে সাথে সাথে'),
            sectionTitle('মূল সেবা'),
            card(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                for (final k in AppConfig.featureKeys.take(6)) ...[
                  toggleRow(_meta[k]!.$1, AppConfig.featureNames[k]!,
                      _meta[k]!.$2, store.config.on(k),
                      (v) => _set(context, k, v)),
                  if (k != 'fee') const Divider(height: 1, indent: 84),
                ],
              ]),
            ),
            sectionTitle('অন্যান্য অপশন'),
            card(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                for (final k in AppConfig.featureKeys.skip(6)) ...[
                  toggleRow(_meta[k]!.$1, AppConfig.featureNames[k]!,
                      _meta[k]!.$2, store.config.on(k),
                      (v) => _set(context, k, v)),
                  if (k != 'student_portal')
                    const Divider(height: 1, indent: 84),
                ],
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Container(
                decoration: BoxDecoration(
                    color: const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(24)),
                child: toggleRow(
                    Icons.construction,
                    'রক্ষণাবেক্ষণ মোড',
                    'চালু করলে সবাই "রক্ষণাবেক্ষণ চলছে" দেখবে',
                    store.config.maintenance,
                    (v) => _maintenance(context, v),
                    tint: errColor),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Text(
                  'টগল বদলালেই সবার অ্যাপে কার্যকর — নতুন বিল্ড লাগবে না। ওয়েবসাইটে এই টগল এখনো কাজ করে না, শুধু অ্যাপে।',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 13, height: 1.4)),
            ),
          ]),
    );
  }
}

/* ---------- ৩. অ্যাপ আপডেট ও কনফিগ ---------- */
class _SuperUpdate extends StatefulWidget {
  const _SuperUpdate();
  @override
  State<_SuperUpdate> createState() => _SuperUpdateState();
}

class _SuperUpdateState extends State<_SuperUpdate> {
  final code = TextEditingController(text: '${appVersionCode + 1}');
  final name = TextEditingController();
  final url = TextEditingController();
  final notes = TextEditingController();
  final announcement = TextEditingController();
  final smsPrice = TextEditingController();
  final approval = TextEditingController();
  bool mandatory = false;
  bool busy = false;
  Release? latest;

  @override
  void initState() {
    super.initState();
    announcement.text = store.config.announcement;
    smsPrice.text = '${store.config.smsPrice}';
    fetchLatestRelease().then((r) {
      if (mounted) setState(() => latest = r);
    });
  }

  @override
  void dispose() {
    for (final c in [code, name, url, notes, announcement, smsPrice, approval]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _publish() async {
    final c = int.tryParse(code.text.trim()) ?? 0;
    if (c <= appVersionCode) {
      return toast(context,
          'বিল্ড কোড বর্তমান (${bn(appVersionCode)})-এর চেয়ে বড় হতে হবে।',
          error: true);
    }
    if (name.text.trim().isEmpty || !url.text.trim().startsWith('http')) {
      return toast(context, 'ভার্সনের নাম ও সঠিক APK লিংক দিন।', error: true);
    }
    setState(() => busy = true);
    try {
      await sb.from('app_releases').upsert({
        'version_code': c,
        'version_name': name.text.trim(),
        'apk_url': url.text.trim(),
        'notes': notes.text.trim(),
        'mandatory': mandatory,
      }, onConflict: 'version_code');
      await store.logActivity(
          'নতুন অ্যাপ সংস্করণ প্রকাশ করেছেন', 'v${name.text.trim()} ($c)');
      latest = await fetchLatestRelease();
      if (mounted) {
        setState(() {});
        toast(context, 'প্রকাশ হয়েছে — সবার ফোনে আপডেটের পপআপ যাবে।');
      }
    } catch (e) {
      if (mounted) {
        toast(context,
            'প্রকাশ হয়নি। Supabase-এ upgrade_superadmin.sql Run করা আছে কিনা দেখুন।',
            error: true);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _saveConfigBits() async {
    store.config.announcement = announcement.text.trim();
    store.config.smsPrice = numv(smsPrice.text) == 0
        ? store.config.smsPrice
        : numv(smsPrice.text);
    try {
      await store.saveConfig();
      await store.logActivity('ঘোষণা / SMS মূল্য হালনাগাদ করেছেন',
          store.config.announcement.isEmpty
              ? 'ঘোষণা খালি'
              : store.config.announcement);
      if (mounted) toast(context, 'সংরক্ষণ হয়েছে — হোমে ব্যানার দেখাবে।');
    } catch (e) {
      if (mounted) {
        toast(context,
            'সংরক্ষণ হয়নি। Supabase-এ upgrade_superadmin.sql Run করা আছে কিনা দেখুন।',
            error: true);
      }
    }
  }

  Future<void> _saveApproval() async {
    if (approval.text.trim().length < 4) {
      return toast(context, 'কোড কমপক্ষে ৪ অক্ষরের দিন।', error: true);
    }
    await sb.from('settings').upsert({
      'key': 'approval_code',
      'value': approval.text.trim(),
    }, onConflict: 'key');
    await store.logActivity('অনুমোদন কোড বদলেছেন', 'সুপার অ্যাডমিন প্যানেল থেকে');
    approval.clear();
    await store.loadAll();
    if (mounted) toast(context, 'অনুমোদন কোড বদল হয়েছে।');
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      _superHeader('অ্যাপ আপডেট', 'শুধু সুপার অ্যাডমিন আপডেট প্রকাশ করতে পারে'),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: floatingCard(
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: const BoxDecoration(
                  color: paleGreen, shape: BoxShape.circle),
              child: const Icon(Icons.verified_outlined,
                  color: primary, size: 25),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('বর্তমান ভার্সন v${bn(appVersionName)}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    Text(
                        latest == null
                            ? 'বিল্ড ${bn(appVersionCode)} · সার্ভারে কোনো আপডেট প্রকাশ করা নেই'
                            : 'বিল্ড ${bn(appVersionCode)} · সার্ভারে সর্বশেষ v${bn(latest!.name)} (কোড ${bn(latest!.code)})',
                        style: const TextStyle(color: muted, fontSize: 13)),
                  ]),
            ),
            pill('সর্বশেষ', primaryContainer),
          ]),
        ),
      ),
      sectionTitle('নতুন আপডেট প্রকাশ'),
      card(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            Expanded(
                child: field(
                    'ভার্সন নাম',
                    TextField(
                        controller: name,
                        decoration: inputDec('যেমন: 1.1.6')))),
            const SizedBox(width: 12),
            Expanded(
                child: field(
                    'বিল্ড কোড',
                    TextField(
                        controller: code,
                        keyboardType: TextInputType.number,
                        decoration: inputDec('যেমন: ${appVersionCode + 1}')))),
          ]),
          field(
              'APK লিংক',
              TextField(
                  controller: url,
                  keyboardType: TextInputType.url,
                  decoration: inputDec('https://…/app-release.apk')),
              'লিংকটি পাবলিক হতে হবে — প্রাইভেট GitHub Release-এর লিংক ফোনে নামবে না। Supabase Storage-এর পাবলিক বাকেটে APK তুলে সেই লিংক দিন।'),
          field(
              'আপডেট নোট',
              TextField(
                  controller: notes,
                  maxLines: 3,
                  decoration: inputDec('নতুন কী কী আছে লিখুন'))),
          toggleRow(Icons.priority_high, 'বাধ্যতামূলক আপডেট',
              'চালু থাকলে আপডেট না করে অ্যাপ চলবে না ("পরে" বাটন থাকবে না)',
              mandatory, (v) => setState(() => mandatory = v)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: busy ? null : _publish,
              icon: const Icon(Icons.publish),
              label: Text(busy ? 'প্রকাশ হচ্ছে…' : 'আপডেট প্রকাশ করুন'),
              style: FilledButton.styleFrom(backgroundColor: primary),
            ),
          ),
        ]),
      ),
      Container(
        margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: paleGreen, borderRadius: BorderRadius.circular(18)),
        child: const Row(children: [
          Icon(Icons.lock_outline, color: primary, size: 20),
          SizedBox(width: 10),
          Expanded(
              child: Text(
                  'সাধারণ সেটিংসে OTA অপশন নেই — আপডেট এলে ব্যবহারকারী শুধু পপআপ পাবে।',
                  style: TextStyle(
                      color: primary, fontWeight: FontWeight.w600, height: 1.35))),
        ]),
      ),
      sectionTitle('অ্যাপ কনফিগারেশন'),
      card(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          field(
              'ঘোষণা বার্তা (হোমে ব্যানার)',
              TextField(
                  controller: announcement,
                  maxLines: 2,
                  decoration: inputDec('যেমন: আগামী শুক্রবার কোচিং বন্ধ থাকবে')),
              'খালি রাখলে কোনো ব্যানার দেখাবে না।'),
          field(
              'SMS প্রতি মূল্য (৳)',
              TextField(
                  controller: smsPrice,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: inputDec('যেমন: 0.50'))),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _saveConfigBits,
              style: FilledButton.styleFrom(backgroundColor: primary),
              child: const Text('ঘোষণা ও মূল্য সংরক্ষণ করুন'),
            ),
          ),
          const Divider(height: 30),
          field('নতুন অনুমোদন কোড',
              TextField(controller: approval, decoration: inputDec('নতুন কোড লিখুন'))),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              onPressed: _saveApproval,
              child: const Text('অনুমোদন কোড বদলান'),
            ),
          ),
        ]),
      ),
    ]);
  }
}

/* ---------- ৪. ব্যবহারকারী নিয়ন্ত্রণ ---------- */
class _SuperUsers extends StatefulWidget {
  const _SuperUsers();
  @override
  State<_SuperUsers> createState() => _SuperUsersState();
}

class _SuperUsersState extends State<_SuperUsers> {
  String q = '';

  String _roleLabel(DbRow p) => switch (str(p['role'])) {
        'super_admin' => 'সুপার অ্যাডমিন',
        'admin' => 'পরিচালক',
        'teacher' =>
          'শিক্ষক${str(p['subject']).isEmpty ? '' : ' · ${str(p['subject'])}'}',
        _ => str(p['role']),
      };

  Future<void> _toggleActive(DbRow p, bool v) async {
    if (p['id'] == store.profile?['id'] || p['role'] == 'super_admin') {
      toast(context, 'সুপার অ্যাডমিনকে নিষ্ক্রিয় করা যাবে না।', error: true);
      return;
    }
    if (!v &&
        !await confirmDlg(context, '${str(p['name'])}-কে নিষ্ক্রিয় করবেন?',
            'তিনি আর অ্যাপে লগইন করতে পারবেন না। পরে আবার সক্রিয় করা যাবে।')) {
      return;
    }
    try {
      await sb.from('profiles').update({'active': v}).eq('id', p['id']);
      await store.logActivity(
          'ব্যবহারকারী ${v ? 'সক্রিয়' : 'নিষ্ক্রিয়'} করেছেন',
          '${str(p['name'])} (${bn(p['phone'])})');
      await store.loadAll();
      if (mounted) {
        toast(context, '${str(p['name'])} ${v ? 'সক্রিয়' : 'নিষ্ক্রিয়'} হয়েছেন।');
      }
    } catch (e) {
      if (mounted) {
        toast(context,
            'হয়নি। Supabase-এ upgrade_superadmin.sql Run করা আছে কিনা দেখুন।',
            error: true);
      }
    }
  }

  Future<void> _addSms() async {
    final amt = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('SMS ব্যালেন্স যোগ করুন'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('বর্তমান ব্যালেন্স: ${bn(store.smsBalance)}টি',
              style: const TextStyle(color: muted)),
          const SizedBox(height: 14),
          TextField(
              controller: amt,
              keyboardType: TextInputType.number,
              decoration: inputDec('কতটি SMS যোগ করবেন')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('বাতিল')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Text('যোগ করুন')),
        ],
      ),
    );
    if (ok != true) return;
    final add = intv(amt.text);
    if (add <= 0) return;
    await sb.from('settings').upsert({
      'key': 'sms_balance',
      'value': '${store.smsBalance + add}',
    }, onConflict: 'key');
    await store.logActivity(
        'এসএমএস ব্যালেন্স যোগ করেছেন', '${bn(add)}টি (সুপার অ্যাডমিন)');
    await store.loadAll();
    if (mounted) toast(context, '${bn(add)}টি SMS যোগ হয়েছে।');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        int rank(DbRow p) => switch (str(p['role'])) {
              'super_admin' => 0,
              'admin' => 1,
              'teacher' => 2,
              _ => 3,
            };
        final list = store.profiles.where((p) {
          if (q.isEmpty) return true;
          return normSearch('${p['name']} ${p['phone']} ${p['subject']}')
              .contains(normSearch(q));
        }).toList()
          ..sort((a, b) => rank(a).compareTo(rank(b)));
        return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          CurveHeader(
            title: 'ব্যবহারকারী',
            subtitle: 'পরিচালক ও শিক্ষক নিয়ন্ত্রণ',
            leading: headerLogo(),
            child: TextField(
              onChanged: (v) => setState(() => q = v),
              style: const TextStyle(fontSize: 16, color: onSurface),
              decoration: inputDec('নাম বা মোবাইল দিয়ে খুঁজুন').copyWith(
                prefixIcon: const Icon(Icons.search, color: muted, size: 26),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (list.isEmpty) emptyState('কোনো ব্যবহারকারী পাওয়া যায়নি'),
          card(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              for (var i = 0; i < list.length; i++) ...[
                Builder(builder: (_) {
                  final p = list[i];
                  final active = p['active'] != false;
                  final isSuperRow = p['role'] == 'super_admin';
                  return Opacity(
                    opacity: active ? 1 : .55,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      child: Row(children: [
                        avatarOf(str(p['name']), r: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Flexible(
                                    child: Text(str(p['name']),
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16)),
                                  ),
                                  const SizedBox(width: 7),
                                  pill(_roleLabel(p),
                                      isSuperRow ? primary : secondary),
                                ]),
                                Text(
                                    '${bn(p['phone'])}${active ? '' : ' · নিষ্ক্রিয়'}',
                                    style: const TextStyle(
                                        color: muted, fontSize: 13)),
                              ]),
                        ),
                        Switch(
                          value: active,
                          onChanged: isSuperRow
                              ? null
                              : (v) => _toggleActive(p, v),
                          activeColor: Colors.white,
                          activeTrackColor: primaryContainer,
                        ),
                      ]),
                    ),
                  );
                }),
                if (i != list.length - 1)
                  const Divider(height: 1, indent: 84),
              ],
            ]),
          ),
          sectionTitle('দ্রুত অ্যাকশন'),
          card(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              settingRow(Icons.sms_outlined, 'SMS ব্যালেন্স যোগ করুন',
                  'বর্তমান ${bn(store.smsBalance)}টি',
                  trailing: pill('+ যোগ', primaryContainer),
                  onTap: _addSms),
              const Divider(height: 1, indent: 84),
              settingRow(Icons.key_outlined, 'পাসওয়ার্ড রিসেট',
                  'কারো পাসওয়ার্ড ভুলে গেলে',
                  onTap: () => showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('পাসওয়ার্ড রিসেট'),
                          content: const Text(
                              'অ্যাপ থেকে অন্য কারো পাসওয়ার্ড বদলানো যায় না — এটা Supabase-এর নিরাপত্তা নিয়ম।\n\n'
                              'Supabase Dashboard → Authentication → Users-এ গিয়ে ওই মোবাইলের অ্যাকাউন্ট (নম্বর@abcunit4.app) থেকে পাসওয়ার্ড রিসেট/বদল করতে হবে।',
                              style: TextStyle(height: 1.45)),
                          actions: [
                            FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                                child: const Text('বুঝেছি')),
                          ],
                        ),
                      )),
              const Divider(height: 1, indent: 84),
              settingRow(Icons.history, 'কার্যক্রম লগ দেখুন',
                  'কে কখন কী করেছেন',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ActivityLogPage()))),
            ]),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: primary, borderRadius: BorderRadius.circular(20)),
            child: const Row(children: [
              Icon(Icons.shield, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('সুপার অ্যাডমিন আইডি',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16)),
                      Text(
                          'ডাটাবেজে আলাদা রোল: super_admin\nশুধু এই আইডিতেই এই প্যানেল খুলবে।',
                          style: TextStyle(
                              color: Color(0xFFDCF2E2),
                              fontSize: 13,
                              height: 1.4)),
                    ]),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}

/* ---------- ডেমো ডেটা মোছা (শুধু সুপার অ্যাডমিন) ----------
   seed_demo.sql-এর ডেটাই শুধু চেনা হয়: নির্দিষ্ট student_id / ডেমো
   ফোন প্যাটার্ন, ডেমো পরীক্ষা, সিড খরচ (নোট+ক্যাটাগরি+অঙ্ক মিললে),
   সিড রুটিন (শিক্ষক+রুম মিললে), ডেমো নোটিশ। প্রোফাইল/শিক্ষক/
   সেটিংস/app_config/app_releases/activity_log কখনো মোছা হয় না। */
const _demoStudentIds = {
  'U4-301', 'U4-302', 'U4-501', 'U4-502', 'U4-101', 'U4-102',
  'U4-103', 'U4-104', 'U4-201', 'U4-202', 'U4-1001', 'U4-1002',
};
const _demoBatchNames = {
  'প্রাইমারি ক', 'প্রাইমারি খ', 'ব্যাচ ক', 'ব্যাচ খ', 'এসএসসি স্পেশাল',
};
// (নোট, ক্যাটাগরি, অঙ্ক) — তিনটাই মিললেই সিড খরচ ধরা হয়
const _demoExpenses = {
  ('ডিসেম্বর মাসের ভাড়া', 'বাসা ভাড়া', 45000),
  ('বিদ্যুৎ বিল', 'বিদ্যুৎ', 10000),
  ('প্রাইমারি শিক্ষক বেতন', 'শিক্ষক বেতন', 42000),
  ('হাইস্কুল শিক্ষক বেতন', 'শিক্ষক বেতন', 118000),
  ('লিফলেট', 'প্রচার', 5000),
};
const _demoRoutineTeachers = {
  'রাফি আহমেদ', 'মোঃ সুমন আলী', 'শারমিন আক্তার',
  'মোঃ হেলাল উদ্দিন', 'তানজিদ হাসান',
};
const _demoRoutineRooms = {'রুম ২০১', 'রুম ২০২', 'রুম ২০৩'};

bool _isDemoStudent(DbRow s) {
  if (_demoStudentIds.contains(str(s['student_id']))) return true;
  for (final k in ['whatsapp', 'father_phone', 'mother_phone']) {
    final p = str(s[k]).replaceAll(RegExp(r'[^0-9]'), '');
    if (p.startsWith('0171100') || p.startsWith('0181100')) return true;
  }
  return false;
}

class _DemoFound {
  final List<DbRow> students, payments, attendance, marks, sheetDists,
      exams, expenses, routine, notices, emptyBatches;
  _DemoFound(this.students, this.payments, this.attendance, this.marks,
      this.sheetDists, this.exams, this.expenses, this.routine,
      this.notices, this.emptyBatches);
  int get total => students.length + payments.length + attendance.length +
      marks.length + sheetDists.length + exams.length + expenses.length +
      routine.length + notices.length;
}

_DemoFound _findDemoData() {
  final students = store.students.where(_isDemoStudent).toList();
  final uuids = students.map((s) => str(s['id'])).toSet();
  final exams =
      store.exams.where((e) => str(e['name']) == 'বার্ষিক মডেল টেস্ট').toList();
  final examIds = exams.map((e) => str(e['id'])).toSet();
  bool ofStudent(DbRow r) => uuids.contains(str(r['student_id']));
  final emptyBatches = store.batches.where((b) {
    if (!_demoBatchNames.contains(str(b['name']))) return false;
    // ডেমো শিক্ষার্থী মোছার পরও কেউ থাকলে ব্যাচ মোছা যাবে না
    return !store.students
        .any((s) => s['batch_id'] == b['id'] && !uuids.contains(str(s['id'])));
  }).toList();
  return _DemoFound(
    students,
    store.payments.where(ofStudent).toList(),
    store.attendance.where(ofStudent).toList(),
    store.marks
        .where((m) => ofStudent(m) || examIds.contains(str(m['exam_id'])))
        .toList(),
    store.sheetDists.where(ofStudent).toList(),
    exams,
    store.expenses
        .where((e) => _demoExpenses
            .contains((str(e['note']), str(e['category']), intv(e['amount']))))
        .toList(),
    store.routine
        .where((r) =>
            _demoRoutineTeachers.contains(str(r['teacher_name'])) &&
            _demoRoutineRooms.contains(str(r['room'])))
        .toList(),
    store.notices
        .where((n) => str(n['title']) == 'বার্ষিক মডেল টেস্টের ফলাফল প্রকাশিত')
        .toList(),
    emptyBatches,
  );
}

Future<void> _demoDeleteFlow(BuildContext context) async {
  if (!store.isSuper) return;
  final found = _findDemoData();
  if (found.total == 0 && found.emptyBatches.isEmpty) {
    toast(context, 'কোনো ডেমো ডেটা পাওয়া যায়নি।');
    return;
  }
  var deleteBatches = false;
  var understood = false;
  Widget countRow(String label, int n) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14.5))),
          Text('${bn(n)}টি',
              style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: errColor)),
        ]),
      );
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDlg) => AlertDialog(
        title: const Text('ডেমো ডেটা মুছবেন?'),
        content: SingleChildScrollView(
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('নিচের ডেমো ডেটা স্থায়ীভাবে মুছে যাবে:',
                    style: TextStyle(fontSize: 14.5)),
                const SizedBox(height: 8),
                countRow('ডেমো শিক্ষার্থী', found.students.length),
                countRow('ফি আদায়', found.payments.length),
                countRow('উপস্থিতি', found.attendance.length),
                countRow('নম্বর (মার্কস)', found.marks.length),
                countRow('শীট বিতরণ', found.sheetDists.length),
                countRow('ডেমো পরীক্ষা', found.exams.length),
                countRow('সিড খরচ', found.expenses.length),
                countRow('সিড রুটিন', found.routine.length),
                countRow('ডেমো নোটিশ', found.notices.length),
                if (found.emptyBatches.isNotEmpty) ...[
                  const Divider(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                        'খালি ডেমো ব্যাচও মুছুন (${bn(found.emptyBatches.length)}টি)',
                        style: const TextStyle(fontSize: 14.5)),
                    subtitle: Text(
                        found.emptyBatches
                            .map((b) => str(b['name']))
                            .join(', '),
                        style: const TextStyle(fontSize: 12.5, color: muted)),
                    value: deleteBatches,
                    onChanged: (v) => setDlg(() => deleteBatches = v),
                  ),
                ],
                const Divider(height: 20),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                      'বুঝেছি, ডেমো ডেটা স্থায়ীভাবে মুছে যাবে',
                      style: TextStyle(fontSize: 14.5)),
                  value: understood,
                  onChanged: (v) => setDlg(() => understood = v ?? false),
                ),
                const Text(
                    'আসল শিক্ষার্থী, শিক্ষক, সেটিংস ও কার্যক্রম লগ মোছা হবে না।',
                    style: TextStyle(fontSize: 12.5, color: muted)),
              ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('বাতিল')),
          FilledButton(
            onPressed: understood ? () => Navigator.pop(ctx, true) : null,
            style: FilledButton.styleFrom(backgroundColor: errColor),
            child: const Text('মুছে ফেলুন'),
          ),
        ],
      ),
    ),
  );
  if (go != true || !context.mounted) return;
  final sure = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('শেষ নিশ্চিতকরণ'),
      content: Text(
          'সত্যিই ${bn(found.total)}টি ডেমো রেকর্ড${deleteBatches ? ' ও ${bn(found.emptyBatches.length)}টি খালি ডেমো ব্যাচ' : ''} স্থায়ীভাবে মুছবেন? এটা ফেরত আনা যাবে না।',
          style: const TextStyle(fontSize: 15, height: 1.4)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('বাতিল')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: FilledButton.styleFrom(backgroundColor: errColor),
          child: const Text('হ্যাঁ, স্থায়ীভাবে মুছুন'),
        ),
      ],
    ),
  );
  if (sure != true || !context.mounted) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const AlertDialog(
      content: Row(children: [
        CircularProgressIndicator(color: primary),
        SizedBox(width: 16),
        Expanded(child: Text('ডেমো ডেটা মোছা হচ্ছে…')),
      ]),
    ),
  );

  final done = <String, int>{};
  final failed = <String>[];
  Future<void> delStep(String label, String table, List<DbRow> rows) async {
    var n = 0;
    try {
      for (final r in rows) {
        await sb.from(table).delete().eq('id', r['id']);
        n++;
      }
      done[label] = n;
    } catch (e) {
      done[label] = n;
      failed.add('$label (${bn(n)}/${bn(rows.length)} হয়েছে): $e');
    }
  }

  // FK-নিরাপদ ক্রম: আগে নির্ভরশীল রেকর্ড, তারপর শিক্ষার্থী/পরীক্ষা/ব্যাচ
  await delStep('শীট বিতরণ', 'sheet_distributions', found.sheetDists);
  await delStep('নম্বর', 'marks', found.marks);
  await delStep('ফি আদায়', 'fee_payments', found.payments);
  await delStep('উপস্থিতি', 'attendance', found.attendance);
  await delStep('শিক্ষার্থী', 'students', found.students);
  await delStep('পরীক্ষা', 'exams', found.exams);
  await delStep('খরচ', 'expenses', found.expenses);
  await delStep('রুটিন', 'routine', found.routine);
  await delStep('নোটিশ', 'notices', found.notices);
  if (deleteBatches) {
    await delStep('খালি ডেমো ব্যাচ', 'batches', found.emptyBatches);
  }

  final summary = done.entries
      .where((e) => e.value > 0)
      .map((e) => '${e.key} ${bn(e.value)}টি')
      .join(', ');
  await store.logActivity('ডেমো ডেটা মুছেছেন',
      summary.isEmpty ? 'কিছুই মোছা হয়নি' : summary);
  await store.loadAll();
  if (!context.mounted) return;
  Navigator.pop(context); // progress dialog
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(failed.isEmpty ? 'ডেমো ডেটা মোছা হয়েছে' : 'আংশিক মোছা হয়েছে'),
      content: SingleChildScrollView(
        child: Text(
          [
            if (summary.isNotEmpty) 'মোছা হয়েছে: $summary।',
            if (failed.isNotEmpty)
              'ব্যর্থ ধাপ:\n${failed.map((f) => '• $f').join('\n')}',
            if (summary.isEmpty && failed.isEmpty) 'কিছুই মোছা হয়নি।',
          ].join('\n\n'),
          style: const TextStyle(fontSize: 14.5, height: 1.45),
        ),
      ),
      actions: [
        FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            child: const Text('ঠিক আছে')),
      ],
    ),
  );
}
