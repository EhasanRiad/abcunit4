import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'auth.dart';
import 'config.dart';
import 'super_admin.dart';
import 'data.dart';
import 'widgets.dart';

/* ---------------- ব্যাচ ---------------- */
class BatchesPage extends StatelessWidget {
  const BatchesPage({super.key});

  Future<void> _form(BuildContext context, [DbRow? e]) async {
    final name = TextEditingController(text: str(e?['name']));
    final schedule = TextEditingController(text: str(e?['schedule']));
    final admFee = TextEditingController(text: '${intv(e?['admission_fee'])}');
    final monFee = TextEditingController(text: '${intv(e?['monthly_fee'])}');
    var classLevel = e == null ? 8 : intv(e['class_level']);
    var active = e == null ? true : e['active'] == true;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(e == null ? 'নতুন ব্যাচ যোগ' : 'ব্যাচ সম্পাদনা',
                  style: const TextStyle(
                      fontSize: 17.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              field('ব্যাচের নাম',
                  TextField(controller: name, decoration: inputDec('যেমন: ব্যাচ ক'))),
              field(
                  'ক্লাস',
                  DropdownButtonFormField<int>(
                    value: classLevel,
                    decoration: inputDec('ক্লাস'),
                    items: [
                      for (var i = 1; i <= 12; i++)
                        DropdownMenuItem(
                            value: i,
                            child: Text(
                                'ক্লাস ${bn(i)} · ${i <= 5 ? 'প্রাইমারি' : 'হাইস্কুল ও কলেজ'}')),
                    ],
                    onChanged: (v) => setS(() => classLevel = v ?? classLevel),
                  )),
              field('সময় ও দিন',
                  TextField(controller: schedule, decoration: inputDec('যেমন: শনি–বৃহঃ বিকাল ৪টা'))),
              Row(children: [
                Expanded(
                    child: field(
                        'ভর্তি ফি (৳)',
                        TextField(
                            controller: admFee,
                            keyboardType: TextInputType.number,
                            decoration: inputDec('ভর্তি ফি')))),
                const SizedBox(width: 12),
                Expanded(
                    child: field(
                        'মাসিক ফি (৳)',
                        TextField(
                            controller: monFee,
                            keyboardType: TextInputType.number,
                            decoration: inputDec('মাসিক ফি')))),
              ]),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('সক্রিয় ব্যাচ'),
                value: active,
                onChanged: (v) => setS(() => active = v),
              ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: FilledButton.styleFrom(backgroundColor: primary),
                  child: const Text('সংরক্ষণ করুন'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    final row = {
      'name': name.text.trim(),
      'class_level': classLevel,
      'schedule': schedule.text.trim(),
      'admission_fee': numv(admFee.text),
      'monthly_fee': numv(monFee.text),
      'active': active,
    };
    try {
      if (e == null) {
        await sb.from('batches').insert(row);
        await store.logActivity('নতুন ব্যাচ যোগ করেছেন',
            '${name.text.trim()} · ক্লাস ${bn(classLevel)}');
      } else {
        await sb.from('batches').update(row).eq('id', e['id']);
        await store.logActivity('ব্যাচ সম্পাদনা করেছেন', name.text.trim());
      }
      await store.loadAll();
      if (context.mounted) toast(context, 'ব্যাচ সংরক্ষণ হয়েছে।');
    } catch (err) {
      if (context.mounted) toast(context, 'হয়নি: $err', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('ব্যাচ ব্যবস্থাপনা')),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('নতুন ব্যাচ'),
          onPressed: () => _form(context),
        ),
        body: ListView(padding: const EdgeInsets.only(bottom: 84), children: [
          if (store.batches.isEmpty) emptyState('কোনো ব্যাচ নেই'),
          for (final b in store.batches)
            card(
              onTap: () => _form(context, b),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: primary.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.groups_outlined, color: primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(str(b['name']),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        Text(
                            'ক্লাস ${bn(b['class_level'])} · ${sectionName(sectionOf(b['class_level']))} · ${bn(store.activeStudents.where((s) => s['batch_id'] == b['id']).length)} জন শিক্ষার্থী',
                            style: const TextStyle(color: muted, fontSize: 13)),
                        Text(
                            '${str(b['schedule'])} · ভর্তি ${money(b['admission_fee'])} · মাসিক ${money(b['monthly_fee'])}',
                            style: const TextStyle(color: muted, fontSize: 13)),
                      ]),
                ),
                pill(b['active'] == true ? 'সক্রিয়' : 'বন্ধ',
                    b['active'] == true ? primaryContainer : errColor),
              ]),
            ),
        ]),
      ),
    );
  }
}

/* ---------------- শিক্ষক ---------------- */
class TeachersPage extends StatelessWidget {
  const TeachersPage({super.key});

