import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'data.dart';
import 'widgets.dart';

/* ===== ডকুমেন্ট (রসিদ / রেজাল্ট শিট / মার্কশিট) =====
   ডিজাইন হুবহু কোচিং খাতার মতো (receipt.dart + result_sheet.dart),
   ব্র্যান্ডিং ABC শিক্ষা পরিবার ইউনিট-৪। Flutter-এ এঁকে ছবি ধরে
   PNG শেয়ার, আর ওই ছবি A4 পেজে বসিয়ে PDF শেয়ার — বাংলা লেখা
   ঠিক থাকে এভাবেই, PDF-এ আলাদা ফন্ট লাগে না। */

const docName = 'ABC শিক্ষা পরিবার ইউনিট-৪';
const docAddress = 'স্নিগ্ধা আবাসিক এলাকা রোড ০২, উপশহর, বগুড়া';
const docPhone = '০১৭১০-৬৯৬০৬৯';

const _blue = Color(0xFF0B4F9E);
const _blueSoft = Color(0xFFEAF2FB);
const _blueLine = Color(0xFFCFE0F2);
const _docBg = Color(0xFFEDF1F5);

/// টাকার অঙ্ক বাংলায় কথায় (কোচিং খাতা থেকে হুবহু)
String takaWords(num v) {
  const ones = ['', 'এক', 'দুই', 'তিন', 'চার', 'পাঁচ', 'ছয়', 'সাত', 'আট', 'নয়', 'দশ', 'এগারো', 'বারো', 'তেরো', 'চৌদ্দ', 'পনেরো', 'ষোলো', 'সতেরো', 'আঠারো', 'ঊনিশ', 'বিশ', 'একুশ', 'বাইশ', 'তেইশ', 'চব্বিশ', 'পঁচিশ', 'ছাব্বিশ', 'সাতাশ', 'আঠাশ', 'ঊনত্রিশ', 'ত্রিশ', 'একত্রিশ', 'বত্রিশ', 'তেত্রিশ', 'চৌত্রিশ', 'পঁয়ত্রিশ', 'ছত্রিশ', 'সাঁইত্রিশ', 'আটত্রিশ', 'ঊনচল্লিশ', 'চল্লিশ', 'একচল্লিশ', 'বিয়াল্লিশ', 'তেতাল্লিশ', 'চুয়াল্লিশ', 'পঁয়তাল্লিশ', 'ছেচল্লিশ', 'সাতচল্লিশ', 'আটচল্লিশ', 'ঊনপঞ্চাশ', 'পঞ্চাশ', 'একান্ন', 'বাহান্ন', 'তিপ্পান্ন', 'চুয়ান্ন', 'পঞ্চান্ন', 'ছাপ্পান্ন', 'সাতান্ন', 'আটান্ন', 'ঊনষাট', 'ষাট', 'একষট্টি', 'বাষট্টি', 'তেষট্টি', 'চৌষট্টি', 'পঁয়ষট্টি', 'ছেষট্টি', 'সাতষট্টি', 'আটষট্টি', 'ঊনসত্তর', 'সত্তর', 'একাত্তর', 'বাহাত্তর', 'তিয়াত্তর', 'চুয়াত্তর', 'পঁচাত্তর', 'ছিয়াত্তর', 'সাতাত্তর', 'আটাত্তর', 'ঊনআশি', 'আশি', 'একাশি', 'বিরাশি', 'তিরাশি', 'চুরাশি', 'পঁচাশি', 'ছিয়াশি', 'সাতাশি', 'আটাশি', 'ঊননব্বই', 'নব্বই', 'একানব্বই', 'বিরানব্বই', 'তিরানব্বই', 'চুরানব্বই', 'পঁচানব্বই', 'ছিয়ানব্বই', 'সাতানব্বই', 'আটানব্বই', 'নিরানব্বই'];
  String below1000(int n) {
    final parts = <String>[];
    if (n >= 100) parts.add('${ones[n ~/ 100]}শত');
    if (n % 100 > 0) parts.add(ones[n % 100]);
    return parts.join(' ');
  }

  var n = v.round();
  if (n <= 0) return 'শূন্য';
  final parts = <String>[];
  if (n >= 10000000) {
    parts.add('${below1000(n ~/ 10000000)} কোটি');
    n %= 10000000;
  }
  if (n >= 100000) {
    parts.add('${ones[n ~/ 100000]} লক্ষ');
    n %= 100000;
  }
  if (n >= 1000) {
    parts.add('${ones[n ~/ 1000]} হাজার');
    n %= 1000;
  }
  if (n > 0) parts.add(below1000(n));
  return parts.join(' ');
}

