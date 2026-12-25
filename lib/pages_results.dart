import 'package:flutter/material.dart';
import 'data.dart';
import 'docs.dart';
import 'widgets.dart';

List<DbRow> examStudents(DbRow exam, {String? batchId}) {
  return store.activeStudents.where((s) {
    if (intv(s['class_level']) != intv(exam['class_level'])) return false;
    final eb = exam['batch_id'];
    if (eb != null && str(eb).isNotEmpty && s['batch_id'] != eb) return false;
    if (batchId != null && batchId.isNotEmpty && s['batch_id'] != batchId) {
      return false;
    }
    return true;
  }).toList()
    ..sort((a, b) => str(a['roll']).compareTo(str(b['roll'])));
}

class StudentTotal {
  final DbRow student;
  final double total, full;
  final int count;
  StudentTotal(this.student, this.total, this.full, this.count);
  double get pct => full == 0 ? 0 : total / full * 100;
  double get avg => count == 0 ? 0 : total / count;
}

List<StudentTotal> totalsFor(DbRow exam, List<DbRow> students) {
  final out = <StudentTotal>[];
  for (final s in students) {
    final ms = store.marks.where((m) =>
        m['exam_id'] == exam['id'] &&
        m['student_id'] == s['id'] &&
        m['obtained'] != null);
    if (ms.isEmpty) continue;
    out.add(StudentTotal(
      s,
      ms.fold(0.0, (a, m) => a + numv(m['obtained'])),
      ms.fold(0.0, (a, m) => a + numv(m['full_marks'])),
      ms.length,
    ));
  }
  out.sort((a, b) => b.total.compareTo(a.total));
  return out;
}

int positionOf(List<StudentTotal> list, String studentId) {
  for (var i = 0; i < list.length; i++) {
    if (list[i].student['id'] == studentId) {
      // সমান নম্বরে একই তম
      var pos = i + 1;
      while (pos > 1 && list[pos - 2].total == list[i].total) {
        pos--;
      }
      return pos;
    }
  }
  return 0;
}

/// পরীক্ষার বিষয় তালিকা (নম্বর এন্ট্রি থেকে)
List<String> examSubjects(DbRow exam) {
  final subs = <String>[];
  for (final m in store.marks.where((m) => m['exam_id'] == exam['id'])) {
    if (!subs.contains(str(m['subject']))) subs.add(str(m['subject']));
  }
  subs.sort((a, b) => subjects.indexOf(a).compareTo(subjects.indexOf(b)));
  return subs;
}

/// রেজাল্ট শিট ডকুমেন্টের সারি (মেধাক্রমসহ)
List<ResultRowData> resultRows(DbRow exam, List<StudentTotal> totals) => [
      for (final t in totals)
        ResultRowData(
          positionOf(totals, str(t.student['id'])),
          t.student,
          {
            for (final sub in examSubjects(exam))
              sub: () {
                final m = store.marks.where((m) =>
                    m['exam_id'] == exam['id'] &&
                    m['student_id'] == t.student['id'] &&
                    m['subject'] == sub &&
                    m['obtained'] != null);
                return m.isEmpty ? null : numv(m.first['obtained']);
              }(),
          },
          t.total,
          t.full,
        ),
    ];

/* ---------------- পরীক্ষা তালিকা ---------------- */
class ExamsPage extends StatelessWidget {
  const ExamsPage({super.key});

