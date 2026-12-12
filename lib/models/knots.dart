/// A fishing knot with where it's used and step-by-step tying instructions.
class Knot {
  final String name;
  final String use; // one-line "what it's for"
  final String best; // when to reach for it
  final List<String> steps;
  final int wraps; // coil count for the diagram
  final String kind; // which knot the diagram draws: fg|uni|loop|palomar|clinch
  const Knot(this.name,
      {required this.use,
      required this.best,
      required this.steps,
      required this.kind,
      this.wraps = 5});
}

/// The core knots for shore / lure fishing on this coast.
const List<Knot> fishingKnots = <Knot>[
  Knot(
    'FG Knot',
    kind: 'fg',
    wraps: 7,
    use: 'Braid main line → mono/fluoro leader',
    best:
        'The go-to for casting lures — slim enough to run through the guides.',
    steps: [
      'Hold the braid tight (loop it round your hand or a rod butt) under tension.',
      'Lay the leader over the braid and make 20+ alternating wraps of braid around the leader (over, under, over…).',
      'Pinch the wraps, then lock them with 4–5 half-hitches of the braid tag around the leader.',
      'Trim the leader tag close. Add 3–4 more half-hitches with the braid for insurance.',
      'Moisten and seat everything tight, then trim the braid tag.',
    ],
  ),
  Knot(
    'Uni Knot',
    kind: 'uni',
    wraps: 6,
    use: 'Line → hook, swivel or snap (and line→line as a Double Uni)',
    best: 'The all-rounder — easy to tie, holds well in mono and braid.',
    steps: [
      'Run the line through the hook eye and double back, making a loop alongside the standing line.',
      'Wrap the tag end through the loop and around both lines 5–6 times (6–7 for braid).',
      'Moisten the knot.',
      'Pull the tag to snug the coils, then slide the knot down tight to the eye.',
      'Trim the tag. For line-to-line, tie a Uni on each line and pull them together (Double Uni).',
    ],
  ),
  Knot(
    'Non-Slip Loop Knot',
    kind: 'loop',
    wraps: 4,
    use: 'Line → minnow / stickbait / snap — a loop that lets the lure swing',
    best: 'For minnows and hard lures: the open loop gives a livelier action.',
    steps: [
      'Make an overhand knot in the line, leaving it loose, and pass the tag through the lure eye.',
      'Bring the tag back through that overhand loop.',
      'Wrap the tag around the standing line 4–5 times.',
      'Pass the tag back down through the overhand loop again (same side it came out).',
      'Moisten, then pull the tag and standing line to seat it — leave a small loop. Trim.',
    ],
  ),
  Knot(
    'Palomar Knot',
    kind: 'palomar',
    wraps: 3,
    use: 'Line → hook, snap or swivel — very strong, quick',
    best:
        'Best strength in braid; ideal for tying on snaps and jig heads fast.',
    steps: [
      'Double about 15 cm of line and pass the loop through the eye (or snap).',
      'Tie a loose overhand knot with the doubled line — the hook/snap hangs in the loop.',
      'Pass the loop over the hook / snap entirely.',
      'Moisten, then pull the standing line and tag together to seat it.',
      'Trim the tag close.',
    ],
  ),
  Knot(
    'Improved Clinch',
    kind: 'clinch',
    wraps: 6,
    use: 'Line → hook or snap swivel',
    best: 'A classic, reliable bait-fishing knot in mono up to ~10 kg.',
    steps: [
      'Thread the line through the eye and wrap the tag 5–7 times around the standing line.',
      'Pass the tag through the small loop just above the eye.',
      'Then pass it through the big loop you just formed.',
      'Moisten and pull the standing line to coil it down neatly to the eye.',
      'Trim the tag.',
    ],
  ),
];

/// Quick "which knot when" pointers.
const List<String> knotTips = [
  'Braid to leader: FG knot for casting lures (slimmest), or a Double Uni if you want a faster tie.',
  'Snaps for quick lure changes: Palomar or Uni to the snap, then clip minnows/spoons on and off.',
  'Minnows & stickbaits: a Non-Slip Loop knot gives the best swimming action.',
  'Tangigue / toothy fish: add a short wire or heavy-fluoro trace — no knot survives those teeth.',
  'Always moisten every knot before you pull it tight, or the friction weakens the line.',
];
