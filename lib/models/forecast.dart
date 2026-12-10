import 'conditions.dart';
import 'outlook.dart';
import 'spot.dart';
import 'tides.dart';
import '../services/bite_score.dart';
import '../services/solunar_service.dart';

/// Everything one load produces, shared across the tabs.
class Forecast {
  final Conditions wx;
  final SolunarDay sol;
  final BiteScore bite;
  final Spot spot;
  final DateTime dayStart;
  final DateTime loadedAt;
  final List<DayOutlook> outlook; // today + next 6 days
  final Tides? tides; // null when no WorldTides key / fetch failed

  Forecast({
    required this.wx,
    required this.sol,
    required this.bite,
    required this.spot,
    required this.dayStart,
    required this.loadedAt,
    required this.outlook,
    this.tides,
  });
}