  Future<void> _form(BuildContext context, [DbRow? e]) async {
    final name = TextEditingController(text: str(e?['name']));
    final phone = TextEditingController(text: str(e?['phone']));
    var subject = str(e?['subject']).isEmpty ? subjects.first : str(e?['subject']);
    final classes = <int>{
      for (final x in (e?['classes'] as List? ?? [])) intv(x)
    };
    var active = e == null ? true : e['active'] == true;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(e == null ? 'নতুন শিক্ষক যোগ' : 'শিক্ষকের তথ্য সম্পাদনা',
                  style: const TextStyle(
                      fontSize: 17.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text(
                  'শিক্ষক বিষয়ভিত্তিক — বিষয় ও যেসব ক্লাসে পড়ান তা বাছুন। এই মোবাইল নম্বর দিয়েই শিক্ষক রেজিস্ট্রেশন করে লগইন করবেন।',
                  style: TextStyle(color: muted, fontSize: 13)),
              const SizedBox(height: 16),
              field('শিক্ষকের নাম',
                  TextField(controller: name, decoration: inputDec('নাম'))),
              field(
                  'মোবাইল নম্বর',
                  TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: inputDec('01XXXXXXXXX'))),
              field(
                  'বিষয়',
                  DropdownButtonFormField<String>(
                    value: subjects.contains(subject) ? subject : subjects.first,
                    decoration: inputDec('বিষয়'),
                    items: [
                      for (final s in subjects)
                        DropdownMenuItem(value: s, child: Text(s)),
                    ],
                    onChanged: (v) => setS(() => subject = v ?? subject),
                  )),
              field(
                  'যেসব ক্লাসে পড়ান',
                  Wrap(spacing: 7, runSpacing: 7, children: [
                    for (var i = 1; i <= 12; i++)
                      ChoiceChip(
                        label: Text(bn(i)),
                        selected: classes.contains(i),
                        onSelected: (_) => setS(() =>
                            classes.contains(i)
                                ? classes.remove(i)
                                : classes.add(i)),
                        selectedColor: primary,
                        labelStyle: TextStyle(
                            color: classes.contains(i)
                                ? Colors.white
                                : onSurface,
                            fontWeight: FontWeight.w700),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: outline),
                        showCheckmark: false,
                      ),
                  ])),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('সক্রিয়'),
                value: active,
                onChanged: (v) => setS(() => active = v),
              ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: FilledButton.styleFrom(backgroundColor: primary),
                  child: const Text('সংরক্ষণ করুন'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    if (ok != true) return;
    if (name.text.trim().isEmpty || phone.text.trim().length < 11) {
      if (context.mounted) {
        toast(context, 'নাম ও সঠিক মোবাইল নম্বর দিন।', error: true);
      }
      return;
    }
    final row = {
      'name': name.text.trim(),
      'phone': phone.text.replaceAll(RegExp(r'\D'), ''),
      'subject': subject,
      'classes': classes.toList()..sort(),
      'active': active,
    };
    try {
      if (e == null) {
        await sb.from('profiles').insert({...row, 'role': 'teacher'});
        await store.logActivity('নতুন শিক্ষক যোগ করেছেন',
            '${name.text.trim()} · $subject');
      } else {
        await sb.from('profiles').update(row).eq('id', e['id']);
        await store.logActivity('শিক্ষকের তথ্য সম্পাদনা করেছেন', name.text.trim());
      }
      await store.loadAll();
      if (context.mounted) toast(context, 'শিক্ষক সংরক্ষণ হয়েছে।');
    } catch (err) {
      if (context.mounted) {
        toast(context, 'হয়নি — এই মোবাইল নম্বর আগেই থাকতে পারে। ($err)',
            error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('শিক্ষক (বিষয়ভিত্তিক)')),
        floatingActionButton: store.isAdmin
            ? FloatingActionButton.extended(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.person_add_alt),
                label: const Text('নতুন শিক্ষক'),
                onPressed: () => _form(context),
              )
            : null,
        body: ListView(padding: const EdgeInsets.only(bottom: 84), children: [
          if (store.teachers.isEmpty) emptyState('এখনো কোনো শিক্ষক যোগ হয়নি'),
          for (final t in store.teachers)
            card(
              onTap: store.isAdmin ? () => _form(context, t) : null,
              child: Row(children: [
                avatarOf(str(t['name'])),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(str(t['name']),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        Text(
                            '${str(t['subject'])} · ক্লাস ${((t['classes'] as List?) ?? []).map((x) => bn(x)).join(', ')}',
                            style: const TextStyle(color: muted, fontSize: 13)),
                        Text(bn(t['phone']),
                            style: const TextStyle(color: muted, fontSize: 13)),
                      ]),
                ),
                pill(
                    t['auth_id'] != null ? 'লগইন চালু' : 'রেজিস্ট্রেশন বাকি',
                    t['auth_id'] != null
                        ? primaryContainer
                        : const Color(0xFFB45309)),
              ]),
            ),
        ]),
      ),
    );
  }
}

