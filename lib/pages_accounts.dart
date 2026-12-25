import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';
import 'pages_students.dart';

/* ---------------- উপস্থিতি ---------------- */
class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});
  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String batchId = '';
  String date = todayStr();
  final marks = <String, String>{};
  bool busy = false;

  void _loadMarks() {
    marks.clear();
    for (final a in store.attendance.where((a) => a['date'] == date)) {
      marks[str(a['student_id'])] = str(a['status']);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!store.featureOn('attendance')) {
      return Scaffold(body: SafeArea(child: featureOffBody('উপস্থিতি')));
    }
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final batches =
            store.batches.where((b) => b['active'] == true).toList();
        if (batchId.isEmpty && batches.isNotEmpty) {
          batchId = str(batches.first['id']);
          _loadMarks();
        }
        final students = store.activeStudents
            .where((s) => s['batch_id'] == batchId)
            .toList()
          ..sort((a, b) => str(a['roll']).compareTo(str(b['roll'])));
        int count(String st) =>
            students.where((s) => (marks[str(s['id'])] ?? 'present') == st).length;
        return Scaffold(
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            pageHead('দৈনিক উপস্থিতি', fmtDate(date)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: batchId.isEmpty ? null : batchId,
                    decoration: inputDec('ব্যাচ'),
                    items: [
                      for (final b in batches)
                        DropdownMenuItem(
                            value: str(b['id']),
                            child: Text(
                                '${str(b['name'])} (ক্লাস ${bn(b['class_level'])})')),
                    ],
                    onChanged: (v) => setState(() => batchId = v ?? ''),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.parse(date),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        date =
                            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                        _loadMarks();
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_month_outlined),
                  style: IconButton.styleFrom(backgroundColor: primary),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(children: [
                pill('উপস্থিত ${bn(count('present'))}', primaryContainer),
                const SizedBox(width: 8),
                pill('অনুপস্থিত ${bn(count('absent'))}', errColor),
                const SizedBox(width: 8),
                pill('ছুটি ${bn(count('leave'))}', const Color(0xFFB45309)),
                const Spacer(),
                Text('মোট ${bn(students.length)} জন',
                    style: const TextStyle(color: muted, fontSize: 14.5)),
              ]),
            ),
            const SizedBox(height: 8),
            if (students.isEmpty)
              emptyState('এই ব্যাচে কোনো শিক্ষার্থী নেই'),
            for (final s in students)
              card(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(children: [
                  avatarOf(str(s['name']), r: 19),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(str(s['name']),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          Text('রোল ${bn(s['roll'])} · ${str(s['student_id'])}',
                              style: const TextStyle(
                                  color: muted, fontSize: 14)),
                        ]),
                  ),
                  for (final (v, label, col) in [
                    ('present', 'উপস্থিত', primaryContainer),
                    ('absent', 'অনুপস্থিত', errColor),
                    ('leave', 'ছুটি', const Color(0xFFB45309)),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: ChoiceChip(
                        label: Text(label, style: const TextStyle(fontSize: 14)),
                        selected: (marks[str(s['id'])] ?? 'present') == v,
                        onSelected: (_) =>
                            setState(() => marks[str(s['id'])] = v),
                        selectedColor: col,
                        labelStyle: TextStyle(
                            color: (marks[str(s['id'])] ?? 'present') == v
                                ? Colors.white
                                : muted,
                            fontWeight: FontWeight.w600),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: outline),
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ]),
              ),
            if (students.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 16, 0),
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () async {
                            setState(() => busy = true);
                            try {
                              final rows = [
                                for (final s in students)
                                  {
                                    'student_id': s['id'],
                                    'batch_id': batchId,
                                    'date': date,
                                    'status': marks[str(s['id'])] ?? 'present',
                                  }
                              ];
                              await sb.from('attendance').upsert(rows,
                                  onConflict: 'student_id,date');
                              final b = store.batchById(batchId);
                              await store.logActivity('উপস্থিতি সংরক্ষণ করেছেন',
                                  '${str(b?['name'])} · ${fmtDate(date)} · উপস্থিত ${bn(count('present'))}, অনুপস্থিত ${bn(count('absent'))}, ছুটি ${bn(count('leave'))}');
                              await store.loadAll();
                              if (context.mounted) {
                                toast(context, 'উপস্থিতি সংরক্ষণ হয়েছে।');
                              }
                            } catch (e) {
                              if (context.mounted) {
                                toast(context, 'সংরক্ষণ হয়নি: $e', error: true);
                              }
                            } finally {
                              if (mounted) setState(() => busy = false);
                            }
                          },
                    icon: const Icon(Icons.save_outlined),
                    label: Text(busy ? 'সংরক্ষণ হচ্ছে…' : 'উপস্থিতি সংরক্ষণ করুন'),
                    style: FilledButton.styleFrom(backgroundColor: primary),
                  ),
                ),
              ),
          ]),
        );
      },
    );
  }
}

