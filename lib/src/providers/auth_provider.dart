import 'package:dio/dio.dart';
import 'api_provider.dart';


class AuthProvider {
  final _dio = ApiProvider.dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await _dio.post('/login', data: {
        'email':    email,
        'password': password,
      });
      return res.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<void> changePassword(String current, String newPass) async {
    try {
      await _dio.post('/auth/cambiar-password', data: {
        'current_password': current,
        'new_password':     newPass,
      });
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }
}
