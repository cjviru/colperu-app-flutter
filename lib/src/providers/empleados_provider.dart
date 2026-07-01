import 'package:dio/dio.dart';
import '../pages/employees/employee_model.dart';
import 'api_provider.dart';

class EmpleadosProvider {
  final _dio = ApiProvider.dio;

  Future<List<Employee>> getAll() async {
    try {
      final res = await _dio.get('/empleados');
      final list = _toList(res.data);
      return list.map((e) => Employee.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  List _toList(dynamic data) {
    if (data is List) return data;
    if (data is Map) return (data['data'] ?? data['empleados'] ?? []) as List;
    return [];
  }

  Future<Employee> getById(String id) async {
    try {
      final res = await _dio.get('/empleados/$id');
      return Employee.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Employee> create(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/empleados', data: data);
      return Employee.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Employee> update(String id, Map<String, dynamic> data) async {
    try {
      final res = await _dio.patch('/empleados/$id', data: data);
      return Employee.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete('/empleados/$id');
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }
}
