import 'conditions.dart';
import 'spot.dart';
import '../services/bite_score.dart';
import '../services/solunar_service.dart';

/// Everything one load produces, shared across the tabs.
class Forecast {
  final Conditions wx;
  final SolunarDay sol;
  final BiteScore bite;
  final Spot spot;
  final DateTime dayStart;

  Forecast({
    required this.wx,
    required this.sol,
    required this.bite,
    required this.spot,
    required this.dayStart,
  });
}
