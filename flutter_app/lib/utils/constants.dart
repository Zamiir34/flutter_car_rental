import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class Constants {
  // Use 10.0.2.2 for Android Emulator, localhost for others (Windows/iOS emulator/Web)
  static String get baseUrl {
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://localhost:5000/api';
  }
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
}
