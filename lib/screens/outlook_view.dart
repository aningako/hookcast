import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/forecast.dart';
import '../models/outlook.dart';
import '../services/species_score.dart';
import '../theme.dart';
import '../widgets/fish_avatar.dart';

/// 7-day fishing outlook for the selected spot: a headline rating per day, the
/// best window, moon phase, and the fish most likely to be on each day.
class OutlookView extends StatelessWidget {
  final Forecast f;
  const OutlookView(this.f, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Text('7-day outlook · ${f.spot.name}',
            style: const TextStyle(
                color: HC.sand, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text(
            'Daily bite rating, best window and top fish. Tap a day for detail.',
            style: TextStyle(color: HC.slate, fontSize: 13)),
        const SizedBox(height: 12),
        for (var i = 0; i < f.outlook.length; i++)
          _dayCard(f.outlook[i], i == 0),
      ],
    );
  }

  Widget _dayCard(DayOutlook d, bool isToday) {
    final dow = isToday ? 'Today' : DateFormat('EEE').format(d.day);
    final date = DateFormat('MMM d').format(d.day);
    final tf = DateFormat('h:mm a');
    final top = d.species.take(3).toList();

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
              _ratingBadge(d.rating, dow, date),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule, color: HC.teal, size: 14),
                        const SizedBox(width: 5),
                        Text('Best ${tf.format(d.bestTime)}',
                            style:
                                const TextStyle(color: HC.sand, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(_moonGlyph(d.sol.illum),
                            style: const TextStyle(fontSize: 13)),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                              '${d.sol.phaseName} · ${(d.sol.illum * 100).round()}%',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: HC.slate, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  for (final r in top)
                    Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: FishAvatar(r.species.local, size: 26),
                    ),
                ],
              ),
            ],
          ),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          children: [
            const Divider(color: HC.line, height: 1),
            const SizedBox(height: 10),
            const Text('Top fish this day',
                style: TextStyle(
                    color: HC.slate,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            for (final r in d.species.take(4)) _fishRow(r),
            const SizedBox(height: 6),
            Text(
                'Peak "${d.quality}" · sunrise ${_fmt(d.sol.sunrise)} · sunset ${_fmt(d.sol.sunset)}',
                style: const TextStyle(color: HC.slate, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _fishRow(RankedSpecies r) {
    final color = r.score >= 70
        ? HC.sunrise
        : r.score >= 55
            ? HC.teal
            : HC.slate;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          FishAvatar(r.species.local, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.species.local,
                    style: const TextStyle(
                        color: HC.sand,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                Text(r.species.english,
                    style: const TextStyle(color: HC.slate, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${r.score}  ${SpeciesScore.label(r.score)}',
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _ratingBadge(int rating, String dow, String date) {
    final color = rating >= 70
        ? HC.sunrise
        : rating >= 55
            ? HC.teal
            : rating >= 40
                ? HC.teal.withValues(alpha: 0.6)
                : HC.slate;
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(dow,
              style: const TextStyle(
                  color: HC.sand, fontSize: 12, fontWeight: FontWeight.w600)),
          Text(date, style: const TextStyle(color: HC.slate, fontSize: 10)),
          const SizedBox(height: 4),
          Text('$rating',
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  String _moonGlyph(double illum) {
    if (illum < 0.06) return '🌑';
    if (illum < 0.44) return '🌒';
    if (illum < 0.56) return '🌓';
    if (illum < 0.94) return '🌔';
    return '🌕';
  }

  String _fmt(DateTime? t) => t == null ? '—' : DateFormat('h:mm a').format(t);
}
