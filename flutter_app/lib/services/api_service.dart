import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  late Dio _dio;
  
  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: Constants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptor to add token to requests
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(Constants.tokenKey);
        
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        // Handle errors globally if needed
        return handler.next(e);
      },
    ));
  }

  // Auth
  Future<Response> login(String email, String password) async {
    return _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<Response> register(String name, String email, String password, {String role = 'user'}) async {
    return _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    });
  }

  Future<Response> getMe() async {
    return _dio.get('/auth/me');
  }

  // Cars
  Future<Response> getCars({Map<String, dynamic>? queryParameters}) async {
    return _dio.get('/cars', queryParameters: queryParameters);
  }

  Future<Response> getCar(String id) async {
    return _dio.get('/cars/$id');
  }

  // Bookings
  Future<Response> createBooking(Map<String, dynamic> data) async {
    return _dio.post('/bookings', data: data);
  }

  Future<Response> getMyBookings() async {
    return _dio.get('/bookings/my-bookings');
  }

  Future<Response> getAllBookings() async {
    return _dio.get('/bookings');
  }

  // Admin
  Future<Response> getUsers() async {
    return _dio.get('/auth/users');
  }

  Future<Response> deleteUser(String id) async {
    return _dio.delete('/auth/users/$id');
  }

  Future<Response> getStats() async {
    return _dio.get('/reports/stats');
  }

  Future<Response> updateBooking(String id, String status) async {
    return _dio.put('/bookings/$id', data: {'status': status});
  }

  Future<Response> deleteBooking(String id) async {
    return _dio.delete('/bookings/$id');
  }

  Future<Response> createCar(Map<String, dynamic> data) async {
    return _dio.post('/cars', data: data);
  }

  Future<Response> updateCar(String id, Map<String, dynamic> data) async {
    return _dio.put('/cars/$id', data: data);
  }

  Future<Response> deleteCar(String id) async {
    return _dio.delete('/cars/$id');
  }
}
