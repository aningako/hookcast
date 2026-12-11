import 'dart:convert';

import 'package:http/http.dart' as http;

import '../secrets.dart';

/// Total HookCast downloads (all releases, all platforms), from the server.
/// Null when disabled or offline.
class StatsService {
  static Future<int?>? _memo;

  static bool get enabled => statsUrl.trim().isNotEmpty;

  static Future<int?> downloads() => _memo ??= _get().then((v) {
        if (v == null) _memo = null;
        return v;
      });

  static Future<int?> _get() async {
    if (!enabled) return null;
    try {
      final r = await http
          .get(Uri.parse(statsUrl.trim()))
          .timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return null;
      final n = (json.decode(r.body) as Map)['downloads'];
      return n is int && n > 0 ? n : null;
    } catch (_) {
      return null;
    }
  }
}
