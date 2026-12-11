import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../app_info.dart';
import '../secrets.dart';

/// Sends feedback to the HookCast server. It is kept private until the
/// developer approves it; approved feedback appears on the HookCast website.
class FeedbackService {
  static bool get enabled => feedbackUrl.trim().isNotEmpty;

  static String get _platform {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.macOS => 'macos',
      _ => 'other',
    };
  }

  /// Returns null on success, or a short message to show the user.
  static Future<String?> send(
      {required String name,
      required String message,
      required int rating}) async {
    try {
      final r = await http
          .post(Uri.parse(feedbackUrl.trim()),
              headers: {'Content-Type': 'application/json'},
              body: json.encode({
                'name': name.trim(),
                'message': message.trim(),
                'rating': rating,
                'platform': _platform,
                'version': appVersion,
              }))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode == 200) return null;
      if (r.statusCode == 429)
        return 'Too many messages — try again in an hour.';
      return 'Could not send right now. Please try again later.';
    } catch (_) {
      return 'No connection. Please try again later.';
    }
  }
}
