import 'dart:ui' show AppExitType;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../services/update_service.dart';

/// "Update available" dialog: Update now (downloads the new version for this
/// device) or Later.
Future<void> showUpdateDialog(BuildContext context, UpdateInfo info) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      final notes = info.notes.trim();
      return AlertDialog(
        icon: const Icon(Icons.system_update, size: 36),
        title: const Text('Update available'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    'HookCast v${info.version} is out. You have v$appVersion.'),
                const SizedBox(height: 8),
                const Text('Do you want to update now?'),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text("What's new",
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: cs.primary)),
                  const SizedBox(height: 4),
                  Text(notes,
                      style:
                          TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Later'),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await launchUrl(Uri.parse(info.downloadUrl),
                  mode: LaunchMode.externalApplication);
              if (context.mounted) await _showInstallSteps(context, info);
            },
            icon: const Icon(Icons.download),
            label: const Text('Update now'),
          ),
        ],
      );
    },
  );
}

/// Install steps for this device, then closes HookCast so the new version can
/// replace it (on Windows the installer can't replace a running app).
Future<void> _showInstallSteps(BuildContext context, UpdateInfo info) {
  final file = Uri.parse(info.downloadUrl).pathSegments.last;
  final steps = switch (defaultTargetPlatform) {
    TargetPlatform.android => [
        'When the download finishes, open $file (from the notification or your Downloads).',
        'Tap Update (or Install). No need to uninstall — your saved spots stay.',
        'Only if Android says "App not installed": uninstall the old HookCast first, then open the file again. (Uninstalling removes your saved spots.)',
      ],
    TargetPlatform.windows => [
        'When the download finishes, open $file from your Downloads.',
        'Click through the installer — it replaces the old version. No need to uninstall.',
        'Open HookCast again from the Start menu.',
      ],
    _ => [
        'When the download finishes, open $file — or run: sudo apt install ./$file',
        'It upgrades the old version. No need to uninstall.',
        'Open HookCast again from your app menu.',
      ],
  };
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.install_desktop, size: 36),
      title: Text('Install HookCast v${info.version}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your download has started in the browser.'),
            const SizedBox(height: 12),
            for (var i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${i + 1}.  ',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Expanded(child: Text(steps[i])),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            const Text('HookCast will close now so the update can install.',
                style: TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Not now'),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.of(ctx).pop();
            _closeApp();
          },
          icon: const Icon(Icons.exit_to_app),
          label: const Text('Close HookCast & install'),
        ),
      ],
    ),
  );
}

void _closeApp() {
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    SystemNavigator.pop();
  } else {
    ServicesBinding.instance.exitApplication(AppExitType.required);
  }
}
