import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';
import 'pages_accounts.dart';
import 'pages_results.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});
  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  String q = '';
  String batchId = '';
  String sec = 'all';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        var list = store.students.where((s) {
          if (batchId.isNotEmpty && s['batch_id'] != batchId) return false;
          if (sec != 'all' && sectionOf(s['class_level']) != sec) return false;
          if (q.isNotEmpty) {
            final nq = normSearch(q);
            final hit = normSearch(s['name']).contains(nq) ||
                normSearch(s['student_id']).contains(nq) ||
                normSearch(s['roll']).contains(nq);
            if (!hit) return false;
          }
          return true;
        }).toList()
          ..sort((a, b) => str(a['roll'])
              .compareTo(str(b['roll'])));
        return Scaffold(
          body: ListView(children: [
            pageHead(
                'শিক্ষার্থী',
                'মোট ${bn(store.activeStudents.length)} জন সক্রিয়',
                store.isAdmin
                    ? headerIconBtn(
                        Icons.person_add_alt,
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AdmissionPage())),
                        tooltip: 'ভর্তি')
                    : null),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => setState(() => q = v),
                decoration: inputDec('নাম, আইডি বা রোল দিয়ে খুঁজুন')
                    .copyWith(prefixIcon: const Icon(Icons.search)),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: chipWrap(
                  ['সব', 'প্রাইমারি ১–৫', 'হাইস্কুল ও কলেজ ৬–১২'],
                  ['all', 'primary', 'high'].indexOf(sec),
                  (i) => setState(() => sec = ['all', 'primary', 'high'][i])),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                ChoiceChip(
                  label: const Text('সব ব্যাচ'),
                  selected: batchId.isEmpty,
                  onSelected: (_) => setState(() => batchId = ''),
                  selectedColor: primary,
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
                      onSelected: (_) => setState(() => batchId = str(b['id'])),
                      selectedColor: primary,
                      labelStyle: TextStyle(
                          color: batchId == b['id'] ? Colors.white : onSurface),
                      showCheckmark: false,
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 8),
            if (list.isEmpty)
              emptyState('কোনো শিক্ষার্থী পাওয়া যায়নি',
                  store.isAdmin ? 'উপরের বাটনে নতুন শিক্ষার্থী যোগ করুন।' : null),
            if (list.isNotEmpty)
              groupCard([for (final s in list) _studentTile(context, s)]),
            const SizedBox(height: 24),
          ]),
        );
      },
    );
  }
}

Widget _studentTile(BuildContext context, DbRow s) {
  final due = store.studentDue(s).due;
  final batch = store.batchById(s['batch_id']);
  return InkWell(
    onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => StudentProfilePage(studentId: str(s['id'])))),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        avatarOf(str(s['name']), r: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(str(s['name']),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            Text(
                'আইডি ${str(s['student_id'])} · রোল ${bn(s['roll'])} · ক্লাস ${bn(s['class_level'])}${batch != null ? ' · ${str(batch['name'])}' : ''}',
                style: const TextStyle(color: muted, fontSize: 13)),
          ]),
        ),
        const SizedBox(width: 8),
        if (s['status'] != 'active')
          pill('বন্ধ', errColor)
        else if (due > 0)
          pill('বকেয়া ${money(due)}', errColor)
        else
          const Text('পরিশোধিত', style: TextStyle(color: muted, fontSize: 13)),
        const Icon(Icons.chevron_right, color: muted, size: 20),
      ]),
    ),
  );
}

