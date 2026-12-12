/// A target species for the Subic Bay / Zambales / Bataan shore, with the
/// tackle & bait that work for it and preference weights used to score how
/// likely it is to be active given today's conditions.
class Species {
  final String local; // Filipino / local name
  final String english;
  final String habitat;
  final String method;
  final List<String> lures;
  final List<String> baits;
  final String bestWindow;
  final String hook; // suggested hook size
  final String sinker; // suggested sinker weight (grams)
  final String imageUrl; // open-licensed photo (Wikimedia Commons)
  final String wikiUrl; // species page for "learn more"
  final Map<String, double> habitats; // water-type affinity (0..1)

  // Preference weights (0..1 unless noted) used by SpeciesScore.
  final double lowLight; // likes dawn/dusk/night
  final double tideMove; // likes moving / spring tides
  final double idealWave; // preferred swell height (m)
  final double waveTol; // tolerance band (m)
  final double clarity; // +1 wants clear water, -1 likes murky, 0 neutral
  final double amihan; // boost during NE monsoon (Dec–Feb)
  final int baseline; // how common on this coast (0..100)

  const Species(
    this.local,
    this.english, {
    required this.habitat,
    required this.method,
    this.lures = const [],
    required this.baits,
    required this.bestWindow,
    required this.hook,
    required this.sinker,
    this.imageUrl = '',
    this.wikiUrl = '',
    this.habitats = const {},
    required this.lowLight,
    required this.tideMove,
    required this.idealWave,
    required this.waveTol,
    required this.clarity,
    required this.amihan,
    required this.baseline,
  });
}