  Future<void> _create(BuildContext context) async {
    final name = TextEditingController();
    var classLevel = 8;
    String batchId = '';
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('নতুন পরীক্ষা তৈরি',
                style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            field('পরীক্ষার নাম',
                TextField(controller: name, decoration: inputDec('যেমন: মডেল টেস্ট ১'))),
            field(
                'ক্লাস',
                DropdownButtonFormField<int>(
                  value: classLevel,
                  decoration: inputDec('ক্লাস'),
                  items: [
                    for (var i = 1; i <= 12; i++)
                      DropdownMenuItem(value: i, child: Text('ক্লাস ${bn(i)}')),
                  ],
                  onChanged: (v) => setS(() {
                    classLevel = v ?? classLevel;
                    batchId = '';
                  }),
                )),
            field(
                'ব্যাচ (ঐচ্ছিক — খালি রাখলে সম্পূর্ণ ক্লাস)',
                DropdownButtonFormField<String>(
                  value: batchId.isEmpty ? null : batchId,
                  decoration: inputDec('সব ব্যাচ'),
                  items: [
                    for (final b in store.batches
                        .where((b) => intv(b['class_level']) == classLevel))
                      DropdownMenuItem(
                          value: str(b['id']), child: Text(str(b['name']))),
                  ],
                  onChanged: (v) => setS(() => batchId = v ?? ''),
                )),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(backgroundColor: primary),
                child: const Text('পরীক্ষা তৈরি করুন'),
              ),
            ),
          ]),
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    try {
      await sb.from('exams').insert({
        'name': name.text.trim(),
        'class_level': classLevel,
        'batch_id': batchId.isEmpty ? null : batchId,
        'published': false,
      });
      await store.logActivity(
          'নতুন পরীক্ষা তৈরি করেছেন', '${name.text.trim()} · ক্লাস ${bn(classLevel)}');
      await store.loadAll();
      if (context.mounted) toast(context, 'পরীক্ষা তৈরি হয়েছে।');
    } catch (e) {
      if (context.mounted) toast(context, 'হয়নি: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!store.featureOn('results')) {
      return Scaffold(
          appBar: AppBar(title: const Text('পরীক্ষা ও ফলাফল')),
          body: featureOffBody('ফলাফল প্রকাশ'));
    }
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('পরীক্ষা ও ফলাফল')),
        floatingActionButton: store.isAdmin
            ? FloatingActionButton.extended(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add),
                label: const Text('নতুন পরীক্ষা'),
                onPressed: () => _create(context),
              )
            : null,
        body: ListView(padding: const EdgeInsets.only(bottom: 84), children: [
          if (store.exams.isEmpty)
            emptyState('এখনো কোনো পরীক্ষা তৈরি হয়নি',
                store.isAdmin ? 'নিচের বাটনে পরীক্ষা তৈরি করুন।' : null),
          for (final e in store.exams)
            card(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(str(e['name']),
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800)),
                              Text(
                                  'ক্লাস ${bn(e['class_level'])}${e['batch_id'] != null ? ' · ${str(store.batchById(e['batch_id'])?['name'])}' : ' · সম্পূর্ণ ক্লাস'} · ${fmtDate(e['created_at'])}',
                                  style: const TextStyle(
                                      color: muted, fontSize: 13)),
                            ]),
                      ),
                      pill(e['published'] == true ? 'প্রকাশিত' : 'খসড়া',
                          e['published'] == true
                              ? primaryContainer
                              : const Color(0xFFB45309)),
                    ]),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      FilledButton.tonalIcon(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => MarksEntryPage(exam: e))),
                        icon: const Icon(Icons.edit_note, size: 22),
                        label: const Text('নম্বর এন্ট্রি'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ResultsPage(exam: e))),
                        icon: const Icon(Icons.leaderboard_outlined, size: 22),
                        label: const Text('ফলাফল'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => BatchMarksheetPage(exam: e))),
                        icon: const Icon(Icons.table_chart_outlined, size: 22),
                        label: const Text('ব্যাচ মার্কশিট'),
                      ),
                      if (store.isAdmin)
                        OutlinedButton.icon(
                          onPressed: () async {
                            final next = e['published'] != true;
                            await sb.from('exams')
                                .update({'published': next}).eq('id', e['id']);
                            await store.logActivity(
                                next ? 'ফলাফল প্রকাশ করেছেন' : 'ফলাফল খসড়া করেছেন',
                                '${str(e['name'])} · ক্লাস ${bn(e['class_level'])}');
                            await store.loadAll();
                          },
                          icon: Icon(e['published'] == true
                              ? Icons.visibility_off_outlined
                              : Icons.publish),
                          label: Text(
                              e['published'] == true ? 'খসড়া করুন' : 'প্রকাশ করুন'),
                        ),
                    ]),
                  ]),
            ),
        ]),
      ),
    );
  }
}

/* ---------------- নম্বর এন্ট্রি ---------------- */
class MarksEntryPage extends StatefulWidget {
  final DbRow exam;
  const MarksEntryPage({super.key, required this.exam});
  @override
  State<MarksEntryPage> createState() => _MarksEntryPageState();
}

