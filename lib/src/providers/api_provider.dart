import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../config/themes/colors.dart';
import '../utils/responsive.dart';

class ApiProvider {
  static const _baseUrl = 'https://colperu-api.up.railway.app/api';

  static final Dio dio = _buildDio();

  static bool _sessionExpiredShown = false;

  static Dio _buildDio() {
    final d = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    ));

    d.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = GetStorage().read<String>('jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException e, handler) {
        final isLoginEndpoint = e.requestOptions.path.endsWith('/login');
        if (e.response?.statusCode == 401 && !isLoginEndpoint) {
          _handleSessionExpired();
        }
        handler.next(e);
      },
    ));

    return d;
  }

  static void _handleSessionExpired() {
    if (_sessionExpiredShown) return;
    _sessionExpiredShown = true;

    final storage = GetStorage();
    storage.remove('session');
    storage.remove('jwt_token');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context == null) return;
      final r = Responsive.of(Get.context!);
      Get.dialog(
        Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(r.ip(2))),
          backgroundColor: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(r.wp(6)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: r.ip(7),
                height: r.ip(7),
                decoration: BoxDecoration(
                    color: ColorsApp.redBg, shape: BoxShape.circle),
                child: Icon(Icons.lock_clock_outlined,
                    size: r.ip(3.5), color: ColorsApp.redDark),
              ),
              SizedBox(height: r.hp(2)),
              Text('Sesión expirada',
                  style: TextStyle(
                      fontSize: r.ip(1.9),
                      fontWeight: FontWeight.w700,
                      color: ColorsApp.textDark)),
              SizedBox(height: r.hp(1)),
              Text(
                'Tu sesión ha expirado. Por favor inicia sesión nuevamente.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: r.ip(1.35),
                    color: ColorsApp.textMuted,
                    height: 1.4),
              ),
              SizedBox(height: r.hp(2.5)),
              SizedBox(
                width: double.infinity,
                height: r.hp(6),
                child: ElevatedButton(
                  onPressed: () {
                    _sessionExpiredShown = false;
                    Get.offAllNamed('/');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsApp.blueNavy,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(r.ip(1.2))),
                  ),
                  child: Text('Iniciar sesión',
                      style: TextStyle(
                          fontSize: r.ip(1.6),
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),
            ]),
          ),
        ),
        barrierDismissible: false,
      );
    });
  }

  static String parseError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Tiempo de espera agotado. Verifica tu conexión.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Sin conexión a internet.';
    }
    final status = e.response?.statusCode;
    if (status == 401) return e.response?.data?['message'] ?? 'Credenciales incorrectas.';
    if (status == 404) return 'Recurso no encontrado.';
    if (status == 422) {
      final errors = e.response?.data?['errors'];
      if (errors is Map) {
        return (errors.values.first as List).first.toString();
      }
      return e.response?.data?['message'] ?? 'Datos inválidos.';
    }
    if (status != null && status >= 500) {
      final msg = e.response?.data?['message']?.toString().toLowerCase() ?? '';
      if (msg.contains('foreign key') ||
          msg.contains('constraint') ||
          msg.contains('integrity') ||
          msg.contains('1451')) {
        return 'No se puede eliminar porque tiene clientes asociados. Reasigna o elimina los clientes primero.';
      }
      return 'Error en el servidor.';
    }
    return e.response?.data?['message'] ?? 'Error inesperado.';
  }
}
