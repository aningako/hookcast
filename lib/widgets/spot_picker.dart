import 'package:flutter/material.dart';

import '../models/spot.dart';
import '../models/spot_type.dart';
import '../services/location_service.dart';
import '../theme.dart';

/// What the angler picked in the spot sheet.
sealed class SpotChoice {}

class PickSpot extends SpotChoice {
  final Spot spot;
  PickSpot(this.spot);
}

class UseMyLocation extends SpotChoice {}

class SaveMyLocation extends SpotChoice {}

class DeleteSpot extends SpotChoice {
  final Spot spot;
  DeleteSpot(this.spot);
}

Future<SpotChoice?> showSpotPicker(
    BuildContext context, Spot current, List<Spot> saved) {
  return showModalBottomSheet<SpotChoice>(
    context: context,
    backgroundColor: HC.panel,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      Widget header(String t) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Text(t,
                style: const TextStyle(
                    color: HC.slate,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          );
      Widget tile(Spot s, {Widget? trailing}) {
        final sel = s == current;
        return ListTile(
          dense: true,
          leading: Icon(
              s.kind == SpotKind.saved
                  ? Icons.star_rounded
                  : Icons.place_outlined,
              color: sel ? HC.sunrise : HC.teal),
          title: Text(s.name,
              style: TextStyle(
                  color: sel ? HC.sunrise : HC.sand,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
          subtitle: Text(s.area,
              style: const TextStyle(color: HC.slate, fontSize: 12)),
          trailing: trailing,
          onTap: () => Navigator.of(ctx).pop(PickSpot(s)),
        );
      }

      return SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
          child: ListView(
            shrinkWrap: true,
            children: [
              if (LocationService.supported) ...[
                ListTile(
                  leading: Icon(Icons.my_location,
                      color:
                          current.kind == SpotKind.gps ? HC.sunrise : HC.teal),
                  title: Text('Use my location',
                      style: TextStyle(
                          color: current.kind == SpotKind.gps
                              ? HC.sunrise
                              : HC.sand,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      current.kind == SpotKind.gps
                          ? current.area
                          : 'Forecast for exactly where you are',
                      style: const TextStyle(color: HC.slate, fontSize: 12)),
                  onTap: () => Navigator.of(ctx).pop(UseMyLocation()),
                ),
                ListTile(
                  leading: const Icon(Icons.add_location_alt_outlined,
                      color: HC.teal),
                  title: const Text('Save my location as a spot',
                      style: TextStyle(color: HC.sand)),
                  subtitle: const Text('Saved only on this device',
                      style: TextStyle(color: HC.slate, fontSize: 12)),
                  onTap: () => Navigator.of(ctx).pop(SaveMyLocation()),
                ),
              ],
              if (saved.isNotEmpty) ...[
                header('YOUR SPOTS'),
                for (final s in saved)
                  tile(s,
                      trailing: IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline, color: HC.slate),
                        onPressed: () => Navigator.of(ctx).pop(DeleteSpot(s)),
                      )),
              ],
              header('SPOTS'),
              for (final s in seedSpots) tile(s),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    },
  );
}

/// Asks for a name and water type for a new saved spot at [lat], [lon].
Future<(String, SpotType)?> showSaveSpotDialog(
    BuildContext context, double lat, double lon) {
  return showDialog<(String, SpotType)>(
    context: context,
    builder: (_) => _SaveSpotDialog(lat, lon),
  );
}

class _SaveSpotDialog extends StatefulWidget {
  const _SaveSpotDialog(this.lat, this.lon);
  final double lat, lon;
  @override
  State<_SaveSpotDialog> createState() => _SaveSpotDialogState();
}

class _SaveSpotDialogState extends State<_SaveSpotDialog> {
  final _name = TextEditingController();
  SpotType _type = SpotType.beach;

  @override
  void initState() {
    super.initState();
    final (near, km) = nearestSeed(widget.lat, widget.lon);
    if (km <= 15) {
      // Guess the water type from the nearest built-in spot.
      final h = near.habitat;
      double v(String k) => h[k] ?? 0;
      final best = [
        (SpotType.beach, v('surf') + v('sandy')),
        (SpotType.rocky, v('reef') * 2),
        (SpotType.pier, v('structure') * 2),
        (SpotType.river, v('estuary') * 2),
      ]..sort((a, b) => b.$2.compareTo(a.$2));
      _type = best.first.$1;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (near, km) = nearestSeed(widget.lat, widget.lon);
    final name = _name.text.trim();
    return AlertDialog(
      title: const Text('Save this spot'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '${widget.lat.toStringAsFixed(5)}, ${widget.lon.toStringAsFixed(5)}'
                '${km <= 50 ? '  ·  ${formatKm(km)} from ${near.name}' : ''}',
                style: const TextStyle(color: HC.slate, fontSize: 12)),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 30,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                  labelText: 'Spot name', hintText: 'e.g. Sa bato ni Kuya'),
            ),
            const Text('Water type',
                style: TextStyle(color: HC.sand, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in SpotType.values)
                  ChoiceChip(
                    label: Text(t.label),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
                'The water type decides which fish are ranked for this spot. '
                'Your spots stay only on this device.',
                style:
                    TextStyle(color: HC.slate, fontSize: 11.5, height: 1.35)),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: name.isEmpty
                ? null
                : () => Navigator.of(context).pop((name, _type)),
            child: const Text('Save')),
      ],
    );
  }
}
