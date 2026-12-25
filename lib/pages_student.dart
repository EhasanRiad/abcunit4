import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';

DbRow get _me => DbRow.from(store.portal!['student'] as Map);
List<DbRow> _rows(String k) => ((store.portal![k] as List?) ?? [])
    .map((e) => DbRow.from(e as Map))
    .toList();

DueInfo _portalDue() {
  final st = _me;
  final admissionDue = numv(st['total_fee']) > 0
      ? (numv(st['total_fee']) - numv(st['down_payment'])).clamp(0, double.infinity)
      : (numv(st['admission_fee']) - numv(st['first_payment']))
          .clamp(0, double.infinity);
  var from = str(st['fee_start_month']);
  if (from.isEmpty) {
    final ad = str(st['admission_date']);
    from = ad.length >= 7 ? ad.substring(0, 7) : monthKey();
  }
  final months = monthsInclusive(from, monthKey());
  final expected = admissionDue + months * numv(st['monthly_fee']);
  final paid =
      _rows('payments').fold(0.0, (a, p) => a + numv(p['amount']));
  return DueInfo(admissionDue.toDouble(), months, expected, paid,
      (expected - paid).clamp(0, double.infinity).toDouble());
}

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final me = _me;
    final results = _rows('results');
    final att = Map<String, dynamic>.from(store.portal!['attendance'] as Map);
    final totalAtt = intv(att['total']);
    final attPct =
        totalAtt == 0 ? 0 : (intv(att['present']) / totalAtt * 100).round();
    final due = _portalDue();
    final last = results.isEmpty ? null : results.first;
    final lastPct = last == null || numv(last['full_total']) == 0
        ? 0.0
        : numv(last['total']) / numv(last['full_total']) * 100;
    final avgPct = results.isEmpty
        ? 0.0
        : results.fold(0.0, (a, r) {
              final f = numv(r['full_total']);
              return a + (f == 0 ? 0 : numv(r['total']) / f * 100);
            }) /
            results.length;
    final todayRoutine = _rows('routine')
        .where((r) => r['day'] == todayDayName())
        .toList()
      ..sort((a, b) => str(a['start_time']).compareTo(str(b['start_time'])));
    final notices = _rows('notices');

    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      CurveHeader(
        title: 'আসসালামু আলাইকুম, ${str(me['name']).split(' ').last}',
        subtitle:
            '${str(me['student_id'])} · রোল ${bn(me['roll'])} · ক্লাস ${bn(me['class_level'])} · ${str(me['batch_name'])}',
        leading: headerLogo(),
      ),
      announcementBanner(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00331C), primary, primaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('আমার অগ্রগতি',
                style: TextStyle(color: Color(0xFFCDE8D2), fontSize: 13.5)),
            const SizedBox(height: 6),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic, children: [
              Text('${bn(avgPct.toStringAsFixed(1))}%',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      height: 1,
                      fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Text('গড় · গ্রেড ${gradeOf(avgPct)}',
                  style: const TextStyle(
                      color: Color(0xFFCDE8D2), fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (avgPct / 100).clamp(0, 1),
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: .22),
                valueColor: const AlwaysStoppedAnimation(onPrimaryContainer),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              _heroStat('উপস্থিতি', '${bn(attPct)}%'),
              const SizedBox(width: 26),
              _heroStat('পরীক্ষা দিয়েছি', '${bn(results.length)}টি'),
              const SizedBox(width: 26),
              _heroStat('শেষ পরীক্ষা',
                  last == null ? '—' : '${bn(lastPct.toStringAsFixed(0))}%'),
            ]),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(children: [
          Expanded(
              child: statCard(
                  due.due > 0 ? 'ফি বকেয়া আছে' : 'ফি পরিশোধিত',
                  money(due.due),
                  Icons.account_balance_wallet_outlined,
                  due.due > 0 ? const Color(0xFFB45309) : primaryContainer)),
          const SizedBox(width: 10),
          Expanded(
              child: statCard('মোট জমা', money(due.paid),
                  Icons.payments_outlined, secondary)),
        ]),
      ),
      pageHead('আজকের ক্লাস', todayDayName()),
      if (todayRoutine.isEmpty) emptyState('আজ কোনো ক্লাস নেই'),
      for (final r in todayRoutine)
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
                    Text(str(r['subject']),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15.5)),
                    Text(
                        '${bn(r['start_time'])} – ${bn(r['end_time'])}${str(r['teacher_name']).isNotEmpty ? ' · ${str(r['teacher_name'])}' : ''}${str(r['room']).isNotEmpty ? ' · রুম ${bn(r['room'])}' : ''}',
                        style: const TextStyle(color: muted, fontSize: 12.5)),
                  ]),
            ),
          ]),
        ),
      if (last != null) ...[
        pageHead('শেষ পরীক্ষার ফলাফল'),
        card(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => PortalResultPage(result: last))),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(str(last['exam_name']),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(
                        'মোট ${bn(numv(last['total']).round())}/${bn(numv(last['full_total']).round())} · ব্যাচে ${ordinal(intv(last['batch_pos']))} · ক্লাসে ${ordinal(intv(last['class_pos']))}',
                        style: const TextStyle(color: muted, fontSize: 12.5)),
                  ]),
            ),
            pill(gradeOf(lastPct), primaryContainer),
            const Icon(Icons.chevron_right, color: muted),
          ]),
        ),
      ],
      if (store.featureOn('notice')) pageHead('নোটিশ'),
      if (store.featureOn('notice') && notices.isEmpty)
        emptyState('কোনো নোটিশ নেই'),
      if (store.featureOn('notice'))
        for (final n in notices.take(5))
        card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.campaign_outlined, color: primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(str(n['title']),
                      style: const TextStyle(fontWeight: FontWeight.w800))),
              Text(fmtDate(n['created_at']),
                  style: const TextStyle(color: muted, fontSize: 12)),
            ]),
            if (str(n['body']).isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(str(n['body']), style: const TextStyle(height: 1.4)),
            ],
          ]),
        ),
    ]);
  }

  Widget _heroStat(String k, String v) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: const TextStyle(color: Color(0xFFA9D3B2), fontSize: 11.5)),
        Text(v,
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
      ]);
}

