import 'package:flutter/material.dart';
import 'data.dart';

/* ===== কোচিং খাতা সাদা খাতা ডিজাইন সিস্টেম =====
   bg উষ্ণ সাদা #FAF7F0, সাদা কার্ড + #E1DAC8 বর্ডার, গভীর সবুজ #166534।
   ফন্ট স্কেল হুবহু কোচিং খাতার: টাইটেল 20-21, সেকশন 17.5, লিস্ট 16,
   বডি 14.5, সাবটাইটেল 13, ছোট 12.5, স্ট্যাট 26, বাটন 16/52, ইনপুট ~52। */
const primary = Color(0xFF166534); // brand
const primaryContainer = Color(0xFF124D28); // brandDark
const onPrimaryContainer = Color(0xFFDCF2E2); // brandSoft
const secondary = Color(0xFF1B7A43);
const bg = Color(0xFFF2F2F7);
const surfaceLow = Color(0xFFE4E4EA);
const onSurface = Color(0xFF111114); // ink
const muted = Color(0xFF5F5F66); // mute
const outline = Color(0xFFD9D9DE); // line
const errColor = Color(0xFFC50F1F); // red
const amber = Color(0xFFF59E0B);
const paleGreen = Color(0xFFDCF2E2); // brandSoft
const mint = Color(0xFF4ADE96);
const inputFill = Colors.white;

const cardBorder =
    Border.fromBorderSide(BorderSide(color: Colors.transparent, width: 0));

/// iOS ধাঁচের গ্রুপ লিস্ট: এক সাদা কার্ডে কয়েকটা সারি, মাঝে হালকা দাগ
Widget groupCard(List<Widget> rows, {double indent = 68}) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: .5, indent: indent, endIndent: 16),
            rows[i],
          ],
        ]),
      ),
    );

/// রঙিন আইকন টাইল (সেটিংস সারি)
Widget iconTile(IconData icon, Color color) => Container(
      width: 32,
      height: 32,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
      child: Icon(icon, color: Colors.white, size: 19),
    );

void toast(BuildContext context, String msg, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(fontSize: 14, height: 1.35)),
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
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      content: Text(body, style: const TextStyle(fontSize: 15, height: 1.4)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('বাতিল', style: TextStyle(fontSize: 15))),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            child:
                const Text('নিশ্চিত করুন', style: TextStyle(fontSize: 15))),
      ],
    ),
  );
  return r == true;
}

/// পেজ হেডার: টাইটেল Expanded-এ (১ লাইন), সাবটাইটেল সর্বোচ্চ ২ লাইন,
/// trailing নিজের মাপে — টাইটেল কখনো অক্ষরে অক্ষরে চেপে যাবে না।
/// (থিমের বাটন minimumSize fromHeight = অসীম প্রস্থ, তাই trailing
/// বাটনে অবশ্যই minimumSize: Size(0, 48) দিতে হবে।)
Widget pageHead(String title, [String? sub, Widget? trailing]) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 30,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: onSurface)),
            if (sub != null) ...[
              const SizedBox(height: 2),
              Text(sub,
                  maxLines: 2,
                  style: const TextStyle(color: muted, fontSize: 13)),
            ],
          ]),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing,
        ],
      ]),
    );

Widget card({required Widget child, EdgeInsets? padding, VoidCallback? onTap}) =>
    Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
              padding: padding ?? const EdgeInsets.all(16), child: child),
        ),
      ),
    );

/// স্ট্যাট কার্ড: ছোট লেবেল, বড় সংখ্যা (বড় অঙ্কে scale-down)
Widget statCard(String label, String value, IconData icon, Color tint,
        {String? sub}) =>
    Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label,
                maxLines: 2,
                style: const TextStyle(
                    color: muted, fontSize: 13, height: 1.2)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value,
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 24,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: tint == secondary ? onSurface : tint)),
            ),
            if (sub != null) ...[
              const SizedBox(height: 4),
              Text(sub, style: const TextStyle(color: muted, fontSize: 13)),
            ],
          ]),
    );

Widget pill(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(99)),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 13, fontWeight: FontWeight.w700)),
    );

