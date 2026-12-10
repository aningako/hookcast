import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/conditions.dart';
import '../models/spot.dart';

/// Fetches marine (waves/SST) + weather (wind/pressure) from Open-Meteo.
/// Free, global, no API key required.
class OpenMeteoService {
  static const _marineBase = 'https://marine-api.open-meteo.com/v1/marine';
  static const _wxBase = 'https://api.open-meteo.com/v1/forecast';

  Future<Conditions> fetch(Spot spot) async {
    final marineUri = Uri.parse(_marineBase).replace(queryParameters: {
      'latitude': spot.lat.toString(),
      'longitude': spot.lon.toString(),
      'hourly':
          'wave_height,wave_period,wave_direction,sea_surface_temperature',
      'timezone': 'auto',
      'forecast_days': '2',
    });
    final wxUri = Uri.parse(_wxBase).replace(queryParameters: {
      'latitude': spot.lat.toString(),
      'longitude': spot.lon.toString(),
      'current':
          'temperature_2m,wind_speed_10m,wind_direction_10m,surface_pressure,weather_code',
      'hourly': 'surface_pressure',
      'timezone': 'auto',
      'forecast_days': '2',
    });

    final results = await Future.wait([
      http.get(marineUri),
      http.get(wxUri),
    ]);

    final marine = _decode(results[0], 'marine');
    final wx = _decode(results[1], 'weather');

    // Build pressure lookup keyed by time string.
    final pMap = <String, double?>{};
    final wxHourly = wx['hourly'] as Map<String, dynamic>?;
    if (wxHourly != null) {
      final wt = (wxHourly['time'] as List?) ?? const [];
      final wp = (wxHourly['surface_pressure'] as List?) ?? const [];
      for (var i = 0; i < wt.length && i < wp.length; i++) {
        pMap[wt[i] as String] = _d(wp[i]);
      }
    }

    final hours = <HourPoint>[];
    final mh = marine['hourly'] as Map<String, dynamic>?;
    if (mh != null) {
      final t = (mh['time'] as List?) ?? const [];
      final wh = (mh['wave_height'] as List?) ?? const [];
      final wpd = (mh['wave_period'] as List?) ?? const [];
      final wdir = (mh['wave_direction'] as List?) ?? const [];
      final sst = (mh['sea_surface_temperature'] as List?) ?? const [];
      for (var i = 0; i < t.length; i++) {
        final key = t[i] as String;
        hours.add(HourPoint(
          time: DateTime.parse(key),
          waveHeight: i < wh.length ? _d(wh[i]) : null,
          wavePeriod: i < wpd.length ? _d(wpd[i]) : null,
          waveDir: i < wdir.length ? _d(wdir[i]) : null,
          sst: i < sst.length ? _d(sst[i]) : null,
          pressure: pMap[key],
        ));
      }
    }

    final cur = wx['current'] as Map<String, dynamic>? ?? const {};
    final current = CurrentWx(
      tempC: _d(cur['temperature_2m']) ?? 0,
      windKmh: _d(cur['wind_speed_10m']) ?? 0,
      windDir: _d(cur['wind_direction_10m']) ?? 0,
      pressure: _d(cur['surface_pressure']) ?? 0,
      weatherCode: (cur['weather_code'] as num?)?.toInt() ?? 0,
    );

    return Conditions(current: current, hours: hours);
  }

  Map<String, dynamic> _decode(http.Response r, String label) {
    if (r.statusCode != 200) {
      throw Exception('Open-Meteo $label error ${r.statusCode}');
    }
    return json.decode(r.body) as Map<String, dynamic>;
  }

  static double? _d(dynamic v) => (v as num?)?.toDouble();
}
