import 'dart:convert';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:3000/api'));

  // 1. Create a quick temp user to test
  final email = 'test_${DateTime.now().millisecondsSinceEpoch}@example.com';
  final password = 'password123';

  print('Registering $email...');
  try {
    await dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'role': 'delivery',
      'first_name': 'Test',
      'last_name': 'Driver',
      'phone': '1234567890'
    });
  } catch (e) {
    print('Register fail: $e');
  }

  // 2. Login
  print('Logging in...');
  String token = '';
  try {
    final loginRes = await dio
        .post('/auth/login', data: {'email': email, 'password': password});
    token = loginRes.data['data']['token'];
  } catch (e) {
    if (e is DioException) {
      print('Login fail: ${e.response?.data}');
    } else {
      print('Login fail: $e');
    }
    return;
  }

  // 3. Get profile
  print('Getting profile...');
  try {
    final profileRes = await dio.get('/driver/profile',
        options: Options(headers: {'Authorization': 'Bearer $token'}));
    print('Profile response:');
    print(jsonEncode(profileRes.data));
  } catch (e) {
    if (e is DioException) {
      print('Profile fail: ${e.response?.data}');
    } else {
      print('Profile fail: $e');
    }
  }
}
