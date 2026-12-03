class Geo {
  const Geo({required this.lat, required this.lng});

  factory Geo.fromJson(Map<String, dynamic> json) {
    return Geo(
      lat: double.parse(json['lat'] as String),
      lng: double.parse(json['lng'] as String),
    );
  }

  final double lat;
  final double lng;

  Map<String, dynamic> toJson() {
    return {'lat': lat.toString(), 'lng': lng.toString()};
  }
}
