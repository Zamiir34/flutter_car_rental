import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/booking.dart';
import '../services/api_service.dart';

class BookingProvider extends ChangeNotifier {
  List<Booking> _bookings = [];
  bool _isLoading = false;
  String? _error;
  final ApiService _apiService = ApiService();

  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchMyBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getMyBookings();
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        _bookings = data.map((json) => Booking.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? e.message ?? 'Failed to fetch bookings';
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getAllBookings();
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        _bookings = data.map((json) => Booking.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? e.message ?? 'Failed to fetch bookings';
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Revised approach: I'll implement createBooking and cancelBooking first.
  
  Future<String?> createBooking(Map<String, dynamic> bookingData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.createBooking(bookingData);
      if (response.statusCode == 201) {
        return null;
      }
      return 'Failed to create booking';
    } on DioException catch (e) {
      return e.response?.data['message'] ?? e.message ?? 'An error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> cancelBooking(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.deleteBooking(id);
      if (response.statusCode == 200) {
        _bookings.removeWhere((booking) => booking.id == id);
        return null;
      }
      return 'Failed to cancel booking';
    } on DioException catch (e) {
      return e.response?.data['message'] ?? e.message ?? 'An error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<String?> updateBookingStatus(String id, String status) async {
    try {
      final response = await _apiService.updateBooking(id, status);
      if (response.statusCode == 200) {
        // Refresh all bookings to show updated state
        await fetchAllBookings();
        return null;
      }
      return 'Failed to update status';
    } catch (e) {
      return e.toString();
    }
  }
}
