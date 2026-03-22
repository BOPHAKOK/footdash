// lib/features/auth/data/auth_repository.dart
import 'package:dio/dio.dart';

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String name;
  final String email;
  final String role;
  final bool verified;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.verified,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        accessToken: j['accessToken'],
        refreshToken: j['refreshToken'],
        userId: j['userId'],
        name: j['name'],
        email: j['email'],
        role: j['role'],
        verified: j['verified'] ?? false,
      );
}

class AuthRepository {
  final Dio _dio;
  const AuthRepository(this._dio);

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return AuthResponse.fromJson(res.data);
  }

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
    return AuthResponse.fromJson(res.data);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
  }

  Future<void> sendOtp(String phone) async {
    await _dio.post('/auth/otp/send', data: {'phone': phone});
  }

  Future<void> verifyOtp(String phone, String code) async {
    await _dio.post('/auth/otp/verify', data: {'phone': phone, 'code': code});
  }
}
