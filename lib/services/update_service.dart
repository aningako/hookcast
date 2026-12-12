import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../app_info.dart';

/// A newer HookCast release found on GitHub.
class UpdateInfo {
  final String version; // e.g. 1.0.2
  final String notes; // release notes (markdown, may be empty)
  final String downloadUrl; // the file for this device, or the release page
  const UpdateInfo(this.version, this.notes, this.downloadUrl);
}

/// Checks GitHub Releases for a newer version of the installed app.
/// Not used on web (the web app is always the latest).
class UpdateService {
  static const _latest =
      'https://api.github.com/repos/aningako/hookcast/releases/latest';

  /// Whether this build can update itself from GitHub releases.
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  /// The newer release, or null when up to date, unsupported or offline.
  Future<UpdateInfo?> check() async {
    if (!supported) return null;
    try {
      final r = await http.get(Uri.parse(_latest), headers: {
        'Accept': 'application/vnd.github+json',
      }).timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return null;
      final j = json.decode(r.body) as Map<String, dynamic>;
      final tag = '${j['tag_name'] ?? ''}'.replaceFirst(RegExp(r'^v'), '');
      if (tag.isEmpty || compareVersions(tag, appVersion) <= 0) return null;
      final assets = (j['assets'] as List?) ?? const [];
      String? pick(bool Function(String name) match) {
        for (final a in assets) {
          final m = a as Map<String, dynamic>;
          if (match('${m['name']}'.toLowerCase())) {
            return '${m['browser_download_url']}';
          }
        }
        return null;
      }

      final file = switch (defaultTargetPlatform) {
        TargetPlatform.android => pick((n) => n.endsWith('.apk')),
        TargetPlatform.windows => pick((n) => n.endsWith('-setup.exe')),
        TargetPlatform.linux =>
          pick((n) => n.endsWith('.deb')) ?? pick((n) => n.endsWith('.tar.gz')),
        _ => null,
      };
      return UpdateInfo(tag, '${j['body'] ?? ''}', file ?? '${j['html_url']}');
    } catch (_) {
      return null;
    }
  }
}

/// Compares dotted versions ("1.0.10" > "1.0.9"). Negative, zero or positive.
int compareVersions(String a, String b) {
  List<int> parts(String v) =>
      v.split(RegExp(r'[.+-]')).map((p) => int.tryParse(p) ?? 0).toList();
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}
