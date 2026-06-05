import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const baseUrl = 'http://127.0.0.1:8000/api';

  static Future<Dio> createDio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept'       : 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ));
  }
}