import 'conditions.dart';
import 'forecast.dart';

/// One logged catch. Stored only on this device.
class CatchEntry {
  final String id;
  final DateTime time;
  final String species; // local name from the fish list, or the angler's own
  final double? lengthCm;
  final double? weightKg;
  final String bait;
  final String notes;
  final String? photo; // file name inside the app's photo folder
  final String spot;
  final double lat, lon;
  final CatchConditions? conditions; // null when logged for another day

  const CatchEntry({
    required this.id,
    required this.time,
    required this.species,
    this.lengthCm,
    this.weightKg,
    this.bait = '',
    this.notes = '',
    this.photo,
    required this.spot,
    required this.lat,
    required this.lon,
    this.conditions,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time.toIso8601String(),
        'species': species,
        'lengthCm': lengthCm,
        'weightKg': weightKg,
        'bait': bait,
        'notes': notes,
        'photo': photo,
        'spot': spot,
        'lat': lat,
        'lon': lon,
        'conditions': conditions?.toJson(),
      };

  static double? _d(Object? v) => v is num ? v.toDouble() : null;

  factory CatchEntry.fromJson(Map<String, dynamic> j) => CatchEntry(
        id: '${j['id']}',
        time: DateTime.parse('${j['time']}'),
        species: '${j['species'] ?? ''}',
        lengthCm: _d(j['lengthCm']),
        weightKg: _d(j['weightKg']),
        bait: '${j['bait'] ?? ''}',
        notes: '${j['notes'] ?? ''}',
        photo: j['photo'] as String?,
        spot: '${j['spot'] ?? ''}',
        lat: _d(j['lat']) ?? 0,
        lon: _d(j['lon']) ?? 0,
        conditions: j['conditions'] is Map
            ? CatchConditions.fromJson(
                Map<String, dynamic>.from(j['conditions'] as Map))
            : null,
      );

  /// "62 cm · 3.4 kg", or '' when no size was entered.
  String get sizeLabel {
    String n(double v) =>
        v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return [
      if (lengthCm != null) '${n(lengthCm!)} cm',
      if (weightKg != null) '${n(weightKg!)} kg',
    ].join(' · ');
  }
}

/// The conditions when the fish was caught, filled in automatically.
class CatchConditions {
  final int? biteScore; // 0..100 for that hour
  final String? tide; // Rising / Falling / Slack
  final double? tideHeight; // m
  final String moonPhase;
  final int moonLitPct;
  final String? solunar; // e.g. "Major · Moon overhead"
  final double? pressure; // hPa
  final double? windKmh;
  final String? windDir;
  final double? waveHeight; // m
  final double? waterTemp; // °C

  const CatchConditions({
    this.biteScore,
    this.tide,
    this.tideHeight,
    required this.moonPhase,
    required this.moonLitPct,
    this.solunar,
    this.pressure,
    this.windKmh,
    this.windDir,
    this.waveHeight,
    this.waterTemp,
  });

  Map<String, dynamic> toJson() => {
        'biteScore': biteScore,
        'tide': tide,
        'tideHeight': tideHeight,
        'moonPhase': moonPhase,
        'moonLitPct': moonLitPct,
        'solunar': solunar,
        'pressure': pressure,
        'windKmh': windKmh,
        'windDir': windDir,
        'waveHeight': waveHeight,
        'waterTemp': waterTemp,
      };

  static double? _d(Object? v) => v is num ? v.toDouble() : null;

  factory CatchConditions.fromJson(Map<String, dynamic> j) => CatchConditions(
        biteScore: (j['biteScore'] as num?)?.toInt(),
        tide: j['tide'] as String?,
        tideHeight: _d(j['tideHeight']),
        moonPhase: '${j['moonPhase'] ?? ''}',
        moonLitPct: (j['moonLitPct'] as num?)?.toInt() ?? 0,
        solunar: j['solunar'] as String?,
        pressure: _d(j['pressure']),
        windKmh: _d(j['windKmh']),
        windDir: j['windDir'] as String?,
        waveHeight: _d(j['waveHeight']),
        waterTemp: _d(j['waterTemp']),
      );

  /// Snapshot from the loaded forecast at [t]. Null when [t] is not on the
  /// forecast's day (conditions for other days aren't loaded).
  static CatchConditions? from(Forecast f, DateTime t) {
    final d = f.dayStart;
    if (t.year != d.year || t.month != d.month || t.day != d.day) return null;
    String? tide;
    double? height;
    final tides = f.tides;
    if (tides != null) {
      height = tides.heightAt(t);
      final later = tides.heightAt(t.add(const Duration(minutes: 20)));
      if (height != null && later != null) {
        final move = tides.movementAt(t);
        tide = move < 0.2 ? 'Slack' : (later > height ? 'Rising' : 'Falling');
      }
    }
    String? solunar;
    for (final p in f.sol.periods) {
      if (!t.isBefore(p.start) && t.isBefore(p.end)) {
        solunar = '${p.kind} · ${p.label}';
      }
    }
    final hp = f.wx.at(t);
    final nearNow = DateTime.now().difference(t).inMinutes.abs() <= 90;
    return CatchConditions(
      biteScore: f.bite.hourly[t.hour],
      tide: tide,
      tideHeight: height,
      moonPhase: f.sol.phaseName,
      moonLitPct: (f.sol.illum * 100).round(),
      solunar: solunar,
      pressure: hp?.pressure ?? (nearNow ? f.wx.current.pressure : null),
      windKmh: nearNow ? f.wx.current.windKmh : null,
      windDir: nearNow ? compass(f.wx.current.windDir) : null,
      waveHeight: hp?.waveHeight,
      waterTemp: hp?.sst,
    );
  }
}
