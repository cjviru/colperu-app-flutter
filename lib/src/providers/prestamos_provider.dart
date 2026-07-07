import 'package:dio/dio.dart';
import '../pages/clients/models/prestamo_model.dart';
import 'api_provider.dart';

class PrestamosProvider {
  final _dio = ApiProvider.dio;

  // ── Préstamos ──────────────────────────────────────────────────────────────

  Future<List<Prestamo>> getByCliente(String clienteId) async {
    try {
      final res     = await _dio.get('/clientes/$clienteId');
      final raw     = res.data as Map<String, dynamic>;
      final data    = raw.containsKey('data') && raw['data'] is Map
          ? raw['data'] as Map<String, dynamic>
          : raw;
      final rawList = (data['prestamos'] as List?) ?? [];
      if (rawList.isEmpty) return [];
      // Intentar fetch individual para obtener estado actualizado;
      // si falla, usar los datos embebidos del cliente.
      try {
        final ids = rawList
            .map((e) => (e as Map<String, dynamic>)['id'].toString())
            .toList();
        return await Future.wait(ids.map((id) => getById(id)));
      } catch (_) {
        return rawList
            .map((e) => Prestamo.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Prestamo> getById(String id) async {
    try {
      final res = await _dio.get('/prestamos/$id');
      final raw = res.data as Map<String, dynamic>;
      final Map<String, dynamic> json;
      if (raw.containsKey('prestamo') && raw['prestamo'] is Map) {
        json = raw['prestamo'] as Map<String, dynamic>;
      } else if (raw.containsKey('data') && raw['data'] is Map) {
        json = raw['data'] as Map<String, dynamic>;
      } else {
        json = raw;
      }
      final prestamo = Prestamo.fromJson(json);
      if (prestamo.id.isEmpty || prestamo.id == 'null') {
        throw 'Respuesta inesperada del servidor';
      }
      return prestamo;
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Prestamo> create(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/prestamos', data: data);
      final raw = res.data as Map<String, dynamic>;
      final Map<String, dynamic> json;
      if (raw.containsKey('prestamo') && raw['prestamo'] is Map) {
        json = raw['prestamo'] as Map<String, dynamic>;
      } else if (raw.containsKey('data') && raw['data'] is Map) {
        json = raw['data'] as Map<String, dynamic>;
      } else {
        json = raw;
      }
      return Prestamo.fromJson(json);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete('/prestamos/$id');
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<void> cancelar(String id) async {
    try {
      await _dio.patch('/prestamos/$id', data: {'estado': 'cancelado'});
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  // ── Cuotas ─────────────────────────────────────────────────────────────────

  Future<List<Cuota>> getCuotas(String prestamoId) async {
    try {
      final res = await _dio.get('/prestamos/$prestamoId/cuotas');
      final list = _toList(res.data);
      return list.map((e) => Cuota.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  List _toList(dynamic data) {
    if (data is List) return data;
    if (data is Map) return (data['data'] ?? data['cuotas'] ?? []) as List;
    return [];
  }

  Future<Cuota> createCuota(String prestamoId, Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/prestamos/$prestamoId/cuotas', data: data);
      final raw  = res.data as Map<String, dynamic>;
      final json = raw.containsKey('cuota')
          ? raw['cuota'] as Map<String, dynamic>
          : raw;
      return Cuota.fromJson(json);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }

  Future<Cuota> updateCuota(String prestamoId, int cuotaId, Map<String, dynamic> data) async {
    try {
      final res  = await _dio.patch('/prestamos/$prestamoId/cuotas/$cuotaId', data: data);
      final raw  = res.data as Map<String, dynamic>;
      final json = raw.containsKey('cuota')
          ? raw['cuota'] as Map<String, dynamic>
          : raw;
      return Cuota.fromJson(json);
    } on DioException catch (e) {
      throw ApiProvider.parseError(e);
    }
  }
}
