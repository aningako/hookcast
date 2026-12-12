import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/catch_entry.dart';

/// The catch log, kept only on this device (newest first).
class CatchStore {
  static const _key = 'catch_log_v1';

  static Future<List<CatchEntry>> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return [];
      final list = [
        for (final j in json.decode(raw) as List)
          CatchEntry.fromJson(Map<String, dynamic>.from(j as Map))
      ]..sort((a, b) => b.time.compareTo(a.time));
      return list;
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAll(List<CatchEntry> all) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, json.encode([for (final c in all) c.toJson()]));
  }

  static Future<List<CatchEntry>> add(CatchEntry c) async {
    final all = (await load()).where((e) => e.id != c.id).toList()..add(c);
    all.sort((a, b) => b.time.compareTo(a.time));
    await saveAll(all);
    return all;
  }

  static Future<List<CatchEntry>> remove(CatchEntry c) async {
    final all = (await load()).where((e) => e.id != c.id).toList();
    await saveAll(all);
    return all;
  }

  static String newId() =>
      '${DateTime.now().millisecondsSinceEpoch}-${DateTime.now().microsecond}';
}
