import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data.dart';
import 'widgets.dart';

String phoneEmail(String phone) =>
    '${phone.replaceAll(RegExp(r'\D'), '')}@abcunit4.app';

/// প্রোফাইল লোড/লিংক — ওয়েবের মতোই: auth_id দিয়ে, না পেলে মোবাইল দিয়ে লিংক
Future<DbRow?> loadProfile(User user, {Map<String, String>? pending}) async {
  var res = await sb.from('profiles').select().eq('auth_id', user.id).maybeSingle();
  if (res != null) return DbRow.from(res);
  final phone = pending?['phone'] ?? (user.email ?? '').split('@').first;
  final byPhone =
      await sb.from('profiles').select().eq('phone', phone).maybeSingle();
  if (byPhone != null) {
    if (byPhone['auth_id'] != null && byPhone['auth_id'] != user.id) {
      throw Exception('এই মোবাইল নম্বর অন্য অ্যাকাউন্টের সাথে যুক্ত। পরিচালকের সাথে যোগাযোগ করুন।');
    }
    await sb.from('profiles').update({
      'auth_id': user.id,
      if (str(byPhone['name']).isEmpty && (pending?['name'] ?? '').isNotEmpty)
        'name': pending!['name'],
    }).eq('id', byPhone['id']);
  } else {
    if (pending == null || pending['role'] == 'teacher') {
      throw Exception(
          'এই মোবাইল নম্বরে প্রোফাইল পাওয়া যায়নি। শিক্ষক হলে আগে অ্যাডমিন প্যানেল থেকে যোগ করতে হবে।');
    }
    await sb.from('profiles').insert({
      'auth_id': user.id,
      'role': 'admin',
      'name': pending['name'] ?? '',
      'phone': phone,
    });
  }
  res = await sb.from('profiles').select().eq('auth_id', user.id).maybeSingle();
  return res == null ? null : DbRow.from(res);
}

Future<Map<String, dynamic>?> fetchPortal(String id, String phone) async {
  final res = await sb.rpc('student_portal',
      params: {'p_student_id': id.trim(), 'p_phone': phone.trim()});
  if (res == null) return null;
  return Map<String, dynamic>.from(res as Map);
}

class LoginPage extends StatefulWidget {
  final VoidCallback onDone;
  const LoginPage({super.key, required this.onDone});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  int tab = 2; // 0 শিক্ষার্থী 1 শিক্ষক 2 অ্যাডমিন
  bool register = false;
  bool busy = false;
  bool showPass = false;
  final name = TextEditingController();
  final phone = TextEditingController();
  final studentId = TextEditingController();
  final pass = TextEditingController();
  final code = TextEditingController();

