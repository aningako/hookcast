import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/forecast.dart';
import '../models/spot.dart';
import '../models/spot_type.dart';
import '../secrets.dart';

/// The AI-written "HookCast read": a server turns the day's rule-based facts
/// into a short, friendly read (Gemini). Returns null when disabled, offline or
/// the AI is unavailable, so the app keeps showing the rule-based read.
class AiReadService {
  static final _memo = <String, Future<String?>>{};

  static bool get enabled => aiReadUrl.trim().isNotEmpty;

  Future<String?> fetch(Forecast f) {
    if (!enabled || !inCoverage(f.spot.lat, f.spot.lon)) {
      return Future.value(null);
    }
    final d = f.dayStart;
    final date =
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final slot = DateTime.now().hour ~/ 3;
    final key = '${f.spot.key}|${f.spot.lat}|${f.spot.lon}|$date|$slot';
    return _memo[key] ??= _get(f, date).then((v) {
      if (v == null) _memo.remove(key); // let a later rebuild try again
      return v;
    });
  }

  Future<String?> _get(Forecast f, String date) async {
    try {
      final r = await http
          .post(Uri.parse(aiReadUrl.trim()),
              headers: {'Content-Type': 'application/json'},
              body: json.encode({
                'spot': f.spot.kind == SpotKind.gps
                    ? 'a spot ${f.spot.area}'
                    : f.spot.name,
                'date': date,
                'lat': f.spot.lat,
                'lon': f.spot.lon,
                'facts': f.bite.summary,
              }))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return null;
      final read = '${(json.decode(r.body) as Map)['read'] ?? ''}'.trim();
      return read.isEmpty ? null : read;
    } catch (_) {
      return null;
    }
  }
}