/* ---------------- রুটিন ---------------- */
class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key});
  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  String day = todayDayName();
  String batchId = '';

  Future<void> _add() async {
    var bId = batchId.isNotEmpty
        ? batchId
        : (store.batches.isEmpty ? '' : str(store.batches.first['id']));
    var d = day;
    var subject = store.isTeacher && str(store.effProfile?['subject']).isNotEmpty
        ? str(store.effProfile!['subject'])
        : subjects.first;
    var teacherId = '';
    final start = TextEditingController(text: '16:00');
    final end = TextEditingController(text: '17:00');
    final room = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('রুটিনে ক্লাস যোগ',
                  style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              field(
                  'ব্যাচ',
                  DropdownButtonFormField<String>(
                    value: bId.isEmpty ? null : bId,
                    decoration: inputDec('ব্যাচ'),
                    items: [
                      for (final b in store.batches)
                        DropdownMenuItem(
                            value: str(b['id']), child: Text(str(b['name']))),
                    ],
                    onChanged: (v) => setS(() => bId = v ?? bId),
                  )),
              field('বার',
                  chipWrap(daysBn, daysBn.indexOf(d), (i) => setS(() => d = daysBn[i]))),
              field(
                  'বিষয়',
                  DropdownButtonFormField<String>(
                    value: subjects.contains(subject) ? subject : subjects.first,
                    decoration: inputDec('বিষয়'),
                    items: [
                      for (final s in subjects)
                        DropdownMenuItem(value: s, child: Text(s)),
                    ],
                    onChanged: (v) => setS(() => subject = v ?? subject),
                  )),
              field(
                  'শিক্ষক',
                  DropdownButtonFormField<String>(
                    value: teacherId.isEmpty ? null : teacherId,
                    decoration: inputDec('শিক্ষক বাছুন (ঐচ্ছিক)'),
                    items: [
                      for (final t in store.teachers)
                        DropdownMenuItem(
                            value: str(t['id']),
                            child: Text('${str(t['name'])} · ${str(t['subject'])}')),
                    ],
                    onChanged: (v) => setS(() => teacherId = v ?? ''),
                  )),
              Row(children: [
                Expanded(
                    child: field(
                        'শুরু (ঘণ্টা:মিনিট)',
                        TextField(
                            controller: start,
                            decoration: inputDec('16:00')))),
                const SizedBox(width: 12),
                Expanded(
                    child: field(
                        'শেষ (ঘণ্টা:মিনিট)',
                        TextField(
                            controller: end, decoration: inputDec('17:00')))),
              ]),
              field('রুম', TextField(controller: room, decoration: inputDec('রুম নম্বর'))),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: FilledButton.styleFrom(backgroundColor: primary),
                  child: const Text('ক্লাস যোগ করুন'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    if (ok != true || bId.isEmpty) return;
    final teacherMatches =
        store.profiles.where((p) => p['id'] == teacherId).toList();
    final DbRow? teacher = teacherMatches.isEmpty ? null : teacherMatches.first;
    try {
      await sb.from('routine').insert({
        'batch_id': bId,
        'day': d,
        'subject': subject,
        'teacher_id': teacherId.isEmpty ? null : teacherId,
        'teacher_name': str(teacher?['name']),
        'start_time': start.text.trim(),
        'end_time': end.text.trim(),
        'room': room.text.trim(),
      });
      await store.logActivity('রুটিনে ক্লাস যোগ করেছেন',
          '${str(store.batchById(bId)?['name'])} · $d · $subject ${start.text}');
      await store.loadAll();
      if (mounted) toast(context, 'ক্লাস যোগ হয়েছে।');
    } catch (e) {
      if (mounted) toast(context, 'হয়নি: $e', error: true);
    }
  }

  String _time12(String t) {
    final p = t.split(':');
    if (p.length < 2) return bn(t);
    var h = int.tryParse(p[0]) ?? 0;
    final ap = h < 12 ? 'সকাল' : h < 17 ? 'দুপুর' : h < 20 ? 'বিকাল' : 'রাত';
    h = h % 12;
    if (h == 0) h = 12;
    return '$ap ${bn(h)}:${bn(p[1])}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final list = store.routine
            .where((r) =>
                r['day'] == day &&
                (batchId.isEmpty || r['batch_id'] == batchId))
            .toList()
          ..sort((a, b) => str(a['start_time']).compareTo(str(b['start_time'])));
        final now = TimeOfDay.now();
        final nowMin = now.hour * 60 + now.minute;
        int toMin(String t) {
          final p = t.split(':');
          return p.length < 2
              ? 0
              : (int.tryParse(p[0]) ?? 0) * 60 + (int.tryParse(p[1]) ?? 0);
        }

        return Scaffold(
          appBar: AppBar(title: const Text('ক্লাস রুটিন')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('ক্লাস যোগ'),
            onPressed: _add,
          ),
          body: ListView(padding: const EdgeInsets.only(bottom: 84), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final d in daysBn)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(d),
                        selected: day == d,
                        onSelected: (_) => setState(() => day = d),
                        selectedColor: primary,
                        labelStyle: TextStyle(
                            color: day == d ? Colors.white : onSurface,
                            fontWeight: FontWeight.w700),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: outline),
                        showCheckmark: false,
                      ),
                    ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  ChoiceChip(
                    label: const Text('সব ব্যাচ'),
                    selected: batchId.isEmpty,
                    onSelected: (_) => setState(() => batchId = ''),
                    selectedColor: secondary,
                    labelStyle: TextStyle(
                        color: batchId.isEmpty ? Colors.white : onSurface),
                    showCheckmark: false,
                  ),
                  for (final b in store.batches.where((b) => b['active'] == true))
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(str(b['name'])),
                        selected: batchId == b['id'],
                        onSelected: (_) =>
                            setState(() => batchId = str(b['id'])),
                        selectedColor: secondary,
                        labelStyle: TextStyle(
                            color: batchId == b['id'] ? Colors.white : onSurface),
                        showCheckmark: false,
                      ),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              emptyState('$day বারে কোনো ক্লাস নেই'),
            for (final r in list)
              Builder(builder: (_) {
                final isToday = day == todayDayName();
                final st = !isToday
                    ? ''
                    : nowMin > toMin(str(r['end_time']))
                        ? 'সম্পন্ন'
                        : nowMin >= toMin(str(r['start_time']))
                            ? 'চলমান'
                            : 'আসন্ন';
                return card(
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
                                    fontWeight: FontWeight.w800, fontSize: 16)),
                            Text(
                                '${_time12(str(r['start_time']))} – ${_time12(str(r['end_time']))}${str(r['teacher_name']).isNotEmpty ? ' · ${str(r['teacher_name'])}' : ''}${str(r['room']).isNotEmpty ? ' · রুম ${bn(r['room'])}' : ''}',
                                style: const TextStyle(
                                    color: muted, fontSize: 13)),
                          ]),
                    ),
                    if (st.isNotEmpty)
                      pill(
                          st,
                          st == 'চলমান'
                              ? primaryContainer
                              : st == 'সম্পন্ন'
                                  ? muted
                                  : const Color(0xFFB45309)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: errColor),
                      onPressed: () async {
                        if (!await confirmDlg(context, 'ক্লাস মুছবেন?',
                            '${str(r['subject'])} · $day ${_time12(str(r['start_time']))}')) {
                          return;
                        }
                        await sb.from('routine').delete().eq('id', r['id']);
                        await store.logActivity('রুটিন থেকে ক্লাস মুছেছেন',
                            '${str(r['subject'])} · $day');
                        await store.loadAll();
                      },
                    ),
                  ]),
                );
              }),
          ]),
        );
      },
    );
  }
}

/* ---------------- নোটিশ ---------------- */
class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});

  Future<void> _add(BuildContext context) async {
    final title = TextEditingController();
    final body = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('নতুন নোটিশ',
              style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          field('শিরোনাম',
              TextField(controller: title, decoration: inputDec('নোটিশের শিরোনাম'))),
          field(
              'বিবরণ',
              TextField(
                  controller: body,
                  maxLines: 4,
                  decoration: inputDec('নোটিশের লেখা'))),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: primary),
              child: const Text('নোটিশ প্রকাশ করুন'),
            ),
          ),
        ]),
      ),
    );
    if (ok != true || title.text.trim().isEmpty) return;
    await sb.from('notices')
        .insert({'title': title.text.trim(), 'body': body.text.trim()});
    await store.logActivity('নোটিশ প্রকাশ করেছেন', title.text.trim());
    await store.loadAll();
    if (context.mounted) toast(context, 'নোটিশ প্রকাশ হয়েছে।');
  }

  @override
  Widget build(BuildContext context) {
    if (!store.featureOn('notice')) {
      return Scaffold(
          appBar: AppBar(title: const Text('নোটিশ')),
          body: featureOffBody('নোটিশ'));
    }
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('নোটিশ')),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.campaign_outlined),
          label: const Text('নতুন নোটিশ'),
          onPressed: () => _add(context),
        ),
        body: ListView(padding: const EdgeInsets.only(bottom: 84), children: [
          if (store.notices.isEmpty) emptyState('কোনো নোটিশ নেই'),
          for (final n in store.notices)
            card(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.campaign_outlined, color: primary),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(str(n['title']),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                      Text(fmtDate(n['created_at']),
                          style: const TextStyle(color: muted, fontSize: 13)),
                    ]),
                    if (str(n['body']).isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(str(n['body']),
                          style: const TextStyle(height: 1.45)),
                    ],
                  ]),
            ),
        ]),
      ),
    );
  }
}

