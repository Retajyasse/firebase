import 'package:dio/dio.dart';

class AuthService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  Future<String> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          "username": username,
          "password": password,
        },
      );

      print("RESPONSE: ${response.data}");

      return response.data['accessToken'];
    } on DioException catch (e) {
      print("ERROR: ${e.response?.data}");
      throw e.response?.data['message'] ?? "Invalid credentials";
    }
  }
}