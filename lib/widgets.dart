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
const paleGreen = Color(0xFFE6F2E9);
const mint = Color(0xFF9CF1DB);
const inputFill = Color(0xFFEEF4EE);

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
    Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: primary.withValues(alpha: .07),
              blurRadius: 18,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
              padding: padding ?? const EdgeInsets.all(16), child: child),
        ),
      ),
    );

Widget statCard(String label, String value, IconData icon, Color tint) =>
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: primary.withValues(alpha: .06),
              blurRadius: 14,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: tint.withValues(alpha: .12), shape: BoxShape.circle),
          child: Icon(icon, size: 19, color: tint),
        ),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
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

/// Design B ইনপুট: ভরা হালকা সবুজ, বর্ডার নেই।
/// গুরুত্বপূর্ণ: labelText বসানো হয় না — field() উপরে লেবেল দেখায়,
/// ঘরের ভেতরে শুধু উদাহরণ/প্লেসহোল্ডার থাকে (ডাবল লেবেলের বাগ ঠিক)।
/// একা ব্যবহার হলে প্রথম আর্গুমেন্টটাই প্লেসহোল্ডার হিসেবে দেখায়।
InputDecoration inputDec(String label, {String? hint, String? helper}) =>
    InputDecoration(
      hintText: hint ?? (label.isEmpty ? null : label),
      hintStyle: const TextStyle(color: Color(0xFF8A968C), fontSize: 14),
      helperText: helper,
      filled: true,
      fillColor: inputFill,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.6)),
    );

Widget field(String label, Widget child, [String? hint]) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 13, color: onSurface)),
        const SizedBox(height: 6),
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
                fontWeight: FontWeight.w700),
            backgroundColor: inputFill,
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99)),
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
      ],
    );

/// ছোট SMS ব্যালেন্স কার্ড (Design B — বড় hero কার্ড আর নেই;
/// হোমে ব্যালেন্স হেডারের ছোট পিলে, SMS সেন্টারে এই কমপ্যাক্ট সারি)
Widget smsHeroCard(BuildContext context, {VoidCallback? onTap}) {
  final bal = store.smsBalance;
  final low = bal < 100;
  return card(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
            color: paleGreen, shape: BoxShape.circle),
        child: const Icon(Icons.sms_outlined, color: primary, size: 21),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('এসএমএস ব্যালেন্স',
              style: TextStyle(color: muted, fontSize: 12.5)),
          Text('${bn(bal)}টি',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: low ? errColor : primary)),
        ]),
      ),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('আজ ${bn(store.smsSentSince(todayStr()))}টি · এ মাসে ${bn(store.smsSentSince(monthKey()))}টি',
            style: const TextStyle(color: muted, fontSize: 12)),
        if (low)
          const Text('ব্যালেন্স কম — রিচার্জ করুন',
              style: TextStyle(
                  color: errColor, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
      if (onTap != null) ...[
        const SizedBox(width: 6),
        const Icon(Icons.chevron_right, color: muted),
      ],
    ]),
  );
}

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

/* ================= Design B শেয়ার্ড উইজেট ================= */

/// গাঢ় সবুজ গ্র্যাডিয়েন্ট কার্ভ হেডার (নিচের কোণ রাউন্ডেড ২৮)
class CurveHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? child;
  final double bottomPad;
  const CurveHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.child,
    this.bottomPad = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28)),
      ),
      child: Stack(children: [
        Positioned(
          right: -36,
          top: -46,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .06)),
          ),
        ),
        Positioned(
          right: 46,
          bottom: -64,
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .05)),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18, 14, 18, bottomPad),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800)),
                          if (subtitle != null)
                            Text(subtitle!,
                                style: const TextStyle(
                                    color: Color(0xFFCDE8D2), fontSize: 12.5)),
                        ]),
                  ),
                  ...actions,
                ]),
                if (child != null) ...[
                  const SizedBox(height: 14),
                  child!,
                ],
              ]),
        ),
      ]),
    );
  }
}

/// হেডারের সাদা লোগো বাক্স
Widget headerLogo({double size = 46}) => Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Image.asset('assets/logo.png', fit: BoxFit.contain),
    );

/// হেডারের গোল আইকন বাটন (বেল/শিল্ড)
Widget headerIconBtn(IconData icon, VoidCallback onTap,
        {bool dot = false, String? tooltip}) =>
    IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Badge(
        isLabelVisible: dot,
        backgroundColor: errColor,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );

/// হেডারে ছোট SMS ব্যালেন্স পিল
Widget smsPill(VoidCallback onTap) => Material(
      color: Colors.white.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.sms_outlined, color: mint, size: 16),
            const SizedBox(width: 5),
            Text(bn(store.smsBalance),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5)),
          ]),
        ),
      ),
    );

