import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/conditions.dart';
import '../models/forecast.dart';
import '../models/spot.dart';
import '../models/tides.dart';
import '../services/bite_score.dart';
import '../services/open_meteo_service.dart';
import '../services/outlook_service.dart';
import '../services/solunar_service.dart';
import '../services/tides_service.dart';
import '../services/update_service.dart';
import '../widgets/update_dialog.dart';
import '../theme.dart';
import 'about_view.dart';
import 'fish_view.dart';
import 'knots_view.dart';
import 'outlook_view.dart';
import 'today_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _api = OpenMeteoService();
  final _tideApi = TidesService();
  Spot _spot = seedSpots.first;
  int _tab = 0;
  late Future<Forecast> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (isMobilePlatform) await _showWelcome();
      await _checkForUpdate();
    });
  }

  /// Quietly asks GitHub for a newer release; if there is one, asks the user
  /// whether to update now or later.
  Future<void> _checkForUpdate() async {
    final info = await UpdateService().check();
    if (info == null || !mounted) return;
    await showUpdateDialog(context, info);
  }

  Future<void> _showWelcome() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          icon: const Text('🎣', style: TextStyle(fontSize: 40)),
          title: const Text('Welcome to HookCast'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Salamat for installing, bro! Watch the bite windows, '
                'match the spot, and tight lines out there.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Made by $appAuthor  ·  v$appVersion',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop(),
              icon: const Icon(Icons.phishing),
              label: const Text('Fish on!'),
            ),
          ],
        );
      },
    );
  }

  Future<Forecast> _load() async {
    final spot = _spot;
    final results = await Future.wait([
      _api.fetch(spot),
      _tideApi.fetch(spot),
    ]);
    final wx = results[0] as Conditions;
    final tides = results[1] as Tides?;
    final now = DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);
    final sol = SolunarService.computeDay(dayStart, spot.lat, spot.lon);
    final bite = BiteScore.compute(sol, wx, dayStart, spot, tides: tides);
    final outlook = OutlookService.build(wx, spot, tides: tides);
    return Forecast(
      wx: wx,
      sol: sol,
      bite: bite,
      spot: spot,
      dayStart: dayStart,
      loadedAt: DateTime.now(),
      outlook: outlook,
      tides: tides,
    );
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(Icons.phishing, color: HC.sunrise, size: 24),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                    fontSize: 21,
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
        actions: [
          _spotMenu(),
          IconButton(
            icon: const Icon(Icons.favorite_outline, color: HC.sand),
            tooltip: 'About & support',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AboutView()),
            ),
          ),
        ],
      ),
      body: FutureBuilder<Forecast>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: HC.sunrise));
          }
          if (snap.hasError) {
            return _error('${snap.error}');
          }
          final f = snap.data!;
          return RefreshIndicator(
            color: HC.sunrise,
            onRefresh: () async => _reload(),
            child: IndexedStack(
              index: _tab,
              children: [
                TodayView(f),
                FishView(f),
                OutlookView(f),
                const KnotsView(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: HC.panel,
        indicatorColor: HC.sunrise.withValues(alpha: 0.22),
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.waves_outlined, color: HC.slate),
              selectedIcon: Icon(Icons.waves, color: HC.sunrise),
              label: 'Today'),
          NavigationDestination(
              icon: Icon(Icons.set_meal_outlined, color: HC.slate),
              selectedIcon: Icon(Icons.set_meal, color: HC.sunrise),
              label: 'Fish'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined, color: HC.slate),
              selectedIcon: Icon(Icons.calendar_month, color: HC.sunrise),
              label: '7-Day'),
          NavigationDestination(
              icon: Icon(Icons.anchor_outlined, color: HC.slate),
              selectedIcon: Icon(Icons.anchor, color: HC.sunrise),
              label: 'Knots'),
        ],
      ),
    );
  }

  Widget _spotMenu() {
    return PopupMenuButton<Spot>(
      color: HC.panel,
      onSelected: (s) => setState(() {
        _spot = s;
        _future = _load();
      }),
      itemBuilder: (_) => [
        for (final s in seedSpots)
          PopupMenuItem(
            value: s,
            child: Text('${s.name} · ${s.area}',
                style: TextStyle(
                    color: s == _spot ? HC.sunrise : HC.sand, fontSize: 13)),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const Icon(Icons.place, color: HC.teal, size: 18),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Text(_spot.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: HC.sand, fontSize: 13)),
            ),
            const Icon(Icons.arrow_drop_down, color: HC.slate),
          ],
        ),
      ),
    );
  }

  Widget _error(String msg) {
    return ListView(children: [
      const SizedBox(height: 120),
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Icon(Icons.cloud_off, color: HC.slate, size: 40),
            const SizedBox(height: 12),
            Text('Could not load forecast.\n$msg',
                textAlign: TextAlign.center,
                style: const TextStyle(color: HC.slate)),
            const SizedBox(height: 16),
            FilledButton(onPressed: _reload, child: const Text('Retry')),
          ]),
        ),
      ),
    ]);
  }
}