class _MarksEntryPageState extends State<MarksEntryPage> {
  String subject = subjects.first;
  final fullCtl = TextEditingController(text: '100');
  final ctls = <String, TextEditingController>{};
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (store.isTeacher && str(store.effProfile?['subject']).isNotEmpty) {
      subject = str(store.effProfile!['subject']);
    }
    _fill();
  }

  void _fill() {
    for (final s in examStudents(widget.exam)) {
      final m = store.marks.where((m) =>
          m['exam_id'] == widget.exam['id'] &&
          m['student_id'] == s['id'] &&
          m['subject'] == subject);
      final ctl = ctls.putIfAbsent(str(s['id']), () => TextEditingController());
      ctl.text = m.isEmpty || m.first['obtained'] == null
          ? ''
          : '${numv(m.first['obtained']).round()}';
      if (m.isNotEmpty) fullCtl.text = '${numv(m.first['full_marks']).round()}';
    }
  }

  @override
  void dispose() {
    fullCtl.dispose();
    for (final c in ctls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save(bool publish) async {
    setState(() => busy = true);
    try {
      final full = numv(fullCtl.text) <= 0 ? 100 : numv(fullCtl.text);
      final rows = <Map<String, dynamic>>[];
      for (final s in examStudents(widget.exam)) {
        final v = ctls[str(s['id'])]?.text.trim() ?? '';
        if (v.isEmpty) continue;
        rows.add({
          'exam_id': widget.exam['id'],
          'student_id': s['id'],
          'subject': subject,
          'full_marks': full,
          'obtained': numv(v).clamp(0, full),
        });
      }
      if (rows.isEmpty) {
        if (mounted) toast(context, 'অন্তত একজনের নম্বর দিন।', error: true);
        return;
      }
      await sb.from('marks').upsert(rows,
          onConflict: 'exam_id,student_id,subject');
      if (publish) {
        await sb.from('exams')
            .update({'published': true}).eq('id', widget.exam['id']);
      }
      await store.logActivity(
          publish ? 'নম্বর সংরক্ষণ ও ফলাফল প্রকাশ করেছেন' : 'নম্বর খসড়া সংরক্ষণ করেছেন',
          '${str(widget.exam['name'])} · $subject · ${bn(rows.length)} জন');
      await store.loadAll();
      if (mounted) {
        toast(context, publish ? 'নম্বর সংরক্ষণ ও প্রকাশ হয়েছে।' : 'খসড়া সংরক্ষণ হয়েছে।');
      }
    } catch (e) {
      if (mounted) toast(context, 'সংরক্ষণ হয়নি: $e', error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final students = examStudents(widget.exam);
    final entered = students
        .where((s) => (ctls[str(s['id'])]?.text.trim() ?? '').isNotEmpty)
        .length;
    return Scaffold(
      appBar: AppBar(title: Text('নম্বর এন্ট্রি · ${str(widget.exam['name'])}')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        card(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(children: [
              Expanded(
                flex: 3,
                child: field(
                    store.isTeacher ? 'আপনার বিষয়' : 'বিষয়',
                    store.isTeacher
                        ? InputDecorator(
                            decoration: inputDec('বিষয়'),
                            child: Text(subject,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)))
                        : DropdownButtonFormField<String>(
                            value: subjects.contains(subject)
                                ? subject
                                : subjects.first,
                            decoration: inputDec('বিষয়'),
                            items: [
                              for (final s in subjects)
                                DropdownMenuItem(value: s, child: Text(s)),
                            ],
                            onChanged: (v) => setState(() {
                              subject = v ?? subject;
                              _fill();
                            }),
                          )),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: field(
                    'পূর্ণমান',
                    TextField(
                        controller: fullCtl,
                        keyboardType: TextInputType.number,
                        decoration: inputDec('পূর্ণমান'))),
              ),
            ]),
            Row(children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: students.isEmpty ? 0 : entered / students.length,
                    minHeight: 8,
                    backgroundColor: surfaceLow,
                    color: primaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${bn(entered)}/${bn(students.length)} জন',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: primary)),
            ]),
          ]),
        ),
        if (students.isEmpty)
          emptyState('এই ক্লাসে কোনো সক্রিয় শিক্ষার্থী নেই'),
        for (final s in students)
          card(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(children: [
              avatarOf(str(s['name']), r: 19),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(str(s['name']),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('রোল ${bn(s['roll'])} · ${str(s['student_id'])}',
                          style: const TextStyle(color: muted, fontSize: 13)),
                    ]),
              ),
              Builder(builder: (_) {
                final v = numv(ctls[str(s['id'])]?.text);
                final full = numv(fullCtl.text) <= 0 ? 100 : numv(fullCtl.text);
                final has =
                    (ctls[str(s['id'])]?.text.trim() ?? '').isNotEmpty;
                return has
                    ? pill(gradeOf(v / full * 100), primaryContainer)
                    : pill('বাকি', const Color(0xFFB45309));
              }),
              const SizedBox(width: 10),
              SizedBox(
                width: 84,
                child: TextField(
                  controller: ctls.putIfAbsent(
                      str(s['id']), () => TextEditingController()),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  onChanged: (_) => setState(() {}),
                  decoration: inputDec('নম্বর'),
                ),
              ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: busy ? null : () => _save(false),
                  child: const Text('খসড়া সংরক্ষণ'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: busy ? null : () => _save(true),
                  style: FilledButton.styleFrom(backgroundColor: primary),
                  child: const Text('সংরক্ষণ ও প্রকাশ'),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/* ---------------- ফলাফল (মেধাক্রম) ---------------- */
class ResultsPage extends StatefulWidget {
  final DbRow exam;
  const ResultsPage({super.key, required this.exam});
  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  String mode = 'class'; // batch | class
  String batchId = '';
  final exportKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final exam = store.exams.firstWhere((e) => e['id'] == widget.exam['id'],
            orElse: () => widget.exam);
        final classBatches = store.batches
            .where((b) =>
                intv(b['class_level']) == intv(exam['class_level']) &&
                b['active'] == true)
            .toList();
        if (mode == 'batch' &&
            batchId.isEmpty &&
            classBatches.isNotEmpty) {
          batchId = str(classBatches.first['id']);
        }
        final students = mode == 'batch'
            ? examStudents(exam, batchId: batchId)
            : examStudents(exam);
        final totals = totalsFor(exam, students);
        final highest = totals.isEmpty ? 0.0 : totals.first.total;
        final avg = totals.isEmpty
            ? 0.0
            : totals.fold(0.0, (a, t) => a + t.total) / totals.length;
        final scopeLabel = mode == 'batch'
            ? str(store.batchById(batchId)?['name'])
            : 'সম্পূর্ণ ক্লাস ${bn(exam['class_level'])}';
        return Scaffold(
          appBar: AppBar(title: Text('ফলাফল · ${str(exam['name'])}')),
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'batch', label: Text('ব্যাচ অনুযায়ী')),
                  ButtonSegment(value: 'class', label: Text('সম্পূর্ণ ক্লাস')),
                ],
                selected: {mode},
                onSelectionChanged: (s) => setState(() => mode = s.first),
                style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: primary,
                    selectedForegroundColor: Colors.white,
                    backgroundColor: Colors.white),
              ),
            ),
            if (mode == 'batch')
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: DropdownButtonFormField<String>(
                  value: batchId.isEmpty ? null : batchId,
                  decoration: inputDec('ব্যাচ'),
                  items: [
                    for (final b in classBatches)
                      DropdownMenuItem(
                          value: str(b['id']), child: Text(str(b['name']))),
                  ],
                  onChanged: (v) => setState(() => batchId = v ?? ''),
                ),
              ),
            docSheet(
                exportKey,
                ResultSheetDoc(
                  examName: str(exam['name']),
                  scopeLabel: scopeLabel,
                  classLevel: intv(exam['class_level']),
                  subjects: examSubjects(exam),
                  rows: resultRows(exam, totals),
                  onRowTap: (st) => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              MarksheetPage(exam: exam, student: st))),
                )),
            DocShareButtons(
              docKey: exportKey,
              baseName: 'ABC-Result-${str(exam['name'])}',
              onShare: () => store.logActivity('রেজাল্ট শীট শেয়ার করেছেন',
                  '${str(exam['name'])} · $scopeLabel'),
            ),
          ]),
        );
      },
    );
  }

}