/* ---------------- শীট প্রদান ---------------- */
class SheetsPage extends StatefulWidget {
  const SheetsPage({super.key});
  @override
  State<SheetsPage> createState() => _SheetsPageState();
}

class _SheetsPageState extends State<SheetsPage> {
  String batchId = '';
  String sheetId = '';
  String filter = 'all';
  String q = '';
  final draft = <String, bool>{};
  String draftKey = '';
  bool busy = false;

  List<DbRow> _students(String bId) => store.activeStudents
      .where((s) => s['batch_id'] == bId)
      .toList()
    ..sort((a, b) => str(a['roll']).compareTo(str(b['roll'])));

  Future<void> _newSheet() async {
    final subject = TextEditingController();
    final chapter = TextEditingController();
    final title = TextEditingController();
    var date = todayStr();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('নতুন শীট — ${str(store.batchById(batchId)?['name'])}',
                  style: const TextStyle(
                      fontSize: 17.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              field(
                  'বিষয়',
                  TextField(
                      controller: subject,
                      decoration: inputDec('যেমন: পদার্থবিজ্ঞান'))),
              field('অধ্যায়',
                  TextField(controller: chapter, decoration: inputDec('যেমন: ৪'))),
              field('শিরোনাম',
                  TextField(controller: title, decoration: inputDec('যেমন: কাজ, শক্তি ও ক্ষমতা'))),
              field(
                  'তারিখ',
                  InkWell(
                    onTap: () async {
                      final p = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.parse(date),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100));
                      if (p != null) {
                        setS(() => date =
                            '${p.year}-${p.month.toString().padLeft(2, '0')}-${p.day.toString().padLeft(2, '0')}');
                      }
                    },
                    child: InputDecorator(
                        decoration: inputDec('তারিখ'),
                        child: Text(fmtDate(date))),
                  )),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: FilledButton.styleFrom(backgroundColor: primary),
                  child: const Text('শীট যোগ করুন'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    if (ok != true || subject.text.trim().isEmpty) return;
    try {
      final inserted = await sb.from('sheets').insert({
        'batch_id': batchId,
        'subject': subject.text.trim(),
        'chapter': chapter.text.trim(),
        'title': title.text.trim(),
        'sheet_date': date,
        'created_by': store.profile?['id'],
        'created_by_name': str(store.profile?['name']),
      }).select().single();
      await store.logActivity('নতুন শীট যোগ করেছেন',
          '${str(store.batchById(batchId)?['name'])} · ${subject.text.trim()} অধ্যায় ${chapter.text.trim()}');
      await store.loadAll();
      if (mounted) {
        setState(() {
          sheetId = str(inserted['id']);
          draftKey = '';
        });
        toast(context, 'শীট যোগ হয়েছে — কে পেয়েছে চিহ্নিত করুন।');
      }
    } catch (e) {
      if (mounted) toast(context, 'হয়নি: $e', error: true);
    }
  }

  Future<void> _save(DbRow sheet, List<DbRow> students) async {
    setState(() => busy = true);
    try {
      final rows = [
        for (final s in students)
          {
            'sheet_id': sheet['id'],
            'student_id': s['id'],
            'received': draft[str(s['id'])] ?? false,
            'updated_by': store.profile?['id'],
            'updated_at': DateTime.now().toIso8601String(),
          }
      ];
      if (rows.isNotEmpty) {
        await sb.from('sheet_distributions')
            .upsert(rows, onConflict: 'sheet_id,student_id');
      }
      final got = students.where((s) => draft[str(s['id'])] == true).length;
      await store.logActivity('শীট বিতরণ সংরক্ষণ করেছেন',
          '${str(store.batchById(batchId)?['name'])} · ${str(sheet['subject'])} অধ্যায় ${str(sheet['chapter'])} · পেয়েছে ${bn(got)}/${bn(students.length)}');
      await store.loadAll();
      if (mounted) {
        draftKey = '';
        toast(context,
            '${str(store.batchById(batchId)?['name'])}-এর শীট বিতরণের তথ্য সফলভাবে সংরক্ষণ করা হয়েছে।');
      }
    } catch (e) {
      if (mounted) toast(context, 'সংরক্ষণ হয়নি: $e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!store.featureOn('sheet')) {
      return Scaffold(
          appBar: AppBar(title: const Text('শীট প্রদান')),
          body: featureOffBody('শীট প্রদান'));
    }
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final batches =
            store.batches.where((b) => b['active'] == true).toList();
        if (!batches.any((b) => b['id'] == batchId) && batches.isNotEmpty) {
          batchId = str(batches.first['id']);
        }
        final students = _students(batchId);
        final sheets = store.sheets
            .where((x) => x['batch_id'] == batchId)
            .toList()
          ..sort((a, b) =>
              str(b['sheet_date']).compareTo(str(a['sheet_date'])));
        if (!sheets.any((x) => x['id'] == sheetId)) {
          sheetId = sheets.isEmpty ? '' : str(sheets.first['id']);
        }
        final sheetMatches = sheets.where((x) => x['id'] == sheetId).toList();
        final DbRow? sheet = sheetMatches.isEmpty ? null : sheetMatches.first;
        if (sheet != null && draftKey != sheet['id']) {
          draft.clear();
          for (final s in students) {
            final d = store.sheetDists.where((x) =>
                x['sheet_id'] == sheet['id'] && x['student_id'] == s['id']);
            draft[str(s['id'])] = d.isNotEmpty && d.first['received'] == true;
          }
          draftKey = str(sheet['id']);
        }
        final got = students.where((s) => draft[str(s['id'])] == true).length;
        final notGot = students.length - got;
        var list = students.toList()
          ..sort((a, b) {
            final ga = draft[str(a['id'])] == true ? 1 : 0;
            final gb = draft[str(b['id'])] == true ? 1 : 0;
            if (ga != gb) return ga - gb;
            return str(a['roll']).compareTo(str(b['roll']));
          });
        if (filter == 'notgot') {
          list = list.where((s) => draft[str(s['id'])] != true).toList();
        }
        if (filter == 'got') {
          list = list.where((s) => draft[str(s['id'])] == true).toList();
        }
        if (q.isNotEmpty) {
          final nq = normSearch(q);
          list = list
              .where((s) =>
                  normSearch(s['name']).contains(nq) ||
                  normSearch(s['roll']).contains(nq) ||
                  normSearch(s['student_id']).contains(nq))
              .toList();
        }
        int receivedCount(DbRow sh) => store.sheetDists
            .where((x) => x['sheet_id'] == sh['id'] && x['received'] == true)
            .length;

        return Scaffold(
          appBar: AppBar(
            title: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('শীট প্রদান'),
                  Text('ব্যাচভিত্তিক লেকচার শীট বিতরণ',
                      style: TextStyle(fontSize: 13, color: Color(0xFFDCF2E2))),
                ]),
          ),
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            if (batches.isEmpty)
              emptyState('কোনো ব্যাচ নেই', 'আগে সেটিংস → ব্যাচ থেকে ব্যাচ যোগ করুন।')
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final b in batches)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                              '${str(b['name'])} (${bn(_students(str(b['id'])).length)})'),
                          selected: batchId == b['id'],
                          onSelected: (_) => setState(() {
                            batchId = str(b['id']);
                            sheetId = '';
                            draftKey = '';
                            filter = 'all';
                            q = '';
                          }),
                          selectedColor: primary,
                          labelStyle: TextStyle(
                              color:
                                  batchId == b['id'] ? Colors.white : onSurface,
                              fontWeight: FontWeight.w700),
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: outline),
                          showCheckmark: false,
                        ),
                      ),
                  ]),
                ),
              ),
              pageHead('ব্যাচে দেওয়া শীটসমূহ', 'মোট ${bn(sheets.length)}টি শীট'),
              if (sheets.isEmpty)
                emptyState('এই ব্যাচে এখনো কোনো শীট দেওয়া হয়নি',
                    'নিচের বাটনে নতুন শীট যোগ করুন।'),
              for (final sh in sheets)
                card(
                  onTap: () => setState(() {
                    sheetId = str(sh['id']);
                    draftKey = '';
                  }),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: primary.withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.description_outlined,
                          color: primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${str(sh['subject'])} · অধ্যায় ${bn(sh['chapter'])}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            Text(
                                '${str(sh['title'])} · ${fmtDate(sh['sheet_date'])}',
                                style: const TextStyle(
                                    color: muted, fontSize: 13)),
                          ]),
                    ),
                    if (sh['id'] == sheetId)
                      pill('সক্রিয়', primaryContainer)
                    else
                      pill(
                          '${bn(receivedCount(sh))}/${bn(students.length)}',
                          receivedCount(sh) >= students.length &&
                                  students.isNotEmpty
                              ? primaryContainer
                              : const Color(0xFFB45309)),
                  ]),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: OutlinedButton.icon(
                  onPressed: _newSheet,
                  icon: const Icon(Icons.add),
                  label: const Text('নতুন শীট'),
                ),
              ),
              if (sheet != null)
                card(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${str(sheet['subject'])} · অধ্যায় ${bn(sheet['chapter'])}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800)),
                        Text(
                            '${str(sheet['title'])} — কে শীট পায়নি তা চিহ্নিত করুন',
                            style: const TextStyle(color: muted)),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, children: [
                          pill('পেয়েছে ${bn(got)}', primaryContainer),
                          pill('পায়নি ${bn(notGot)}', errColor),
                          pill('মোট ${bn(students.length)} জন', muted),
                        ]),
                        const SizedBox(height: 12),
                        TextField(
                          onChanged: (v) => setState(() => q = v),
                          decoration: inputDec('নাম, রোল বা আইডি দিয়ে খুঁজুন')
                              .copyWith(
                                  prefixIcon: const Icon(Icons.search)),
                        ),
                        const SizedBox(height: 10),
                        chipWrap(
                            [
                              'সকল (${bn(students.length)})',
                              'পায়নি (${bn(notGot)})',
                              'পেয়েছে (${bn(got)})'
                            ],
                            ['all', 'notgot', 'got'].indexOf(filter),
                            (i) => setState(() =>
                                filter = ['all', 'notgot', 'got'][i])),
                        const SizedBox(height: 8),
                        if (list.isEmpty) emptyState('এই তালিকায় কেউ নেই'),
                        for (final s in list)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(children: [
                              avatarOf(str(s['name']), r: 19),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(str(s['name']),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      Text(
                                          'রোল ${bn(s['roll'])} · আইডি ${str(s['student_id'])}',
                                          style: const TextStyle(
                                              color: muted, fontSize: 13)),
                                    ]),
                              ),
                              ChoiceChip(
                                label: Text(
                                    draft[str(s['id'])] == true
                                        ? 'পেয়েছে'
                                        : 'পায়নি'),
                                selected: draft[str(s['id'])] == true,
                                onSelected: (_) => setState(() =>
                                    draft[str(s['id'])] =
                                        draft[str(s['id'])] != true),
                                selectedColor: primaryContainer,
                                labelStyle: TextStyle(
                                    color: draft[str(s['id'])] == true
                                        ? Colors.white
                                        : errColor,
                                    fontWeight: FontWeight.w700),
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                    color: draft[str(s['id'])] == true
                                        ? primaryContainer
                                        : errColor),
                                showCheckmark: false,
                              ),
                            ]),
                          ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton.icon(
                            onPressed:
                                busy ? null : () => _save(sheet, students),
                            icon: const Icon(Icons.save_outlined),
                            label: Text(busy
                                ? 'সংরক্ষণ হচ্ছে…'
                                : 'শীট বিতরণ তথ্য সংরক্ষণ করুন'),
                            style: FilledButton.styleFrom(
                                backgroundColor: primary),
                          ),
                        ),
                      ]),
                ),
            ],
          ]),
        );
      },
    );
  }
}

