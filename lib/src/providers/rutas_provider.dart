import 'package:dio/dio.dart';
import '../pages/routes/ruta_model.dart';
import 'api_provider.dart';

class RutasProvider {
  final _dio = ApiProvider.dio;

  Future<List<Ruta>> getAll() async {
    try {
      final res  = await _dio.get('/rutas');
      final list = _toList(res.data);
      return list.map((e) => Ruta.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Ruta> create(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/rutas', data: data);
      return Ruta.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Ruta> update(String id, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/rutas/$id', data: data);
      return Ruta.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete('/rutas/$id');
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  List _toList(dynamic data) {
    if (data is List) return data;
    if (data is Map) return (data['data'] ?? data['rutas'] ?? []) as List;
    return [];
  }
}