/* ---------------- ব্যাচ মার্কশিট ---------------- */
class BatchMarksheetPage extends StatefulWidget {
  final DbRow exam;
  const BatchMarksheetPage({super.key, required this.exam});
  @override
  State<BatchMarksheetPage> createState() => _BatchMarksheetPageState();
}

class _BatchMarksheetPageState extends State<BatchMarksheetPage> {
  String batchId = '';
  final exportKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final exam = widget.exam;
        final classBatches = store.batches
            .where((b) =>
                intv(b['class_level']) == intv(exam['class_level']) &&
                b['active'] == true)
            .toList();
        if (batchId.isEmpty && classBatches.isNotEmpty) {
          batchId = str(classBatches.first['id']);
        }
        final students = examStudents(exam, batchId: batchId);
        final totals = totalsFor(exam, students);
        final subs = <String>[];
        for (final m in store.marks.where((m) => m['exam_id'] == exam['id'])) {
          if (!subs.contains(str(m['subject']))) subs.add(str(m['subject']));
        }
        subs.sort((a, b) => subjects.indexOf(a).compareTo(subjects.indexOf(b)));
        return Scaffold(
          appBar: AppBar(title: const Text('ব্যাচভিত্তিক মার্কশিট')),
          body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DropdownButtonFormField<String>(
                value: batchId.isEmpty ? null : batchId,
                decoration: inputDec('ব্যাচ'),
                items: [
                  for (final b in classBatches)
                    DropdownMenuItem(
                        value: str(b['id']), child: Text(str(b['name']))),
                ],
                onChanged: (v) => setState(() => batchId = v ?? ''),
              ),
            ),
            docSheet(
                exportKey,
                ResultSheetDoc(
                  examName: str(exam['name']),
                  scopeLabel: str(store.batchById(batchId)?['name']),
                  classLevel: intv(exam['class_level']),
                  subjects: subs,
                  rows: resultRows(exam, totals),
                  onRowTap: (st) => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              MarksheetPage(exam: exam, student: st))),
                )),
            DocShareButtons(
              docKey: exportKey,
              baseName: 'ABC-Batch-Marksheet-${str(exam['name'])}',
              onShare: () => store.logActivity('ব্যাচ মার্কশিট শেয়ার করেছেন',
                  '${str(exam['name'])} · ${str(store.batchById(batchId)?['name'])}'),
            ),
          ]),
        );
      },
    );
  }
}

