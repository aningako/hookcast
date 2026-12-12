import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/catch_entry.dart';
import '../models/forecast.dart';
import '../models/species.dart';
import '../services/catch_store.dart';
import '../services/photo_store.dart';
import '../theme.dart';
import '../widgets/fish_avatar.dart';
import 'catch_form.dart';

/// The catch log: your stats, then every catch (newest first).
class LogView extends StatefulWidget {
  const LogView(this.f, {super.key});
  final Forecast f;
  @override
  State<LogView> createState() => _LogViewState();
}

class _LogViewState extends State<LogView> {
  List<CatchEntry>? _all;

  @override
  void initState() {
    super.initState();
    CatchStore.load().then((v) {
      if (mounted) setState(() => _all = v);
    });
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _add() async {
    final e = await Navigator.of(context).push<CatchEntry>(MaterialPageRoute(
        fullscreenDialog: true, builder: (_) => CatchForm(widget.f)));
    if (e == null) return;
    final all = await CatchStore.load();
    if (!mounted) return;
    setState(() => _all = all);
    _toast('Nice catch! ${e.species} logged 🎣');
  }

  Future<void> _open(CatchEntry c) async {
    final deleted = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => CatchDetail(c)));
    if (deleted != true) return;
    await PhotoStore.delete(c.photo);
    final all = await CatchStore.remove(c);
    if (mounted) setState(() => _all = all);
  }

  Future<void> _backup() async {
    final all = _all ?? [];
    if (all.isEmpty) return _toast('Nothing to back up yet.');
    try {
      final msg = await LogBackup.export(all);
      if (msg != null && mounted) _toast(msg);
    } catch (e) {
      if (mounted) _toast('Backup failed: $e');
    }
  }

  Future<void> _restore() async {
    try {
      final before = _all?.length ?? 0;
      final merged = await LogBackup.import();
      if (merged == null || !mounted) return;
      setState(() => _all = merged);
      _toast('Restored ${merged.length - before} catches.');
    } catch (_) {
      if (mounted) _toast('That file is not a HookCast catch log backup.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all == null) {
      return const Center(child: CircularProgressIndicator(color: HC.sunrise));
    }
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Catch log',
                      style: TextStyle(
                          color: HC.sand,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                ),
                if (LogBackup.supported)
                  PopupMenuButton<String>(
                    tooltip: 'Backup',
                    icon: const Icon(Icons.more_vert, color: HC.slate),
                    color: HC.panel,
                    onSelected: (v) => v == 'b' ? _backup() : _restore(),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                          value: 'b',
                          child: ListTile(
                              leading: Icon(Icons.backup_outlined),
                              title: Text('Back up log'),
                              subtitle:
                                  Text('Save catches + photos to a file'))),
                      PopupMenuItem(
                          value: 'r',
                          child: ListTile(
                              leading: Icon(Icons.restore),
                              title: Text('Restore from backup'),
                              subtitle:
                                  Text('Add catches from a backup file'))),
                    ],
                  ),
              ],
            ),
            const Text(
                'Your catches stay only on this device. Use Back up to keep them safe.',
                style: TextStyle(color: HC.slate, fontSize: 12)),
            const SizedBox(height: 14),
            if (all.isEmpty)
              _empty()
            else ...[
              _Stats(all),
              const SizedBox(height: 16),
              for (final c in all) _tile(c),
            ],
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: _add,
            backgroundColor: HC.sunrise,
            foregroundColor: HC.deepOcean,
            icon: const Icon(Icons.add),
            label: const Text('Log a catch'),
          ),
        ),
      ],
    );
  }

  Widget _empty() => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: const [
            Text('🎣', style: TextStyle(fontSize: 40)),
            SizedBox(height: 10),
            Text('No catches yet',
                style: TextStyle(
                    color: HC.sand, fontSize: 16, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Text(
                'Tap "Log a catch" after you land one. HookCast saves the tide, moon, '
                'weather and bite score automatically, so over time you learn what works for you.',
                textAlign: TextAlign.center,
                style: TextStyle(color: HC.slate, height: 1.4)),
          ]),
        ),
      );

  Widget _tile(CatchEntry c) {
    final sp = speciesNamed(c.species);
    return Card(
      child: ListTile(
        onTap: () => _open(c),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 52,
            height: 52,
            child: c.photo != null && PhotoStore.supported
                ? PhotoStore.image(c.photo!)
                : FishAvatar(c.species, size: 52, imageUrl: sp?.imageUrl ?? ''),
          ),
        ),
        title: Text(c.species,
            style:
                const TextStyle(color: HC.sand, fontWeight: FontWeight.w600)),
        subtitle: Text(
            [
              if (c.sizeLabel.isNotEmpty) c.sizeLabel,
              DateFormat('MMM d, h:mm a').format(c.time),
              c.spot,
            ].join('  ·  '),
            style: const TextStyle(color: HC.slate, fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: HC.slate),
      ),
    );
  }
}

Species? speciesNamed(String name) {
  for (final s in zambalesSpecies) {
    if (s.local == name) return s;
  }
  return null;
}

/// Stats learned from your own catches.
class _Stats extends StatelessWidget {
  const _Stats(this.all);
  final List<CatchEntry> all;

  static String? _top(Iterable<String> xs) {
    final m = <String, int>{};
    for (final x in xs) {
      if (x.trim().isEmpty) continue;
      final k = x.trim();
      m[k] = (m[k] ?? 0) + 1;
    }
    if (m.isEmpty) return null;
    final e = m.entries.reduce((a, b) => b.value > a.value ? b : a);
    return '${e.key} (${e.value})';
  }