/* ---------- ছবি ধরা + PNG/PDF শেয়ার ---------- */

Future<Uint8List> captureDocPng(GlobalKey key, {double pixelRatio = 3}) async {
  final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await b.toImage(pixelRatio: pixelRatio);
  final bd = await image.toByteData(format: ui.ImageByteFormat.png);
  return bd!.buffer.asUint8List();
}

Future<void> shareDocPng(
    BuildContext context, GlobalKey key, String filename) async {
  try {
    final bytes = await captureDocPng(key);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles([XFile(file.path, mimeType: 'image/png')],
        text: docName);
  } catch (e) {
    if (context.mounted) toast(context, 'PNG তৈরি হয়নি: $e', error: true);
  }
}

/// PDF = ধরা PNG ছবিটা A4 পেজে বসানো (দেখতে হুবহু PNG-র মতো)
Future<void> shareDocPdf(
    BuildContext context, GlobalKey key, String filename) async {
  try {
    final png = await captureDocPng(key);
    final doc = pw.Document();
    final im = pw.MemoryImage(png);
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      build: (_) => pw.Align(
          alignment: pw.Alignment.topCenter,
          child: pw.Image(im, fit: pw.BoxFit.contain)),
    ));
    await Printing.sharePdf(bytes: await doc.save(), filename: filename);
  } catch (e) {
    if (context.mounted) toast(context, 'PDF তৈরি হয়নি: $e', error: true);
  }
}

/// ডকুমেন্টের নিচে PNG শেয়ার + PDF শেয়ার বাটন জোড়া
class DocShareButtons extends StatelessWidget {
  final GlobalKey docKey;
  final String baseName; // এক্সটেনশন ছাড়া
  final VoidCallback? onShare;
  const DocShareButtons(
      {super.key, required this.docKey, required this.baseName, this.onShare});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              onShare?.call();
              shareDocPng(context, docKey, '$baseName.png');
            },
            icon: const Icon(Icons.image_outlined, size: 22),
            label: const Text('PNG শেয়ার'),
            style: FilledButton.styleFrom(
                backgroundColor: primary,
                minimumSize: const Size(0, 52)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              onShare?.call();
              shareDocPdf(context, docKey, '$baseName.pdf');
            },
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 22),
            label: const Text('PDF শেয়ার'),
            style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                minimumSize: const Size(0, 52)),
          ),
        ),
      ]),
    );
  }
}

/// ডকুমেন্ট পেজে নির্দিষ্ট প্রস্থের শিট স্ক্রিনে মানিয়ে দেখানো
Widget docSheet(GlobalKey key, Widget doc) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: RepaintBoundary(key: key, child: doc),
      ),
    );

/* ---------- ফি রসিদ (কোচিং খাতা ডিজাইন A) ---------- */

class ReceiptDoc extends StatelessWidget {
  final DbRow student;
  final DbRow payment;
  final num? dueRemaining; // এই জমার পর বাকি বকেয়া
  const ReceiptDoc(
      {super.key,
      required this.student,
      required this.payment,
      this.dueRemaining});