/// Realistic shore / surf / rock / estuary catches for the west-facing
/// Zambales–Bataan coast and the Subic Bay Freeport.
const List<Species> zambalesSpecies = <Species>[
  Species(
    'Talakitok',
    'Giant Trevally / jacks',
    habitat: 'Surf, rocky points, islands (Grande, Chiquita)',
    method:
        'Cast lures across current seams off points; fast, erratic retrieve.',
    lures: ['Poppers', 'Stickbaits', 'Metal jigs', 'Spoons'],
    baits: ['Live sardine', 'Squid'],
    bestWindow: 'Dawn & dusk on a moving tide',
    hook: '3/0–5/0 (strong)',
    sinker: '20–40 g (none when casting lures)',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/e/ed/Caranx_ignobilis.jpg/330px-Caranx_ignobilis.jpg',
    wikiUrl: 'https://en.wikipedia.org/wiki/Giant_trevally',
    habitats: {
      'surf': 0.9,
      'reef': 0.7,
      'structure': 0.4,
      'estuary': 0.3,
      'sandy': 0.2
    },
    lowLight: 0.9,
    tideMove: 0.9,
    idealWave: 0.8,
    waveTol: 0.7,
    clarity: 0.3,
    amihan: 0.6,
    baseline: 55,
  ),
  Species(
    'Apahap',
    'Barramundi / sea bass',
    habitat: 'River mouths, estuaries, mangroves (Kalaklan, Sta. Rita)',
    method: 'Work soft plastics / jerkbaits along current edges and structure.',
    lures: ['Soft plastics', 'Minnow jerkbaits', 'Paddletails'],
    baits: ['Live shrimp', 'Live mullet'],
    bestWindow: 'Tide change, night & low light',
    hook: '2/0–4/0 (worm/live)',
    sinker: '7–20 g (light, estuary)',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/5/50/Lates_calcarifer%2C_2014-09-19a.jpg/330px-Lates_calcarifer%2C_2014-09-19a.jpg',
    wikiUrl: 'https://en.wikipedia.org/wiki/Barramundi',
    habitats: {
      'estuary': 1.0,
      'structure': 0.5,
      'surf': 0.3,
      'sandy': 0.3,
      'reef': 0.1
    },
    lowLight: 1.0,
    tideMove: 1.0,
    idealWave: 0.3,
    waveTol: 0.5,
    clarity: -0.2,
    amihan: 0.2,
    baseline: 46,
  ),
  Species(
    'Lapu-lapu',
    'Grouper',
    habitat: 'Breakwaters, piers, rocky bottom',
    method:
        'Bottom rig tight to structure — turn its head fast so it can\'t hole up.',
    lures: ['Soft plastics worked near rocks'],
    baits: ['Live shrimp', 'Squid', 'Cut fish'],
    bestWindow: 'Slack-to-moving tide, night',
    hook: '2/0–4/0 (short shank)',
    sinker: '20–40 g (hold near rocks)',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/5/59/Baltimore_Aquarium_-_Mycteroperca_microlepis_-_05.jpg/330px-Baltimore_Aquarium_-_Mycteroperca_microlepis_-_05.jpg',
    wikiUrl: 'https://en.wikipedia.org/wiki/Grouper',
    habitats: {
      'structure': 0.9,
      'reef': 0.8,
      'estuary': 0.3,
      'sandy': 0.2,
      'surf': 0.2
    },
    lowLight: 0.7,
    tideMove: 0.5,
    idealWave: 0.4,
    waveTol: 0.6,
    clarity: 0.1,
    amihan: 0.3,
    baseline: 50,
  ),
  Species(
    'Maya-maya',
    'Red snapper',
    habitat: 'Deeper bottom near reef / structure',
    method: 'Fresh bait on a bottom rig; fish the drift over structure.',
    baits: ['Squid', 'Cut fish', 'Sardine'],
    bestWindow: 'Night on a moving tide',
    hook: '2/0–4/0',
    sinker: '30–60 g (reach the bottom)',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d6/Lutjanus_argentimaculatus_Taiwan.png/330px-Lutjanus_argentimaculatus_Taiwan.png',
    wikiUrl: 'https://en.wikipedia.org/wiki/Mangrove_red_snapper',
    habitats: {
      'reef': 0.7,
      'structure': 0.7,
      'estuary': 0.3,
      'sandy': 0.3,
      'surf': 0.3
    },
    lowLight: 0.9,
    tideMove: 0.7,
    idealWave: 0.5,
    waveTol: 0.7,
    clarity: 0.2,
    amihan: 0.4,
    baseline: 45,
  ),
  Species(
    'Tangigue',
    'Spanish mackerel',
    habitat: 'Drop-offs & clearer water, pelagic',
    method: 'Fast retrieve or troll — ALWAYS use a wire trace (razor teeth).',
    lures: ['Metal spoons', 'Metal jigs', 'Sinking stickbaits'],
    baits: ['Live garfish', 'Live sardine'],
    bestWindow: 'Early morning in clearer water',
    hook: '2/0–4/0 + wire trace',
    sinker: 'none–20 g (free-line or light)',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/5/5e/Sccom_u0.gif',
    wikiUrl: 'https://en.wikipedia.org/wiki/Narrow-barred_Spanish_mackerel',
    habitats: {
      'surf': 0.7,
      'reef': 0.6,
      'sandy': 0.3,
      'structure': 0.2,
      'estuary': 0.1
    },
    lowLight: 0.6,
    tideMove: 0.6,
    idealWave: 0.6,
    waveTol: 0.6,
    clarity: 1.0,
    amihan: 0.5,
    baseline: 40,
  ),
  Species(
    'Danggit / Samaral',
    'Rabbitfish',
    habitat: 'Reef, rocky and weedy shallows',
    method:
        'Light line, small hooks, a little berley — handle spines carefully.',
    baits: ['Seaweed (lumot)', 'Bread', 'Small shrimp'],
    bestWindow: 'Daytime, calmer water',
    hook: '#8–#12 (small)',
    sinker: '5–15 g (light)',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8e/2_Siganus_rivulatus_Creta2011_7597c.JPG/330px-2_Siganus_rivulatus_Creta2011_7597c.JPG',
    wikiUrl: 'https://en.wikipedia.org/wiki/Rabbitfish',
    habitats: {
      'reef': 0.9,
      'structure': 0.4,
      'sandy': 0.2,
      'surf': 0.2,
      'estuary': 0.1
    },
    lowLight: 0.2,
    tideMove: 0.4,
    idealWave: 0.3,
    waveTol: 0.4,
    clarity: 0.4,
    amihan: 0.1,
    baseline: 42,
  ),
  Species(
    'Kanduli / Hito',
    'Catfish',
    habitat: 'Brackish river mouths, murky water',
    method: 'Bottom rig, smelly bait, sit and wait — mind the pectoral spines.',
    baits: ['Shrimp', 'Worms', 'Cut bait'],
    bestWindow: 'Night, after rain, murky water',
    hook: '1/0–3/0',
    sinker: '15–30 g (anchor bottom)',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e8/Clarias_batrachus-ZOO.Brno.jpg/330px-Clarias_batrachus-ZOO.Brno.jpg',
    wikiUrl: 'https://en.wikipedia.org/wiki/Walking_catfish',
    habitats: {
      'estuary': 1.0,
      'sandy': 0.5,
      'structure': 0.2,
      'surf': 0.1,
      'reef': 0.0
    },
    lowLight: 0.8,
    tideMove: 0.5,
    idealWave: 0.2,
    waveTol: 0.4,
    clarity: -1.0,
    amihan: -0.1,
    baseline: 36,
  ),
  Species(
    'Bisugo',
    'Threadfin bream',
    habitat: 'Sandy / muddy bottom',
    method: 'Light bottom rig with small hooks and strip bait.',
    baits: ['Squid strips', 'Shrimp'],
    bestWindow: 'Day or night on a moving tide',
    hook: '#4–#8 (small)',
    sinker: '15–30 g',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f3/Nemipterus_furcosus_JNC1121.JPG/330px-Nemipterus_furcosus_JNC1121.JPG',
    wikiUrl: 'https://en.wikipedia.org/wiki/Nemipterus',
    habitats: {
      'sandy': 0.9,
      'estuary': 0.3,
      'reef': 0.3,
      'structure': 0.2,
      'surf': 0.2
    },
    lowLight: 0.3,
    tideMove: 0.6,
    idealWave: 0.4,
    waveTol: 0.6,
    clarity: 0.2,
    amihan: 0.2,
    baseline: 38,
  ),
  Species(
    'Kitang',
    'Spadefish / scat',
    habitat: 'Pilings, jetties, brackish structure',
    method: 'Small baits fished close to pilings and posts.',
    baits: ['Shrimp', 'Bread', 'Seaweed'],
    bestWindow: 'Daytime, moving tide',
    hook: '#6–#10 (small)',
    sinker: '10–20 g',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7a/Scatophagus_argus.jpg/330px-Scatophagus_argus.jpg',
    wikiUrl: 'https://en.wikipedia.org/wiki/Scatophagus_argus',
    habitats: {
      'structure': 0.8,
      'estuary': 0.7,
      'reef': 0.2,
      'sandy': 0.2,
      'surf': 0.1
    },
    lowLight: 0.3,
    tideMove: 0.5,
    idealWave: 0.3,
    waveTol: 0.4,
    clarity: 0.1,
    amihan: 0.1,
    baseline: 33,
  ),
  Species(
    'Molmol / Aligasin',
    'Parrotfish',
    habitat: 'Reef and rocky edges',
    method: 'Small baited hooks worked over reef and rubble.',
    baits: ['Shrimp', 'Crab', 'Seaweed'],
    bestWindow: 'Daytime, calmer water',
    hook: '#4–#8 (small)',
    sinker: '10–20 g',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f3/Stoplight-parrotfish.jpg/330px-Stoplight-parrotfish.jpg',
    wikiUrl: 'https://en.wikipedia.org/wiki/Parrotfish',
    habitats: {
      'reef': 1.0,
      'structure': 0.3,
      'surf': 0.2,
      'sandy': 0.1,
      'estuary': 0.1
    },
    lowLight: 0.2,
    tideMove: 0.4,
    idealWave: 0.3,
    waveTol: 0.4,
    clarity: 0.4,
    amihan: 0.1,
    baseline: 32,
  ),
];
