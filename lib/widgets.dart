import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'data.dart';

const primary = Color(0xFF004526);
const primaryContainer = Color(0xFF0B5D34);
const onPrimaryContainer = Color(0xFF87C69A);
const secondary = Color(0xFF006B5A);
const bg = Color(0xFFF7FAF5);
const surfaceLow = Color(0xFFF1F5F0);
const onSurface = Color(0xFF181D19);
const muted = Color(0xFF404941);
const outline = Color(0xFFC0C9C0);
const errColor = Color(0xFFBA1A1A);

void toast(BuildContext context, String msg, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: error ? errColor : primary,
    behavior: SnackBarBehavior.floating,
  ));
}

Future<bool> confirmDlg(BuildContext context, String title, String body) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('বাতিল')),
        FilledButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('নিশ্চিত করুন')),
      ],
    ),
  );
  return r == true;
}

Widget pageHead(String title, [String? sub, Widget? trailing]) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, color: onSurface)),
            if (sub != null)
              Text(sub, style: const TextStyle(color: muted, fontSize: 13)),
          ]),
        ),
        if (trailing != null) trailing,
      ]),
    );

Widget card({required Widget child, EdgeInsets? padding, VoidCallback? onTap}) =>
    Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE1E8E0))),
      elevation: 0,
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: padding ?? const EdgeInsets.all(14), child: child),
      ),
    );

Widget statCard(String label, String value, IconData icon, Color tint) =>
    Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E8E0)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
              color: tint.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 19, color: tint),
        ),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        Text(label, style: const TextStyle(color: muted, fontSize: 12.5)),
      ]),
    );

Widget pill(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(99)),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );

Widget avatarOf(String name, {double r = 21}) => CircleAvatar(
      radius: r,
      backgroundColor: const Color(0xFFDCEBDD),
      child: Text(name.trim().isEmpty ? '?' : String.fromCharCode(name.trim().runes.first),
          style: TextStyle(
              color: primary, fontWeight: FontWeight.w700, fontSize: r * .8)),
    );

Widget emptyState(String title, [String? sub]) => Padding(
      padding: const EdgeInsets.all(28),
      child: Column(children: [
        const Icon(Icons.inbox_outlined, size: 42, color: outline),
        const SizedBox(height: 10),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        if (sub != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(sub,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 13)),
          ),
      ]),
    );

InputDecoration inputDec(String label, {String? hint, String? helper}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: outline)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: outline)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.6)),
    );

Widget field(String label, Widget child, [String? hint]) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
        const SizedBox(height: 5),
        child,
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(hint, style: const TextStyle(color: muted, fontSize: 12)),
          ),
      ]),
    );

Widget chipWrap(List<String> labels, int selected, ValueChanged<int> onTap) =>
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < labels.length; i++)
          ChoiceChip(
            label: Text(labels[i]),
            selected: selected == i,
            onSelected: (_) => onTap(i),
            selectedColor: primary,
            labelStyle: TextStyle(
                color: selected == i ? Colors.white : onSurface,
                fontWeight: FontWeight.w600),
            backgroundColor: Colors.white,
            side: const BorderSide(color: outline),
            showCheckmark: false,
          ),
      ],
    );

/// সুন্দর SMS ব্যালেন্স hero কার্ড — হোম ও SMS সেন্টারে
Widget smsHeroCard(BuildContext context, {VoidCallback? onTap}) {
  final bal = store.smsBalance;
  final today = store.smsSentSince(todayStr());
  final month = store.smsSentSince(monthKey());
  final low = bal < 100;
  final frac = (bal / 2000).clamp(0.0, 1.0);
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: low
                  ? const [Color(0xFF7A2E0E), Color(0xFFB45309)]
                  : const [Color(0xFF00331C), primary, primaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(children: [
            Positioned(
              right: -28,
              top: -34,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .07),
                ),
              ),
            ),
            Positioned(
              right: 34,
              bottom: -52,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.sms_outlined,
                            color: Colors.white, size: 21),
                      ),
                      const SizedBox(width: 10),
                      const Text('এসএমএস ব্যালেন্স',
                          style: TextStyle(
                              color: Color(0xFFCDE8D2),
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (onTap != null)
                        const Icon(Icons.arrow_forward_ios,
                            color: Color(0xFFCDE8D2), size: 15),
                    ]),
                    const SizedBox(height: 12),
                    Row(crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic, children: [
                      Text(bn(bal),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 44,
                              height: 1,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(width: 7),
                      const Text('টি SMS',
                          style: TextStyle(
                              color: Color(0xFFCDE8D2),
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: frac,
                        minHeight: 7,
                        backgroundColor: Colors.white.withValues(alpha: .22),
                        valueColor: AlwaysStoppedAnimation(
                            low ? const Color(0xFFFBBF24) : onPrimaryContainer),
                      ),
                    ),
                    const SizedBox(height: 11),
                    Row(children: [
                      _smsMiniStat('আজ পাঠানো', '${bn(today)}টি'),
                      const SizedBox(width: 22),
                      _smsMiniStat('এ মাসে', '${bn(month)}টি'),
                      const Spacer(),
                      if (low)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.warning_amber_rounded,
                                size: 14, color: Color(0xFF451A03)),
                            SizedBox(width: 4),
                            Text('ব্যালেন্স কম — রিচার্জ করুন',
                                style: TextStyle(
                                    color: Color(0xFF451A03),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ]),
                        ),
                    ]),
                  ]),
            ),
          ]),
        ),
      ),
    ),
  );
}

Widget _smsMiniStat(String label, String value) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(color: Color(0xFFA9D3B2), fontSize: 11.5)),
      Text(value,
          style: const TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
    ]);

Future<void> shareBoundaryPng(
    BuildContext context, GlobalKey key, String filename) async {
  try {
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.6);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    await Share.shareXFiles([XFile(file.path)], text: 'ABC শিক্ষা পরিবার ইউনিট-৪');
  } catch (e) {
    if (context.mounted) toast(context, 'PNG তৈরি হয়নি: $e', error: true);
  }
}

Widget exportHeader(String title, String sub) => Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Image.asset('assets/logo.png', width: 46, height: 46),
        const SizedBox(width: 10),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ABC শিক্ষা পরিবার ইউনিট-৪',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: primary)),
          Text('স্নিগ্ধা আবাসিক এলাকা রোড ০২, উপশহর, বগুড়া · ০১৭১০-৬৯৬০৬৯',
              style: TextStyle(color: muted, fontSize: 11.5)),
        ]),
      ]),
      const SizedBox(height: 8),
      Text(title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      Text(sub, style: const TextStyle(color: muted, fontSize: 12.5)),
      const Divider(height: 20, color: outline),
    ]);
