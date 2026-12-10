import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/conditions.dart';
import '../models/spot.dart';
import '../services/bite_score.dart';
import '../services/open_meteo_service.dart';
import '../services/solunar_service.dart';
import '../theme.dart';

class _Forecast {
  final Conditions wx;
  final SolunarDay sol;
  final BiteScore bite;
  _Forecast(this.wx, this.sol, this.bite);
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _api = OpenMeteoService();
  Spot _spot = seedSpots.first;
  late Future<_Forecast> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Forecast> _load() async {
    final wx = await _api.fetch(_spot);
    final now = DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);
    final sol = SolunarService.computeDay(dayStart, _spot.lat, _spot.lon);
    final bite = BiteScore.compute(sol, wx, dayStart, _spot);
    return _Forecast(wx, sol, bite);
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.phishing, color: HC.sunrise, size: 26),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5),
                children: [
                  TextSpan(text: 'Hook', style: TextStyle(color: HC.sand)),
                  TextSpan(text: 'Cast', style: TextStyle(color: HC.sunrise)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: HC.sunrise,
        onRefresh: () async => _reload(),
        child: FutureBuilder<_Forecast>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: HC.sunrise));
            }
            if (snap.hasError) {
              return ListView(children: [
                const SizedBox(height: 120),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      const Icon(Icons.cloud_off, color: HC.slate, size: 40),
                      const SizedBox(height: 12),
                      Text('Could not load forecast.\n${snap.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: HC.slate)),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: _reload, child: const Text('Retry')),
                    ]),
                  ),
                ),
              ]);
            }
            final f = snap.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _spotPicker(),
                const SizedBox(height: 12),
                _currentCard(f),
                const SizedBox(height: 12),
                _biteCard(f),
                const SizedBox(height: 12),
                _windowsCard(f),
                const SizedBox(height: 12),
                _readCard(f),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _spotPicker() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.place_outlined, color: HC.teal),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Spot>(
                  value: _spot,
                  isExpanded: true,
                  dropdownColor: HC.panel,
                  items: [
                    for (final s in seedSpots)
                      DropdownMenuItem(
                        value: s,
                        child: Text('${s.name} · ${s.area}',
                            style: const TextStyle(color: HC.sand)),
                      ),
                  ],
                  onChanged: (s) {
                    if (s != null) {
                      setState(() {
                      _spot = s;
                      _future = _load();
                    });
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currentCard(_Forecast f) {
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
                _stat('${c.windKmh.toStringAsFixed(0)} km/h ${compass(c.windDir)}',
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

  Widget _biteCard(_Forecast f) {
    final scores = f.bite.hourly;
    final now = DateTime.now();
    final nowHour = now.hour;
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
                        color: HC.sand, fontSize: 16, fontWeight: FontWeight.w600)),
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

  Widget _windowsCard(_Forecast f) {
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
                      padding:
                          const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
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
                          style: const TextStyle(color: HC.slate, fontSize: 13)),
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

  Widget _readCard(_Forecast f) {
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
                        color: HC.sand, fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            Text(f.bite.summary,
                style: const TextStyle(
                    color: HC.sand, fontSize: 14, height: 1.45)),
            const SizedBox(height: 10),
            const Text('Preview — rule-based. Tides + AI narrative coming next.',
                style: TextStyle(
                    color: HC.slate, fontSize: 11, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}
