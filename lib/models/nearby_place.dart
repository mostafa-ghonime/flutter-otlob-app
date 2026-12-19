/// A real restaurant, as OpenStreetMap holds it.
///
/// This is not a [Product] and deliberately does not pretend to be one: it has
/// no price, no photograph and no menu, because the source has none of those.
/// Turning one of these into a card that shows a price would be inventing data,
/// so the screen shows what the source actually knows.
class NearbyPlace {
  const NearbyPlace({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.street,
    this.houseNumber,
    this.area,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;

  /// The street the door is on, when the source records one.
  final String? street;

  final String? houseNumber;

  /// The district, which is what a person in Cairo uses instead of a postcode.
  final String? area;

  /// The second line of an address: street and number when there is one,
  /// otherwise the district, otherwise nothing at all rather than a dash.
  String? get addressLine {
    final String? line = switch ((street, houseNumber)) {
      (final String s, final String n) => '$n $s',
      (final String s, null) => s,
      _ => null,
    };
    if (line == null) return area;
    if (area == null) return line;
    return '$line, $area';
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'lat': latitude,
    'lon': longitude,
    'street': street,
    'house': houseNumber,
    'area': area,
  };

  static NearbyPlace? fromJson(Map<String, Object?> json) {
    final Object? id = json['id'];
    final Object? name = json['name'];
    final Object? lat = json['lat'];
    final Object? lon = json['lon'];
    if (id is! String || name is! String || lat is! num || lon is! num) {
      return null;
    }
    return NearbyPlace(
      id: id,
      name: name,
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
      street: json['street'] as String?,
      houseNumber: json['house'] as String?,
      area: json['area'] as String?,
    );
  }
}