  Widget _row(String k, String v, {Color? vc}) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFE3EAF2)))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 150,
              child: Text(k,
                  style: const TextStyle(color: muted, fontSize: 16))),
          Expanded(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: vc ?? onSurface))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final amount = numv(payment['amount']);
    final dueNow = dueRemaining;
    final dueBefore = dueNow == null ? null : dueNow + amount;
    final batchName = str(store.batchById(student['batch_id'])?['name']);
    final receiver = str(payment['collected_by_name']);
    final roleRaw = str(payment['collected_by_role']);
    final receiverRole = switch (roleRaw) {
      'admin' => 'অ্যাডমিন',
      'super_admin' => 'সুপার অ্যাডমিন',
      'teacher' => 'শিক্ষক',
      'staff' => 'স্টাফ',
      _ => roleRaw,
    };
    return Container(
      width: 560,
      color: _docBg,
      padding: const EdgeInsets.all(18),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _blueLine, width: 1.5),
        ),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // সাদা হেডার: বাঁয়ে গোল লোগো, মাঝে নীল নাম + আউটলাইন পিল
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(30, 26, 30, 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _blueLine, width: 2),
                ),
                child: ClipOval(
                    child: Image.asset('assets/logo.png', fit: BoxFit.contain)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(children: [
                  const Text(docName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: _blue)),
                  const Text('$docAddress · $docPhone',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: muted)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 26, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: _blue, width: 2),
                    ),
                    child: const Text('ফি জমার রসিদ',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _blue)),
                  ),
                ]),
              ),
              const SizedBox(width: 80),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 14, 30, 22),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _row('রসিদ নং', bn(payment['receipt_no'])),
              _row('তারিখ', fmtDate(payment['created_at'])),
              _row('শিক্ষার্থীর নাম', str(student['name'])),
              _row('আইডি', str(student['student_id'])),
              _row('শ্রেণি / রোল',
                  'শ্রেণি ${bn(student['class_level'])} · রোল ${bn(student['roll'])}'),
              if (batchName.isNotEmpty) _row('ব্যাচ', batchName),
              _row('মাস', monthLabel(str(payment['month']))),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                decoration: BoxDecoration(
                  color: _blueSoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _blueLine),
                ),
                child: Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('জমার পরিমাণ',
                            style: TextStyle(color: muted, fontSize: 15)),
                        Text('${takaWords(amount)} টাকা মাত্র',
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: _blue)),
                      ])),
                  Text(money(amount),
                      style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: _blue)),
                ]),
              ),
              if (dueBefore != null) ...[
                const SizedBox(height: 8),
                _row('আগের বকেয়া', money(dueBefore),
                    vc: dueBefore > 0 ? errColor : _blue),
                _row('এখন বকেয়া', money(dueNow),
                    vc: (dueNow ?? 0) > 0 ? errColor : _blue),
              ],
              if (str(payment['note']).isNotEmpty)
                _row('মন্তব্য', str(payment['note'])),
              const SizedBox(height: 22),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('গ্রহণকারী',
                            style: TextStyle(color: muted, fontSize: 15)),
                        Text(receiver.isEmpty ? '—' : receiver,
                            style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: onSurface)),
                        if (receiverRole.isNotEmpty)
                          Text(receiverRole,
                              style:
                                  const TextStyle(color: muted, fontSize: 15)),
                      ]),
                ),
                Column(children: [
                  Transform.rotate(
                    angle: -0.07,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: _blue, width: 2.5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text('জমা হয়েছে',
                          style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: _blue)),
                    ),
                  ),
                  const SizedBox(height: 34),
                  const SizedBox(
                      width: 150,
                      child: Divider(color: onSurface, thickness: 1)),
                  const SizedBox(height: 5),
                  const Text('স্বাক্ষর',
                      style: TextStyle(color: muted, fontSize: 14)),
                ]),
              ]),
              const SizedBox(height: 20),
              const Text('ABC UNIT-4',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/* ---------- রেজাল্ট শিট / মার্কশিট (কোচিং খাতা স্টাইল) ---------- */

/// সবুজ হেডার: লোগো + নাম + ঠিকানা + পরীক্ষার শিরোনাম, লাল বিন্দু
Widget _docGreenHeader(String examTitle) => Container(
      decoration: const BoxDecoration(
        color: primaryContainer,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 20),
      child: Stack(children: [
        Row(children: [
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16)),
            child: Image.asset('assets/logo.png', fit: BoxFit.contain),
          ),
          const SizedBox(width: 16),
          Expanded(
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(docName,
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            const Text('$docAddress · $docPhone',
                style: TextStyle(fontSize: 15, color: Color(0xFFB2DFC0))),
            const SizedBox(height: 4),
            Text(examTitle,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ])),
        ]),
        Positioned(
            top: 2,
            right: 2,
            child: Container(
                width: 15,
                height: 15,
                decoration: const BoxDecoration(
                    color: errColor, shape: BoxShape.circle))),
      ]),
    );

Widget _docMeta(String k, String v) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
            color: const Color(0xFFEFF7F0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFCFE6D4))),
        child: Column(children: [
          Text(k, style: const TextStyle(color: muted, fontSize: 12.5)),
          Text(v,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: primaryContainer,
                  fontSize: 15)),
        ]),
      ),
    );

Widget _docFooter() => Column(children: [
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            color: paleGreen, borderRadius: BorderRadius.circular(16)),
        child: const Text('সকল শিক্ষার্থীকে অভিনন্দন',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: primaryContainer)),
      ),
      const SizedBox(height: 26),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: 26),
          Divider(color: outline, height: 1),
          SizedBox(height: 6),
          Text('পরিচালকের স্বাক্ষর',
              style: TextStyle(color: muted, fontSize: 14)),
        ])),
        const SizedBox(width: 40),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const Text('প্রকাশ করেছেন: পরিচালক',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: primaryContainer,
                  fontSize: 15)),
          Text(fmtDate(todayStr()),
              style: const TextStyle(color: muted, fontSize: 13)),
        ]),
      ]),
      const SizedBox(height: 14),
      const Text('ABC UNIT-4',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: muted)),
    ]);

