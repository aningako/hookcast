import 'package:intl/intl.dart';

import '../models/conditions.dart';
import '../models/spot.dart';
import '../models/tides.dart';
import 'solunar_service.dart';

/// Fuses solunar windows, twilight, barometric trend and wave quality into an
/// hourly bite score (0..100) and a plain-language daily read.
///
/// NOTE: rule-based for now. The "AI read" is templated; swap in the Claude
/// API later for a richer narrative. Tide movement will add a big factor once
/// the tide provider is wired (WorldTides).
class BiteScore {
  final List<int> hourly; // 24 scores, index = local hour
  final int bestHour;
  final String summary;

  BiteScore(this.hourly, this.bestHour, this.summary);

  static BiteScore compute(
    SolunarDay sol,
    Conditions wx,
    DateTime dayStart,
    Spot spot, {
    Tides? tides,
  }) {
    final scores = <int>[];
    for (var h = 0; h < 24; h++) {
      final center = dayStart.add(Duration(hours: h, minutes: 30));
      double s = 15;

      for (final p in sol.periods) {
        if (center.isAfter(p.start) && center.isBefore(p.end)) {
          s += p.kind == 'Major' ? 45 : 25;
        }
      }

      if (_near(center, sol.sunrise, 60) || _near(center, sol.sunset, 60)) {
        s += 20;
      }

      // Real tidal flow: fish feed on the moving water, less at slack.
      if (tides != null && !tides.isEmpty) {
        s += tides.movementAt(center) * 16 - 4;
      }

      final here = wx.at(center);
      final prev = wx.at(center.subtract(const Duration(hours: 3)));
      if (here?.pressure != null && prev?.pressure != null) {
        final dp = here!.pressure! - prev!.pressure!;
        if (dp <= -1.0) {
          s += 12; // falling barometer → feeding
        } else if (dp >= 1.0) {
          s -= 5;
        }
      }

      final wh = here?.waveHeight;
      if (wh != null) {
        if (wh >= 0.4 && wh <= 1.2) {
          s += 8; // workable surf
        } else if (wh < 0.2 || wh > 2.5) {
          s -= 8; // flat or blown out
        }
      }

      scores.add(s.clamp(0, 100).round());
    }

    var best = 0;
    for (var h = 1; h < 24; h++) {
      if (scores[h] > scores[best]) best = h;
    }

    return BiteScore(
        scores, best, _summary(sol, scores, best, wx, dayStart, tides));
  }

  static bool _near(DateTime c, DateTime? e, int mins) =>
      e != null && c.difference(e).inMinutes.abs() <= mins;

  static String _summary(
    SolunarDay sol,
    List<int> scores,
    int best,
    Conditions wx,
    DateTime dayStart,
    Tides? tides,
  ) {
    final tf = DateFormat('h:mm a');
    final bestTime = dayStart.add(Duration(hours: best, minutes: 30));
    final q = quality(scores[best]);

    final buf = StringBuffer();
    buf.write('Best window today is around ${tf.format(bestTime)} ($q). ');

    // Which solunar period drives it?
    SolunarPeriod? driver;
    for (final p in sol.periods) {
      if (bestTime.isAfter(p.start) && bestTime.isBefore(p.end)) {
        driver = p;
        break;
      }
    }
    if (driver != null) {
      buf.write(
          '${driver.label} (${driver.kind.toLowerCase()} period) lines up then. ');
    }

    if (sol.sunrise != null && sol.sunset != null) {
      buf.write(
          'Sunrise ${tf.format(sol.sunrise!)}, sunset ${tf.format(sol.sunset!)}. ');
    }

    final now = wx.at(bestTime);
    final before = wx.at(bestTime.subtract(const Duration(hours: 3)));
    if (now?.pressure != null && before?.pressure != null) {
      final dp = now!.pressure! - before!.pressure!;
      if (dp <= -1.0) {
        buf.write('Barometer is falling — a good sign. ');
      } else if (dp >= 1.0) {
        buf.write('Barometer is rising — bite may be slower. ');
      } else {
        buf.write('Barometer steady. ');
      }
    }

    if (now?.waveHeight != null) {
      final wh = now!.waveHeight!.toStringAsFixed(1);
      final per = now.wavePeriod != null
          ? ' at ${now.wavePeriod!.toStringAsFixed(0)}s'
          : '';
      buf.write('Surf ~$wh m$per. ');
    }

    if (tides != null && !tides.isEmpty) {
      final nx = tides.nextAfter(bestTime);
      if (nx != null) {
        buf.write(
            'Tide ${nx.high ? 'rising to a high' : 'dropping to a low'} ~${tf.format(nx.time)} — fish the moving water. ');
      }
    }

    buf.write('Moon: ${sol.phaseName} (${(sol.illum * 100).round()}% lit).');
    return buf.toString();
  }

  static String quality(int score) {
    if (score >= 75) return 'strong';
    if (score >= 55) return 'good';
    if (score >= 40) return 'fair';
    return 'slow';
  }
}
