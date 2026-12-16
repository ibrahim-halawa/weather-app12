/// A city returned by the geocoding search.
class City {
  const City({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.region,
  });

  final String name;
  final String? region;
  final String country;
  final double latitude;
  final double longitude;

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      region: json['admin1'] as String?,
      country: (json['country'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  /// "Region, Country" line shown under the city name.
  String get subtitle {
    final parts = <String>[];
    final regionName = region;
    if (regionName != null && regionName.isNotEmpty) parts.add(regionName);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(', ');
  }
}
