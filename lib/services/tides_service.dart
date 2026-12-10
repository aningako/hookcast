import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/spot.dart';
import '../models/tides.dart';
import '../secrets.dart';

/// Fetches tide extremes from WorldTides (https://www.worldtides.info).
///
/// The WorldTides key must never ship inside a distributed artifact (web JS,
/// APK, desktop binary) — anyone could extract it. So by default every platform
/// goes through a server-side proxy that injects the key: the web build uses a
/// same-origin path ([webTideProxy], default `/tides`) and native builds use an
/// absolute URL ([tideProxyUrl]). Only if no proxy is configured does a native
/// build fall back to calling WorldTides directly with [worldTidesKey] (for
/// local dev). Returns null when nothing is available so the app falls back to
/// the moon-phase tide proxy.
class TidesService {
  static const _base = 'https://www.worldtides.info/api/v3';

  /// The proxy endpoint for this platform (same-origin on web, absolute URL on
  /// native), or '' if none configured.
  static String get _proxy =>
      (kIsWeb ? webTideProxy : tideProxyUrl).trim();

  /// Whether tides can be fetched: via the proxy, or (native only) a direct key.
  static bool get enabled =>
      _proxy.isNotEmpty || (!kIsWeb && worldTidesKey.trim().isNotEmpty);

  /// Tide extremes for [spot] covering today + the next [days]-1 days (one
  /// API call). Returns null if disabled or on error (caller falls back).
  Future<Tides?> fetch(Spot spot, {int days = 7}) async {
    if (!enabled) return null;
    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final params = <String, String>{
      'extremes': '',
      'date': date,
      'days': days.toString(),
      'lat': spot.lat.toString(),
      'lon': spot.lon.toString(),
      'datum': 'CD', // chart datum → heights are positive above lowest tide
    };
    // Prefer the key-injecting proxy (no key in the artifact). Only fall back to
    // a direct keyed call on native when no proxy is set.
    final Uri uri;
    if (_proxy.isNotEmpty) {
      uri = Uri.parse(_proxy).replace(queryParameters: params);
    } else {
      uri = Uri.parse(_base)
          .replace(queryParameters: {...params, 'key': worldTidesKey.trim()});
    }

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
