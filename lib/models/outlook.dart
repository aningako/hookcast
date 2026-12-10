import '../services/bite_score.dart';
import '../services/species_score.dart';
import '../services/solunar_service.dart';

/// One day in the 7-day outlook for the selected spot: its solunar data, the
/// hourly bite curve, a headline rating, and the fish most likely to be on.
class DayOutlook {
  final DateTime day; // local midnight
  final SolunarDay sol;
  final BiteScore bite;
  final int rating; // 0..100 headline for the day
  final List<RankedSpecies> species; // ranked best → worst for this day

  DayOutlook({
    required this.day,
    required this.sol,
    required this.bite,
    required this.rating,
    required this.species,
  });

  String get quality => BiteScore.quality(rating);

  DateTime get bestTime =>
      day.add(Duration(hours: bite.bestHour, minutes: 30));
}
