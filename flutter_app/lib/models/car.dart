class Car {
  final String id;
  final String carName;
  final String carType;
  final num pricePerDay;
  final bool availability;
  final String description;
  final String? imageUrl;
  final List<String> features;

  Car({
    required this.id,
    required this.carName,
    required this.carType,
    required this.pricePerDay,
    required this.availability,
    required this.description,
    this.imageUrl,
    this.features = const [],
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['_id'] ?? '',
      carName: json['carName'] ?? '',
      carType: json['carType'] ?? '',
      pricePerDay: json['pricePerDay'] ?? 0,
      availability: json['availability'] ?? true,
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'],
      features: (json['features'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'carName': carName,
      'carType': carType,
      'pricePerDay': pricePerDay,
      'availability': availability,
      'description': description,
      'imageUrl': imageUrl,
      'features': features,
    };
  }
}