/* ---------------- শিক্ষার্থীর মার্কশিট ---------------- */
class MarksheetPage extends StatelessWidget {
  final DbRow exam;
  final DbRow student;
  const MarksheetPage({super.key, required this.exam, required this.student});

  @override
  Widget build(BuildContext context) {
    final exportKey = GlobalKey();
    final ms = store.marks
        .where((m) =>
            m['exam_id'] == exam['id'] &&
            m['student_id'] == student['id'] &&
            m['obtained'] != null)
        .toList()
      ..sort((a, b) => subjects
          .indexOf(str(a['subject']))
          .compareTo(subjects.indexOf(str(b['subject']))));
    final total = ms.fold(0.0, (a, m) => a + numv(m['obtained']));
    final ownAvg = ms.isEmpty ? 0.0 : total / ms.length;

    final batchTotals =
        totalsFor(exam, examStudents(exam, batchId: str(student['batch_id'])));
    final classTotals = totalsFor(exam, examStudents(exam));
    final batchPos = positionOf(batchTotals, str(student['id']));
    final classPos = positionOf(classTotals, str(student['id']));
    double firstAvg(List<StudentTotal> l) =>
        l.isEmpty ? 0 : l.map((t) => t.avg).reduce((a, b) => a > b ? a : b);
    final batchGap = firstAvg(batchTotals) - ownAvg;
    final classGap = firstAvg(classTotals) - ownAvg;

    return Scaffold(
      appBar: AppBar(title: const Text('সমন্বিত মার্কশিট')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        docSheet(
            exportKey,
            MarksheetDoc(
              examName: str(exam['name']),
              classLevel: intv(exam['class_level']),
              student: student,
              subjects: ms,
              batchPos: batchPos,
              batchCount: batchTotals.length,
              classPos: classPos,
              classCount: classTotals.length,
              batchGap: batchGap,
              classGap: classGap,
            )),
        DocShareButtons(
          docKey: exportKey,
          baseName: 'ABC-Marksheet-${str(student['student_id'])}',
          onShare: () => store.logActivity('মার্কশিট শেয়ার করেছেন',
              '${str(student['name'])} · ${str(exam['name'])}'),
        ),
      ]),
    );
  }
}
