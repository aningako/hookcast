import '../models/conditions.dart';
import '../models/species.dart';
import '../models/spot.dart';
import '../models/tides.dart';
import 'solunar_service.dart';

class RankedSpecies {
  final Species species;
  final int score;
  RankedSpecies(this.species, this.score);
}

/// Scores each species for a given day's conditions (season, tide energy from
/// moon phase, swell, water clarity, low-light preference) and ranks them.
///
/// NOTE: tide ENERGY is proxied from moon phase (spring tides near new/full)
/// until the real tide API (WorldTides) is wired — then swap in actual tidal
/// range/flow.
class SpeciesScore {
  /// Rank species for [dayStart] (local midnight) using that day's [sol]unar
  /// data and the shared [wx] series.
  static List<RankedSpecies> rank(
    SolunarDay sol,
    Conditions wx,
    DateTime dayStart,
    Spot spot, {
    Tides? tides,
  }) {
    final avg = _avgWave(wx, dayStart);
    // Tide energy for the day. With real tides: the day's tidal range (spring
    // tides = bigger range = more movement). Else proxy from moon phase.
    final range = tides?.rangeOn(dayStart);
    final tideEnergy = range != null
        ? (range / 1.6).clamp(0.0, 1.0)
        : ((sol.illum - 0.5).abs() * 2).clamp(0.0, 1.0);
    // Rough clarity proxy: calmer swell = clearer water.
    final clearScore = (1 - (avg / 1.5)).clamp(0.0, 1.0);
    final month = dayStart.month;
    final isAmihan = month == 12 || month <= 2;

    // How well each species' preferred water matches this spot. Centered below
    // so the spot re-orders the list instead of inflating every score.
    final spotMatch = <Species, double>{};
    for (final sp in zambalesSpecies) {
      double dot = 0;
      spot.habitat.forEach((k, v) => dot += v * (sp.habitats[k] ?? 0));
      spotMatch[sp] = dot;
    }
    final meanMatch = spotMatch.values.isEmpty
        ? 0.0
        : spotMatch.values.reduce((a, b) => a + b) / spotMatch.length;

    final ranked = <RankedSpecies>[];
    for (final sp in zambalesSpecies) {
      double s = sp.baseline.toDouble();
      s += sp.tideMove * tideEnergy * 25;
      s += sp.lowLight * 12;

      final dw = (avg - sp.idealWave).abs();
      final tol = sp.waveTol <= 0 ? 0.4 : sp.waveTol;
      final match = 1 - (dw / tol).clamp(0.0, 1.0);
      s += match * 15 - 5;

      s += isAmihan ? sp.amihan * 12 : -sp.amihan * 4;
      s += sp.clarity * (clearScore - 0.5) * 16;

      // Spot/habitat fit (centered): the biggest lever for "depends on spot".
      s += ((spotMatch[sp] ?? 0) - meanMatch) * 26;

      ranked.add(RankedSpecies(sp, s.clamp(0, 100).round()));
    }

    ranked.sort((a, b) => b.score.compareTo(a.score));
    return ranked;
  }

  static double _avgWave(Conditions wx, DateTime dayStart) {
    double sum = 0;
    int n = 0;
    for (final h in wx.hours) {
      if (h.time.year == dayStart.year &&
          h.time.month == dayStart.month &&
          h.time.day == dayStart.day &&
          h.waveHeight != null) {
        sum += h.waveHeight!;
        n++;
      }
    }
    if (n > 0) return sum / n;
    final first = wx.hours.isNotEmpty ? wx.hours.first.waveHeight : null;
    return first ?? 0.5;
  }

  static String label(int score) {
    if (score >= 70) return 'Hot';
    if (score >= 55) return 'Good';
    if (score >= 40) return 'Fair';
    return 'Slow';
  }
}