/* ---------------- SMS সেন্টার ---------------- */
class SmsPage extends StatefulWidget {
  const SmsPage({super.key});
  @override
  State<SmsPage> createState() => _SmsPageState();
}

class _SmsPageState extends State<SmsPage> {
  String category = 'নোটিশ';
  String batchId = ''; // '' = সবাই
  String target = 'guardian'; // guardian | student | both
  final msg = TextEditingController();
  bool busy = false;

  List<DbRow> get recipients => store.activeStudents
      .where((s) => batchId.isEmpty || s['batch_id'] == batchId)
      .toList();

  int get numbersPerStudent => target == 'both' ? 2 : 1;
  int get parts {
    final len = msg.text.length;
    if (len == 0) return 0;
    final unicode = msg.text.runes.any((r) => r > 127);
    final per = unicode ? 70 : 160;
    return (len / per).ceil();
  }

  int get totalCost => recipients.length * numbersPerStudent * parts;

  Future<void> _send() async {
    if (msg.text.trim().isEmpty) {
      return toast(context, 'বার্তা লিখুন।', error: true);
    }
    if (recipients.isEmpty) {
      return toast(context, 'প্রাপক নেই।', error: true);
    }
    if (totalCost > store.smsBalance) {
      return toast(
          context,
          'ব্যালেন্স কম — লাগবে ${bn(totalCost)}টি, আছে ${bn(store.smsBalance)}টি। আগে রিচার্জ করুন।',
          error: true);
    }
    setState(() => busy = true);
    try {
      await sb.from('sms_log').insert({
        'category': category,
        'recipient_count': recipients.length * numbersPerStudent,
        'message': msg.text.trim(),
      });
      await sb.from('settings').upsert({
        'key': 'sms_balance',
        'value': '${store.smsBalance - totalCost}',
      }, onConflict: 'key');
      await store.logActivity('এসএমএস পাঠিয়েছেন (লগে সংরক্ষিত)',
          '$category · ${bn(recipients.length)} জন · ${bn(totalCost)}টি SMS');
      await store.loadAll();
      if (mounted) {
        msg.clear();
        toast(context, 'SMS লগে সংরক্ষিত হয়েছে, ব্যালেন্স থেকে ${bn(totalCost)}টি কেটেছে।');
      }
    } catch (e) {
      if (mounted) toast(context, 'হয়নি: $e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _recharge() async {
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
    await store.logActivity('এসএমএস ব্যালেন্স যোগ করেছেন', '${bn(add)}টি');
    await store.loadAll();
    if (mounted) toast(context, '${bn(add)}টি SMS যোগ হয়েছে।');
  }

  @override
  Widget build(BuildContext context) {
    if (!store.featureOn('sms')) {
      return Scaffold(
          appBar: AppBar(title: const Text('এসএমএস সেন্টার')),
          body: featureOffBody('এসএমএস সেন্টার'));
    }
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('এসএমএস সেন্টার')),
        body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          smsHeroCard(context),
          if (store.isAdmin)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: OutlinedButton.icon(
                onPressed: _recharge,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('ব্যালেন্স রিচার্জ / যোগ করুন'),
              ),
            ),
          const SizedBox(height: 10),
          card(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  field(
                      'ক্যাটাগরি',
                      chipWrap(['ফলাফল', 'অনুপস্থিতি', 'নোটিশ', 'ফি বকেয়া'],
                          ['ফলাফল', 'অনুপস্থিতি', 'নোটিশ', 'ফি বকেয়া']
                              .indexOf(category),
                          (i) => setState(() => category = [
                                'ফলাফল',
                                'অনুপস্থিতি',
                                'নোটিশ',
                                'ফি বকেয়া'
                              ][i]))),
                  field(
                      'প্রাপক ব্যাচ',
                      DropdownButtonFormField<String>(
                        value: batchId.isEmpty ? null : batchId,
                        decoration: inputDec('সব শিক্ষার্থী'),
                        items: [
                          for (final b in store.batches
                              .where((b) => b['active'] == true))
                            DropdownMenuItem(
                                value: str(b['id']),
                                child: Text(
                                    '${str(b['name'])} (${bn(store.activeStudents.where((s) => s['batch_id'] == b['id']).length)} জন)')),
                        ],
                        onChanged: (v) => setState(() => batchId = v ?? ''),
                      )),
                  field(
                      'কার নম্বরে যাবে',
                      chipWrap(
                          ['অভিভাবক', 'শিক্ষার্থী', 'উভয়'],
                          ['guardian', 'student', 'both'].indexOf(target),
                          (i) => setState(() =>
                              target = ['guardian', 'student', 'both'][i]))),
                  field(
                      'বার্তা',
                      TextField(
                        controller: msg,
                        maxLines: 5,
                        onChanged: (_) => setState(() {}),
                        decoration: inputDec('বার্তা লিখুন…'),
                      )),
                  Wrap(spacing: 7, children: [
                    for (final ph in ['{নাম}', '{আইডি}', '{বকেয়া}', '{ফলাফল}'])
                      ActionChip(
                        label: Text(ph),
                        onPressed: () => setState(() {
                          msg.text = '${msg.text}$ph ';
                          msg.selection = TextSelection.fromPosition(
                              TextPosition(offset: msg.text.length));
                        }),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    pill('${bn(msg.text.length)} অক্ষর', muted),
                    const SizedBox(width: 8),
                    pill('${bn(parts)} SMS/জন', secondary),
                    const SizedBox(width: 8),
                    pill('প্রাপক ${bn(recipients.length)} জন', primaryContainer),
                    const Spacer(),
                    Text('মোট কাটবে ${bn(totalCost)}টি',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: totalCost > store.smsBalance
                                ? errColor
                                : primary)),
                  ]),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: busy ? null : _send,
                      icon: const Icon(Icons.send),
                      label: Text(busy ? 'পাঠানো হচ্ছে…' : 'SMS পাঠান'),
                      style:
                          FilledButton.styleFrom(backgroundColor: primary),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                        'নোট: SMS গেটওয়ে এখনো যুক্ত হয়নি — পাঠালে লগে সংরক্ষিত হবে ও ব্যালেন্স কাটবে, আসল SMS যাবে গেটওয়ে যুক্ত হলে।',
                        style: TextStyle(color: muted, fontSize: 13)),
                  ),
                ]),
          ),
          pageHead('সাম্প্রতিক SMS'),
          if (store.smsLog.isEmpty) emptyState('এখনো কোনো SMS পাঠানো হয়নি'),
          for (final l in store.smsLog.take(15))
            card(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      pill(str(l['category']), secondary),
                      const SizedBox(width: 8),
                      Text('${bn(l['recipient_count'])} জন',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text(fmtDateTime(l['created_at']),
                          style: const TextStyle(color: muted, fontSize: 13)),
                    ]),
                    const SizedBox(height: 7),
                    Text(str(l['message']),
                        style: const TextStyle(height: 1.4)),
                  ]),
            ),
        ]),
      ),
    );
  }
}

