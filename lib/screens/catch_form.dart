import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../models/catch_entry.dart';
import '../models/forecast.dart';
import '../models/species.dart';
import '../services/catch_store.dart';
import '../services/photo_store.dart';
import '../theme.dart';

/// Full-screen form to log a catch at the current spot. Returns the saved
/// entry, or null if cancelled.
class CatchForm extends StatefulWidget {
  const CatchForm(this.f, {super.key});
  final Forecast f;
  @override
  State<CatchForm> createState() => _CatchFormState();
}

class _CatchFormState extends State<CatchForm> {
  static const _other = 'Other…';
  String? _species;
  final _otherName = TextEditingController();
  final _len = TextEditingController();
  final _kg = TextEditingController();
  final _bait = TextEditingController();
  final _notes = TextEditingController();
  DateTime _time = DateTime.now();
  XFile? _photo;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_otherName, _len, _kg, _bait, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isMobile =>
      Theme.of(context).platform == TargetPlatform.android ||
      Theme.of(context).platform == TargetPlatform.iOS;

  Future<void> _pick(ImageSource src) async {
    try {
      final x = await ImagePicker().pickImage(
          source: src, maxWidth: 1600, maxHeight: 1600, imageQuality: 82);
      if (x != null) setState(() => _photo = x);
    } catch (_) {
      _toast(
          'Could not open the ${src == ImageSource.camera ? 'camera' : 'photos'}.');
    }
  }

  Future<void> _pickTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _time,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(_time));
    if (t == null) return;
    setState(() => _time = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  double? _num(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    final species =
        _species == _other ? _otherName.text.trim() : (_species ?? '');
    if (species.isEmpty) {
      _toast('Pick the fish you caught.');
      return;
    }
    setState(() => _saving = true);
    final f = widget.f;
    final photo = _photo == null ? null : await PhotoStore.save(_photo!);
    final entry = CatchEntry(
      id: CatchStore.newId(),
      time: _time,
      species: species,
      lengthCm: _num(_len),
      weightKg: _num(_kg),
      bait: _bait.text.trim(),
      notes: _notes.text.trim(),
      photo: photo,
      spot: f.spot.kind.name == 'gps' ? f.spot.area : f.spot.name,
      lat: f.spot.lat,
      lon: f.spot.lon,
      conditions: CatchConditions.from(f, _time),
    );
    await CatchStore.add(entry);
    if (mounted) Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.f;
    final names = [for (final s in zambalesSpecies) s.local, _other];
    final today = CatchConditions.from(f, _time) != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log a catch'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save')),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Photo
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(
                  color: HC.panel, borderRadius: BorderRadius.circular(14)),
              clipBehavior: Clip.antiAlias,
              child: _photo != null
                  ? Stack(fit: StackFit.expand, children: [
                      _PickedPreview(_photo!),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: IconButton.filledTonal(
                            tooltip: 'Remove photo',
                            onPressed: () => setState(() => _photo = null),
                            icon: const Icon(Icons.close)),
                      ),
                    ])
                  : !PhotoStore.supported
                      ? const Center(
                          child: Text('Photos are available in the app.',
                              style: TextStyle(color: HC.slate)))
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.photo_camera_outlined,
                                color: HC.slate, size: 40),
                            const SizedBox(height: 10),
                            Wrap(spacing: 10, children: [
                              if (_isMobile)
                                FilledButton.icon(
                                    onPressed: () => _pick(ImageSource.camera),
                                    icon: const Icon(Icons.photo_camera),
                                    label: const Text('Take photo')),
                              OutlinedButton.icon(
                                  onPressed: () => _pick(ImageSource.gallery),
                                  icon:
                                      const Icon(Icons.photo_library_outlined),
                                  label: Text(
                                      _isMobile ? 'Gallery' : 'Choose photo')),
                            ]),
                          ],
                        ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Fish',
              style: TextStyle(color: HC.sand, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in names)
                ChoiceChip(
                  label: Text(n),
                  selected: _species == n,
                  onSelected: (_) => setState(() => _species = n),
                ),
            ],
          ),
          if (_species == _other)
            TextField(
              controller: _otherName,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Fish name'),
            ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _len,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Length (cm)'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _kg,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
              ),
            ),
          ]),
          TextField(
            controller: _bait,
            maxLength: 40,
            decoration: const InputDecoration(
                labelText: 'Bait or lure',
                hintText: 'e.g. Live shrimp, popper'),
          ),
          TextField(
            controller: _notes,
            maxLength: 300,
            maxLines: 3,
            minLines: 1,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.schedule, color: HC.teal),
              title: Text(DateFormat('EEE, MMM d · h:mm a').format(_time)),
              subtitle: Text(
                  '${f.spot.kind.name == 'gps' ? f.spot.area : f.spot.name}\n'
                  '${today ? 'Tide, moon, weather and bite score are saved automatically.' : 'Conditions are only saved for catches logged today.'}',
                  style: const TextStyle(color: HC.slate, fontSize: 12)),
              isThreeLine: true,
              trailing:
                  TextButton(onPressed: _pickTime, child: const Text('Change')),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
              'To log a catch at another spot, switch spots at the top first. '
              'Your log stays only on this device.',
              style: TextStyle(color: HC.slate, fontSize: 11.5)),
        ],
      ),
    );
  }
}

class _PickedPreview extends StatelessWidget {
  const _PickedPreview(this.x);
  final XFile x;
  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: x.readAsBytes(),
        builder: (c, s) => s.hasData
            ? Image.memory(s.data!, fit: BoxFit.cover)
            : const Center(child: CircularProgressIndicator()),
      );
}
