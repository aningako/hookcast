/// One hour of merged marine + weather data.
class HourPoint {
  final DateTime time;
  final double? waveHeight; // m
  final double? wavePeriod; // s
  final double? waveDir; // deg
  final double? sst; // sea surface temp, °C
  final double? pressure; // hPa

  HourPoint({
    required this.time,
    this.waveHeight,
    this.wavePeriod,
    this.waveDir,
    this.sst,
    this.pressure,
  });
}

/// Current conditions snapshot.
class CurrentWx {
  final double tempC;
  final double windKmh;
  final double windDir; // deg
  final double pressure; // hPa
  final int weatherCode; // WMO code

  CurrentWx({
    required this.tempC,
    required this.windKmh,
    required this.windDir,
    required this.pressure,
    required this.weatherCode,
  });
}

class Conditions {
  final CurrentWx current;
  final List<HourPoint> hours; // multi-day hourly series

  Conditions({required this.current, required this.hours});

  /// Nearest hourly point to [t] (same day & hour preferred).
  HourPoint? at(DateTime t) {
    if (hours.isEmpty) return null;
    HourPoint best = hours.first;
    int bestDiff = (hours.first.time.difference(t)).inMinutes.abs();
    for (final h in hours) {
      final d = h.time.difference(t).inMinutes.abs();
      if (d < bestDiff) {
        bestDiff = d;
        best = h;
      }
    }
    return bestDiff <= 90 ? best : null;
  }
}

/// Compass label from a bearing in degrees.
String compass(double deg) {
  const dirs = [
    'N',
    'NNE',
    'NE',
    'ENE',
    'E',
    'ESE',
    'SE',
    'SSE',
    'S',
    'SSW',
    'SW',
    'WSW',
    'W',
    'WNW',
    'NW',
    'NNW',
  ];
  return dirs[((deg % 360) / 22.5).round() % 16];
}
