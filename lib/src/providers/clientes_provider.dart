import 'package:dio/dio.dart';
import '../pages/clients/clientscontroller.dart';
import 'api_provider.dart';

class ClientesProvider {
  final _dio = ApiProvider.dio;

  Future<List<Cliente>> getAll() async {
    try {
      final res = await _dio.get('/clientes');
      final list = _toList(res.data);
      return list.map((e) => Cliente.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  List _toList(dynamic data) {
    if (data is List) return data;
    if (data is Map) return (data['data'] ?? data['clientes'] ?? []) as List;
    return [];
  }

  Future<Cliente> getById(String id) async {
    try {
      final res = await _dio.get('/clientes/$id');
      return Cliente.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Cliente> create(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/clientes', data: data);
      return Cliente.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Cliente> update(String id, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/clientes/$id', data: data);
      return Cliente.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete('/clientes/$id');
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }
}