/* ---------------- হিসাব ---------------- */
class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});
  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  String sec = 'all';
  int tab = 0; // 0 আদায় 1 বকেয়া 2 খরচ

  Future<void> _addExpense() async {
    final amount = TextEditingController();
    final note = TextEditingController();
    var category = 'বাসা ভাড়া';
    var section = 'joint';
    var date = todayStr();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('খরচ যোগ করুন',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            field(
                'খাত',
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: inputDec('খাত'),
                  items: [
                    for (final c in ['বাসা ভাড়া', 'বিদ্যুৎ', 'শিক্ষক বেতন', 'প্রচার', 'শীট/ছাপা', 'অন্যান্য'])
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setS(() => category = v ?? category),
                )),
            field(
                'পরিমাণ (৳)',
                TextField(
                    controller: amount,
                    keyboardType: TextInputType.number,
                    decoration: inputDec('পরিমাণ'))),
            field(
                'সেকশন',
                chipWrap(['প্রাইমারি', 'হাইস্কুল ও কলেজ', 'যৌথ'],
                    ['primary', 'high', 'joint'].indexOf(section),
                    (i) => setS(
                        () => section = ['primary', 'high', 'joint'][i]))),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('যৌথ খরচ দুই সেকশনে অর্ধেক-অর্ধেক ভাগ হবে।',
                  style: TextStyle(color: muted, fontSize: 14.5)),
            ),
            const SizedBox(height: 12),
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
            field('মন্তব্য', TextField(controller: note, decoration: inputDec('মন্তব্য (ঐচ্ছিক)'))),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(backgroundColor: primary),
                child: const Text('খরচ যোগ করুন'),
              ),
            ),
          ]),
        ),
      ),
    );
    if (ok != true) return;
    final amt = numv(amount.text);
    if (amt <= 0) {
      if (mounted) toast(context, 'সঠিক পরিমাণ দিন।', error: true);
      return;
    }
    try {
      await sb.from('expenses').insert({
        'category': category,
        'amount': amt,
        'section': section,
        'date': date,
        'note': note.text.trim(),
      });
      await store.logActivity('খরচ যোগ করেছেন',
          '$category · ${money(amt)} · ${sectionName(section)}');
      await store.loadAll();
      if (mounted) toast(context, 'খরচ যোগ হয়েছে।');
    } catch (e) {
      if (mounted) toast(context, 'হয়নি: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final acc = store.sectionAccounts(sec);
        final pays = store.payments
            .where((p) => sec == 'all' || p['section'] == sec)
            .take(40)
            .toList();
        final duesList = store.activeStudents
            .where((s) => sec == 'all' || sectionOf(s['class_level']) == sec)
            .map((s) => (s, store.studentDue(s).due))
            .where((x) => x.$2 > 0)
            .toList()
          ..sort((a, b) => b.$2.compareTo(a.$2));
        final exps = store.expenses
            .where((e) => sec == 'all' || e['section'] == sec || e['section'] == 'joint')
            .take(40)
            .toList();
        return Scaffold(
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            pageHead('ফি হিসাব', 'আদায় · বকেয়া · খরচ',
                FilledButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const FeeCollectPage())),
                  icon: const Icon(Icons.payments, size: 22),
                  label: const Text('ফি সংগ্রহ'),
                  style: FilledButton.styleFrom(backgroundColor: primary),
                )),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'all', label: Text('সব মিলিয়ে')),
                  ButtonSegment(value: 'primary', label: Text('প্রাইমারি ১–৫')),
                  ButtonSegment(value: 'high', label: Text('হাইস্কুল ও কলেজ ৬–১২')),
                ],
                selected: {sec},
                onSelectionChanged: (s) => setState(() => sec = s.first),
                style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: primary,
                    selectedForegroundColor: Colors.white,
                    backgroundColor: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.9,
                children: [
                  statCard('এ মাসের আদায়', money(acc['monthIncome']),
                      Icons.trending_up, primaryContainer),
                  statCard('মোট বকেয়া', money(acc['dues']),
                      Icons.hourglass_bottom, const Color(0xFFB45309)),
                  statCard('এ মাসের খরচ', money(acc['monthExpense']),
                      Icons.receipt_long_outlined, errColor),
                  statCard('হাতে আছে (মোট)', money(acc['balance']),
                      Icons.account_balance_wallet_outlined, secondary),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: chipWrap(['সাম্প্রতিক আদায়', 'বকেয়া তালিকা', 'খরচ'], tab,
                  (i) => setState(() => tab = i)),
            ),
            const SizedBox(height: 8),
            if (tab == 0) ...[
              if (pays.isEmpty) emptyState('এখনো কোনো আদায় নেই'),
              for (final p in pays) _payTile(context, p),
            ] else if (tab == 1) ...[
              if (duesList.isEmpty) emptyState('কারো বকেয়া নেই'),
              for (final (s, due) in duesList)
                card(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => FeeCollectPage(student: s))),
                  child: Row(children: [
                    avatarOf(str(s['name']), r: 19),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(str(s['name']),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                                'আইডি ${str(s['student_id'])} · রোল ${bn(s['roll'])} · ক্লাস ${bn(s['class_level'])}',
                                style: const TextStyle(
                                    color: muted, fontSize: 14.5)),
                          ]),
                    ),
                    pill(money(due), const Color(0xFFB45309)),
                  ]),
                ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 2, 16, 8),
                child: OutlinedButton.icon(
                  onPressed: _addExpense,
                  icon: const Icon(Icons.add),
                  label: const Text('খরচ যোগ করুন'),
                ),
              ),
              if (exps.isEmpty) emptyState('এখনো কোনো খরচ নেই'),
              for (final e in exps)
                card(
                  child: Row(children: [
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(str(e['category']),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                                '${fmtDate(e['date'])} · ${sectionName(str(e['section']))}${str(e['note']).isNotEmpty ? ' · ${str(e['note'])}' : ''}',
                                style: const TextStyle(
                                    color: muted, fontSize: 14.5)),
                          ]),
                    ),
                    Text(money(e['amount']),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, color: errColor)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: errColor),
                      onPressed: () async {
                        if (!await confirmDlg(context, 'খরচ মুছবেন?',
                            '${str(e['category'])} · ${money(e['amount'])}')) {
                          return;
                        }
                        await sb.from('expenses').delete().eq('id', e['id']);
                        await store.logActivity('খরচের রেকর্ড মুছেছেন',
                            '${str(e['category'])} · ${money(e['amount'])}');
                        await store.loadAll();
                      },
                    ),
                  ]),
                ),
            ],
          ]),
        );
      },
    );
  }

  Widget _payTile(BuildContext context, DbRow p) {
    final s = store.studentById(p['student_id']);
    return card(
      onTap: s == null
          ? null
          : () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      StudentProfilePage(studentId: str(s['id'])))),
      child: Row(children: [
        avatarOf(str(s?['name']), r: 19),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${str(s?['name'])} · ${money(p['amount'])}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
                '${monthLabel(str(p['month']))} · ${str(p['receipt_no'])} · ${fmtDate(p['created_at'])}',
                style: const TextStyle(color: muted, fontSize: 14.5)),
            if (str(p['collected_by_name']).isNotEmpty)
              Text('গ্রহণকারী: ${str(p['collected_by_name'])}',
                  style: const TextStyle(color: muted, fontSize: 14.5)),
          ]),
        ),
        pill(sectionName(str(p['section'])), secondary),
      ]),
    );
  }
}