class StudentProfilePage extends StatelessWidget {
  final String studentId;
  const StudentProfilePage({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final s = store.studentById(studentId);
        if (s == null) {
          return Scaffold(
              appBar: AppBar(),
              body: emptyState('শিক্ষার্থী পাওয়া যায়নি'));
        }
        final due = store.studentDue(s);
        final pays = store.payments
            .where((p) => p['student_id'] == s['id'])
            .toList();
        final att = store.attendance.where((a) => a['student_id'] == s['id']);
        final present = att.where((a) => a['status'] == 'present').length;
        final absent = att.where((a) => a['status'] == 'absent').length;
        final leave = att.where((a) => a['status'] == 'leave').length;
        final attPct = att.isEmpty ? 0 : (present / att.length * 100).round();
        final batch = store.batchById(s['batch_id']);
        return Scaffold(
          appBar: AppBar(
            title: const Text('শিক্ষার্থীর প্রোফাইল'),
            actions: [
              if (store.isAdmin)
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'সম্পাদনা',
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AdmissionPage(existing: s))),
                ),
            ],
          ),
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            card(
              child: Row(children: [
                avatarOf(str(s['name']), r: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(str(s['name']),
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(
                            'আইডি ${str(s['student_id'])} · রোল ${bn(s['roll'])} · ক্লাস ${bn(s['class_level'])}${batch != null ? ' · ${str(batch['name'])}' : ''}',
                            style: const TextStyle(color: muted)),
                        const SizedBox(height: 5),
                        Row(children: [
                          pill(sectionName(sectionOf(s['class_level'])),
                              secondary),
                          const SizedBox(width: 6),
                          pill(s['status'] == 'active' ? 'সক্রিয়' : 'বন্ধ',
                              s['status'] == 'active'
                                  ? primaryContainer
                                  : errColor),
                        ]),
                      ]),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: statCard('মোট বকেয়া', money(due.due),
                            Icons.account_balance_wallet_outlined,
                            const Color(0xFFB45309))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: statCard('মোট জমা', money(due.paid),
                            Icons.payments_outlined, primaryContainer)),
                  ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: statCard(
                  'উপস্থিতি',
                  att.isEmpty ? '—' : '${bn(attPct)}%',
                  Icons.fact_check_outlined,
                  secondary,
                  sub: att.isEmpty
                      ? 'এখনো হাজিরা নেওয়া হয়নি'
                      : 'মোট ${bn(att.length)} দিনের হিসাব'),
            ),
            card(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: attSummaryRow(present, absent, leave),
            ),
            card(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ফি বিবরণ',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _kv('ভর্তি ফি', money(s['admission_fee'])),
                    _kv('মাসিক ফি', money(s['monthly_fee'])),
                    _kv('ভর্তি বকেয়া', money(due.admissionDue)),
                    _kv('বেতনের মাস ধরা হয়েছে', '${bn(due.months)} মাস'),
                    _kv('সর্বমোট পাওনা', money(due.expected)),
                    _kv('জমা হয়েছে', money(due.paid)),
                    _kv('বাকি আছে', money(due.due), bold: true),
                    if (store.isAdmin && due.due > 0) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      FeeCollectPage(student: s))),
                          icon: const Icon(Icons.payments),
                          label: const Text('ফি সংগ্রহ করুন'),
                          style: FilledButton.styleFrom(
                              backgroundColor: primary),
                        ),
                      ),
                    ],
                  ]),
            ),
            card(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ব্যক্তিগত তথ্য',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _kv('স্কুল',
                        s['school_type'] == 'Others' ? str(s['school_name']) : str(s['school_type'])),
                    _kv('জন্ম তারিখ', fmtDate(s['dob'])),
                    _kv('লিঙ্গ', str(s['gender'])),
                    _kv('ধর্ম', str(s['religion'])),
                    _kv('রক্তের গ্রুপ', str(s['blood_group'])),
                    _kv('হোয়াটসঅ্যাপ', bn(s['whatsapp'])),
                    _kv('ঠিকানা', str(s['address'])),
                    _kv('অভিভাবক', str(s['guardian_name'])),
                    _kv('পিতার মোবাইল', bn(s['father_phone'])),
                    _kv('মাতার মোবাইল', bn(s['mother_phone'])),
                    _kv('রেফার করেছেন', str(s['refer_by'])),
                    _kv('ভর্তির তারিখ', fmtDate(s['admission_date'])),
                  ]),
            ),
            pageHead('ফলাফল'),
            _studentResults(context, s),
            pageHead('জমার ইতিহাস'),
            if (pays.isEmpty) emptyState('এখনো কোনো জমা নেই'),
            for (final p in pays)
              card(
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(money(p['amount']),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16)),
                          Text(
                              '${monthLabel(str(p['month']))} · ${str(p['receipt_no'])} · ${fmtDate(p['created_at'])}',
                              style: const TextStyle(color: muted, fontSize: 13)),
                          if (str(p['collected_by_name']).isNotEmpty)
                            Text(
                                'গ্রহণকারী: ${str(p['collected_by_name'])}${str(p['collected_by_role']).isNotEmpty ? ' (${p['collected_by_role'] == 'admin' ? 'অ্যাডমিন' : 'শিক্ষক'})' : ''}',
                                style: const TextStyle(
                                    color: muted, fontSize: 13)),
                        ]),
                  ),
                  if (store.isAdmin)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: errColor),
                      onPressed: () async {
                        if (!await confirmDlg(context, 'জমা মুছবেন?',
                            '${money(p['amount'])}-এর এই জমার রেকর্ড মুছে যাবে।')) {
                          return;
                        }
                        await sb.from('fee_payments').delete().eq('id', p['id']);
                        await store.logActivity('ফি জমার রেকর্ড মুছেছেন',
                            '${str(s['name'])} · ${money(p['amount'])}');
                        await store.loadAll();
                      },
                    ),
                ]),
              ),
            if (store.isAdmin)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final next = s['status'] == 'active' ? 'inactive' : 'active';
                    if (!await confirmDlg(
                        context,
                        next == 'inactive' ? 'শিক্ষার্থী বন্ধ করবেন?' : 'শিক্ষার্থী চালু করবেন?',
                        str(s['name']))) {
                      return;
                    }
                    await sb.from('students')
                        .update({'status': next}).eq('id', s['id']);
                    await store.logActivity(
                        next == 'active'
                            ? 'শিক্ষার্থী চালু করেছেন'
                            : 'শিক্ষার্থী বন্ধ করেছেন',
                        '${str(s['name'])} (${str(s['student_id'])})');
                    await store.loadAll();
                  },
                  icon: Icon(s['status'] == 'active'
                      ? Icons.person_off_outlined
                      : Icons.person_outline),
                  label: Text(s['status'] == 'active'
                      ? 'শিক্ষার্থী বন্ধ করুন'
                      : 'শিক্ষার্থী চালু করুন'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor:
                          s['status'] == 'active' ? errColor : primary),
                ),
              ),
          ]),
        );
      },
    );
  }

  Widget _kv(String k, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 2,
              child: Text(k, style: const TextStyle(color: muted, fontSize: 14))),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(v.isEmpty ? '—' : v,
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 14)),
          ),
        ]),
      );

  Widget _studentResults(BuildContext context, DbRow s) {
    final examIds = store.marks
        .where((m) => m['student_id'] == s['id'] && m['obtained'] != null)
        .map((m) => m['exam_id'])
        .toSet();
    final exams = store.exams
        .where((e) => examIds.contains(e['id']) && e['published'] == true)
        .toList();
    if (exams.isEmpty) return emptyState('এখনো প্রকাশিত ফলাফল নেই');
    return Column(children: [
      for (final e in exams)
        Builder(builder: (_) {
          final ms = store.marks
              .where((m) => m['exam_id'] == e['id'] && m['student_id'] == s['id'] && m['obtained'] != null)
              .toList();
          final total = ms.fold(0.0, (a, m) => a + numv(m['obtained']));
          final full = ms.fold(0.0, (a, m) => a + numv(m['full_marks']));
          final pct = full == 0 ? 0.0 : total / full * 100;
          return card(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => MarksheetPage(exam: e, student: s))),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(str(e['name']),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('মোট ${bn(total.round())}/${bn(full.round())} · ${bn(pct.toStringAsFixed(1))}%',
                          style: const TextStyle(color: muted, fontSize: 13)),
                    ]),
              ),
              pill(gradeOf(pct), primaryContainer),
              const Icon(Icons.chevron_right, color: muted),
            ]),
          );
        }),
    ]);
  }
}