  static String _timeOfDay(DateTime t) {
    final h = t.hour;
    if (h >= 4 && h < 8) return 'Dawn';
    if (h >= 8 && h < 11) return 'Morning';
    if (h >= 11 && h < 14) return 'Midday';
    if (h >= 14 && h < 17) return 'Afternoon';
    if (h >= 17 && h < 20) return 'Dusk';
    return 'Night';
  }

  @override
  Widget build(BuildContext context) {
    // Personal best per species: longest, else heaviest.
    final pb = <String, CatchEntry>{};
    for (final c in all) {
      if (c.lengthCm == null && c.weightKg == null) continue;
      final cur = pb[c.species];
      double score(CatchEntry e) =>
          (e.lengthCm ?? 0) * 1000 + (e.weightKg ?? 0);
      if (cur == null || score(c) > score(cur)) pb[c.species] = c;
    }
    final rows = <(String, String)>[
      ('Catches', '${all.length}'),
      if (_top(all.map((c) => c.bait)) case final b?) ('Best bait', b),
      if (_top(all.map((c) => c.spot)) case final s?) ('Best spot', s),
      if (_top(all.map((c) => _timeOfDay(c.time))) case final t?)
        ('Best time', t),
      if (_top(all.map((c) => c.conditions?.tide ?? '')) case final t?)
        ('Best tide', t),
      if (_top(all.map((c) {
        final k = c.conditions?.solunar?.split(' · ').first;
        return k == null ? '' : '$k period';
      }))
          case final s?)
        ('Solunar', s),
    ];
    return Card(
      color: HC.teal.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              Icon(Icons.insights, color: HC.sunrise, size: 18),
              SizedBox(width: 8),
              Text('Your stats',
                  style: TextStyle(
                      color: HC.sand,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 10),
            for (final (k, v) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  SizedBox(
                      width: 92,
                      child: Text(k,
                          style:
                              const TextStyle(color: HC.slate, fontSize: 13))),
                  Expanded(
                      child: Text(v,
                          style:
                              const TextStyle(color: HC.sand, fontSize: 13))),
                ]),
              ),
            if (pb.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('🏆 Personal bests',
                  style:
                      TextStyle(color: HC.sand, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              for (final e in pb.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                      '${e.key}: ${e.value.sizeLabel}  ·  ${DateFormat('MMM d, y').format(e.value.time)}',
                      style: const TextStyle(color: HC.sand, fontSize: 13)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One catch, with its photo and the conditions when it was caught.
/// Pops true when the angler deletes it.
class CatchDetail extends StatelessWidget {
  const CatchDetail(this.c, {super.key});
  final CatchEntry c;

  @override
  Widget build(BuildContext context) {
    final k = c.conditions;
    String n1(double v) => v.toStringAsFixed(1);
    final rows = <(IconData, String, String)>[
      (Icons.place_outlined, 'Spot', c.spot),
      (
        Icons.schedule,
        'When',
        DateFormat('EEE, MMM d, y · h:mm a').format(c.time)
      ),
      if (c.sizeLabel.isNotEmpty) (Icons.straighten, 'Size', c.sizeLabel),
      if (c.bait.isNotEmpty) (Icons.phishing, 'Bait / lure', c.bait),
      if (k != null) ...[
        if (k.biteScore != null)
          (Icons.bar_chart, 'Bite score', '${k.biteScore} / 100'),
        if (k.tide != null)
          (
            Icons.waves,
            'Tide',
            '${k.tide}${k.tideHeight != null ? ' · ${n1(k.tideHeight!)} m' : ''}'
          ),
        (
          Icons.nightlight_round,
          'Moon',
          '${k.moonPhase} · ${k.moonLitPct}% lit'
        ),
        if (k.solunar != null) (Icons.auto_awesome, 'Solunar', k.solunar!),
        if (k.pressure != null)
          (Icons.speed, 'Pressure', '${k.pressure!.round()} hPa'),
        if (k.windKmh != null)
          (Icons.air, 'Wind', '${k.windKmh!.round()} km/h ${k.windDir ?? ''}'),
        if (k.waveHeight != null)
          (Icons.surfing, 'Surf', '${n1(k.waveHeight!)} m'),
        if (k.waterTemp != null)
          (Icons.thermostat, 'Water', '${n1(k.waterTemp!)} °C'),
      ],
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(c.species),
        actions: [
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete this catch?'),
                  content: const Text('It will be removed from your log.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Delete')),
                  ],
                ),
              );
              if (ok == true && context.mounted)
                Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (c.photo != null && PhotoStore.supported)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                  aspectRatio: 4 / 3, child: PhotoStore.image(c.photo!)),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                for (final (icon, label, value) in rows)
                  ListTile(
                    dense: true,
                    leading: Icon(icon, color: HC.teal, size: 20),
                    title: Text(label,
                        style: const TextStyle(color: HC.slate, fontSize: 12)),
                    subtitle: Text(value,
                        style: const TextStyle(color: HC.sand, fontSize: 14)),
                  ),
              ]),
            ),
          ),
          if (k == null)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                  'No conditions saved — this catch was logged for another day.',
                  style: TextStyle(color: HC.slate, fontSize: 12)),
            ),
          if (c.notes.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(c.notes,
                    style: const TextStyle(color: HC.sand, height: 1.4)),
              ),
            ),
        ],
      ),
    );
  }
}
