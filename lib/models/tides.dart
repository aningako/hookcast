import 'dart:math' as math;

/// A tidal high or low.
class TideExtreme {
  final DateTime time;
  final double height; // m, relative to the requested datum
  final bool high;
  TideExtreme(this.time, this.height, this.high);
}

/// Tide data for a spot: the high/low extremes (and an optional height series).
/// Movement is derived from the extremes — water moves fastest midway between
/// a high and a low, and is near-slack at the turns.
class Tides {
  final List<TideExtreme> extremes; // chronological
  Tides(this.extremes);

  bool get isEmpty => extremes.length < 2;

  /// The extreme at or before [t], and the next one after — the pair that
  /// brackets [t].
  List<TideExtreme?> _bracket(DateTime t) {
    TideExtreme? prev, next;
    for (final e in extremes) {
      if (!e.time.isAfter(t)) {
        prev = e;
      } else {
        next = e;
        break;
      }
    }
    return [prev, next];
  }

  /// Tidal movement (flow speed) at [t], 0 (slack) … 1 (max run). Approximates
  /// the tide as a cosine between extremes, so speed ∝ |sin|.
  double movementAt(DateTime t) {
    final b = _bracket(t);
    final prev = b[0], next = b[1];
    if (prev == null || next == null) return 0.5;
    final span = next.time.difference(prev.time).inSeconds;
    if (span <= 0) return 0.5;
    final phase = t.difference(prev.time).inSeconds / span; // 0..1
    return math.sin(math.pi * phase.clamp(0.0, 1.0)).abs();
  }

  /// Interpolated tide height at [t] (cosine between the bracketing extremes).
  double? heightAt(DateTime t) {
    final b = _bracket(t);
    final prev = b[0], next = b[1];
    if (prev == null || next == null) return null;
    final span = next.time.difference(prev.time).inSeconds;
    if (span <= 0) return prev.height;
    final phase = t.difference(prev.time).inSeconds / span;
    final c = (1 - math.cos(math.pi * phase.clamp(0.0, 1.0))) / 2; // 0..1
    return prev.height + (next.height - prev.height) * c;
  }

  /// The next extreme strictly after [t].
  TideExtreme? nextAfter(DateTime t) {
    for (final e in extremes) {
      if (e.time.isAfter(t)) return e;
    }
    return null;
  }

  /// Extremes that fall on [day] (local).
  List<TideExtreme> onDay(DateTime day) => extremes
      .where((e) =>
          e.time.year == day.year &&
          e.time.month == day.month &&
          e.time.day == day.day)
      .toList();

  /// Tidal range on [day] = highest high − lowest low. Bigger = spring tides
  /// = more water movement. Returns null if that day has no extremes.
  double? rangeOn(DateTime day) {
    final es = onDay(day);
    if (es.isEmpty) return null;
    final hs = es.map((e) => e.height);
    return hs.reduce(math.max) - hs.reduce(math.min);
  }
}
