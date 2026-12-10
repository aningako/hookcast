import '../models/conditions.dart';
import '../models/outlook.dart';
import '../models/spot.dart';
import '../models/tides.dart';
import 'bite_score.dart';
import 'solunar_service.dart';
import 'species_score.dart';

/// Builds the multi-day outlook: for each of the next [days] days, compute the
/// solunar windows, the bite curve and the species ranking at [spot].
class OutlookService {
  static List<DayOutlook> build(Conditions wx, Spot spot,
      {int days = 7, Tides? tides}) {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    final out = <DayOutlook>[];

    for (var i = 0; i < days; i++) {
      final day = base.add(Duration(days: i));
      final sol = SolunarService.computeDay(day, spot.lat, spot.lon);
      final bite = BiteScore.compute(sol, wx, day, spot, tides: tides);
      final species = SpeciesScore.rank(sol, wx, day, spot, tides: tides);

      // Headline = mostly the day's peak, nudged by the overall level so days
      // separate instead of all pinning near the same best-hour value.
      final peak = bite.hourly[bite.bestHour];
      final mean = bite.hourly.reduce((a, b) => a + b) / bite.hourly.length;
      final rating = (peak * 0.6 + mean * 0.4).round().clamp(0, 100);

      out.add(DayOutlook(
        day: day,
        sol: sol,
        bite: bite,
        rating: rating,
        species: species,
      ));
    }
    return out;
  }
}