class StudentRoutinePage extends StatefulWidget {
  const StudentRoutinePage({super.key});
  @override
  State<StudentRoutinePage> createState() => _StudentRoutinePageState();
}

class _StudentRoutinePageState extends State<StudentRoutinePage> {
  String day = todayDayName();

  @override
  Widget build(BuildContext context) {
    final list = _rows('routine').where((r) => r['day'] == day).toList()
      ..sort((a, b) => str(a['start_time']).compareTo(str(b['start_time'])));
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      pageHead('আমার রুটিন', str(_me['batch_name'])),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
      const SizedBox(height: 10),
      if (list.isEmpty) emptyState('$day বারে কোনো ক্লাস নেই'),
      for (final r in list)
        card(
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: primary.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.menu_book_outlined, color: primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(str(r['subject']),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15.5)),
                    Text(
                        '${bn(r['start_time'])} – ${bn(r['end_time'])}${str(r['teacher_name']).isNotEmpty ? ' · ${str(r['teacher_name'])}' : ''}${str(r['room']).isNotEmpty ? ' · রুম ${bn(r['room'])}' : ''}',
                        style: const TextStyle(color: muted, fontSize: 12.5)),
                  ]),
            ),
          ]),
        ),
    ]);
  }
}

class StudentResultsPage extends StatelessWidget {
  const StudentResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!store.featureOn('results')) {
      return SafeArea(child: featureOffBody('ফলাফল প্রকাশ'));
    }
    final results = _rows('results');
    final avgPct = results.isEmpty
        ? 0.0
        : results.fold(0.0, (a, r) {
              final f = numv(r['full_total']);
              return a + (f == 0 ? 0 : numv(r['total']) / f * 100);
            }) /
            results.length;
    final best = results.isEmpty
        ? 0.0
        : results
            .map((r) => numv(r['full_total']) == 0
                ? 0.0
                : numv(r['total']) / numv(r['full_total']) * 100)
            .reduce((a, b) => a > b ? a : b);
    final bestPos = results.isEmpty
        ? 0
        : results.map((r) => intv(r['batch_pos'])).reduce((a, b) => a < b ? a : b);
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      pageHead('আমার সকল ফলাফল'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          Expanded(
              child: statCard('গড়', '${bn(avgPct.toStringAsFixed(1))}% ${gradeOf(avgPct)}',
                  Icons.trending_up, primaryContainer)),
          const SizedBox(width: 10),
          Expanded(
              child: statCard('পরীক্ষা', '${bn(results.length)}টি',
                  Icons.assignment_outlined, secondary)),
          const SizedBox(width: 10),
          Expanded(
              child: statCard('সেরা', '${bn(best.toStringAsFixed(0))}%',
                  Icons.emoji_events_outlined, const Color(0xFFB45309))),
          const SizedBox(width: 10),
          Expanded(
              child: statCard('সেরা অবস্থান',
                  bestPos == 0 ? '—' : ordinal(bestPos),
                  Icons.leaderboard_outlined, primary)),
        ]),
      ),
      const SizedBox(height: 10),
      if (results.isEmpty) emptyState('এখনো কোনো ফলাফল প্রকাশ হয়নি'),
      for (final r in results)
        Builder(builder: (_) {
          final pct = numv(r['full_total']) == 0
              ? 0.0
              : numv(r['total']) / numv(r['full_total']) * 100;
          return card(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => PortalResultPage(result: r))),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(str(r['exam_name']),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15.5)),
                      Text(
                          'মোট ${bn(numv(r['total']).round())}/${bn(numv(r['full_total']).round())} · ${bn(pct.toStringAsFixed(1))}% · ব্যাচে ${ordinal(intv(r['batch_pos']))}/${bn(r['batch_count'])} · ক্লাসে ${ordinal(intv(r['class_pos']))}/${bn(r['class_count'])}',
                          style: const TextStyle(color: muted, fontSize: 12.5)),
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

