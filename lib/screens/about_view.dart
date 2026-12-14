import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../services/feedback_service.dart';
import '../services/stats_service.dart';
import '../services/update_service.dart';
import '../theme.dart';
import '../util/tv_check.dart';
import '../widgets/feedback_dialog.dart';
import '../widgets/update_dialog.dart';

/// About & Help — what HookCast is, how to use it, credits, and a Ko-fi link
/// for anyone who wants to support the app.
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  static const _kofi = 'https://ko-fi.com/aningako';
  static const _github = 'https://github.com/aningako/hookcast';

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  /// Opens [url]; on a smart TV shows a QR code to scan with a phone instead
  /// (some sites, like Ko-fi, crash the TV's built-in browser engine).
  Future<void> _openOrQr(BuildContext context, String url, String what) async {
    if (!isSmartTv) return _open(url);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(what, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: QrImageView(data: url, size: 240),
            ),
            const SizedBox(height: 12),
            const Text('Scan with your phone camera',
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(url.replaceFirst('https://', ''),
                style: const TextStyle(fontSize: 13, color: HC.slate)),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _checkUpdates(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(
        content: Text('Checking for updates…'),
        duration: Duration(seconds: 2)));
    final info = await UpdateService().check();
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    if (info != null) {
      await showUpdateDialog(context, info);
    } else {
      messenger.showSnackBar(SnackBar(
          content: Text("You're on the latest version (v$appVersion).")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About & Help',
            style: TextStyle(color: HC.sand, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: HC.sand),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Row(
            children: [
              const Icon(Icons.phishing, color: HC.sunrise, size: 30),
              const SizedBox(width: 10),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5),
                  children: [
                    TextSpan(text: 'Hook', style: TextStyle(color: HC.sand)),
                    TextSpan(text: 'Cast', style: TextStyle(color: HC.sunrise)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Know when they bite.  ·  v$appVersion  ·  by $appAuthor',
              style: TextStyle(color: HC.slate, fontSize: 13)),
          const SizedBox(height: 18),

          _card(
            icon: Icons.info_outline,
            title: 'What it is',
            child: const Text(
              'HookCast is a surf & shore fishing forecast for the Subic Bay '
              'Freeport and the Zambales–Bataan coast. It blends solunar '
              'feeding times, swell, wind and barometric pressure into an '
              'hourly bite window, ranks the fish most likely to be on, and '
              'gives you a 7-day outlook, rig tips and knot guides.',
              style: TextStyle(color: HC.sand, fontSize: 13.5, height: 1.5),
            ),
          ),

          _card(
            icon: Icons.menu_book_outlined,
            title: 'How to use it',
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Help('Today',
                    'Live conditions, the hourly bite chart and feeding periods for today.'),
                _Help('Fish',
                    'What’s biting near your spot — tap a fish for where, how, hook, sinker, lures & bait.'),
                _Help('7-Day',
                    'A daily bite rating, best window and top fish for the next week.'),
                if (!kIsWeb)
                  _Help('Log',
                      'Log your catches with a photo — tide, moon and weather are saved automatically. See your stats and personal bests.'),
                _Help('Knots',
                    'FG, Uni, loop, Palomar & clinch — step by step, with a picture for each step.'),
                _Help('Spot picker',
                    'Tap the place name in the top bar to use your GPS location, save your own spots, or switch spots. Pull down to refresh.'),
              ],
            ),
          ),

          // Web only: grab the Android app.
          if (kIsWeb)
            Card(
              color: HC.sunrise.withValues(alpha: 0.10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.android, color: HC.sunrise, size: 18),
                        SizedBox(width: 8),
                        Text('Get it on your phone',
                            style: TextStyle(
                                color: HC.sand,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Running HookCast in a browser? Install the Android app '
                      'for offline access and a native feel.',
                      style: TextStyle(
                          color: HC.sand, fontSize: 13.5, height: 1.45),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _open(apkDownloadUrl),
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('Download the Android app (APK)'),
                    ),
                  ],
                ),
              ),
            ),

          if (UpdateService.supported)
            _card(
              icon: Icons.system_update,
              title: 'Updates',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'You have HookCast v$appVersion. The app checks for a '
                      'new version each time it opens.',
                      style: const TextStyle(
                          color: HC.sand, fontSize: 13.5, height: 1.45)),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _checkUpdates(context),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Check for updates'),
                  ),
                ],
              ),
            ),

          FutureBuilder<int?>(
            future: StatsService.downloads(),
            builder: (context, snap) {
              final n = snap.data;
              if (n == null) return const SizedBox.shrink();
              return Card(
                color: HC.teal.withValues(alpha: 0.14),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.download_done,
                          color: HC.sunrise, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(TextSpan(children: [
                          TextSpan(
                              text: '$n',
                              style: const TextStyle(
                                  color: HC.sunrise,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700)),
                          TextSpan(
                              text: n == 1
                                  ? '  download so far — thanks for fishing with HookCast!'
                                  : '  downloads so far — thanks for fishing with HookCast!',
                              style: const TextStyle(
                                  color: HC.sand, fontSize: 13.5)),
                        ])),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          if (FeedbackService.enabled)
            _card(
              icon: Icons.rate_review_outlined,
              title: 'Feedback',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                      'Tell us what you think — what works, what to add, what to fix. '
                      'Some feedback is featured on the HookCast website.',
                      style: TextStyle(
                          color: HC.sand, fontSize: 13.5, height: 1.45)),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => showFeedbackDialog(context),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Send feedback'),
                  ),
                ],
              ),
            ),

          // Ko-fi donate.
          Card(
            color: HC.sunrise.withValues(alpha: 0.14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.favorite, color: HC.sunrise, size: 18),
                      SizedBox(width: 8),
                      Text('Support HookCast',
                          style: TextStyle(
                              color: HC.sand,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'HookCast is free and made by one angler. If it helps you '
                    'land more fish, you can buy me a coffee — salamat! 🎣',
                    style:
                        TextStyle(color: HC.sand, fontSize: 13.5, height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: HC.sunrise,
                        foregroundColor: HC.deepOcean),
                    onPressed: () =>
                        _openOrQr(context, _kofi, 'Donate on Ko-fi'),
                    icon: const Icon(Icons.coffee, size: 18),
                    label: const Text('Donate on Ko-fi'),
                  ),
                ],
              ),
            ),
          ),

          _card(
            icon: Icons.handshake_outlined,
            title: 'Credits',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• Marine & weather data: Open-Meteo (free, no key)\n'
                  '• Species photos: Wikimedia Commons contributors\n'
                  '• Solunar: Schlyter low-precision sun/moon ephemeris\n'
                  '• iOS version made possible by SKYDEV.SOLUTIONS INC — thank you!',
                  style: TextStyle(color: HC.sand, fontSize: 13, height: 1.6),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () =>
                      _openOrQr(context, _github, 'HookCast on GitHub'),
                  child: const Row(
                    children: [
                      Icon(Icons.code, size: 15, color: HC.teal),
                      SizedBox(width: 6),
                      Text('Source on GitHub',
                          style: TextStyle(
                              color: HC.teal,
                              fontSize: 13,
                              decoration: TextDecoration.underline,
                              decorationColor: HC.teal)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),
          const Text(
            'Forecasts are guidance, not guarantees — always check local '
            'conditions and regulations, and fish safely.',
            style: TextStyle(
                color: HC.slate, fontSize: 11.5, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text('Made by aning · Olongapo, Zambales',
                style: TextStyle(color: HC.slate, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _card(
      {required IconData icon, required String title, required Widget child}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: HC.sunrise, size: 18),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        color: HC.sand,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _Help extends StatelessWidget {
  final String tab;
  final String desc;
  const _Help(this.tab, this.desc);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 68,
            child: Text(tab,
                style: const TextStyle(
                    color: HC.teal,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700)),
          ),
          Expanded(
            child: Text(desc,
                style: const TextStyle(
                    color: HC.sand, fontSize: 12.5, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
