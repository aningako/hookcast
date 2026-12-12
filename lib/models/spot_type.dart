import 'dart:math' as math;

import 'spot.dart';

/// Water types for the angler's own spots. Each sets the habitat mix that
/// biases which fish are ranked, plus general tips for that kind of water.
enum SpotType {
  beach('Surf beach', {
    'surf': 0.9,
    'sandy': 0.8,
    'estuary': 0.2,
    'reef': 0.1,
    'structure': 0.1
  }, [
    'Read the beach for gutters and sandbars — fish the deeper water between them.',
    'A moving tide at dawn or dusk is the best window on open sand.',
    'Bottom rigs with shrimp or cut bait for bisugo; cast lures for talakitok.',
  ]),
  rocky('Rocky shore / reef', {
    'reef': 0.9,
    'structure': 0.5,
    'surf': 0.4,
    'sandy': 0.1,
    'estuary': 0.1
  }, [
    'Cast poppers and stickbaits along the rocks at first light for trevally.',
    'Grouper sit tight to the rocks — use a strong leader and turn their heads fast.',
    'Clear water suits metal jigs; use a wire trace if tangigue are around.',
  ]),
  pier('Pier / jetty / breakwater', {
    'structure': 0.95,
    'reef': 0.3,
    'estuary': 0.3,
    'sandy': 0.2,
    'surf': 0.1
  }, [
    'Fish tight to the pilings and rocks for snapper and grouper on a bottom rig.',
    'Night sessions under the lights draw baitfish and the predators that hunt them.',
    'Drop live shrimp or squid along the structure on the tide change.',
  ]),
  river('River mouth / estuary', {
    'estuary': 0.95,
    'sandy': 0.5,
    'surf': 0.3,
    'structure': 0.2,
    'reef': 0.1
  }, [
    'Fish the outgoing tide where the river meets the sea — bait gets flushed out.',
    'Apahap (barramundi) love river mouths, especially after rain.',
    'Murky brackish water at night is catfish time — use smelly bait.',
  ]);

  const SpotType(this.label, this.habitat, this.tips);
  final String label;
  final Map<String, double> habitat;
  final List<String> tips;

  static SpotType byName(String? n) => SpotType.values
      .firstWhere((t) => t.name == n, orElse: () => SpotType.beach);
}

/// The area HookCast's tide and AI-read services cover (Subic / Zambales / Bataan).
bool inCoverage(double lat, double lon) =>
    lat >= 13.5 && lat <= 16.5 && lon >= 119 && lon <= 121.5;

/// Great-circle distance in km.
double distanceKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// Nearest built-in spot and its distance in km.
(Spot, double) nearestSeed(double lat, double lon) {
  Spot best = seedSpots.first;
  var bestD = double.infinity;
  for (final s in seedSpots) {
    final d = distanceKm(lat, lon, s.lat, s.lon);
    if (d < bestD) {
      best = s;
      bestD = d;
    }
  }
  return (best, bestD);
}

String formatKm(double km) => km < 1
    ? '${(km * 1000).round()} m'
    : km < 10
        ? '${km.toStringAsFixed(1)} km'
        : '${km.round()} km';

/// A spot at the angler's GPS position: borrows the nearest built-in spot's
/// water type and tips when it is close (within 15 km).
Spot gpsSpot(double lat, double lon) {
  final (near, km) = nearestSeed(lat, lon);
  final close = km <= 15;
  return Spot(
    'My location',
    close
        ? '${formatKm(km)} from ${near.name}'
        : 'GPS ${lat.toStringAsFixed(3)}, ${lon.toStringAsFixed(3)}',
    lat,
    lon,
    habitat: close
        ? near.habitat
        : const {
            'surf': 0.5,
            'sandy': 0.5,
            'reef': 0.4,
            'structure': 0.4,
            'estuary': 0.4
          },
    tips: close
        ? near.tips
        : const [
            'Save this place as your own spot (spot menu → Save my location) and pick its water type for better fish rankings.',
            'Fish the moving tide around dawn and dusk, and match your rig to the bottom.',
          ],
    kind: SpotKind.gps,
  );
}
