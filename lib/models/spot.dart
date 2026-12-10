/// A fishing spot. Lat/lon feed every forecast API.
class Spot {
  final String name;
  final String area;
  final double lat;
  final double lon;
  const Spot(this.name, this.area, this.lat, this.lon);
}

/// Seed spots — centred on the Subic Bay Freeport Zone, then the wider
/// west-facing Zambales / Bataan coast. Coordinates are approximate shore
/// points; refine per real fishing marks later.
const List<Spot> seedSpots = <Spot>[
  Spot('Malawaan Park', 'SBFZ waterfront, Subic', 14.79, 120.28),
  Spot('Subic Bay Freeport', 'SBFZ, Olongapo', 14.80, 120.27),
  Spot('Camayan / Triboa', 'Bay mouth, SBFZ', 14.76, 120.24),
  Spot('Morong', 'Bataan', 14.68, 120.27),
  Spot('Pundaquit', 'San Antonio, Zambales', 14.94, 120.08),
  Spot('Botolan', 'Zambales', 15.28, 119.97),
  Spot('Iba', 'Zambales', 15.33, 119.97),
];
