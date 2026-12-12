import 'dart:math' as math;

const double _rad = math.pi / 180.0;

double _rev(double x) => x - (x / 360.0).floor() * 360.0;
double _sin(double d) => math.sin(d * _rad);
double _cos(double d) => math.cos(d * _rad);
double _asin(double x) => math.asin(x.clamp(-1.0, 1.0)) / _rad;
double _atan2(double y, double x) => math.atan2(y, x) / _rad;

/// A feeding window (solunar Major = moon overhead/underfoot,
/// Minor = moonrise/moonset).
class SolunarPeriod {
  final DateTime start;
  final DateTime end;
  final String kind; // 'Major' | 'Minor'
  final String label;
  SolunarPeriod(this.start, this.end, this.kind, this.label);
  DateTime get mid => start.add(end.difference(start) ~/ 2);
}

class SolunarDay {
  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime? moonrise;
  final DateTime? moonset;
  final DateTime? moonUpper; // overhead transit
  final DateTime? moonLower; // underfoot
  final double illum; // 0..1 illuminated fraction
  final String phaseName;
  final List<SolunarPeriod> periods;

  SolunarDay({
    this.sunrise,
    this.sunset,
    this.moonrise,
    this.moonset,
    this.moonUpper,
    this.moonLower,
    required this.illum,
    required this.phaseName,
    required this.periods,
  });
}

/// Low-precision sun/moon ephemeris (Paul Schlyter's method) — accurate to a
/// few arc-minutes, good to a few minutes for rise/set and solunar windows.
class SolunarService {
  /// Compute the solunar day for [localDay] (a local midnight) at [lat]/[lonE].
  static SolunarDay computeDay(DateTime localDay, double lat, double lonE) {
    final times = <DateTime>[];
    final sunAlt = <double>[];
    final moonAlt = <double>[];

    for (var m = 0; m <= 1440; m += 2) {
      final t = localDay.add(Duration(minutes: m));
      final u = t.toUtc();
      final d = _dayNumber(u);
      final sun = _sunRaDec(d);
      final moon = _moonRaDec(d);
      times.add(t);
      sunAlt.add(_altitude(sun[0], sun[1], lat, lonE, u));
      moonAlt.add(_altitude(moon[0], moon[1], lat, lonE, u));
    }

    const double h = -0.833; // standard rise/set altitude
    final sunrise = _cross(times, sunAlt, h, true);
    final sunset = _cross(times, sunAlt, h, false);
    final moonrise = _cross(times, moonAlt, h, true);
    final moonset = _cross(times, moonAlt, h, false);

    // Upper transit = max altitude; lower transit = min altitude.
    var iMax = 0, iMin = 0;
    for (var i = 1; i < moonAlt.length; i++) {
      if (moonAlt[i] > moonAlt[iMax]) iMax = i;
      if (moonAlt[i] < moonAlt[iMin]) iMin = i;
    }
    final moonUpper = times[iMax];
    final moonLower = times[iMin];

    // Moon phase at local midday.
    final midday = localDay.add(const Duration(hours: 12)).toUtc();
    final illum = _illumination(_dayNumber(midday));

    final periods = <SolunarPeriod>[];
    void major(DateTime? c, String lbl) {
      if (c == null) return;
      periods.add(SolunarPeriod(
        c.subtract(const Duration(minutes: 60)),
        c.add(const Duration(minutes: 60)),
        'Major',
        lbl,
      ));
    }

    void minor(DateTime? c, String lbl) {
      if (c == null) return;
      periods.add(SolunarPeriod(
        c.subtract(const Duration(minutes: 30)),
        c.add(const Duration(minutes: 30)),
        'Minor',
        lbl,
      ));
    }

    major(moonUpper, 'Moon overhead');
    major(moonLower, 'Moon underfoot');
    minor(moonrise, 'Moonrise');
    minor(moonset, 'Moonset');
    periods.sort((a, b) => a.start.compareTo(b.start));

    return SolunarDay(
      sunrise: sunrise,
      sunset: sunset,
      moonrise: moonrise,
      moonset: moonset,
      moonUpper: moonUpper,
      moonLower: moonLower,
      illum: illum,
      phaseName: _phaseName(_dayNumber(midday)),
      periods: periods,
    );
  }

  // --- event detection ---
  static DateTime? _cross(
      List<DateTime> t, List<double> a, double thr, bool rising) {
    for (var i = 1; i < a.length; i++) {
      final crossed = rising
          ? (a[i - 1] < thr && a[i] >= thr)
          : (a[i - 1] >= thr && a[i] < thr);
      if (crossed) {
        final f = (thr - a[i - 1]) / (a[i] - a[i - 1]);
        final ms = t[i - 1].millisecondsSinceEpoch +
            (f *
                    (t[i].millisecondsSinceEpoch -
                        t[i - 1].millisecondsSinceEpoch))
                .round();
        return DateTime.fromMillisecondsSinceEpoch(ms);
      }
    }
    return null;
  }

  // --- ephemeris ---
  static double _dayNumber(DateTime u) {
    final ut = u.hour + u.minute / 60.0 + u.second / 3600.0;
    final y = u.year, mo = u.month, da = u.day;
    return (367 * y -
                (7 * (y + ((mo + 9) ~/ 12))) ~/ 4 +
                (275 * mo) ~/ 9 +
                da -
                730530)
            .toDouble() +
        ut / 24.0;
  }

