import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/car.dart';
import '../services/api_service.dart';

class CarProvider extends ChangeNotifier {
  List<Car> _cars = [];
  bool _isLoading = false;
  String? _error;
  final ApiService _apiService = ApiService();

  List<Car> get cars => _cars;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCars({Map<String, dynamic>? queryParameters}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getCars(queryParameters: queryParameters);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        _cars = data.map((json) => Car.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      _error = e.response?.data['message'] ?? e.message ?? 'Failed to fetch cars';
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Car?> fetchCar(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.getCar(id);
      if (response.statusCode == 200) {
        return Car.fromJson(response.data['data']);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return null;
  }

  Future<String?> addCar(Map<String, dynamic> carData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.createCar(carData);
      if (response.statusCode == 201) {
        // Refresh list
        await fetchCars();
        return null;
      }
      return 'Failed to add car';
    } on DioException catch (e) {
      return e.response?.data['message'] ?? e.message ?? 'An error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> updateCar(String id, Map<String, dynamic> carData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.updateCar(id, carData);
      if (response.statusCode == 200) {
        await fetchCars();
        return null;
      }
      return 'Failed to update car';
    } on DioException catch (e) {
      return e.response?.data['message'] ?? e.message ?? 'An error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> deleteCar(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.deleteCar(id);
      if (response.statusCode == 200) {
        _cars.removeWhere((car) => car.id == id);
        return null;
      }
      return 'Failed to delete car';
    } on DioException catch (e) {
      return e.response?.data['message'] ?? e.message ?? 'An error occurred';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