class PortalResultPage extends StatelessWidget {
  final DbRow result;
  const PortalResultPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final exportKey = GlobalKey();
    final me = _me;
    final subs = ((result['subjects'] as List?) ?? [])
        .map((e) => DbRow.from(e as Map))
        .toList();
    final total = numv(result['total']);
    final full = numv(result['full_total']);
    final pct = full == 0 ? 0.0 : total / full * 100;
    final ownAvg = subs.isEmpty ? 0.0 : total / subs.length;
    final batchGap = numv(result['batch_first_avg']) - ownAvg;
    final classGap = numv(result['class_first_avg']) - ownAvg;

    Widget gapCard(String scope, int pos, int count, double gap) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: pos == 1 ? primary : surfaceLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(children: [
              Text('$scope ${ordinal(pos)}',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: pos == 1 ? Colors.white : primary)),
              Text('${bn(count)} জনের মধ্যে',
                  style: TextStyle(
                      fontSize: 12,
                      color: pos == 1 ? onPrimaryContainer : muted)),
              const SizedBox(height: 6),
              Text(
                  pos == 1
                      ? 'অভিনন্দন! ১ম হয়েছেন'
                      : '১ম হতে গড়ে আরো +${bn(gap.toStringAsFixed(1))} নম্বর লাগত',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: pos == 1 ? Colors.white : onSurface)),
            ]),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('সমন্বিত মার্কশিট')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: RepaintBoundary(
            key: exportKey,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: outline)),
              child: Column(children: [
                exportHeader('সমন্বিত মার্কশিট',
                    '${str(result['exam_name'])} · ক্লাস ${bn(me['class_level'])}'),
                Row(children: [
                  avatarOf(str(me['name']), r: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(str(me['name']),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          Text(
                              'আইডি ${str(me['student_id'])} · রোল ${bn(me['roll'])} · ${str(me['batch_name'])}',
                              style: const TextStyle(color: muted)),
                        ]),
                  ),
                  Column(children: [
                    Text('${bn(total.round())}/${bn(full.round())}',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: primary)),
                    Text(
                        '${bn(pct.toStringAsFixed(1))}% · GPA ${bn(gpaOf(pct).toStringAsFixed(2))} · ${gradeOf(pct)}',
                        style: const TextStyle(
                            color: muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600)),
                  ]),
                ]),
                const SizedBox(height: 16),
                for (final m in subs)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(children: [
                      Row(children: [
                        Expanded(
                            child: Text(str(m['subject']),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600))),
                        Text(
                            '${bn(numv(m['obtained']).round())}/${bn(numv(m['full_marks']).round())}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(width: 8),
                        pill(
                            gradeOf(numv(m['full_marks']) == 0
                                ? 0
                                : numv(m['obtained']) /
                                    numv(m['full_marks']) *
                                    100),
                            primaryContainer),
                      ]),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: numv(m['full_marks']) == 0
                              ? 0
                              : (numv(m['obtained']) / numv(m['full_marks']))
                                  .clamp(0, 1),
                          minHeight: 7,
                          backgroundColor: surfaceLow,
                          color: primaryContainer,
                        ),
                      ),
                    ]),
                  ),
                const SizedBox(height: 14),
                Row(children: [
                  gapCard('ব্যাচে', intv(result['batch_pos']),
                      intv(result['batch_count']), batchGap),
                  const SizedBox(width: 10),
                  gapCard('ক্লাসে', intv(result['class_pos']),
                      intv(result['class_count']), classGap),
                ]),
              ]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () => shareBoundaryPng(
                  context, exportKey, 'ABC-Marksheet-${str(me['student_id'])}.png'),
              icon: const Icon(Icons.image_outlined),
              label: const Text('PNG সেভ / শেয়ার'),
              style: FilledButton.styleFrom(backgroundColor: primary),
            ),
          ),
        ),
      ]),
    );
  }
}

