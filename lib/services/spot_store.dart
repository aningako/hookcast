import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/spot.dart';
import '../models/spot_type.dart';

/// The angler's saved spots and last-used spot. Stored only on this device.
class SpotStore {
  static const _kSaved = 'saved_spots_v1';
  static const _kLast = 'last_spot_v1';

  static Spot fromJson(Map<String, dynamic> j) {
    final t = SpotType.byName(j['type'] as String?);
    return Spot(
      '${j['name']}',
      t.label,
      (j['lat'] as num).toDouble(),
      (j['lon'] as num).toDouble(),
      habitat: t.habitat,
      tips: t.tips,
      kind: SpotKind.saved,
      type: t.name,
    );
  }

  static Map<String, dynamic> toJson(Spot s) =>
      {'name': s.name, 'type': s.type, 'lat': s.lat, 'lon': s.lon};

  static Future<List<Spot>> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_kSaved);
      if (raw == null) return [];
      return [
        for (final j in json.decode(raw) as List)
          fromJson(Map<String, dynamic>.from(j as Map))
      ];
    } catch (_) {
      return [];
    }
  }

  static Future<void> _write(List<Spot> spots) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kSaved, json.encode([for (final s in spots) toJson(s)]));
  }

  /// Adds [s], replacing a saved spot with the same name.
  static Future<List<Spot>> add(Spot s) async {
    final list = (await load()).where((e) => e.name != s.name).toList()..add(s);
    await _write(list);
    return list;
  }

  static Future<List<Spot>> remove(Spot s) async {
    final list = (await load()).where((e) => e.name != s.name).toList();
    await _write(list);
    return list;
  }

  /// Remembers the last chosen spot (built-in or saved; GPS is re-read).
  static Future<void> setLast(Spot s) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kLast, s.key);
    } catch (_) {}
  }

  static Future<String?> last() async {
    try {
      return (await SharedPreferences.getInstance()).getString(_kLast);
    } catch (_) {
      return null;
    }
  }

  /// Makes a saved spot from a position, a name and a water type.
  static Spot make(String name, SpotType t, double lat, double lon) =>
      fromJson({'name': name, 'type': t.name, 'lat': lat, 'lon': lon});

  static bool covered(Spot s) => inCoverage(s.lat, s.lon);
}
