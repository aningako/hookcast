import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/catch_entry.dart';
import 'catch_store.dart';

/// Catch photos, copied into the app's own folder (private to HookCast).
class PhotoStore {
  static const bool supported = true;

  static Future<Directory> _dir() async {
    final d = Directory(
        '${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}catch_photos');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  static String? _dirPath;
  static Future<String> dirPath() async => _dirPath ??= (await _dir()).path;

  /// Copies a picked photo in; returns its file name.
  static Future<String?> save(XFile picked) async {
    try {
      final ext = picked.name.contains('.')
          ? picked.name.substring(picked.name.lastIndexOf('.')).toLowerCase()
          : '.jpg';
      final name = 'catch_${DateTime.now().millisecondsSinceEpoch}$ext';
      await File(picked.path)
          .copy('${await dirPath()}${Platform.pathSeparator}$name');
      return name;
    } catch (_) {
      return null;
    }
  }

  static Future<void> delete(String? name) async {
    if (name == null) return;
    try {
      final f = File('${await dirPath()}${Platform.pathSeparator}$name');
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  static Widget image(String name, {BoxFit fit = BoxFit.cover}) =>
      FutureBuilder<String>(
        future: dirPath(),
        builder: (c, s) => s.hasData
            ? Image.file(File('${s.data}${Platform.pathSeparator}$name'),
                fit: fit, errorBuilder: (c, e, st) => const SizedBox.shrink())
            : const SizedBox.shrink(),
      );
}

/// Backup / restore of the whole log (catches + photos) as one .hookcast file.
class LogBackup {
  static const bool supported = true;

  static bool get _mobile =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Writes the backup. Phones: opens the share sheet (save to Drive, Files,
  /// send to yourself). Desktop: asks where to save. Returns a status message.
  static Future<String?> export(List<CatchEntry> all) async {
    final arc = Archive();
    final data = utf8.encode(json.encode({
      'app': 'hookcast',
      'kind': 'catch-log',
      'version': 1,
      'catches': [for (final c in all) c.toJson()],
    }));
    arc.addFile(ArchiveFile('catches.json', data.length, data));
    final dir = await PhotoStore.dirPath();
    for (final c in all) {
      if (c.photo == null) continue;
      final f = File('$dir${Platform.pathSeparator}${c.photo}');
      if (await f.exists()) {
        final b = await f.readAsBytes();
        arc.addFile(ArchiveFile('photos/${c.photo}', b.length, b));
      }
    }
    final bytes = ZipEncoder().encode(arc);
    final d = DateTime.now();
    final fname =
        'hookcast-catch-log-${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}.hookcast';
    if (_mobile) {
      final tmp = File('${(await getTemporaryDirectory()).path}/$fname');
      await tmp.writeAsBytes(bytes);
      await SharePlus.instance.share(ShareParams(
          files: [XFile(tmp.path)],
          subject: 'HookCast catch log backup',
          text: 'HookCast catch log backup (${all.length} catches)'));
      return null;
    }
    final loc =
        await getSaveLocation(suggestedName: fname, acceptedTypeGroups: [
      const XTypeGroup(label: 'HookCast backup', extensions: ['hookcast'])
    ]);
    if (loc == null) return 'Backup cancelled.';
    await File(loc.path).writeAsBytes(bytes);
    return 'Backup saved: ${loc.path}';
  }

  /// Opens a backup file and merges it into the log (same catches are not
  /// duplicated). Returns the merged log, or null if cancelled / not valid.
  static Future<List<CatchEntry>?> import() async {
    final file = await openFile(acceptedTypeGroups: [
      const XTypeGroup(
          label: 'HookCast backup', extensions: ['hookcast', 'zip'])
    ]);
    if (file == null) return null;
    final arc = ZipDecoder().decodeBytes(await file.readAsBytes());
    final jf = arc.findFile('catches.json');
    if (jf == null) throw const FormatException('Not a HookCast backup');
    final j = json.decode(utf8.decode(jf.content as List<int>)) as Map;
    if (j['app'] != 'hookcast') {
      throw const FormatException('Not a HookCast backup');
    }
    final dir = await PhotoStore.dirPath();
    for (final f in arc.files) {
      if (!f.isFile || !f.name.startsWith('photos/')) continue;
      final name = f.name.substring(7);
      // Only plain file names — never write outside the photo folder.
      if (name.isEmpty ||
          name.contains('/') ||
          name.contains('\\') ||
          name.contains('..')) {
        continue;
      }
      final out = File('$dir${Platform.pathSeparator}$name');
      if (!await out.exists()) await out.writeAsBytes(f.content as List<int>);
    }
    final incoming = [
      for (final c in j['catches'] as List)
        CatchEntry.fromJson(Map<String, dynamic>.from(c as Map))
    ];
    final current = await CatchStore.load();
    final ids = current.map((e) => e.id).toSet();
    final merged = [...current, ...incoming.where((e) => !ids.contains(e.id))]
      ..sort((a, b) => b.time.compareTo(a.time));
    await CatchStore.saveAll(merged);
    return merged;
  }
}