/* ---------------- ফি সংগ্রহ ---------------- */
class FeeCollectPage extends StatefulWidget {
  final DbRow? student;
  const FeeCollectPage({super.key, this.student});
  @override
  State<FeeCollectPage> createState() => _FeeCollectPageState();
}

class _FeeCollectPageState extends State<FeeCollectPage> {
  String q = '';
  DbRow? selected;
  final amount = TextEditingController();
  final note = TextEditingController();
  String month = monthKey();
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.student != null) _select(widget.student!);
  }

  void _select(DbRow s) {
    selected = s;
    amount.text = '${store.studentDue(s).due.round()}';
  }

  List<String> get monthOptions => List.generate(8, (i) {
        final d = DateTime(DateTime.now().year, DateTime.now().month - 3 + i);
        return monthKey(d);
      });

  Future<void> _submit() async {
    final s = selected;
    if (s == null) return;
    final amt = numv(amount.text);
    if (amt <= 0) return toast(context, 'সঠিক পরিমাণ দিন।', error: true);
    setState(() => busy = true);
    try {
      final receipt = 'RCP-${4000 + store.payments.length + 1}';
      final inserted = await sb.from('fee_payments').insert({
        'student_id': s['id'],
        'month': month,
        'amount': amt,
        'method': '',
        'receipt_no': receipt,
        'note': note.text.trim(),
        'section': sectionOf(s['class_level']),
        'collected_by': store.profile?['id'],
        'collected_by_name': str(store.profile?['name']),
        'collected_by_role': store.role ?? '',
      }).select().single();
      await store.logActivity('ফি সংগ্রহ করেছেন',
          '${str(s['name'])} (${str(s['student_id'])}) · ${money(amt)} · ${monthLabel(month)} · $receipt');
      await store.loadAll();
      if (!mounted) return;
      final fresh = store.studentById(s['id']) ?? s;
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ReceiptPage(
                  student: fresh, payment: DbRow.from(inserted))));
      if (mounted) {
        setState(() {
          selected = fresh;
          amount.text = '${store.studentDue(fresh).due.round()}';
          note.clear();
        });
      }
    } catch (e) {
      if (mounted) toast(context, 'জমা হয়নি: $e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!store.featureOn('fee')) {
      return Scaffold(
          appBar: AppBar(title: const Text('ফি সংগ্রহ')),
          body: featureOffBody('ফি সংগ্রহ'));
    }
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final results = q.isEmpty
            ? <DbRow>[]
            : store.activeStudents.where((s) {
                final nq = normSearch(q);
                return normSearch(s['name']).contains(nq) ||
                    normSearch(s['student_id']).contains(nq) ||
                    normSearch(s['roll']).contains(nq);
              }).take(12).toList();
        final s = selected;
        final due = s == null ? null : store.studentDue(s);
        final recent = store.payments.take(8).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('ফি সংগ্রহ')),
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 16, 0),
              child: TextField(
                onChanged: (v) => setState(() => q = v),
                decoration: inputDec('রোল, আইডি বা নাম দিয়ে খুঁজুন')
                    .copyWith(prefixIcon: const Icon(Icons.search)),
              ),
            ),
            const SizedBox(height: 8),
            for (final r in results)
              card(
                onTap: () => setState(() {
                  _select(r);
                  q = '';
                }),
                child: Row(children: [
                  avatarOf(str(r['name']), r: 19),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(str(r['name']),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          Text(
                              'আইডি ${str(r['student_id'])} · রোল ${bn(r['roll'])} · ক্লাস ${bn(r['class_level'])}',
                              style: const TextStyle(
                                  color: muted, fontSize: 14.5)),
                        ]),
                  ),
                  pill('বকেয়া ${money(store.studentDue(r).due)}',
                      const Color(0xFFB45309)),
                ]),
              ),
            if (s != null && due != null)
              card(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        avatarOf(str(s['name']), r: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(str(s['name']),
                                    style: const TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800)),
                                Text(
                                    'আইডি ${str(s['student_id'])} · রোল ${bn(s['roll'])} · ক্লাস ${bn(s['class_level'])} · ${str(store.batchById(s['batch_id'])?['name'])}',
                                    style: const TextStyle(color: muted)),
                              ]),
                        ),
                      ]),
                      const Divider(height: 24),
                      _row('ভর্তি ফি বকেয়া', money(due.admissionDue)),
                      _row('মাসিক বকেয়া (${bn(due.months)} মাস)',
                          money(due.expected - due.admissionDue)),
                      _row('মোট জমা হয়েছে', money(due.paid)),
                      _row('সর্বমোট বকেয়া', money(due.due), bold: true),
                      const SizedBox(height: 14),
                      field(
                          'কোন মাসের ফি',
                          DropdownButtonFormField<String>(
                            value: month,
                            decoration: inputDec('মাস'),
                            items: [
                              for (final m in monthOptions)
                                DropdownMenuItem(
                                    value: m, child: Text(monthLabel(m))),
                            ],
                            onChanged: (v) =>
                                setState(() => month = v ?? month),
                          )),
                      field(
                          'পরিমাণ (৳)',
                          TextField(
                              controller: amount,
                              keyboardType: TextInputType.number,
                              decoration: inputDec('পরিমাণ'))),
                      field(
                          'মন্তব্য (ঐচ্ছিক)',
                          TextField(
                              controller: note,
                              decoration: inputDec('মন্তব্য'))),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: busy ? null : _submit,
                          icon: const Icon(Icons.payments),
                          label: Text(busy ? 'জমা হচ্ছে…' : 'ফি সংগ্রহ করুন'),
                          style: FilledButton.styleFrom(
                              backgroundColor: primary),
                        ),
                      ),
                    ]),
              ),
            pageHead('সাম্প্রতিক সংগ্রহ'),
            if (recent.isEmpty) emptyState('এখনো কোনো সংগ্রহ নেই'),
            for (final p in recent)
              Builder(builder: (_) {
                final st = store.studentById(p['student_id']);
                return card(
                  child: Row(children: [
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${str(st?['name'])} · ${money(p['amount'])}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                                '${monthLabel(str(p['month']))} · ${str(p['receipt_no'])} · ${fmtDate(p['created_at'])}${str(p['collected_by_name']).isNotEmpty ? ' · গ্রহণকারী: ${str(p['collected_by_name'])}' : ''}',
                                style: const TextStyle(
                                    color: muted, fontSize: 14.5)),
                          ]),
                    ),
                  ]),
                );
              }),
          ]),
        );
      },
    );
  }

  Widget _row(String k, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(k, style: const TextStyle(color: muted))),
          Text(v,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  fontSize: bold ? 17 : 14,
                  color: bold ? primary : onSurface)),
        ]),
      );
}

