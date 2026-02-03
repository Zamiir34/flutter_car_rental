import 'package:flutter_app/models/car.dart';

class Booking {
  final String id;
  final String userId;
  final String carId;
  final DateTime startDate;
  final DateTime endDate;
  final num totalPrice;
  final String bookingStatus;
  final Car? car; // For populated car data

  Booking({
    required this.id,
    required this.userId,
    required this.carId,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    required this.bookingStatus,
    this.car,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['_id'] ?? '',
      userId: json['userId'] is Map ? json['userId']['_id'] : (json['userId'] ?? ''),
      carId: json['carId'] is Map ? json['carId']['_id'] : (json['carId'] ?? ''),
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'] ?? '') ?? DateTime.now(),
      totalPrice: json['totalPrice'] ?? 0,
      bookingStatus: json['bookingStatus'] ?? 'pending',
      car: json['carId'] is Map ? Car.fromJson(json['carId']) : null,
    );
  }
}
