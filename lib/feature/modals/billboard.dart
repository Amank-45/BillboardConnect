// lib/models/billboard.dart
class Billboard {
  final String Location;
  final double latitude;
  final double longitude;
  final double height;
  final double width;
  final double price;
  final double priceAfterCommission;
  final String status;

  Billboard({
    required this.Location,
    required this.latitude,
    required this.longitude,
    required this.height,
    required this.width,
    required this.price,
    required this.priceAfterCommission,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'name': Location,
      'latitude': latitude,
      'longitude': longitude,
      'height': height,
      'width': width,
      'price': price,
      'price_after_commission': priceAfterCommission,
      'status': status,
      'search_name': Location.toLowerCase().trim(),
    };
  }

  factory Billboard.fromMap(Map<String, dynamic> map) {
    return Billboard(
      Location: map['name'] ?? '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      height: (map['height'] ?? 0).toDouble(),
      width: (map['width'] ?? 0).toDouble(),
      price: (map['price'] ?? 0).toDouble(),
      priceAfterCommission: (map['price_after_commission'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
    );
  }
}
