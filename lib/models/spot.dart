/// A fishing spot. Lat/lon feed every forecast API. [habitat] describes the
/// water (used to bias which species are likely there) and [tips] are local,
/// spot-specific pointers shown on the Fish tab.
///
/// habitat keys: estuary, reef, structure, surf, sandy (0..1 each).
class Spot {
  final String name;
  final String area;
  final double lat;
  final double lon;
  final Map<String, double> habitat;
  final List<String> tips;
  final SpotKind kind;

  /// Water type of a saved spot (null for built-in and GPS spots).
  final String? type;
  const Spot(
    this.name,
    this.area,
    this.lat,
    this.lon, {
    this.habitat = const {},
    this.tips = const [],
    this.kind = SpotKind.builtIn,
    this.type,
  });

  /// Identity for the spot picker and the saved "last spot".
  String get key => '${kind.name}:$name';

  @override
  bool operator ==(Object other) => other is Spot && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

/// Where a spot comes from: the built-in list, the phone's GPS, or one the
/// angler saved.
enum SpotKind { builtIn, gps, saved }

/// Seed spots — centred on the Subic Bay Freeport Zone, then the wider
/// west-facing Zambales / Bataan coast. Coordinates are approximate shore
/// points; refine per real fishing marks later.
const List<Spot> seedSpots = <Spot>[
  Spot(
    'Malawaan Park',
    'SBFZ waterfront, Subic',
    14.79,
    120.28,
    habitat: {
      'structure': 0.9,
      'reef': 0.4,
      'estuary': 0.3,
      'surf': 0.2,
      'sandy': 0.3
    },
    tips: [
      'Fish the breakwater rocks and waterfront ledges for lapu-lapu (grouper) and maya-maya (snapper) on a bottom rig.',
      'Night sessions tight to the structure with live shrimp or squid are prime.',
      'At first light, cast lures along the drop-off for talakitok.',
    ],
  ),
  Spot(
    'Subic Bay Freeport',
    'SBFZ, Olongapo',
    14.80,
    120.27,
    habitat: {
      'structure': 0.9,
      'estuary': 0.5,
      'reef': 0.3,
      'sandy': 0.3,
      'surf': 0.1
    },
    tips: [
      'Work the piers, pilings and harbour structure for grouper, snapper and kitang.',
      'The nearby Kalaklan / Sta. Rita river mouths hold apahap (barramundi) on the tide change.',
      'Protected water — a solid option on windy amihan days.',
    ],
  ),
  Spot(
    'Camayan / Triboa',
    'Bay mouth, SBFZ',
    14.76,
    120.24,
    habitat: {
      'reef': 0.9,
      'surf': 0.5,
      'structure': 0.3,
      'sandy': 0.2,
      'estuary': 0.2
    },
    tips: [
      'Rocky reef points — cast poppers and stickbaits for talakitok at first light.',
      'Clearer water suits tangigue (use a wire trace) and parrotfish over the reef.',
      'Grouper sit tight to the rocks — turn their heads fast so they can’t hole up.',
    ],
  ),
  Spot(
    'Morong',
    'Bataan',
    14.68,
    120.27,
    habitat: {
      'surf': 0.8,
      'estuary': 0.6,
      'sandy': 0.6,
      'reef': 0.2,
      'structure': 0.1
    },
    tips: [
      'Surf beach — read the gutters and sandbars for talakitok and bisugo.',
      'The river mouth is a barramundi (apahap) spot on a moving tide.',
      'Bottom rigs with shrimp or cut bait work the sandy stretches.',
    ],
  ),
  Spot(
    'Pundaquit',
    'San Antonio, Zambales',
    14.94,
    120.08,
    habitat: {
      'reef': 0.8,
      'surf': 0.7,
      'sandy': 0.3,
      'structure': 0.2,
      'estuary': 0.2
    },
    tips: [
      'Cast the rocky points, or run out to Capones / Camara islands for trevally and mackerel.',
      'Clear water here — fish early before the afternoon wind builds.',
      'Metal jigs and spoons shine around the island edges.',
    ],
  ),
  Spot(
    'Botolan',
    'Zambales',
    15.28,
    119.97,
    habitat: {
      'estuary': 0.8,
      'surf': 0.7,
      'sandy': 0.7,
      'reef': 0.2,
      'structure': 0.1
    },
    tips: [
      'The Bucao and Maloma river mouths are top apahap (barramundi) and catfish water — especially after rain.',
      'Surf-fish the open beach for talakitok and bisugo on a moving tide.',
      'Murky brackish water favours catfish on smelly bait at night.',
    ],
  ),
  Spot(
    'Iba',
    'Zambales',
    15.33,
    119.97,
    habitat: {
      'surf': 0.8,
      'sandy': 0.8,
      'estuary': 0.5,
      'reef': 0.2,
      'structure': 0.1
    },
    tips: [
      'Long surf beach — spread out and fish the deeper gutters.',
      'The river mouth holds apahap; the sandy bottom gives bisugo and threadfin bream.',
      'Dawn and dusk on a moving tide are your best windows.',
    ],
  ),
];