class StudentProfileTab extends StatelessWidget {
  const StudentProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final me = _me;
    final due = _portalDue();
    final pays = _rows('payments');
    final att = Map<String, dynamic>.from(store.portal!['attendance'] as Map);
    Widget kv(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(
                child:
                    Text(k, style: const TextStyle(color: muted, fontSize: 13.5))),
            Text(v.isEmpty ? '—' : v,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        );
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const CurveHeader(
          title: 'আমার প্রোফাইল', subtitle: 'ABC UNIT-4 · শিক্ষার্থী'),
      const SizedBox(height: 8),
      card(
        child: Row(children: [
          avatarOf(str(me['name']), r: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(str(me['name']),
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800)),
              Text(
                  'আইডি ${str(me['student_id'])} · রোল ${bn(me['roll'])} · ক্লাস ${bn(me['class_level'])} · ${str(me['batch_name'])}',
                  style: const TextStyle(color: muted)),
              const SizedBox(height: 5),
              pill(sectionName(sectionOf(me['class_level'])), secondary),
            ]),
          ),
        ]),
      ),
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ফি বিবরণ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          kv('ভর্তি ফি', money(me['admission_fee'])),
          kv('মাসিক ফি', money(me['monthly_fee'])),
          kv('মোট জমা', money(due.paid)),
          kv('বকেয়া', money(due.due)),
          kv('উপস্থিতি',
              'উপস্থিত ${bn(att['present'])} · অনুপস্থিত ${bn(att['absent'])} · ছুটি ${bn(att['leave'])}'),
        ]),
      ),
      card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ব্যক্তিগত তথ্য',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          kv('স্কুল',
              me['school_type'] == 'Others' ? str(me['school_name']) : str(me['school_type'])),
          kv('অভিভাবক', str(me['guardian_name'])),
          kv('পিতার মোবাইল', bn(me['father_phone'])),
          kv('মাতার মোবাইল', bn(me['mother_phone'])),
          kv('ঠিকানা', str(me['address'])),
          kv('ভর্তির তারিখ', fmtDate(me['admission_date'])),
        ]),
      ),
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
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(
                        '${monthLabel(str(p['month']))} · ${str(p['receipt_no'])} · ${fmtDate(p['created_at'])}',
                        style: const TextStyle(color: muted, fontSize: 12.5)),
                    if (str(p['collected_by_name']).isNotEmpty)
                      Text('গ্রহণকারী: ${str(p['collected_by_name'])}',
                          style:
                              const TextStyle(color: muted, fontSize: 12.5)),
                  ]),
            ),
          ]),
        ),
    ]);
  }
}
