import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import '../models/catch_entry.dart';

class PhotoStore {
  static const bool supported = false;
  static Future<String?> save(XFile picked) async => null;
  static Future<void> delete(String? name) async {}
  static Widget image(String name, {BoxFit fit = BoxFit.cover}) =>
      const SizedBox.shrink();
}

class LogBackup {
  static const bool supported = false;
  static Future<String?> export(List<CatchEntry> all) async => null;
  static Future<List<CatchEntry>?> import() async => null;
}