/* ---------------- রসিদ ---------------- */
class ReceiptPage extends StatelessWidget {
  final DbRow student;
  final DbRow payment;
  const ReceiptPage({super.key, required this.student, required this.payment});

  @override
  Widget build(BuildContext context) {
    final key = GlobalKey();
    final due = store.studentDue(student);
    return Scaffold(
      appBar: AppBar(title: const Text('ফি রসিদ')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: RepaintBoundary(
            key: key,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: outline),
              ),
              child: Column(children: [
                exportHeader('ফি জমার রসিদ',
                    'রসিদ নং ${str(payment['receipt_no'])} · ${fmtDate(payment['created_at'])}'),
                _r('শিক্ষার্থীর নাম', str(student['name'])),
                _r('আইডি / রোল',
                    '${str(student['student_id'])} / ${bn(student['roll'])}'),
                _r('ক্লাস / ব্যাচ',
                    '${bn(student['class_level'])} / ${str(store.batchById(student['batch_id'])?['name'])}'),
                _r('কোন মাসের ফি', monthLabel(str(payment['month']))),
                const Divider(height: 22),
                _r('জমার পরিমাণ', money(payment['amount']), big: true),
                _r('অবশিষ্ট বকেয়া', money(due.due)),
                if (str(payment['note']).isNotEmpty)
                  _r('মন্তব্য', str(payment['note'])),
                const SizedBox(height: 18),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('গ্রহণকারী',
                                style: TextStyle(color: muted, fontSize: 14)),
                            Text(
                                '${str(payment['collected_by_name'])}${str(payment['collected_by_role']).isNotEmpty ? ' (${payment['collected_by_role'] == 'admin' ? 'অ্যাডমিন' : 'শিক্ষক'})' : ''}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 16)),
                          ]),
                      const Column(children: [
                        SizedBox(
                            width: 130,
                            child: Divider(color: onSurface, thickness: 1)),
                        Text('স্বাক্ষর',
                            style: TextStyle(color: muted, fontSize: 14)),
                      ]),
                    ]),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () => shareBoundaryPng(context, key,
                  'ABC-Receipt-${str(payment['receipt_no'])}.png'),
              icon: const Icon(Icons.share_outlined),
              label: const Text('রসিদ PNG শেয়ার করুন'),
              style: FilledButton.styleFrom(backgroundColor: primary),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _r(String k, String v, {bool big = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(k, style: const TextStyle(color: muted))),
          Text(v,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: big ? 22 : 15,
                  color: big ? primary : onSurface)),
        ]),
      );
}
