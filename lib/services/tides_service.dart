import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/spot.dart';
import '../models/tides.dart';
import '../secrets.dart';

/// Fetches tide extremes from WorldTides (https://www.worldtides.info).
/// Requires [worldTidesKey] in lib/secrets.dart; returns null when no key is
/// set so the app falls back to the moon-phase tide proxy.
class TidesService {
  static const _base = 'https://www.worldtides.info/api/v3';

  /// Whether a key is configured.
  static bool get enabled => worldTidesKey.trim().isNotEmpty;

  /// Tide extremes for [spot] covering today + the next [days]-1 days (one
  /// API call). Returns null if disabled or on error (caller falls back).
  Future<Tides?> fetch(Spot spot, {int days = 7}) async {
    if (!enabled) return null;
    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final uri = Uri.parse(_base).replace(queryParameters: {
      'extremes': '',
      'date': date,
      'days': days.toString(),
      'lat': spot.lat.toString(),
      'lon': spot.lon.toString(),
      'datum': 'CD', // chart datum → heights are positive above lowest tide
      'key': worldTidesKey.trim(),
    });

    try {
      final r = await http.get(uri);
      if (r.statusCode != 200) return null;
      final j = json.decode(r.body) as Map<String, dynamic>;
      if (j['status'] != 200) return null;
      final raw = (j['extremes'] as List?) ?? const [];
      final extremes = <TideExtreme>[];
      for (final e in raw) {
        final m = e as Map<String, dynamic>;
        final dt = m['dt'];
        final t = dt is num
            ? DateTime.fromMillisecondsSinceEpoch(dt.toInt() * 1000,
                    isUtc: true)
                .toLocal()
            : DateTime.tryParse('${m['date']}')?.toLocal();
        if (t == null) continue;
        final h = (m['height'] as num?)?.toDouble() ?? 0;
        final type = '${m['type']}'.toLowerCase();
        extremes.add(TideExtreme(t, h, type.startsWith('h')));
      }
      extremes.sort((a, b) => a.time.compareTo(b.time));
      if (extremes.length < 2) return null;
      return Tides(extremes);
    } catch (_) {
      return null;
    }
  }
}