class ResultRowData {
  final int pos;
  final DbRow student;
  final Map<String, double?> marks; // বিষয় -> প্রাপ্ত (না থাকলে null)
  final double total, full;
  const ResultRowData(
      this.pos, this.student, this.marks, this.total, this.full);
}

/// ব্যাচ/ক্লাস রেজাল্ট শিট: মেধাক্রম ব্যাজ + বিষয়ওয়ারি নম্বর + মোট
class ResultSheetDoc extends StatelessWidget {
  final String examName;
  final String scopeLabel; // ব্যাচের নাম / সম্পূর্ণ ক্লাস
  final int classLevel;
  final List<String> subjects;
  final List<ResultRowData> rows;
  final void Function(DbRow student)? onRowTap;
  const ResultSheetDoc({
    super.key,
    required this.examName,
    required this.scopeLabel,
    required this.classLevel,
    required this.subjects,
    required this.rows,
    this.onRowTap,
  });

  static const _th =
      TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15);

  @override
  Widget build(BuildContext context) {
    final width = subjects.isEmpty
        ? 720.0
        : (430.0 + subjects.length * 76).clamp(720.0, 1280.0);
    return Container(
      width: width,
      color: bg,
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: outline)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _docGreenHeader('$examName পরীক্ষার ফলাফল'),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                _docMeta('ব্যাচ / পরিসর', scopeLabel),
                const SizedBox(width: 10),
                _docMeta('শ্রেণি', 'শ্রেণি ${bn(classLevel)}'),
                const SizedBox(width: 10),
                _docMeta('মোট শিক্ষার্থী', '${bn(rows.length)} জন'),
                const SizedBox(width: 10),
                _docMeta('প্রকাশ', fmtDate(todayStr())),
              ]),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                    color: primary, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  const SizedBox(width: 72, child: Text('মেধাক্রম', style: _th)),
                  const Expanded(child: Text('শিক্ষার্থীর নাম', style: _th)),
                  const SizedBox(
                      width: 52,
                      child: Text('রোল',
                          style: _th, textAlign: TextAlign.center)),
                  for (final sub in subjects)
                    SizedBox(
                        width: 76,
                        child: Text(sub,
                            style: _th,
                            textAlign: TextAlign.center,
                            maxLines: 2)),
                  const SizedBox(
                      width: 96,
                      child: Text('মোট',
                          style: _th, textAlign: TextAlign.right)),
                ]),
              ),
              const SizedBox(height: 6),
              if (rows.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('এখনো কোনো নম্বর দেওয়া হয়নি',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted))),
              for (final r in rows) _row(r),
              _docFooter(),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _row(ResultRowData r) {
    final bgc = r.pos == 1
        ? const Color(0xFFEFF7F0)
        : r.pos <= 3
            ? const Color(0xFFFFF6DC)
            : Colors.transparent;
    final badge = r.pos == 1
        ? amber
        : r.pos <= 3
            ? primary
            : const Color(0xFF9AA39C);
    return InkWell(
      onTap: onRowTap == null ? null : () => onRowTap!(r.student),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration:
            BoxDecoration(color: bgc, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          SizedBox(
            width: 72,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                child: Text(ordinal(r.pos),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ),
            ),
          ),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(str(r.student['name']),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
                Text(
                    'শ্রেণি ${bn(r.student['class_level'])} · আইডি ${str(r.student['student_id'])}',
                    style: const TextStyle(color: muted, fontSize: 12.5)),
              ])),
          SizedBox(
              width: 52,
              child: Text(bn(r.student['roll']),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, fontSize: 15))),
          for (final sub in subjects)
            SizedBox(
                width: 76,
                child: Text(
                    r.marks[sub] == null
                        ? '—'
                        : bn(r.marks[sub]!.round()),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15.5))),
          SizedBox(
            width: 96,
            child: Text('${bn(r.total.round())}/${bn(r.full.round())}',
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: primaryContainer)),
          ),
        ]),
      ),
    );
  }
}

/// একজন শিক্ষার্থীর মার্কশিট: বিষয় টেবিল + মোট + ব্যাচে/ক্লাসে তম +
/// ১ম হতে ব্যবধান (GPA নেই)
class MarksheetDoc extends StatelessWidget {
  final String examName;
  final int classLevel;
  final DbRow student; // name, student_id, roll, batch_name(optional)
  final List<DbRow> subjects; // subject, full_marks, obtained
  final int batchPos, batchCount, classPos, classCount;
  final double batchGap, classGap; // গড়ে ১ম হতে ব্যবধান
  const MarksheetDoc({
    super.key,
    required this.examName,
    required this.classLevel,
    required this.student,
    required this.subjects,
    required this.batchPos,
    required this.batchCount,
    required this.classPos,
    required this.classCount,
    required this.batchGap,
    required this.classGap,
  });

