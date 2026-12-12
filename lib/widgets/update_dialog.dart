import 'package:flutter/material.dart';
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
            onPressed: () {
              Navigator.of(ctx).pop();
              launchUrl(Uri.parse(info.downloadUrl),
                  mode: LaunchMode.externalApplication);
            },
            icon: const Icon(Icons.download),
            label: const Text('Update now'),
          ),
        ],
      );
    },
  );
}
