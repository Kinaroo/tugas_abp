class FactorySite {
  const FactorySite({
    required this.id,
    required this.name,
    required this.centerLat,
    required this.centerLng,
    required this.radiusMeters,
    this.address,
  });

  final String id;
  final String name;
  final double centerLat;
  final double centerLng;
  final double radiusMeters;
  final String? address;

  factory FactorySite.fromMap(String id, Map<String, dynamic> data) {
    return FactorySite(
      id: id,
      name: data['name'] as String? ?? '',
      centerLat: (data['centerLat'] as num?)?.toDouble() ?? 0,
      centerLng: (data['centerLng'] as num?)?.toDouble() ?? 0,
      radiusMeters: (data['radiusMeters'] as num?)?.toDouble() ?? 500,
      address: data['address'] as String?,
    );
  }
}