  static List<double> _sunRaDec(double d) {
    final ws = 282.9404 + 4.70935e-5 * d;
    final es = 0.016709 - 1.151e-9 * d;
    final ms = _rev(356.0470 + 0.9856002585 * d);
    final e = ms + es * (180 / math.pi) * _sin(ms) * (1 + es * _cos(ms));
    final xv = _cos(e) - es;
    final yv = math.sqrt(1 - es * es) * _sin(e);
    final v = _atan2(yv, xv);
    final lonsun = _rev(v + ws);
    final ecl = 23.4393 - 3.563e-7 * d;
    final xs = _cos(lonsun);
    final ys = _sin(lonsun);
    final xe = xs;
    final ye = ys * _cos(ecl);
    final ze = ys * _sin(ecl);
    final ra = _rev(_atan2(ye, xe));
    final dec = _atan2(ze, math.sqrt(xe * xe + ye * ye));
    return [ra, dec];
  }

  static List<double> _moonRaDec(double d) {
    final n = _rev(125.1228 - 0.0529538083 * d);
    const i = 5.1454;
    final w = _rev(318.0634 + 0.1643573223 * d);
    const a = 60.2666;
    const e = 0.054900;
    final mm = _rev(115.3654 + 13.0649929509 * d);

    var ea = mm + e * (180 / math.pi) * _sin(mm) * (1 + e * _cos(mm));
    ea = ea - (ea - e * (180 / math.pi) * _sin(ea) - mm) / (1 - e * _cos(ea));

    final xv = a * (_cos(ea) - e);
    final yv = a * math.sqrt(1 - e * e) * _sin(ea);
    final v = _atan2(yv, xv);
    final r = math.sqrt(xv * xv + yv * yv);

    final xh = r * (_cos(n) * _cos(v + w) - _sin(n) * _sin(v + w) * _cos(i));
    final yh = r * (_sin(n) * _cos(v + w) + _cos(n) * _sin(v + w) * _cos(i));
    final zh = r * (_sin(v + w) * _sin(i));

    var lon = _rev(_atan2(yh, xh));
    var lat = _atan2(zh, math.sqrt(xh * xh + yh * yh));

    // Perturbations
    final ws = 282.9404 + 4.70935e-5 * d;
    final ms = _rev(356.0470 + 0.9856002585 * d);
    final ls = _rev(ws + ms);
    final lm = _rev(n + w + mm);
    final dElong = _rev(lm - ls);
    final f = _rev(lm - n);

    lon += -1.274 * _sin(mm - 2 * dElong) +
        0.658 * _sin(2 * dElong) -
        0.186 * _sin(ms) -
        0.059 * _sin(2 * mm - 2 * dElong) -
        0.057 * _sin(mm - 2 * dElong + ms) +
        0.053 * _sin(mm + 2 * dElong) +
        0.046 * _sin(2 * dElong - ms) +
        0.041 * _sin(mm - ms) -
        0.035 * _sin(dElong) -
        0.031 * _sin(mm + ms) -
        0.015 * _sin(2 * f - 2 * dElong) +
        0.011 * _sin(mm - 4 * dElong);
    lat += -0.173 * _sin(f - 2 * dElong) -
        0.055 * _sin(mm - f - 2 * dElong) -
        0.046 * _sin(mm + f - 2 * dElong) +
        0.033 * _sin(f + 2 * dElong) +
        0.017 * _sin(2 * mm + f);

    final ecl = 23.4393 - 3.563e-7 * d;
    final xg = _cos(lon) * _cos(lat);
    final yg = _sin(lon) * _cos(lat);
    final zg = _sin(lat);
    final xe = xg;
    final ye = yg * _cos(ecl) - zg * _sin(ecl);
    final ze = yg * _sin(ecl) + zg * _cos(ecl);
    final ra = _rev(_atan2(ye, xe));
    final dec = _atan2(ze, math.sqrt(xe * xe + ye * ye));
    return [ra, dec];
  }

  static double _altitude(
      double ra, double dec, double lat, double lonE, DateTime u) {
    final d = _dayNumber(u);
    final ws = 282.9404 + 4.70935e-5 * d;
    final ms = _rev(356.0470 + 0.9856002585 * d);
    final ls = _rev(ws + ms);
    final ut = u.hour + u.minute / 60.0 + u.second / 3600.0;
    final gmst0 = _rev(ls + 180) / 15.0;
    final lst = gmst0 + ut + lonE / 15.0;
    final ha = _rev(lst * 15.0 - ra);
    return _asin(_sin(lat) * _sin(dec) + _cos(lat) * _cos(dec) * _cos(ha));
  }

  static double _elongation(double d) {
    // Illuminated fraction via sun & moon ecliptic longitudes.
    final ws = 282.9404 + 4.70935e-5 * d;
    final es = 0.016709 - 1.151e-9 * d;
    final ms = _rev(356.0470 + 0.9856002585 * d);
    final e = ms + es * (180 / math.pi) * _sin(ms) * (1 + es * _cos(ms));
    final xv = _cos(e) - es;
    final yv = math.sqrt(1 - es * es) * _sin(e);
    final lonsun = _rev(_atan2(yv, xv) + ws);

    final n = _rev(125.1228 - 0.0529538083 * d);
    final w = _rev(318.0634 + 0.1643573223 * d);
    final mm = _rev(115.3654 + 13.0649929509 * d);
    final lm = _rev(n + w + mm);
    return _rev(lm - lonsun);
  }

  static double _illumination(double d) {
    final el = _elongation(d);
    return (1 - _cos(el)) / 2.0;
  }

  static String _phaseName(double d) {
    final el = _elongation(d);
    if (el < 22.5 || el >= 337.5) return 'New Moon';
    if (el < 67.5) return 'Waxing Crescent';
    if (el < 112.5) return 'First Quarter';
    if (el < 157.5) return 'Waxing Gibbous';
    if (el < 202.5) return 'Full Moon';
    if (el < 247.5) return 'Waning Gibbous';
    if (el < 292.5) return 'Last Quarter';
    return 'Waning Crescent';
  }
}