/* ---------------- কার্যক্রম লগ ---------------- */
class ActivityLogPage extends StatefulWidget {
  const ActivityLogPage({super.key});
  @override
  State<ActivityLogPage> createState() => _ActivityLogPageState();
}

class _ActivityLogPageState extends State<ActivityLogPage> {
  String person = '';
  String range = 'all';
  String q = '';
  int limit = 200;

  @override
  Widget build(BuildContext context) {
    if (!store.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('কার্যক্রম লগ')),
        body: emptyState('এই পেজ শুধু অ্যাডমিনের জন্য'),
      );
    }
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final persons = <String>{
          for (final l in store.activityLog)
            if (str(l['actor_name']).isNotEmpty) str(l['actor_name'])
        }.toList()
          ..sort();
        final now = DateTime.now();
        var list = store.activityLog.where((l) {
          if (person.isNotEmpty && l['actor_name'] != person) return false;
          if (range != 'all') {
            final dt = DateTime.tryParse(str(l['created_at']))?.toLocal();
            if (dt == null) return false;
            if (range == 'today' &&
                !(dt.year == now.year &&
                    dt.month == now.month &&
                    dt.day == now.day)) {
              return false;
            }
            if (range == 'week' &&
                dt.isBefore(now.subtract(const Duration(days: 7)))) {
              return false;
            }
          }
          if (q.isNotEmpty &&
              !normSearch('${l['action']} ${l['details']} ${l['actor_name']}')
                  .contains(normSearch(q))) {
            return false;
          }
          return true;
        }).toList();
        final shown = list.take(limit).toList();
        return Scaffold(
          appBar: AppBar(
            title: const Text('কার্যক্রম লগ'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'রিফ্রেশ',
                onPressed: () => store.loadAll(),
              ),
            ],
          ),
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                onChanged: (v) => setState(() => q = v),
                decoration: inputDec('কাজ খুঁজুন')
                    .copyWith(prefixIcon: const Icon(Icons.search)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: person.isEmpty ? null : person,
                    decoration: inputDec('সবাই'),
                    items: [
                      for (final p in persons)
                        DropdownMenuItem(value: p, child: Text(p)),
                    ],
                    onChanged: (v) => setState(() => person = v ?? ''),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: chipWrap(['আজ', 'গত ৭ দিন', 'সব'],
                      ['today', 'week', 'all'].indexOf(range),
                      (i) => setState(
                          () => range = ['today', 'week', 'all'][i])),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            if (shown.isEmpty)
              emptyState('এখনো কোনো কার্যক্রম জমা হয়নি',
                  'লগইন, ফি সংগ্রহ, উপস্থিতি, শীট বিতরণসহ যেকোনো কাজ করলেই এখানে দেখাবে।'),
            for (final l in shown)
              card(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      avatarOf(str(l['actor_name']), r: 19),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Flexible(
                                  child: Text(str(l['actor_name']),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 7),
                                pill(
                                    l['actor_role'] == 'admin'
                                        ? 'অ্যাডমিন'
                                        : 'শিক্ষক',
                                    l['actor_role'] == 'admin'
                                        ? primary
                                        : secondary),
                              ]),
                              Text(str(l['action']),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                              if (str(l['details']).isNotEmpty)
                                Text(str(l['details']),
                                    style: const TextStyle(
                                        color: muted, fontSize: 13)),
                              Text(fmtDateTime(l['created_at']),
                                  style: const TextStyle(
                                      color: muted, fontSize: 13)),
                            ]),
                      ),
                    ]),
              ),
            if (list.length > limit)
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(
                  onPressed: () => setState(() => limit += 200),
                  child: const Text('আরো দেখুন'),
                ),
              ),
          ]),
        );
      },
    );
  }
}