  static const _th =
      TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15);

  Widget _gapCard(String scope, int pos, int count, double gap) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: pos == 1 ? primary : const Color(0xFFEFF7F0),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFCFE6D4)),
          ),
          child: Column(children: [
            Text('$scope ${ordinal(pos)}',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 19,
                    color: pos == 1 ? Colors.white : primaryContainer)),
            Text('${bn(count)} জনের মধ্যে',
                style: TextStyle(
                    fontSize: 13.5,
                    color: pos == 1 ? paleGreen : muted)),
            const SizedBox(height: 6),
            Text(
                pos == 1
                    ? 'অভিনন্দন! ১ম হয়েছেন'
                    : '১ম হতে গড়ে আরো +${bn(gap.toStringAsFixed(1))} নম্বর লাগত',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: pos == 1 ? Colors.white : onSurface)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final total = subjects.fold(0.0, (a, m) => a + numv(m['obtained']));
    final full = subjects.fold(0.0, (a, m) => a + numv(m['full_marks']));
    final pct = full == 0 ? 0.0 : total / full * 100;
    final batchName = str(student['batch_name']).isNotEmpty
        ? str(student['batch_name'])
        : str(store.batchById(student['batch_id'])?['name']);
    return Container(
      width: 720,
      color: bg,
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: outline)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _docGreenHeader('$examName পরীক্ষার ফলাফল'),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                _docMeta('শিক্ষার্থী', str(student['name'])),
                const SizedBox(width: 10),
                _docMeta('আইডি / রোল',
                    '${str(student['student_id'])} / ${bn(student['roll'])}'),
                const SizedBox(width: 10),
                _docMeta('শ্রেণি / ব্যাচ',
                    'শ্রেণি ${bn(classLevel)}${batchName.isEmpty ? '' : ' · $batchName'}'),
                const SizedBox(width: 10),
                _docMeta('প্রকাশ', fmtDate(todayStr())),
              ]),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                decoration: BoxDecoration(
                    color: primary, borderRadius: BorderRadius.circular(14)),
                child: const Row(children: [
                  Expanded(child: Text('বিষয়', style: _th)),
                  SizedBox(
                      width: 110,
                      child: Text('পূর্ণমান',
                          style: _th, textAlign: TextAlign.center)),
                  SizedBox(
                      width: 110,
                      child: Text('প্রাপ্ত নম্বর',
                          style: _th, textAlign: TextAlign.center)),
                  SizedBox(
                      width: 90,
                      child: Text('গ্রেড',
                          style: _th, textAlign: TextAlign.center)),
                ]),
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < subjects.length; i++)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: i.isEven
                        ? const Color(0xFFEFF7F0)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    Expanded(
                        child: Text(str(subjects[i]['subject']),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16))),
                    SizedBox(
                        width: 110,
                        child: Text(bn(numv(subjects[i]['full_marks']).round()),
                            textAlign: TextAlign.center,
                            style:
                                const TextStyle(color: muted, fontSize: 15.5))),
                    SizedBox(
                        width: 110,
                        child: Text(bn(numv(subjects[i]['obtained']).round()),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16))),
                    SizedBox(
                        width: 90,
                        child: Text(
                            gradeOf(numv(subjects[i]['full_marks']) == 0
                                ? 0
                                : numv(subjects[i]['obtained']) /
                                    numv(subjects[i]['full_marks']) *
                                    100),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: primaryContainer,
                                fontSize: 15.5))),
                  ]),
                ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                decoration: BoxDecoration(
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFCFE6D4)),
                ),
                child: Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('সর্বমোট',
                            style: TextStyle(color: muted, fontSize: 15)),
                        Text(
                            '${bn(pct.toStringAsFixed(1))}% · গ্রেড ${gradeOf(pct)}',
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: primaryContainer)),
                      ])),
                  Text('${bn(total.round())} / ${bn(full.round())}',
                      style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: primaryContainer)),
                ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                _gapCard('ব্যাচে', batchPos, batchCount, batchGap),
                const SizedBox(width: 12),
                _gapCard('ক্লাসে', classPos, classCount, classGap),
              ]),
              _docFooter(),
            ]),
          ),
        ]),
      ),
    );
  }
}
