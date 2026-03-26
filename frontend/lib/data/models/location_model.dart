class Location {
  final int? locationId;
  final String wilaya;

  Location({this.locationId, required this.wilaya});

  factory Location.fromMap(Map<String, dynamic> json) => Location(
        locationId: json['location_id'] as int?,
        wilaya: json['wilaya'],
      );

  Map<String, dynamic> toMap() => {
        if (locationId != null) 'location_id': locationId,
        'wilaya': wilaya,
      };
}