/* ===== উপস্থিতির চিহ্ন: ✓ উপস্থিত (সবুজ) · ✕ অনুপস্থিত (লাল) · ছুটি (অ্যাম্বার) ===== */
const attLeaveColor = Color(0xFFB45309);
Color attColor(String st) =>
    st == 'present' ? primary : st == 'absent' ? errColor : attLeaveColor;
IconData attIcon(String st) => st == 'present'
    ? Icons.check
    : st == 'absent'
        ? Icons.close
        : Icons.event_busy_outlined;
String attLabel(String st) =>
    st == 'present' ? 'উপস্থিত' : st == 'absent' ? 'অনুপস্থিত' : 'ছুটি';

/// হাজিরা পেজের বড় চিহ্ন বাটন: গোল বৃত্তে ✓/✕/ছুটির আইকন + নিচে নাম।
/// সিলেক্ট হলে রঙ ভরা + সাদা আইকন, না হলে হালকা আউটলাইন।
Widget attSymbolBtn(String st, bool selected, VoidCallback onTap) {
  final col = attColor(st);
  return Semantics(
    label: attLabel(st),
    button: true,
    selected: selected,
    child: InkResponse(
      onTap: onTap,
      radius: 24,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: selected ? col : bg,
              shape: BoxShape.circle,
            ),
            child: Icon(attIcon(st),
                size: 21, color: selected ? Colors.white : muted),
          ),
        ),
      ),
    ),
  );
}

/// চিহ্ন + নাম + সংখ্যার ছোট পিল (সারাংশে)
Widget attPill(String st, int count) {
  final col = attColor(st);
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
        color: col.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(99)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(attIcon(st), size: 16, color: col),
      const SizedBox(width: 4),
      Text('${attLabel(st)} ${bn(count)}',
          style:
              TextStyle(color: col, fontSize: 13, fontWeight: FontWeight.w700)),
    ]),
  );
}

/// প্রোফাইলে উপস্থিতি সারাংশ: শিরোনাম বাঁয়ে, তিন চিহ্ন পিল মাঝখানে
/// এক সারিতে (জায়গা না হলে Wrap-এ পরের লাইনে, মাঝখানেই)
Widget attSummaryRow(int present, int absent, int leave) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('উপস্থিতি',
            style: TextStyle(
                color: onSurface, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              attPill('present', present),
              attPill('absent', absent),
              attPill('leave', leave),
            ]),
      ]),
    );

const _avatarColors = [
  Color(0xFF2F6F4E),
  Color(0xFF8A5A1E),
  Color(0xFF3D5A98),
  Color(0xFF8B3A62),
  Color(0xFF4C6B22),
  Color(0xFF6B4C9A),
];

Widget avatarOf(String name, {double r = 22}) {
  final n = name.trim();
  return CircleAvatar(
    radius: r,
    backgroundColor:
        _avatarColors[(n.isEmpty ? 0 : n.runes.first) % _avatarColors.length],
    child: Text(n.isEmpty ? '?' : String.fromCharCode(n.runes.first),
        style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: r * .72)),
  );
}

Widget emptyState(String title, [String? sub]) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        const Icon(Icons.inbox_outlined, size: 44, color: muted),
        const SizedBox(height: 12),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        if (sub != null) ...[
          const SizedBox(height: 5),
          Text(sub,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: muted, fontSize: 13, height: 1.4)),
        ],
      ]),
    );

/// সাদা খাতা ইনপুট: সাদা ঘর, #E1DAC8 বর্ডার, radius 16, উচ্চতা ~52,
/// লেখা 16, প্লেসহোল্ডার 15। labelText বসে না — field() উপরে লেবেল
/// দেখায়, ঘরের ভেতরে শুধু উদাহরণ (ডাবল লেবেলের বাগ ঠিক রাখা)।
InputDecoration inputDec(String label, {String? hint, String? helper}) {
  OutlineInputBorder ob(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    hintText: hint ?? (label.isEmpty ? null : label),
    hintStyle: const TextStyle(color: muted, fontSize: 15),
    helperText: helper,
    helperStyle: const TextStyle(color: muted, fontSize: 13, height: 1.35),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: ob(outline),
    enabledBorder: ob(outline),
    focusedBorder: ob(primary, 2),
  );
}

