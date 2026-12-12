import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/conditions.dart';
import '../models/forecast.dart';
import '../services/bite_score.dart';
import '../models/spot_type.dart';
import '../services/ai_read_service.dart';
import '../theme.dart';

class TodayView extends StatelessWidget {
  final Forecast f;
  const TodayView(this.f, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        _dateHeader(),
        const SizedBox(height: 12),
        _currentCard(),
        if (f.tides != null && !f.tides!.isEmpty) ...[
          const SizedBox(height: 12),
          _tideCard(),
        ],
        const SizedBox(height: 12),
        _biteCard(),
        const SizedBox(height: 12),
        _windowsCard(),
        const SizedBox(height: 12),
        _readCard(),
      ],
    );
  }

  Widget _dateHeader() {
    final now = DateTime.now();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('EEEE').format(now),
                style: const TextStyle(
                    color: HC.sand, fontSize: 20, fontWeight: FontWeight.w700)),
            Text(DateFormat('MMMM d, y').format(now),
                style: const TextStyle(color: HC.slate, fontSize: 13)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(DateFormat('h:mm a').format(now),
                style: const TextStyle(
                    color: HC.teal, fontSize: 20, fontWeight: FontWeight.w700)),
            Text('updated ${DateFormat('h:mm a').format(f.loadedAt)}',
                style: const TextStyle(color: HC.slate, fontSize: 11)),
          ],
        ),
      ],
    );
  }

  Widget _currentCard() {
    final c = f.wx.current;
    final nowPt = f.wx.at(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Conditions now',
                style: TextStyle(color: HC.slate, fontSize: 13)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 22,
              runSpacing: 14,
              children: [
                _stat('${c.tempC.toStringAsFixed(0)}°C', 'Air'),
                _stat(
                    '${c.windKmh.toStringAsFixed(0)} km/h ${compass(c.windDir)}',
                    'Wind'),
                _stat('${c.pressure.toStringAsFixed(0)} hPa', 'Pressure'),
                if (nowPt?.waveHeight != null)
                  _stat('${nowPt!.waveHeight!.toStringAsFixed(1)} m', 'Surf'),
                if (nowPt?.sst != null)
                  _stat('${nowPt!.sst!.toStringAsFixed(1)}°C', 'Water'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                color: HC.sand, fontSize: 18, fontWeight: FontWeight.w600)),
        Text(label, style: const TextStyle(color: HC.slate, fontSize: 12)),
      ],
    );
  }

  Widget _tideCard() {
    final tides = f.tides!;
    final tf = DateFormat('h:mm a');
    final now = DateTime.now();
    final nowH = tides.heightAt(now);
    final moving = tides.movementAt(now); // 0 slack … 1 running
    final state = moving >= 0.66
        ? 'running hard'
        : moving >= 0.33
            ? 'moving'
            : 'near slack';
    // Next few highs/lows from today onward.
    final today = DateTime(now.year, now.month, now.day);
    final upcoming = tides.extremes
        .where((e) => e.time.isAfter(now.subtract(const Duration(hours: 1))))
        .where((e) =>
            e.time.isBefore(today.add(const Duration(days: 1, hours: 6))))
        .take(4)
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tide',
                    style: TextStyle(
                        color: HC.sand,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    Icon(
                        moving >= 0.33
                            ? Icons.swap_vert
                            : Icons.pause_circle_outline,
                        color: moving >= 0.33 ? HC.sunrise : HC.slate,
                        size: 16),
                    const SizedBox(width: 5),
                    Text(state,
                        style: TextStyle(
                            color: moving >= 0.33 ? HC.sunrise : HC.slate,
                            fontSize: 13)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 18,
              runSpacing: 12,
              children: [
                if (nowH != null) _stat('${nowH.toStringAsFixed(2)} m', 'Now'),
                for (final e in upcoming)
                  _stat(tf.format(e.time),
                      '${e.high ? 'High' : 'Low'} ${e.height.toStringAsFixed(1)}m'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _biteCard() {
    final scores = f.bite.hourly;
    final nowHour = DateTime.now().hour;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Today's bite window",
                    style: TextStyle(
                        color: HC.sand,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                Text('${BiteScore.quality(scores[f.bite.bestHour])} peak',
                    style: const TextStyle(color: HC.sunrise, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 110,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var h = 0; h < 24; h++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: 8 + scores[h] * 0.92,
                              decoration: BoxDecoration(
                                color: _barColor(scores[h]),
                                borderRadius: BorderRadius.circular(3),
                                border: h == nowHour
                                    ? Border.all(color: HC.sand, width: 1.4)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('12a', style: TextStyle(color: HC.slate, fontSize: 11)),
                Text('6a', style: TextStyle(color: HC.slate, fontSize: 11)),
                Text('12p', style: TextStyle(color: HC.slate, fontSize: 11)),
                Text('6p', style: TextStyle(color: HC.slate, fontSize: 11)),
                Text('12a', style: TextStyle(color: HC.slate, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _barColor(int s) {
    if (s >= 70) return HC.sunrise;
    if (s >= 50) return HC.teal;
    if (s >= 35) return HC.teal.withValues(alpha: 0.55);
    return HC.slate.withValues(alpha: 0.4);
  }

  Widget _windowsCard() {
    final tf = DateFormat('h:mm a');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Feeding periods (solunar)',
                style: TextStyle(
                    color: HC.sand, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            for (final p in f.sol.periods)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.kind == 'Major'
                            ? HC.sunrise.withValues(alpha: 0.18)
                            : HC.teal.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(p.kind,
                          style: TextStyle(
                              color: p.kind == 'Major' ? HC.sunrise : HC.teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(p.label,
                          style:
                              const TextStyle(color: HC.slate, fontSize: 13)),
                    ),
                    Text('${tf.format(p.start)} – ${tf.format(p.end)}',
                        style: const TextStyle(color: HC.sand, fontSize: 13)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _readCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: HC.sunrise, size: 18),
                SizedBox(width: 8),
                Text('HookCast read',
                    style: TextStyle(
                        color: HC.sand,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            FutureBuilder<String?>(
              future: AiReadService().fetch(f),
              builder: (context, snap) {
                final ai = snap.data;
                final waiting = AiReadService.enabled &&
                    snap.connectionState == ConnectionState.waiting;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ai ?? f.bite.summary,
                        style: const TextStyle(
                            color: HC.sand, fontSize: 14, height: 1.45)),
                    const SizedBox(height: 10),
                    Text(
                        waiting
                            ? 'Writing the AI read…'
                            : ai != null
                                ? 'AI read (Gemini) from today\'s live data — always check conditions yourself.'
                                : !inCoverage(f.spot.lat, f.spot.lon)
                                    ? 'Rule-based read. Tides and the AI read cover the Subic–Zambales–Bataan coast only.'
                                    : f.tides != null
                                        ? 'Rule-based read with live tides.'
                                        : 'Rule-based read.',
                        style: const TextStyle(
                            color: HC.slate,
                            fontSize: 11,
                            fontStyle: FontStyle.italic)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
