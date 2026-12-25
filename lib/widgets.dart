import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'data.dart';

/* ===== কোচিং খাতা সাদা খাতা ডিজাইন সিস্টেম (ডেমোর dp মাপ হুবহু) =====
   bg উষ্ণ সাদা #FAF7F0, সাদা কার্ড + #E1DAC8 বর্ডার, গভীর সবুজ #166534।
   ফন্ট: টাইটেল 24, সেকশন 19, বডি 17, সাবটাইটেল 14.5, লেবেল 15.5,
   স্ট্যাট সংখ্যা 30, বাটন/ইনপুট 56 উঁচু। 13-এর নিচে কোনো লেখা নেই। */
const primary = Color(0xFF166534); // brand
const primaryContainer = Color(0xFF124D28); // brandDark
const onPrimaryContainer = Color(0xFFDCF2E2); // brandSoft
const secondary = Color(0xFF1B7A43);
const bg = Color(0xFFFAF7F0);
const surfaceLow = Color(0xFFF3EFE3);
const onSurface = Color(0xFF232D28); // ink
const muted = Color(0xFF6E736C); // mute
const outline = Color(0xFFE1DAC8); // line
const errColor = Color(0xFFD62839); // red
const amber = Color(0xFFF59E0B);
const paleGreen = Color(0xFFDCF2E2); // brandSoft
const mint = Color(0xFF4ADE96);
const inputFill = Colors.white;

const cardBorder = Border.fromBorderSide(BorderSide(color: outline));

void toast(BuildContext context, String msg, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(fontSize: 15.5, height: 1.35)),
    backgroundColor: error ? errColor : primary,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ));
}

Future<bool> confirmDlg(BuildContext context, String title, String body) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      content: Text(body, style: const TextStyle(fontSize: 16, height: 1.4)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('বাতিল', style: TextStyle(fontSize: 16))),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child:
                const Text('নিশ্চিত করুন', style: TextStyle(fontSize: 16))),
      ],
    ),
  );
  return r == true;
}

Widget pageHead(String title, [String? sub, Widget? trailing]) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: onSurface)),
            if (sub != null) ...[
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(color: muted, fontSize: 14.5)),
            ],
          ]),
        ),
        if (trailing != null) trailing,
      ]),
    );

Widget card({required Widget child, EdgeInsets? padding, VoidCallback? onTap}) =>
    Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: cardBorder,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
              padding: padding ?? const EdgeInsets.all(18), child: child),
        ),
      ),
    );

/// স্ট্যাট কার্ড: লেবেল 14.5, সংখ্যা 30 w800 (বড় অঙ্কে FittedBox scale-down,
/// বেস ফন্ট ছোট হয় না), বামে রঙিন অ্যাকসেন্ট বার।
Widget statCard(String label, String value, IconData icon, Color tint,
        {String? sub}) =>
    Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: cardBorder,
      ),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
              width: 4,
              decoration: BoxDecoration(
                  color: tint, borderRadius: BorderRadius.circular(99))),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(icon, size: 20, color: tint),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: muted,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value,
                    maxLines: 1,
                    style: TextStyle(
                        fontSize: 30,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: tint == errColor ? errColor : onSurface)),
              ),
              if (sub != null) ...[
                const SizedBox(height: 4),
                Text(sub,
                    style: const TextStyle(color: muted, fontSize: 14)),
              ],
            ]),
          ),
        ]),
      ),
    );

Widget pill(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(99)),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 13.5, fontWeight: FontWeight.w700)),
    );

Widget avatarOf(String name, {double r = 24}) => CircleAvatar(
      radius: r,
      backgroundColor: paleGreen,
      child: Text(
          name.trim().isEmpty
              ? '?'
              : String.fromCharCode(name.trim().runes.first),
          style: TextStyle(
              color: primary,
              fontWeight: FontWeight.w800,
              fontSize: r * .78)),
    );

Widget emptyState(String title, [String? sub]) => Padding(
      padding: const EdgeInsets.all(30),
      child: Column(children: [
        const Icon(Icons.inbox_outlined, size: 48, color: muted),
        const SizedBox(height: 12),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        if (sub != null) ...[
          const SizedBox(height: 5),
          Text(sub,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: muted, fontSize: 14.5, height: 1.4)),
        ],
      ]),
    );

/// সাদা খাতা ইনপুট: সাদা ঘর, #E1DAC8 বর্ডার, radius 16, উচ্চতা ~56,
/// লেখা 17, প্লেসহোল্ডার 16। labelText বসে না — field() উপরে লেবেল
/// দেখায়, ঘরের ভেতরে শুধু উদাহরণ (ডাবল লেবেলের বাগ ঠিক রাখা)।
InputDecoration inputDec(String label, {String? hint, String? helper}) {
  OutlineInputBorder ob(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint ?? (label.isEmpty ? null : label),
    hintStyle: const TextStyle(color: muted, fontSize: 16),
    helperText: helper,
    helperStyle: const TextStyle(color: muted, fontSize: 14, height: 1.35),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    border: ob(outline),
    enabledBorder: ob(outline),
    focusedBorder: ob(primary, 2),
  );
}

