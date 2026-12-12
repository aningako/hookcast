import 'package:flutter/material.dart';

import '../models/knots.dart';
import '../theme.dart';
import '../widgets/knot_diagram.dart';

/// Knot guide: the essential shore / lure knots with step-by-step tying.
class KnotsView extends StatelessWidget {
  const KnotsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        const Text('Knot guide',
            style: TextStyle(
                color: HC.sand, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text(
            'The knots worth knowing for shore and lure fishing. Tap to tie.',
            style: TextStyle(color: HC.slate, fontSize: 13)),
        const SizedBox(height: 12),
        for (final k in fishingKnots) _knotTile(k),
        const SizedBox(height: 14),
        _tipsCard(),
      ],
    );
  }

  Widget _knotTile(Knot k) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent, useMaterial3: true),
        child: ExpansionTile(
          iconColor: HC.slate,
          collapsedIconColor: HC.slate,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k.name,
                  style: const TextStyle(
                      color: HC.sand,
                      fontSize: 15,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(k.use, style: const TextStyle(color: HC.teal, fontSize: 12)),
            ],
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HC.sunrise.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(k.best,
                  style: const TextStyle(
                      color: HC.sand, fontSize: 12.5, height: 1.35)),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < k.steps.length; i++)
              _step(k, i + 1, k.steps[i]),
          ],
        ),
      ),
    );
  }

  Widget _step(Knot k, int n, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: HC.teal.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text('$n',
                    style: const TextStyle(
                        color: HC.teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text,
                    style: const TextStyle(
                        color: HC.sand, fontSize: 13.5, height: 1.4)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: KnotDiagram(kind: k.kind, step: n, height: 92),
          ),
        ],
      ),
    );
  }

  Widget _tipsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tips_and_updates_outlined,
                    color: HC.sunrise, size: 18),
                SizedBox(width: 8),
                Text('Which knot when',
                    style: TextStyle(
                        color: HC.sand,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            for (final t in knotTips)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  ',
                        style: TextStyle(color: HC.sunrise, fontSize: 14)),
                    Expanded(
                      child: Text(t,
                          style: const TextStyle(
                              color: HC.sand, fontSize: 13, height: 1.4)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