  @override
  void dispose() {
    for (final c in [name, phone, studentId, pass, code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() fn) async {
    setState(() => busy = true);
    try {
      await fn();
    } on AuthException catch (e) {
      if (mounted) toast(context, _authMsg(e.message), error: true);
    } catch (e) {
      if (mounted) toast(context, '$e'.replaceFirst('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _authMsg(String m) {
    if (m.contains('Invalid login')) return 'মোবাইল নম্বর বা পাসওয়ার্ড ভুল।';
    if (m.contains('already registered')) return 'এই মোবাইল নম্বরে আগেই অ্যাকাউন্ট আছে — লগইন করুন।';
    if (m.contains('at least 6')) return 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';
    return m;
  }

  Future<void> _studentLogin() => _run(() async {
        if (studentId.text.trim().isEmpty || phone.text.trim().isEmpty) {
          throw Exception('শিক্ষার্থী আইডি ও অভিভাবকের মোবাইল নম্বর দিন।');
        }
        final portal = await fetchPortal(studentId.text, phone.text);
        if (portal == null) {
          throw Exception('আইডি বা মোবাইল নম্বর মেলেনি। আবার দেখে দিন।');
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('abc_student_id', studentId.text.trim());
        await prefs.setString('abc_student_phone', phone.text.trim());
        store.portal = portal;
        store.role = 'student';
        store.profile = null;
        widget.onDone();
      });

  Future<void> _staffLogin() => _run(() async {
        final res = await sb.auth.signInWithPassword(
            email: phoneEmail(phone.text), password: pass.text);
        final user = res.user;
        if (user == null) throw Exception('লগইন হয়নি, আবার চেষ্টা করুন।');
        final profile = await loadProfile(user);
        if (profile == null) throw Exception('প্রোফাইল পাওয়া যায়নি।');
        if (profile['active'] == false) {
          await sb.auth.signOut();
          throw Exception('আপনার অ্যাকাউন্ট বন্ধ করা আছে। পরিচালকের সাথে যোগাযোগ করুন।');
        }
        store.profile = profile;
        store.role = str(profile['role']);
        await store.loadAll();
        await store.logActivity('লগইন করেছেন',
            store.isAdmin ? 'অ্যাডমিন প্যানেল (অ্যাপ)' : 'শিক্ষক প্যানেল (অ্যাপ)');
        widget.onDone();
      });

  Future<void> _register() => _run(() async {
        if (name.text.trim().isEmpty) throw Exception('আপনার নাম লিখুন।');
        if (phone.text.trim().length < 11) throw Exception('সঠিক মোবাইল নম্বর দিন।');
        final ok = await sb.rpc('check_approval_code',
            params: {'p_code': code.text.trim()});
        if (ok != true) throw Exception('অনুমোদন কোড ভুল।');
        final role = tab == 1 ? 'teacher' : 'admin';
        final res = await sb.auth.signUp(
            email: phoneEmail(phone.text), password: pass.text);
        if (res.session == null) {
          throw Exception(
              'রেজিস্ট্রেশন হয়েছে কিন্তু সরাসরি লগইন হচ্ছে না — Supabase-এ Confirm email বন্ধ করে আবার লগইন করুন।');
        }
        final profile = await loadProfile(res.user!, pending: {
          'name': name.text.trim(),
          'phone': phone.text.replaceAll(RegExp(r'\D'), ''),
          'role': role,
        });
        if (profile == null) throw Exception('প্রোফাইল তৈরি হয়নি।');
        store.profile = profile;
        store.role = str(profile['role']);
        await store.loadAll();
        await store.logActivity('রেজিস্ট্রেশন করে লগইন করেছেন', 'অ্যাপ থেকে');
        widget.onDone();
      });

  @override
  Widget build(BuildContext context) {
    final isStudent = tab == 0 && !register;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 24),
          child: Column(children: [
            Image.asset('assets/logo.png', width: 104, height: 104),
            const SizedBox(height: 10),
            const Text('ABC UNIT-4 কোচিং',
                style: TextStyle(
                    fontSize: 25, fontWeight: FontWeight.w800, color: primary)),
            const Text('স্বপ্ন থেকে শ্রেষ্ঠত্বের পথে',
                style: TextStyle(color: muted, fontSize: 14)),
            const SizedBox(height: 24),
            if (!register)
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('শিক্ষার্থী')),
                  ButtonSegment(value: 1, label: Text('শিক্ষক')),
                  ButtonSegment(value: 2, label: Text('অ্যাডমিন')),
                ],
                selected: {tab},
                onSelectionChanged: (s) => setState(() => tab = s.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: primary,
                  selectedForegroundColor: Colors.white,
                  backgroundColor: Colors.white,
                ),
              )
            else
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 1, label: Text('শিক্ষক')),
                  ButtonSegment(value: 2, label: Text('অ্যাডমিন')),
                ],
                selected: {tab == 0 ? 2 : tab},
                onSelectionChanged: (s) => setState(() => tab = s.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: primary,
                  selectedForegroundColor: Colors.white,
                  backgroundColor: Colors.white,
                ),
              ),
            const SizedBox(height: 20),
            if (register) ...[
              TextField(controller: name, decoration: inputDec('পুরো নাম')),
              const SizedBox(height: 12),
            ],
            if (isStudent) ...[
              TextField(
                  controller: studentId,
                  decoration: inputDec('শিক্ষার্থী আইডি', hint: 'যেমন: U4-101')),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: inputDec(
                  isStudent ? 'অভিভাবকের মোবাইল নম্বর' : 'মোবাইল নম্বর',
                  hint: '01XXXXXXXXX'),
            ),
            if (!isStudent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: pass,
                obscureText: !showPass,
                decoration: inputDec('পাসওয়ার্ড').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(showPass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () => setState(() => showPass = !showPass),
                  ),
                ),
              ),
            ],
            if (register) ...[
              const SizedBox(height: 12),
              TextField(
                  controller: code,
                  decoration: inputDec('প্রতিষ্ঠান অনুমোদন কোড')),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'শিক্ষক হলে আগে অ্যাডমিন প্যানেল থেকে আপনার মোবাইল নম্বর দিয়ে শিক্ষক যোগ করা থাকতে হবে।',
                  style: TextStyle(color: muted, fontSize: 12.5),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: busy
                    ? null
                    : isStudent
                        ? _studentLogin
                        : register
                            ? _register
                            : _staffLogin,
                style: FilledButton.styleFrom(
                    backgroundColor: primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: busy
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : Text(register ? 'রেজিস্ট্রেশন করুন' : 'লগইন করুন',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 12),
            if (!isStudent || register)
              TextButton(
                onPressed: () => setState(() {
                  register = !register;
                  if (register && tab == 0) tab = 2;
                }),
                child: Text(register
                    ? 'আগেই অ্যাকাউন্ট আছে? লগইন করুন'
                    : 'নতুন অ্যাকাউন্ট? রেজিস্ট্রেশন করুন'),
              ),
          ]),
        ),
      ),
    );
  }
}

Future<void> doLogout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('abc_student_id');
  await prefs.remove('abc_student_phone');
  try {
    await sb.auth.signOut();
  } catch (_) {}
  store.profile = null;
  store.role = null;
  store.portal = null;
}