Widget field(String label, Widget child, [String? hint]) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 15.5, color: onSurface)),
        const SizedBox(height: 7),
        DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 17, color: onSurface),
            child: child),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(hint,
                style:
                    const TextStyle(color: muted, fontSize: 14, height: 1.35)),
          ),
      ]),
    );

Widget chipWrap(List<String> labels, int selected, ValueChanged<int> onTap) =>
    Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [
        for (var i = 0; i < labels.length; i++)
          ChoiceChip(
            label: Text(labels[i]),
            selected: selected == i,
            onSelected: (_) => onTap(i),
            selectedColor: primary,
            labelStyle: TextStyle(
                color: selected == i ? Colors.white : onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700),
            backgroundColor: Colors.white,
            side: BorderSide(
                color: selected == i ? primary : outline, width: 1.2),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99)),
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
      ],
    );

/// ছোট SMS ব্যালেন্স কার্ড (বড় hero কার্ড নেই; হোমে ব্যালেন্স ছোট পিলে)
Widget smsHeroCard(BuildContext context, {VoidCallback? onTap}) {
  final bal = store.smsBalance;
  final low = bal < 100;
  return card(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    child: Row(children: [
      Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
            color: paleGreen, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.sms_outlined, color: primary, size: 27),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('এসএমএস ব্যালেন্স',
              style: TextStyle(
                  color: muted, fontSize: 14.5, fontWeight: FontWeight.w600)),
          Text('${bn(bal)}টি',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: low ? errColor : primary)),
        ]),
      ),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(
            'আজ ${bn(store.smsSentSince(todayStr()))}টি · এ মাসে ${bn(store.smsSentSince(monthKey()))}টি',
            style: const TextStyle(color: muted, fontSize: 14)),
        if (low)
          const Text('ব্যালেন্স কম — রিচার্জ করুন',
              style: TextStyle(
                  color: errColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700)),
      ]),
      if (onTap != null) ...[
        const SizedBox(width: 6),
        const Icon(Icons.chevron_right, color: muted, size: 26),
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
        Image.asset('assets/logo.png', width: 52, height: 52),
        const SizedBox(width: 12),
        const Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ABC শিক্ষা পরিবার ইউনিট-৪',
                style: TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w800, color: primary)),
            Text('স্নিগ্ধা আবাসিক এলাকা রোড ০২, উপশহর, বগুড়া · ০১৭১০-৬৯৬০৬৯',
                style: TextStyle(color: muted, fontSize: 14)),
          ]),
        ),
      ]),
      const SizedBox(height: 10),
      Text(title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      Text(sub, style: const TextStyle(color: muted, fontSize: 14.5)),
      const Divider(height: 24, color: outline),
    ]);

/* ================= সাদা খাতা শেয়ার্ড উইজেট =================
   (আগের Design B নামগুলোই রাখা, যাতে সব পেজ একই API-তে চলে;
    কার্ভ হেডার/ফ্লোটিং পিল নেভ আর নেই) */

/// পেজ হেডার: উষ্ণ সাদা ব্যাকগ্রাউন্ডে বড় টাইটেল 24 w800 + সাবটাইটেল 14.5
class CurveHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? child;
  final double bottomPad;
  final double titleSize;
  const CurveHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.child,
    this.bottomPad = 14,
    this.titleSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 16, 18, bottomPad),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12),
          ],
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: TextStyle(
                      color: onSurface,
                      fontSize: titleSize,
                      height: 1.15,
                      fontWeight: FontWeight.w800)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!,
                    style: const TextStyle(color: muted, fontSize: 14.5)),
              ],
            ]),
          ),
          ...actions,
        ]),
        if (child != null) ...[
          const SizedBox(height: 16),
          child!,
        ],
      ]),
    );
  }
}

/// লোগোর সাদা বাক্স (বর্ডারসহ)
Widget headerLogo({double size = 52}) => Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: cardBorder),
      child: Image.asset('assets/logo.png', fit: BoxFit.contain),
    );

/// গোল সাদা আইকন বাটন (বেল/শিল্ড/ব্যাক) — লাল বিন্দু অপশনসহ
Widget headerIconBtn(IconData icon, VoidCallback onTap,
        {bool dot = false, String? tooltip}) =>
    Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: outline)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Tooltip(
            message: tooltip ?? '',
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(alignment: Alignment.center, children: [
                Icon(icon, color: onSurface, size: 26),
                if (dot)
                  Positioned(
                    right: 11,
                    top: 10,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                          color: errColor, shape: BoxShape.circle),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );

/// ছোট SMS ব্যালেন্স পিল (হালকা সবুজ, লেখা 15 w700)
Widget smsPill(VoidCallback onTap) => Material(
      color: paleGreen,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.sms_outlined, color: primary, size: 20),
            const SizedBox(width: 6),
            Text('SMS ${bn(store.smsBalance)}',
                style: const TextStyle(
                    color: primaryContainer,
                    fontWeight: FontWeight.w800,
                    fontSize: 15)),
          ]),
        ),
      ),
    );

