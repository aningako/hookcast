import 'package:flutter/foundation.dart';

/// App version shown in the welcome dialog + About screen. Keep in step with
/// the `version:` line in pubspec.yaml.
const String appVersion = '1.0.3';

/// Credit shown around the app.
const String appAuthor = 'aning';

/// Where the web build points people to grab the Android app. Served alongside
/// the web app.
const String apkDownloadUrl = '/hookcast.apk';

/// True on a phone/tablet (Android or iOS), false on web and desktop. Safe to
/// call on web (uses [defaultTargetPlatform], not dart:io).
bool get isMobilePlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);
