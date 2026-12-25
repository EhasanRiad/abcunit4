import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'config.dart';
import 'data.dart';
import 'widgets.dart';

const _channel = MethodChannel('abc/install');

class Release {
  final int code;
  final String name, url, notes;
  final bool mandatory;
  Release(this.code, this.name, this.url, this.notes, this.mandatory);
  factory Release.fromRow(DbRow r) => Release(
        intv(r['version_code']),
        str(r['version_name']),
        str(r['apk_url']),
        str(r['notes']),
        r['mandatory'] == true,
      );
}

Future<Release?> fetchLatestRelease() async {
  try {
    final rows = await sb
        .from('app_releases')
        .select()
        .order('version_code', ascending: false)
        .limit(1);
    if ((rows as List).isEmpty) return null;
    return Release.fromRow(DbRow.from(rows.first as Map));
  } catch (_) {
    return null; // টেবিল না থাকলে আপডেট নেই ধরে নেওয়া হয়
  }
}

/// চালু হওয়ার পর / ম্যানুয়াল চেকে আপডেট থাকলে ডায়ালগ
Future<void> checkForUpdate(BuildContext context, {bool manual = false}) async {
  final rel = await fetchLatestRelease();
  if (!context.mounted) return;
  if (rel == null || rel.code <= appVersionCode) {
    if (manual) {
      toast(context,
          'আপনি সর্বশেষ সংস্করণেই আছেন (v${bn(appVersionName)})।');
    }
    return;
  }
  store.logActivity('অ্যাপ আপডেট পাওয়া গেছে', 'v${rel.name} (${rel.code})');
  final go = await showDialog<bool>(
    context: context,
    barrierDismissible: !rel.mandatory,
    builder: (_) => AlertDialog(
      icon: const Icon(Icons.system_update_alt, color: primary, size: 36),
      title: Text('নতুন সংস্করণ v${bn(rel.name)} এসেছে'),
      content: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('বর্তমান: v${bn(appVersionName)}  →  নতুন: v${bn(rel.name)}',
            style: const TextStyle(color: muted, fontSize: 14.5)),
        if (rel.notes.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(rel.notes),
        ],
        if (rel.mandatory) ...[
          const SizedBox(height: 10),
          const Text('এই আপডেটটি বাধ্যতামূলক।',
              style: TextStyle(color: errColor, fontWeight: FontWeight.w600)),
        ],
      ]),
      actions: [
        if (!rel.mandatory)
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('পরে')),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.download),
          label: const Text('এখন আপডেট করুন'),
        ),
      ],
    ),
  );
  if (go == true && context.mounted) {
    await downloadAndInstall(context, rel);
  }
}

Future<void> downloadAndInstall(BuildContext context, Release rel) async {
  final progress = ValueNotifier<double?>(null);
  var cancelled = false;
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: const Text('আপডেট নামানো হচ্ছে…'),
      content: ValueListenableBuilder<double?>(
        valueListenable: progress,
        builder: (_, v, __) => Column(mainAxisSize: MainAxisSize.min, children: [
          LinearProgressIndicator(value: v, minHeight: 8),
          const SizedBox(height: 12),
          Text(v == null ? 'সংযোগ হচ্ছে…' : '${bn((v * 100).round())}% নামানো হয়েছে'),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () {
              cancelled = true;
              Navigator.pop(context);
            },
            child: const Text('বাতিল')),
      ],
    ),
  );
  try {
    final client = http.Client();
    final req = http.Request('GET', Uri.parse(rel.url));
    final resp = await client.send(req);
    if (resp.statusCode != 200) {
      throw Exception('ডাউনলোড হয়নি (সার্ভার ${resp.statusCode})। APK লিংকটি পাবলিক কিনা দেখুন।');
    }
    final total = resp.contentLength ?? 0;
    final dir = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/abc-unit4-v${rel.name}.apk');
    final sink = file.openWrite();
    var received = 0;
    final head = <int>[];
    await for (final chunk in resp.stream) {
      if (cancelled) {
        await sink.close();
        client.close();
        return;
      }
      if (head.length < 4) head.addAll(chunk.take(4 - head.length));
      received += chunk.length;
      sink.add(chunk);
      if (total > 0) progress.value = received / total;
    }
    await sink.close();
    client.close();
    // APK = ZIP, শুরুতে PK থাকবে; HTML/লগইন পেজ নামলে এখানে ধরা পড়বে
    if (head.length < 2 || head[0] != 0x50 || head[1] != 0x4B) {
      await file.delete().catchError((_) => file);
      throw Exception(
          'নামানো ফাইলটি APK নয় — লিংকটি পাবলিক ডাউনলোড লিংক হতে হবে (প্রাইভেট GitHub Release-এর লিংক চলবে না)।');
    }
    if (context.mounted) Navigator.pop(context); // progress dialog
    store.logActivity('অ্যাপ আপডেট নামিয়েছেন', 'v${rel.name}');
    final ok = await _channel
        .invokeMethod<bool>('installApk', {'path': file.path})
        .catchError((_) => false);
    if (ok != true && context.mounted) {
      final open = await confirmDlg(context, 'ইনস্টলের অনুমতি লাগবে',
          'এই অ্যাপ থেকে ইনস্টল করার অনুমতি দিন। সেটিংস খুলব?');
      if (open) {
        await _channel.invokeMethod('openInstallSettings').catchError((_) => null);
        if (context.mounted) {
          toast(context, 'অনুমতি দিয়ে ফিরে এসে আবার "আপডেট চেক" করুন।');
        }
      }
    }
  } catch (e) {
    if (context.mounted) {
      Navigator.pop(context);
      toast(context, '$e'.replaceFirst('Exception: ', ''), error: true);
    }
  }
}

// নোট: আপডেট প্রকাশের ফরম শুধু সুপার অ্যাডমিন প্যানেলে (super_admin.dart)।
// সাধারণ ব্যবহারকারী আপডেট এলে শুধু উপরের পপআপটাই পায় — সেটিংসে OTA অপশন নেই।