/// সাদা বর্ডার কার্ড (আগের ফ্লোটিং কার্ডের জায়গায়)
Widget floatingCard({required Widget child, EdgeInsets? padding}) => Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: cardBorder,
      ),
      padding: padding ?? const EdgeInsets.all(18),
      child: child,
    );

/// সাদা বটম নেভিগেশন বার: উচ্চতা 72, আইকন 26, লেবেল 13 w700,
/// সক্রিয়টায় brandSoft পিল ইন্ডিকেটর
class PillBottomNav extends StatelessWidget {
  final List<(IconData, String)> items;
  final int index;
  final ValueChanged<int> onTap;
  const PillBottomNav(
      {super.key, required this.items, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: outline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 4),
                            decoration: BoxDecoration(
                              color: i == index
                                  ? paleGreen
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Icon(items[i].$1,
                                size: 26,
                                color: i == index ? primary : muted),
                          ),
                          const SizedBox(height: 3),
                          Text(items[i].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: i == index
                                      ? primaryContainer
                                      : muted)),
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

/// আরও পেজের বড় মেনু কার্ড (২ কলাম): প্যাডিং 18, আইকন টাইল 56,
/// টাইটেল 17.5 w700, সাবটাইটেল 14
Widget menuCard(IconData icon, String title, String sub, VoidCallback onTap,
        {String? badge}) =>
    Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: cardBorder,
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                      color: paleGreen,
                      borderRadius: BorderRadius.circular(16)),
                  child: Icon(icon, color: primary, size: 28),
                ),
                const SizedBox(height: 12),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 17.5)),
                const SizedBox(height: 3),
                Text(badge ?? sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: badge != null ? primary : muted,
                        fontSize: 14,
                        fontWeight:
                            badge != null ? FontWeight.w700 : FontWeight.w400)),
              ]),
        ),
      ),
    );

/// সেটিংস/সুপার অ্যাডমিনের কার্ড সারি: মিন উচ্চতা 72, আইকন টাইল 52,
/// টাইটেল 17 w700, সাবটাইটেল 14.5
Widget settingRow(IconData icon, String title, String sub,
        {VoidCallback? onTap, Widget? trailing, Color? tint}) =>
    InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  color: (tint ?? primary).withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: tint ?? primary, size: 27),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 17)),
                    if (sub.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(sub,
                          style:
                              const TextStyle(color: muted, fontSize: 14.5)),
                    ],
                  ]),
            ),
            trailing ??
                (onTap != null
                    ? const Icon(Icons.chevron_right, color: muted, size: 26)
                    : const SizedBox.shrink()),
          ]),
        ),
      ),
    );

/// টগল সারি (সুপার অ্যাডমিন ফিচার টগল) — বড় সুইচ
Widget toggleRow(IconData icon, String title, String sub, bool value,
        ValueChanged<bool> onChanged,
        {Color? tint}) =>
    settingRow(icon, title, sub,
        tint: tint,
        trailing: Transform.scale(
          scale: 1.15,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: primary,
          ),
        ));

Widget sectionTitle(String title, [String? sub]) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: muted, fontSize: 14.5)),
        ],
      ]),
    );

/// সুপার অ্যাডমিনের ঘোষণা ব্যানার (হোমে)
Widget announcementBanner() {
  final text = store.config.announcement.trim();
  if (text.isEmpty) return const SizedBox.shrink();
  return Container(
    margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF4E0),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFF2D49B)),
    ),
    child: Row(children: [
      const Icon(Icons.campaign_outlined, color: Color(0xFFB45309), size: 26),
      const SizedBox(width: 12),
      Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B3A00),
                  height: 1.4))),
    ]),
  );
}

/// ফিচার বন্ধ থাকলে দেখানোর পেজ/অংশ
Widget featureOffBody(String name) => Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 76,
            height: 76,
            decoration:
                const BoxDecoration(color: paleGreen, shape: BoxShape.circle),
            child: const Icon(Icons.lock_outline, color: primary, size: 38),
          ),
          const SizedBox(height: 16),
          Text('$name এখন বন্ধ আছে',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('সুপার অ্যাডমিন এই অপশনটি বন্ধ রেখেছেন।\nচালু হলে এখানেই দেখা যাবে।',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 15.5, height: 1.45)),
        ]),
      ),
    );

/// দ্রুত কাজের টাইল: সাদা বর্ডার টাইল 56, আইকন 28, লেবেল 15 w700
Widget circleTile(IconData icon, String label, VoidCallback onTap) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: cardBorder,
          ),
          child: Icon(icon, color: primary, size: 29),
        ),
        const SizedBox(height: 8),
        Text(label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      ]),
    );
