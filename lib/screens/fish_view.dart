import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/spot.dart';
import '../models/forecast.dart';
import '../services/species_score.dart';
import '../theme.dart';
import '../widgets/fish_avatar.dart';

class FishView extends StatelessWidget {
  final Forecast f;
  const FishView(this.f, {super.key});

  bool get _isAmihan => f.dayStart.month == 12 || f.dayStart.month <= 2;

  @override
  Widget build(BuildContext context) {
    final ranked =
        SpeciesScore.rank(f.sol, f.wx, f.dayStart, f.spot, tides: f.tides);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Text(
            f.spot.kind == SpotKind.gps
                ? "What's biting near you"
                : "What's biting near ${f.spot.name}",
            style: const TextStyle(
                color: HC.sand, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text(
            'Ranked for today’s conditions. Tap a fish for tackle & bait.',
            style: TextStyle(color: HC.slate, fontSize: 13)),
        const SizedBox(height: 12),
        for (final r in ranked) _speciesTile(r),
        const SizedBox(height: 14),
        _tipsCard(),
      ],
    );
  }

  Widget _speciesTile(RankedSpecies r) {
    final s = r.species;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent, useMaterial3: true),
        child: ExpansionTile(
          iconColor: HC.slate,
          collapsedIconColor: HC.slate,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          title: Row(
            children: [
              FishAvatar(s.local, size: 44, imageUrl: s.imageUrl),
              const SizedBox(width: 10),
              _scoreChip(r.score),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.local,
                        style: const TextStyle(
                            color: HC.sand,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    Text(s.english,
                        style: const TextStyle(color: HC.slate, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          children: [
            _line(Icons.place_outlined, 'Where', s.habitat),
            _line(Icons.sports_handball_outlined, 'How', s.method),
            _line(Icons.schedule, 'Best', s.bestWindow),
            _line(Icons.phishing, 'Hook', s.hook),
            _line(Icons.scale_outlined, 'Sinker', s.sinker),
            const SizedBox(height: 8),
            if (s.lures.isNotEmpty) _chips('Lures', s.lures, HC.sunrise),
            _chips('Bait', s.baits, HC.teal),
            if (s.wikiUrl.isNotEmpty) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: () => launchUrl(Uri.parse(s.wikiUrl),
                    mode: LaunchMode.externalApplication),
                child: const Row(
                  children: [
                    Icon(Icons.open_in_new, size: 14, color: HC.teal),
                    SizedBox(width: 6),
                    Text('Photo & species info (Wikipedia)',
                        style: TextStyle(
                            color: HC.teal,
                            fontSize: 12,
                            decoration: TextDecoration.underline,
                            decorationColor: HC.teal)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _scoreChip(int score) {
    final color = score >= 70
        ? HC.sunrise
        : score >= 55
            ? HC.teal
            : HC.slate;
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text('$score',
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.w700)),
          Text(SpeciesScore.label(score),
              style: TextStyle(color: color, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: HC.slate),
          const SizedBox(width: 8),
          SizedBox(
            width: 48,
            child: Text(label,
                style: const TextStyle(color: HC.slate, fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: HC.sand, fontSize: 13, height: 1.35)),
          ),
        ],
      ),
    );
  }

  Widget _chips(String label, List<String> items, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 50,
            child: Text(label,
                style: const TextStyle(color: HC.slate, fontSize: 12)),
          ),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final it in items)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child:
                        Text(it, style: TextStyle(color: color, fontSize: 12)),
                  ),
              ],
            ),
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
            Row(
              children: [
                const Icon(Icons.tips_and_updates_outlined,
                    color: HC.sunrise, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Tips for ${f.spot.name}',
                      style: const TextStyle(
                          color: HC.sand,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Spot-specific tips first…
            for (final t in f.spot.tips) _tip(t),
            // …then the general ones that apply up and down this coast.
            if (_isAmihan)
              _tip(
                  'It’s amihan season (Dec–Feb): NE wind, cooler, clearer water — prime for talakitok and tangigue off the points.'),
            _tip(
                'Fish the moving tide — the hour each side of high and low usually beats dead slack water.'),
            _tip(
                'Match the solunar window on the Today tab with dawn or dusk for the strongest bite.'),
          ],
        ),
      ),
    );
  }

  Widget _tip(String t) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: HC.sunrise, fontSize: 14)),
          Expanded(
            child: Text(t,
                style:
                    const TextStyle(color: HC.sand, fontSize: 13, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
