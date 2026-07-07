import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../controllers/network_controller.dart';
import '../../controllers/session_controller.dart';
import '../../providers/api_provider.dart';
import '../clients/models/prestamo_model.dart';

class CobrosHoyItem {
  final String   clienteNombre;
  final String   clienteId;
  final Prestamo prestamo;
  final Cuota    cuota;

  const CobrosHoyItem({
    required this.clienteNombre,
    required this.clienteId,
    required this.prestamo,
    required this.cuota,
  });
}

class CobradorHomeController extends GetxController with WidgetsBindingObserver {
  final _dio = ApiProvider.dio;

  final isLoading = false.obs;
  final errorMsg  = ''.obs;

  // KPIs
  final totalClientes   = '—'.obs;
  final clientesMorosos = '—'.obs;
  final vencidos        = '—'.obs;
  final alDia           = '—'.obs;

  // Cobros de hoy
  final cobrosHoy = <CobrosHoyItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    ever(Get.find<NetworkController>().isConnected, (bool connected) {
      if (connected && !isLoading.value) loadDashboard();
    });
    loadDashboard();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) loadDashboard();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final session = Get.find<SessionController>();
      final empId   = int.tryParse(session.user.value.id) ?? 0;

      final res     = await _dio.get('/clientes');
      final rawData = res.data;
      final List rawList = rawData is Map
          ? (rawData['data'] ?? rawData['clientes'] ?? []) as List
          : (rawData as List? ?? []);

      final myClients = rawList.where((raw) {
        final c = raw as Map<String, dynamic>;
        return _parseInt(c['empleado_id']) == empId;
      }).toList();

      int morososCount = 0;
      int vencidosCount = 0;
      int alDiaCount = 0;

      for (final raw in myClients) {
        final c      = raw as Map<String, dynamic>;
        final estado = c['estado'] as String? ?? '';
        if (estado == 'moroso')   morososCount++;
        if (estado == 'expirado') vencidosCount++;
        if (estado == 'al_dia')   alDiaCount++;
      }

      totalClientes.value   = myClients.length.toString();
      clientesMorosos.value = morososCount.toString();
      vencidos.value        = vencidosCount.toString();
      alDia.value           = alDiaCount.toString();

      // Cobros de hoy: usar prestamos y cuotas embebidos en la respuesta /clientes
      final hoy    = DateTime.now();
      final hoyStr =
          '${hoy.year}-${hoy.month.toString().padLeft(2, '0')}-${hoy.day.toString().padLeft(2, '0')}';

      final items = <CobrosHoyItem>[];
      for (final raw in myClients) {
        final c         = raw as Map<String, dynamic>;
        final cId       = c['id'].toString();
        final nombre    = '${c['nombres'] ?? ''} ${c['apellidos'] ?? ''}'.trim();
        final rawPrests = (c['prestamos'] as List?) ?? [];

        for (final pm in rawPrests) {
          final pMap = pm as Map<String, dynamic>;
          final p    = Prestamo.fromJson(pMap);
          if (p.estado == 'cancelado' ||
              p.estado == 'pagado'    ||
              p.estado == 'anulado') { continue; }

          final rawCuotas = (pMap['cuotas'] as List?) ?? [];
          for (final cm in rawCuotas) {
            final cuota = Cuota.fromJson(cm as Map<String, dynamic>);
            if (cuota.estado == 'pendiente' &&
                cuota.fechaVencimiento.startsWith(hoyStr)) {
              items.add(CobrosHoyItem(
                clienteNombre: nombre,
                clienteId:     cId,
                prestamo:      p,
                cuota:         cuota,
              ));
            }
          }
        }
      }

      cobrosHoy.assignAll(items);
    } on DioException catch (e) {
      errorMsg.value = ApiProvider.parseError(e);
    } catch (e) {
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  static int _parseInt(dynamic v) {
    if (v is num)    return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  void logout() => Get.find<SessionController>().logout();
}
