import 'package:flutter/material.dart';

import '../services/feedback_service.dart';
import '../theme.dart';

/// Feedback form: name (optional), 1–5 star rating and a message.
Future<void> showFeedbackDialog(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const _FeedbackDialog(),
    );

class _FeedbackDialog extends StatefulWidget {
  const _FeedbackDialog();
  @override
  State<_FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<_FeedbackDialog> {
  final _name = TextEditingController();
  final _msg = TextEditingController();
  int _rating = 5;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _msg.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_msg.text.trim().length < 3) {
      setState(() => _error = 'Please write a short message.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final err = await FeedbackService.send(
        name: _name.text, message: _msg.text, rating: _rating);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _sending = false;
        _error = err;
      });
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Salamat! Your feedback was sent. Tight lines!')));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Send feedback'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i star${i > 1 ? 's' : ''}',
                    onPressed:
                        _sending ? null : () => setState(() => _rating = i),
                    icon: Icon(i <= _rating ? Icons.star : Icons.star_border,
                        color: HC.sunrise),
                  ),
              ],
            ),
            TextField(
              controller: _name,
              maxLength: 40,
              enabled: !_sending,
              decoration: const InputDecoration(
                  labelText: 'Your name (optional)',
                  hintText: 'Shown on the website'),
            ),
            TextField(
              controller: _msg,
              maxLength: 600,
              maxLines: 5,
              minLines: 3,
              enabled: !_sending,
              decoration: const InputDecoration(
                  labelText: 'Your feedback',
                  hintText: 'What do you like? What should we add or fix?',
                  alignLabelWithHint: true),
            ),
            const Text(
                'Feedback may be shown on the HookCast website after review. '
                "Don't include phone numbers or private info.",
                style:
                    TextStyle(color: HC.slate, fontSize: 11.5, height: 1.35)),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style: const TextStyle(color: HC.sunrise, fontSize: 13)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: _sending ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: _sending ? null : _send,
            child: _sending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Send')),
      ],
    );
  }
}