/// ফ্লোটিং সাদা কার্ড (হেডারের উপর ভাসে — Stack-এ Positioned দিয়ে বসাতে হয়,
/// অথবা সাধারণ কার্ড হিসেবেও চলে)
Widget floatingCard({required Widget child, EdgeInsets? padding}) => Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: primary.withValues(alpha: .12),
              blurRadius: 22,
              offset: const Offset(0, 10)),
        ],
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );

/// ফ্লোটিং গাঢ় সবুজ পিল বটম নেভিগেশন
class PillBottomNav extends StatelessWidget {
  final List<(IconData, String)> items;
  final int index;
  final ValueChanged<int> onTap;
  const PillBottomNav(
      {super.key, required this.items, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(99),
            boxShadow: [
              BoxShadow(
                  color: primary.withValues(alpha: .35),
                  blurRadius: 18,
                  offset: const Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    borderRadius: BorderRadius.circular(99),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: i == index
                              ? Colors.white
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(items[i].$1,
                            size: 20,
                            color: i == index
                                ? primary
                                : const Color(0xFFB9D8C0)),
                      ),
                      const SizedBox(height: 2),
                      Text(items[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: i == index
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: i == index
                                  ? Colors.white
                                  : const Color(0xFFB9D8C0))),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// আরও পেজের বড় মেনু কার্ড (২ কলাম)
Widget menuCard(IconData icon, String title, String sub, VoidCallback onTap,
        {String? badge}) =>
    Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: primary.withValues(alpha: .06),
                  blurRadius: 14,
                  offset: const Offset(0, 5)),
            ],
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: const BoxDecoration(
                      color: paleGreen, shape: BoxShape.circle),
                  child: Icon(icon, color: primary, size: 23),
                ),
                const SizedBox(height: 10),
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 2),
                Text(badge ?? sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: badge != null ? primaryContainer : muted,
                        fontSize: 12,
                        fontWeight:
                            badge != null ? FontWeight.w700 : FontWeight.w400)),
              ]),
        ),
      ),
    );

/// সেটিংস/সুপার অ্যাডমিনের কার্ড সারি
Widget settingRow(IconData icon, String title, String sub,
        {VoidCallback? onTap, Widget? trailing, Color? tint}) =>
    InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: (tint ?? primary).withValues(alpha: .1),
                shape: BoxShape.circle),
            child: Icon(icon, color: tint ?? primary, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
              if (sub.isNotEmpty)
                Text(sub,
                    style: const TextStyle(color: muted, fontSize: 12.5)),
            ]),
          ),
          trailing ??
              (onTap != null
                  ? const Icon(Icons.chevron_right, color: muted)
                  : const SizedBox.shrink()),
        ]),
      ),
    );

/// টগল সারি (সুপার অ্যাডমিন ফিচার টগল)
Widget toggleRow(IconData icon, String title, String sub, bool value,
        ValueChanged<bool> onChanged,
        {Color? tint}) =>
    settingRow(icon, title, sub,
        tint: tint,
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          activeTrackColor: primaryContainer,
        ));

Widget sectionTitle(String title, [String? sub]) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        if (sub != null)
          Text(sub, style: const TextStyle(color: muted, fontSize: 12.5)),
      ]),
    );

/// সুপার অ্যাডমিনের ঘোষণা ব্যানার (হোমে)
Widget announcementBanner() {
  final text = store.config.announcement.trim();
  if (text.isEmpty) return const SizedBox.shrink();
  return Container(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF4E0),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFF2D49B)),
    ),
    child: Row(children: [
      const Icon(Icons.campaign_outlined, color: Color(0xFFB45309), size: 21),
      const SizedBox(width: 10),
      Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B3A00),
                  height: 1.35))),
    ]),
  );
}

/// ফিচার বন্ধ থাকলে দেখানোর পেজ/অংশ
Widget featureOffBody(String name) => Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration:
                const BoxDecoration(color: paleGreen, shape: BoxShape.circle),
            child: const Icon(Icons.lock_outline, color: primary, size: 34),
          ),
          const SizedBox(height: 14),
          Text('$name এখন বন্ধ আছে',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('সুপার অ্যাডমিন এই অপশনটি বন্ধ রেখেছেন।\nচালু হলে এখানেই দেখা যাবে।',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, height: 1.4)),
        ]),
      ),
    );

/// দ্রুত কাজের গোল আইকন টাইল
Widget circleTile(IconData icon, String label, VoidCallback onTap) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: primary.withValues(alpha: .08),
                  blurRadius: 12,
                  offset: const Offset(0, 5)),
            ],
          ),
          child: Icon(icon, color: primary, size: 24),
        ),
        const SizedBox(height: 7),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
      ]),
    );
