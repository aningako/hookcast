import '../models/forecast.dart';
import '../models/species.dart';

class RankedSpecies {
  final Species species;
  final int score;
  RankedSpecies(this.species, this.score);
}

/// Scores each species for today's conditions (season, tide energy from moon
/// phase, swell, water clarity, low-light preference) and ranks them.
///
/// NOTE: tide ENERGY is proxied from moon phase (spring tides near new/full)
/// until the real tide API (WorldTides) is wired — then swap in actual tidal
/// range/flow.
class SpeciesScore {
  static List<RankedSpecies> rank(Forecast f) {
    final avg = _avgWave(f);
    // Spring tides near new & full moon → stronger movement.
    final tideEnergy = ((f.sol.illum - 0.5).abs() * 2).clamp(0.0, 1.0);
    // Rough clarity proxy: calmer swell = clearer water.
    final clearScore = (1 - (avg / 1.5)).clamp(0.0, 1.0);
    final month = f.dayStart.month;
    final isAmihan = month == 12 || month <= 2;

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

      ranked.add(RankedSpecies(sp, s.clamp(0, 100).round()));
    }

    ranked.sort((a, b) => b.score.compareTo(a.score));
    return ranked;
  }

  static double _avgWave(Forecast f) {
    double sum = 0;
    int n = 0;
    for (final h in f.wx.hours) {
      if (h.time.year == f.dayStart.year &&
          h.time.month == f.dayStart.month &&
          h.time.day == f.dayStart.day &&
          h.waveHeight != null) {
        sum += h.waveHeight!;
        n++;
      }
    }
    if (n > 0) return sum / n;
    final first = f.wx.hours.isNotEmpty ? f.wx.hours.first.waveHeight : null;
    return first ?? 0.5;
  }

  static String label(int score) {
    if (score >= 70) return 'Hot';
    if (score >= 55) return 'Good';
    if (score >= 40) return 'Fair';
    return 'Slow';
  }
}