/* ---------------- সেটিংস + ব্যাকাপ ---------------- */
/// সেটিংসের মূল অংশ (প্রোফাইল + প্রতিষ্ঠান/অ্যাপ সারি + লগআউট) —
/// সেটিংস ট্যাব পেজে গ্রিডের নিচে বসে, সব লেখা মাঝখানে (center)।
class SettingsBody extends StatefulWidget {
  final VoidCallback? onLogout;
  const SettingsBody({super.key, this.onLogout});
  @override
  State<SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<SettingsBody> {
  bool busy = false;

  Future<void> _backup() async {
    setState(() => busy = true);
    try {
      final data = {
        'app': 'ABC Unit-4',
        'version': appVersionName,
        'exported_at': DateTime.now().toIso8601String(),
        'batches': store.batches,
        'students': store.students,
        'profiles': store.profiles,
        'fee_payments': store.payments,
        'expenses': store.expenses,
        'exams': store.exams,
        'marks': store.marks,
        'routine': store.routine,
        'notices': store.notices,
        'sms_log': store.smsLog,
        'attendance': store.attendance,
        'sheets': store.sheets,
        'sheet_distributions': store.sheetDists,
        'activity_log': store.activityLog,
      };
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ABC-Unit4-Backup-${todayStr()}.json');
      await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(data));
      await store.logActivity('ব্যাকাপ ডাউনলোড করেছেন', 'অ্যাপ থেকে JSON');
      await Share.shareXFiles([XFile(file.path)],
          text: 'ABC Unit-4 ব্যাকাপ ${fmtDate(todayStr())}');
    } catch (e) {
      if (mounted) toast(context, 'ব্যাকাপ হয়নি: $e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _instituteInfo() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Image.asset('assets/logo.png', width: 42, height: 42),
          const SizedBox(width: 10),
          const Expanded(child: Text('ABC শিক্ষা পরিবার ইউনিট-৪')),
        ]),
        content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('স্বপ্ন থেকে শ্রেষ্ঠত্বের পথে',
                  style: TextStyle(
                      color: primary, fontWeight: FontWeight.w700)),
              SizedBox(height: 10),
              Text('ঠিকানা: স্নিগ্ধা আবাসিক এলাকা রোড ০২, উপশহর, বগুড়া',
                  style: TextStyle(height: 1.45)),
              Text('হটলাইন: ০১৭১০-৬৯৬০৬৯', style: TextStyle(height: 1.45)),
              Text('ইমেইল: abcunit4@gmail.com',
                  style: TextStyle(height: 1.45)),
              Text('ফেসবুক: facebook.com/abcunit4',
                  style: TextStyle(height: 1.45)),
            ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Text('ঠিক আছে')),
        ],
      ),
    );
  }

  Future<void> _approvalCode() async {
    final code = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('অনুমোদন কোড বদলান'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('নতুন অ্যাডমিন/শিক্ষক রেজিস্ট্রেশনে এই কোড লাগবে।',
              style: TextStyle(color: muted, fontSize: 13)),
          const SizedBox(height: 14),
          TextField(
              controller: code, decoration: inputDec('নতুন কোড লিখুন')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('বাতিল')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Text('কোড বদলান')),
        ],
      ),
    );
    if (ok != true) return;
    if (code.text.trim().length < 4) {
      if (mounted) {
        toast(context, 'কোড কমপক্ষে ৪ অক্ষরের দিন।', error: true);
      }
      return;
    }
    await sb.from('settings').upsert({
      'key': 'approval_code',
      'value': code.text.trim(),
    }, onConflict: 'key');
    await store.logActivity('অনুমোদন কোড বদলেছেন');
    await store.loadAll();
    if (mounted) toast(context, 'অনুমোদন কোড বদল হয়েছে।');
  }

  Future<void> _smsBalance() async {
    final bal = TextEditingController(text: '${store.smsBalance}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('SMS ব্যালেন্স'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('বর্তমান ব্যালেন্স: ${bn(store.smsBalance)}টি',
              style: const TextStyle(color: muted)),
          const SizedBox(height: 14),
          TextField(
              controller: bal,
              keyboardType: TextInputType.number,
              decoration: inputDec('নতুন ব্যালেন্স (টি) লিখুন')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('বাতিল')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Text('সেট করুন')),
        ],
      ),
    );
    if (ok != true) return;
    final v = intv(bal.text);
    await sb.from('settings').upsert({
      'key': 'sms_balance',
      'value': '$v',
    }, onConflict: 'key');
    await store.logActivity('এসএমএস ব্যালেন্স সেট করেছেন', '${bn(v)}টি');
    await store.loadAll();
    if (mounted) toast(context, 'SMS ব্যালেন্স ${bn(v)}টি সেট হয়েছে।');
  }

  Future<void> _logout() async {
    if (!await confirmDlg(context, 'লগআউট করবেন?', 'আবার লগইন করতে হবে।')) {
      return;
    }
    await doLogout();
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
    widget.onLogout?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final p = store.effProfile;
        return Column(children: [
                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: paleGreen,
                                  border: Border.all(
                                      color: Colors.white, width: 2),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                    str(p?['name']).trim().isEmpty
                                        ? '?'
                                        : String.fromCharCode(
                                            str(p?['name']).trim().runes.first),
                                    style: const TextStyle(
                                        color: primary,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800)),
                              ),
                              const SizedBox(height: 10),
                              Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                          str(p?['name']).isEmpty
                                              ? store.roleLabel
                                              : str(p?['name']),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 2),
                                      Text('মোবাইল ${bn(p?['phone'])}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: Color(0xFFDCF2E2),
                                              fontSize: 14)),
                                    ]),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                    color: paleGreen,
                                    borderRadius: BorderRadius.circular(99)),
                                child: Text(store.roleLabel,
                                    style: const TextStyle(
                                        color: primaryContainer,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800)),
                              ),
                            ]),
                          ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, 0),
                        child: Column(children: [
                          sectionTitle('প্রতিষ্ঠান', null, true),
                          card(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(children: [
                              settingRow(Icons.info_outline,
                                  'প্রতিষ্ঠানের তথ্য', 'নাম, ঠিকানা ও হটলাইন',
                                  center: true, onTap: _instituteInfo),
                              if (store.isAdmin) ...[
                                const Divider(height: 1, indent: 16, endIndent: 16),
                                settingRow(Icons.key_outlined,
                                    'অনুমোদন কোড বদলান',
                                    'শিক্ষক / অ্যাডমিন রেজিস্ট্রেশন',
                                    center: true, onTap: _approvalCode),
                              ],
                            ]),
                          ),
                          sectionTitle('অ্যাপ ও ডেটা', null, true),
                          card(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(children: [
                              settingRow(
                                Icons.sms_outlined,
                                'এসএমএস ব্যালেন্স',
                                'বর্তমান ব্যালেন্স',
                                trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('${bn(store.smsBalance)}টি',
                                          style: const TextStyle(
                                              color: primaryContainer,
                                              fontWeight: FontWeight.w800)),
                                      const SizedBox(width: 8),
                                      if (store.isAdmin) pill('রিচার্জ', primary),
                                    ]),
                                center: true,
                                onTap: store.isAdmin ? _smsBalance : null,
                              ),
                              if (store.featureOn('backup') && !store.isStaff) ...[
                                const Divider(height: 1, indent: 16, endIndent: 16),
                                settingRow(Icons.backup_outlined,
                                    'ব্যাকাপ ও রিস্টোর',
                                    'সব ডেটা JSON ফাইলে শেয়ার করুন',
                                    trailing: busy
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2.2))
                                        : null,
                                    center: true, onTap: busy ? null : _backup),
                              ],
                              if (store.isAdmin) ...[
                                const Divider(height: 1, indent: 16, endIndent: 16),
                                settingRow(Icons.history, 'কার্যক্রম লগ',
                                    'কে কখন কী করেছেন',
                                    center: true,
                                    onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const ActivityLogPage()))),
                              ],
                              if (store.isSuper && store.viewAs == null) ...[
                                const Divider(height: 1, indent: 16, endIndent: 16),
                                settingRow(Icons.shield, 'সুপার অ্যাডমিন প্যানেল',
                                    'টগল · আপডেট · টেস্ট মোড',
                                    center: true,
                                    trailing: pill('SUPER', primary),
                                    onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const SuperAdminPage()))),
                              ],
                            ]),
                          ),
                          if (store.viewAs == null)
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              child: Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                child: InkWell(
                                  onTap: _logout,
                                  borderRadius: BorderRadius.circular(18),
                                  child: Container(
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      border:
                                          Border.all(color: errColor, width: 1.4),
                                    ),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.logout,
                                              color: errColor, size: 24),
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
                            child: Text(
                                'ABC UNIT-4 · v${bn(appVersionName)} (বিল্ড ${bn(appVersionCode)})',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: muted, fontSize: 13)),
                          ),
                        ]),
                      ),
        ]);
      },
    );
  }
}

/// আলাদা সেটিংস পেজ (দরকার হলে) — ট্যাবের ভেতরে SettingsBody-ই বসে
class SettingsPage extends StatelessWidget {
  final VoidCallback? onLogout;
  const SettingsPage({super.key, this.onLogout});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            CurveHeader(
              title: 'সেটিংস',
              subtitle: 'প্রতিষ্ঠান ও অ্যাপ ব্যবস্থাপনা',
              center: true,
              leading:
                  headerIconBtn(Icons.arrow_back, () => Navigator.pop(context)),
              bottomPad: 14,
            ),
            SettingsBody(onLogout: onLogout),
          ]),
        ),
      );
}