Widget field(String label, Widget child, [String? hint]) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 14, color: onSurface)),
        const SizedBox(height: 6),
        DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 16, color: onSurface),
            child: child),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(hint,
                style:
                    const TextStyle(color: muted, fontSize: 13, height: 1.35)),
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
                fontSize: 14.5,
                fontWeight: FontWeight.w600),
            backgroundColor: Colors.white,
            side: BorderSide(
                color: selected == i ? primary : outline, width: .8),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99)),
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          ),
      ],
    );

/// ছোট SMS ব্যালেন্স কার্ড (বড় hero কার্ড নেই; হোমে ব্যালেন্স ছোট পিলে)
Widget smsHeroCard(BuildContext context, {VoidCallback? onTap}) {
  final bal = store.smsBalance;
  final low = bal < 100;
  return card(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(children: [
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
            color: paleGreen, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.sms_outlined, color: primary, size: 24),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('এসএমএস ব্যালেন্স',
              style: TextStyle(
                  color: muted, fontSize: 13, fontWeight: FontWeight.w600)),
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
            style: const TextStyle(color: muted, fontSize: 13)),
        if (low)
          const Text('ব্যালেন্স কম — রিচার্জ করুন',
              style: TextStyle(
                  color: errColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
      ]),
      if (onTap != null) ...[
        const SizedBox(width: 6),
        const Icon(Icons.chevron_right, color: muted, size: 24),
      ],
    ]),
  );
}

/* ================= সাদা খাতা শেয়ার্ড উইজেট =================
   (আগের Design B নামগুলোই রাখা, যাতে সব পেজ একই API-তে চলে;
    কার্ভ হেডার/ফ্লোটিং পিল নেভ আর নেই) */

/// পেজ হেডার: উষ্ণ সাদা ব্যাকগ্রাউন্ডে টাইটেল 21 w800 + সাবটাইটেল 13
class CurveHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? child;
  final double bottomPad;
  final double titleSize;
  final bool center;
  const CurveHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.child,
    this.bottomPad = 12,
    this.titleSize = 21,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, bottomPad),
      child: Column(
          crossAxisAlignment:
              center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
        Row(children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
                crossAxisAlignment: center
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: center ? TextAlign.center : TextAlign.start,
                  style: TextStyle(
                      color: onSurface,
                      fontSize: leading == null ? 30 : titleSize,
                      height: 1.25,
                      fontWeight: FontWeight.w800)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!,
                    maxLines: 2,
                    textAlign: center ? TextAlign.center : TextAlign.start,
                    style: const TextStyle(color: muted, fontSize: 13)),
              ],
            ]),
          ),
          ...actions,
        ]),
        if (child != null) ...[
          const SizedBox(height: 12),
          child!,
        ],
      ]),
    );
  }
}

/// লোগোর সাদা বাক্স (বর্ডারসহ)
Widget headerLogo({double size = 48}) => Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12)),
      child: Image.asset('assets/logo.png', fit: BoxFit.contain),
    );

/// গোল সাদা আইকন বাটন (বেল/শিল্ড/ব্যাক) — লাল বিন্দু অপশনসহ
Widget headerIconBtn(IconData icon, VoidCallback onTap,
        {bool dot = false, String? tooltip}) =>
    Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black26,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Tooltip(
            message: tooltip ?? '',
            child: SizedBox(
              width: 44,
              height: 44,
              child: Stack(alignment: Alignment.center, children: [
                Icon(icon, color: primary, size: 23),
                if (dot)
                  Positioned(
                    right: 10,
                    top: 9,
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

/// ছোট SMS ব্যালেন্স পিল (হালকা সবুজ, লেখা 14 w700)
Widget smsPill(VoidCallback onTap) => Material(
      color: paleGreen,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.sms_outlined, color: primary, size: 19),
            const SizedBox(width: 6),
            Text('SMS ${bn(store.smsBalance)}',
                style: const TextStyle(
                    color: primaryContainer,
                    fontWeight: FontWeight.w800,
                    fontSize: 14)),
          ]),
        ),
      ),
    );

/// সাদা বর্ডার কার্ড (আগের ফ্লোটিং কার্ডের জায়গায়)
Widget floatingCard({required Widget child, EdgeInsets? padding}) => Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: cardBorder,
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );

/// সাদা বটম নেভিগেশন বার: উচ্চতা 72, আইকন 24, লেবেল 12 w600,
/// সক্রিয়টায় brandSoft পিল ইন্ডিকেটর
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
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: Material(
          color: Colors.white,
          elevation: 8,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(33),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SizedBox(
              height: 58,
              child: Row(children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      child: InkWell(
                        onTap: () => onTap(i),
                        borderRadius: BorderRadius.circular(29),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: i == index
                                ? primary.withValues(alpha: .12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(29),
                          ),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(items[i].$1,
                                    size: 23,
                                    color: i == index
                                        ? primary
                                        : const Color(0xFF3A3A3F)),
                                Text(items[i].$2,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        height: 1.3,
                                        fontWeight: FontWeight.w600,
                                        color: i == index
                                            ? primary
                                            : const Color(0xFF3A3A3F))),
                              ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// সেটিংস পেজের মেনু কার্ড (২ কলাম): প্যাডিং 16, আইকন টাইল 48,
/// টাইটেল 16 w700, সাবটাইটেল 13
Widget menuCard(IconData icon, String title, String sub, VoidCallback onTap,
        {String? badge, bool center = false}) =>
    Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: cardBorder,
          ),
          child: Column(
              crossAxisAlignment:
                  center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                      color: paleGreen,
                      borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: primary, size: 24),
                ),
                const SizedBox(height: 10),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: center ? TextAlign.center : TextAlign.start,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 3),
                Text(badge ?? sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: center ? TextAlign.center : TextAlign.start,
                    style: TextStyle(
                        color: badge != null ? primary : muted,
                        fontSize: 13,
                        fontWeight:
                            badge != null ? FontWeight.w700 : FontWeight.w400)),
              ]),
        ),
      ),
    );

/// সেটিংস/সুপার অ্যাডমিনের কার্ড সারি: মিন উচ্চতা 64, আইকন টাইল 48,
/// টাইটেল 16 w700, সাবটাইটেল 13
Widget settingRow(IconData icon, String title, String sub,
        {VoidCallback? onTap,
        Widget? trailing,
        Color? tint,
        bool center = false}) =>
    InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            iconTile(icon, tint ?? primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16)),
                    if (sub.isNotEmpty)
                      Text(sub,
                          style:
                              const TextStyle(color: muted, fontSize: 13)),
                  ]),
            ),
            trailing ??
                (onTap != null
                    ? const Icon(Icons.chevron_right, color: muted, size: 22)
                    : const SizedBox.shrink()),
          ]),
        ),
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
            activeTrackColor: primary,
          ));

Widget sectionTitle(String title, [String? sub, bool center = false]) =>
    Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title,
            style:
                const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        if (sub != null)
          Text(sub, style: const TextStyle(color: muted, fontSize: 13)),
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
      const Icon(Icons.campaign_outlined, color: Color(0xFFB45309), size: 24),
      const SizedBox(width: 12),
      Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B3A00),
                  height: 1.4))),
    ]),
  );
}

/// ফিচার বন্ধ থাকলে দেখানোর পেজ/অংশ
Widget featureOffBody(String name) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 68,
            height: 68,
            decoration:
                const BoxDecoration(color: paleGreen, shape: BoxShape.circle),
            child: const Icon(Icons.lock_outline, color: primary, size: 34),
          ),
          const SizedBox(height: 16),
          Text('$name এখন বন্ধ আছে',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('সুপার অ্যাডমিন এই অপশনটি বন্ধ রেখেছেন।\nচালু হলে এখানেই দেখা যাবে।',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 14, height: 1.45)),
        ]),
      ),
    );

/// দ্রুত কাজের টাইল: সাদা বর্ডার টাইল 52, আইকন 26, লেবেল 14 w700
Widget circleTile(IconData icon, String label, VoidCallback onTap) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 58,
          height: 58,
          decoration: const BoxDecoration(
              color: Colors.white, shape: BoxShape.circle),
          child: Icon(icon, color: primary, size: 26),
        ),
        const SizedBox(height: 6),
        Text(label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      ]),
    );