/// ভর্তি ফরম (যোগ + সম্পাদনা) — স্ক্রল ফরম, চিপে রিসেট হয় না
class AdmissionPage extends StatefulWidget {
  final DbRow? existing;
  const AdmissionPage({super.key, this.existing});
  @override
  State<AdmissionPage> createState() => _AdmissionPageState();
}

class _AdmissionPageState extends State<AdmissionPage> {
  final c = <String, TextEditingController>{};
  String batchId = '';
  int classLevel = 8;
  String school = 'BMSC';
  String gender = 'ছেলে';
  String blood = '';
  bool gift = false;
  String feeStart = monthKey();
  bool busy = false;
  String idErr = '';

  int step = 0; // 0 শিক্ষার্থী · 1 অভিভাবক · 2 ফি
  final _stepKeys = List.generate(3, (_) => GlobalKey());
  final _viewKey = GlobalKey();

  void _setStep(int i) {
    if (step != i && mounted) setState(() => step = i);
  }

  void _goStep(int i) {
    FocusScope.of(context).unfocus();
    _setStep(i);
    final ctx = _stepKeys[i].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    }
  }

  // হাত দিয়ে স্ক্রল করলে যে অংশ চোখের সামনে, সেই ধাপ জ্বলবে
  bool _onScroll(ScrollUpdateNotification n) {
    if (n.dragDetails == null || n.metrics.axis != Axis.vertical) return false;
    final view = _viewKey.currentContext?.findRenderObject() as RenderBox?;
    if (view == null) return false;
    var now = 0;
    for (var i = 1; i < 3; i++) {
      final box = _stepKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box != null &&
          box.localToGlobal(Offset.zero, ancestor: view).dy <
              view.size.height * .4) {
        now = i;
      }
    }
    if (n.metrics.extentAfter < 40) now = 2;
    _setStep(now);
    return false;
  }

  // অংশের যেকোনো ঘরে ট্যাপ বা ফোকাস গেলে সেই ধাপ হাইলাইট
  Widget _stepArea(int i, List<Widget> children) => Focus(
        key: _stepKeys[i],
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (has) {
          if (has) _setStep(i);
        },
        child: Listener(
          onPointerDown: (_) => _setStep(i),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children),
        ),
      );

  TextEditingController ctl(String k, [String v = '']) =>
      c.putIfAbsent(k, () => TextEditingController(text: v));

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      batchId = str(e['batch_id']);
      classLevel = intv(e['class_level']);
      school = str(e['school_type']).isEmpty ? 'BMSC' : str(e['school_type']);
      gender = str(e['gender']).isEmpty ? 'ছেলে' : str(e['gender']);
      blood = str(e['blood_group']);
      gift = e['gift'] == true;
      feeStart = str(e['fee_start_month']).isEmpty
          ? monthKey()
          : str(e['fee_start_month']);
      ctl('id', str(e['student_id']));
      ctl('roll', str(e['roll']));
      ctl('name', str(e['name']));
      ctl('schoolName', str(e['school_name']));
      ctl('dob', str(e['dob']));
      ctl('religion', str(e['religion']).isEmpty ? 'ইসলাম' : str(e['religion']));
      ctl('whatsapp', str(e['whatsapp']));
      ctl('address', str(e['address']));
      ctl('guardian', str(e['guardian_name']));
      ctl('father', str(e['father_phone']));
      ctl('mother', str(e['mother_phone']));
      ctl('refer', str(e['refer_by']));
      ctl('fee', '${intv(e['admission_fee'])}');
      ctl('monthly', '${intv(e['monthly_fee'])}');
      ctl('date', str(e['admission_date']).isEmpty ? todayStr() : str(e['admission_date']));
      ctl('course', '${intv(e['course_fee'])}');
      ctl('first', '${intv(e['first_payment'])}');
      ctl('total', '${intv(e['total_fee'])}');
      ctl('down', '${intv(e['down_payment'])}');
    } else {
      ctl('date', todayStr());
      ctl('religion', 'ইসলাম');
      for (final k in ['fee', 'monthly', 'course', 'first', 'total', 'down']) {
        ctl(k, '0');
      }
    }
  }

  @override
  void dispose() {
    for (final x in c.values) {
      x.dispose();
    }
    super.dispose();
  }

  double get dueNow {
    final total = numv(ctl('total').text), down = numv(ctl('down').text);
    final fee = numv(ctl('fee').text), first = numv(ctl('first').text);
    final d = total > 0 ? total - down : fee - first;
    return d < 0 ? 0 : d;
  }

  Future<void> _pickDate(String key) async {
    final cur = DateTime.tryParse(ctl(key).text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: cur,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => ctl(key).text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}');
    }
  }

  Future<void> _submit() async {
    final e = widget.existing;
    final studentId = ctl('id').text.trim();
    if (studentId.isEmpty || ctl('name').text.trim().isEmpty) {
      return toast(context, 'শিক্ষার্থী আইডি ও নাম আবশ্যক।', error: true);
    }
    final dup = store.students.any((s) =>
        str(s['student_id']).toLowerCase() == studentId.toLowerCase() &&
        (e == null || s['id'] != e['id']));
    if (dup) return toast(context, 'এই আইডি আগেই আছে — অন্য আইডি দিন।', error: true);
    if (ctl('father').text.trim().isEmpty &&
        ctl('mother').text.trim().isEmpty) {
      return toast(context, 'বাবা অথবা মায়ের যেকোনো একটি মোবাইল নম্বর আবশ্যক',
          error: true);
    }
    if (batchId.isEmpty) return toast(context, 'ব্যাচ নির্বাচন করুন।', error: true);
    setState(() => busy = true);
    final row = <String, dynamic>{
      'student_id': studentId,
      'roll': ctl('roll').text.trim(),
      'name': ctl('name').text.trim(),
      'batch_id': batchId,
      'class_level': classLevel,
      'school_type': school,
      'school_name': school == 'Others' ? ctl('schoolName').text.trim() : '',
      'dob': ctl('dob').text.trim().isEmpty ? null : ctl('dob').text.trim(),
      'gender': gender,
      'religion': ctl('religion').text.trim(),
      'blood_group': blood,
      'whatsapp': ctl('whatsapp').text.trim(),
      'address': ctl('address').text.trim(),
      'guardian_name': ctl('guardian').text.trim(),
      'father_phone': ctl('father').text.trim(),
      'mother_phone': ctl('mother').text.trim(),
      'refer_by': ctl('refer').text.trim(),
      'admission_fee': numv(ctl('fee').text),
      'gift': gift,
      'monthly_fee': numv(ctl('monthly').text),
      'admission_date': ctl('date').text.trim(),
      'course_fee': numv(ctl('course').text),
      'first_payment': numv(ctl('first').text),
      'total_fee': numv(ctl('total').text),
      'down_payment': numv(ctl('down').text),
      'fee_start_month': feeStart,
    };
    try {
      if (e == null) {
        final inserted =
            await sb.from('students').insert(row).select().single();
        final firstPay = numv(ctl('down').text) > 0
            ? numv(ctl('down').text)
            : numv(ctl('first').text);
        if (firstPay > 0) {
          await sb.from('fee_payments').insert({
            'student_id': inserted['id'],
            'month': feeStart,
            'amount': firstPay,
            'method': '',
            'receipt_no': 'RCP-${4000 + store.payments.length + 1}',
            'note': 'ভর্তির সময় জমা',
            'section': sectionOf(classLevel),
            'collected_by': store.profile?['id'],
            'collected_by_name': str(store.profile?['name']),
            'collected_by_role': store.role ?? '',
          });
        }
        await store.logActivity('নতুন শিক্ষার্থী ভর্তি করেছেন',
            '${ctl('name').text.trim()} ($studentId) · ক্লাস ${bn(classLevel)}');
      } else {
        await sb.from('students').update(row).eq('id', e['id']);
        await store.logActivity('শিক্ষার্থীর তথ্য সম্পাদনা করেছেন',
            '${ctl('name').text.trim()} ($studentId)');
      }
      await store.loadAll();
      if (mounted) {
        toast(context, e == null ? 'ভর্তি সম্পন্ন হয়েছে।' : 'তথ্য হালনাগাদ হয়েছে।');
        Navigator.pop(context);
      }
    } catch (err) {
      if (mounted) toast(context, 'সংরক্ষণ হয়নি: $err', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _sec(int at, String title, List<Widget> children) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: step == at ? primary : Colors.transparent, width: 2),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: step == at ? primary : onSurface)),
          const SizedBox(height: 16),
          ...children,
        ]),
      );

  // একটাই লেবেল (উপরে), ঘরের ভেতরে শুধু উদাহরণ — ডাবল প্লেসহোল্ডার নেই
  static const _placeholders = {
    'name': 'শিক্ষার্থীর পূর্ণ নাম',
    'roll': 'যেমন: ৫',
    'schoolName': 'স্কুলের নাম লিখুন',
    'guardian': 'অভিভাবকের পুরো নাম',
    'father': '01XXXXXXXXX',
    'mother': '01XXXXXXXXX',
    'fee': 'টাকার পরিমাণ',
    'monthly': 'টাকার পরিমাণ',
    'course': 'টাকার পরিমাণ',
    'first': 'টাকার পরিমাণ',
    'total': 'টাকার পরিমাণ',
    'down': 'টাকার পরিমাণ',
  };

  Widget _tf(String key, String label,
          {TextInputType? kb, String? hint, ValueChanged<String>? onChanged}) =>
      field(
          label,
          TextField(
            controller: ctl(key),
            keyboardType: kb,
            onChanged: onChanged,
            decoration:
                inputDec('', hint: hint ?? _placeholders[key] ?? 'লিখুন'),
          ));

  @override
  Widget build(BuildContext context) {
    final feeMonths = List.generate(6, (i) {
      final d = DateTime(DateTime.now().year, DateTime.now().month + i);
      return monthKey(d);
    });
    if (!feeMonths.contains(feeStart)) feeMonths.insert(0, feeStart);
    Widget stepPill(int i, String text) => Expanded(
          child: Semantics(
            button: true,
            selected: step == i,
            child: GestureDetector(
              onTap: () => _goStep(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: step == i ? primary : Colors.white,
                    borderRadius: BorderRadius.circular(22)),
                child: Text(text,
                    style: TextStyle(
                        color: step == i ? Colors.white : muted,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
              ),
            ),
          ),
        );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          CurveHeader(
            title: widget.existing == null
                ? 'ভর্তি ফরম'
                : 'শিক্ষার্থীর তথ্য সম্পাদনা',
            subtitle: widget.existing == null
                ? 'নতুন শিক্ষার্থী ভর্তি'
                : 'তথ্য বদলে সংরক্ষণ করুন',
            leading: headerIconBtn(
                Icons.arrow_back, () => Navigator.pop(context)),
            child: Row(children: [
              stepPill(0, '১ শিক্ষার্থী'),
              const SizedBox(width: 8),
              stepPill(1, '২ অভিভাবক'),
              const SizedBox(width: 8),
              stepPill(2, '৩ ফি'),
            ]),
          ),
          Expanded(
            key: _viewKey,
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: _onScroll,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
        _stepArea(0, [
        _sec(0, 'প্রাতিষ্ঠানিক তথ্য', [
          field(
              'ব্যাচ',
              DropdownButtonFormField<String>(
                value: batchId.isEmpty ? null : batchId,
                decoration: inputDec('ব্যাচ নির্বাচন করুন'),
                items: [
                  for (final b in store.batches.where((b) => b['active'] == true))
                    DropdownMenuItem(
                        value: str(b['id']),
                        child: Text(
                            '${str(b['name'])} (ক্লাস ${bn(b['class_level'])})')),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  final b = store.batchById(v);
                  setState(() {
                    batchId = v;
                    if (b != null) {
                      classLevel = intv(b['class_level']);
                      ctl('fee').text = '${intv(b['admission_fee'])}';
                      ctl('monthly').text = '${intv(b['monthly_fee'])}';
                    }
                  });
                },
              )),
          field(
              'শ্রেণি (১–১২)',
              Wrap(spacing: 9, runSpacing: 9, children: [
                for (var i = 1; i <= 12; i++)
                  ChoiceChip(
                    label: Text(bn(i)),
                    selected: classLevel == i,
                    onSelected: (_) => setState(() => classLevel = i),
                    selectedColor: primary,
                    labelStyle: TextStyle(
                        color: classLevel == i ? Colors.white : onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                        color: classLevel == i ? primary : outline,
                        width: 1.2),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99)),
                    showCheckmark: false,
                  ),
              ])),
          Row(children: [
            Expanded(
                child: _tf('id', 'শিক্ষার্থী আইডি (ম্যানুয়ালি)',
                    hint: 'যেমন: U4-125', onChanged: (v) {
              final dup = store.students.any((s) =>
                  str(s['student_id']).toLowerCase() == v.trim().toLowerCase() &&
                  (widget.existing == null ||
                      s['id'] != widget.existing!['id']));
              setState(() =>
                  idErr = dup ? 'এই আইডি আগেই আছে — অন্য আইডি দিন।' : '');
            })),
            const SizedBox(width: 12),
            Expanded(child: _tf('roll', 'রোল নম্বর')),
          ]),
          if (idErr.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(idErr,
                  style: const TextStyle(
                      color: errColor, fontWeight: FontWeight.w600)),
            ),
        ]),
        _sec(0, 'শিক্ষার্থীর তথ্য', [
          _tf('name', 'নাম *', hint: 'শিক্ষার্থীর পূর্ণ নাম'),
          field(
              'স্কুল',
              chipWrap(['BMSC', 'BLSC', 'অন্যান্য'],
                  ['BMSC', 'BLSC', 'Others'].indexOf(school),
                  (i) => setState(
                      () => school = ['BMSC', 'BLSC', 'Others'][i]))),
          if (school == 'Others') _tf('schoolName', 'স্কুলের নাম লিখুন'),
          Row(children: [
            Expanded(
                child: field(
                    'জন্ম তারিখ',
                    InkWell(
                      onTap: () => _pickDate('dob'),
                      child: InputDecorator(
                        decoration: inputDec(''),
                        child: Text(ctl('dob').text.isEmpty
                            ? 'তারিখ বাছুন'
                            : fmtDate(ctl('dob').text)),
                      ),
                    ))),
            const SizedBox(width: 12),
            Expanded(
                child: field(
                    'ধর্ম',
                    DropdownButtonFormField<String>(
                      value: ctl('religion').text,
                      decoration: inputDec('ধর্ম বাছুন'),
                      items: [
                        for (final r in ['ইসলাম', 'হিন্দু', 'বৌদ্ধ', 'খ্রিস্টান', 'অন্যান্য'])
                          DropdownMenuItem(value: r, child: Text(r)),
                      ],
                      onChanged: (v) =>
                          setState(() => ctl('religion').text = v ?? 'ইসলাম'),
                    ))),
          ]),
          field(
              'লিঙ্গ',
              chipWrap(['ছেলে (M)', 'মেয়ে (F)'],
                  gender == 'মেয়ে' ? 1 : 0,
                  (i) => setState(() => gender = i == 1 ? 'মেয়ে' : 'ছেলে'))),
          field(
              'রক্তের গ্রুপ',
              Wrap(spacing: 7, runSpacing: 7, children: [
                for (final v in ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'])
                  ChoiceChip(
                    label: Text(v),
                    selected: blood == v,
                    onSelected: (_) =>
                        setState(() => blood = blood == v ? '' : v),
                    selectedColor: primary,
                    labelStyle: TextStyle(
                        color: blood == v ? Colors.white : onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                        color: blood == v ? primary : outline, width: 1.2),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99)),
                    showCheckmark: false,
                  ),
              ])),
          _tf('whatsapp', 'হোয়াটসঅ্যাপ নম্বর',
              kb: TextInputType.phone, hint: '01XXXXXXXXX'),
          _tf('address', 'বর্তমান ঠিকানা', hint: 'বাসা/গ্রাম, এলাকা, বগুড়া'),
        ]),
        ]),
        _stepArea(1, [
        _sec(1, 'অভিভাবকের তথ্য', [
          _tf('guardian', 'অভিভাবকের নাম'),
          _tf('father', 'পিতার মোবাইল', kb: TextInputType.phone),
          _tf('mother', 'মাতার মোবাইল', kb: TextInputType.phone),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
                'বাবা অথবা মায়ের যেকোনো একটি মোবাইল নম্বর আবশ্যক — দুটোই দেওয়া বাধ্যতামূলক নয়।',
                style: TextStyle(color: muted, fontSize: 13)),
          ),
          _tf('refer', 'রেফার করেছেন', hint: 'কার মাধ্যমে এসেছেন'),
        ]),
        ]),
        _stepArea(2, [
        _sec(2, 'পেমেন্ট তথ্য', [
          Row(children: [
            Expanded(
                child: _tf('fee', 'এই শিক্ষার্থীর ভর্তি ফি (৳)',
                    kb: TextInputType.number,
                    onChanged: (_) => setState(() {}))),
            const SizedBox(width: 12),
            Expanded(
                child: _tf('monthly', 'এই শিক্ষার্থীর মাসিক ফি (৳)',
                    kb: TextInputType.number)),
          ]),
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
                'ব্যাচ বাছলে ব্যাচের ফি অটো বসবে — এই শিক্ষার্থীর জন্য চাইলে বদলে লিখুন।',
                style: TextStyle(color: muted, fontSize: 13)),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('গিফট / উপহার দেওয়া হয়েছে'),
            value: gift,
            onChanged: (v) => setState(() => gift = v ?? false),
          ),
          Row(children: [
            Expanded(
                child: field(
                    'ভর্তির তারিখ',
                    InkWell(
                      onTap: () => _pickDate('date'),
                      child: InputDecorator(
                        decoration: inputDec(''),
                        child: Text(fmtDate(ctl('date').text)),
                      ),
                    ))),
            const SizedBox(width: 12),
            Expanded(
                child: field(
                    'বেতন শুরুর মাস',
                    DropdownButtonFormField<String>(
                      value: feeStart,
                      decoration: inputDec('মাস বাছুন'),
                      items: [
                        for (final m in feeMonths)
                          DropdownMenuItem(value: m, child: Text(monthLabel(m))),
                      ],
                      onChanged: (v) => setState(() => feeStart = v ?? feeStart),
                    ))),
          ]),
          Row(children: [
            Expanded(
                child: _tf('course', 'কোর্স ফি (৳)', kb: TextInputType.number)),
            const SizedBox(width: 10),
            Expanded(
                child: _tf('first', 'প্রথম পেমেন্ট (৳)',
                    kb: TextInputType.number,
                    onChanged: (_) => setState(() {}))),
            const SizedBox(width: 10),
            Expanded(
                child: _tf('total', 'মোট ফি (৳)',
                    kb: TextInputType.number,
                    onChanged: (_) => setState(() {}))),
          ]),
          Row(children: [
            Expanded(
                child: _tf('down', 'ডাউন পেমেন্ট (৳)',
                    kb: TextInputType.number,
                    onChanged: (_) => setState(() {}))),
            const SizedBox(width: 12),
            Expanded(
              child: field(
                  'বকেয়া থাকবে',
                  Text(money(dueNow),
                      style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: primary))),
            ),
          ]),
        ]),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: busy ? null : _submit,
              style: FilledButton.styleFrom(backgroundColor: primary),
              child: Text(
                  busy
                      ? 'সংরক্ষণ হচ্ছে…'
                      : widget.existing == null
                          ? 'ভর্তি সম্পন্ন করুন'
                          : 'পরিবর্তন সংরক্ষণ করুন',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
