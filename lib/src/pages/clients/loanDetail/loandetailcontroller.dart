import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/prestamo_model.dart';
import '../../../providers/prestamos_provider.dart';
import '../clientDetail/clientdetailcontroller.dart';

class LoanDetailController extends GetxController {
  final _provider = PrestamosProvider();

  late Prestamo prestamo;

  final cuotas    = <Cuota>[].obs;
  final isLoading = false.obs;
  final errorMsg  = ''.obs;

  int get cuotasPagadasCount =>
      cuotas.where((c) => c.estado == 'pagada').length;

  double get progresoActual =>
      prestamo.totalCuotas > 0 ? cuotasPagadasCount / prestamo.totalCuotas : 0;

  int get cuotasPendientesCount =>
      cuotas.where((c) => c.estado != 'pagada').length;

  // Estado calculado desde las cuotas en vivo (se actualiza tras cada pago).
  String get estadoPrestamo {
    final cuotasList = cuotas.toList();
    if (prestamo.estado == 'anulado') return 'anulado';
    if (prestamo.estado == 'pagado')  return 'pagado';
    if (prestamo.estado == 'cancelado') return 'cancelado';
    if (cuotasList.isEmpty) return prestamo.computedEstado;
    if (prestamo.totalCuotas > 0 && cuotasPagadasCount >= prestamo.totalCuotas) {
      return 'pagado';
    }
    if (prestamo.fechaFin.isNotEmpty) {
      try {
        final fin  = DateTime.parse(prestamo.fechaFin);
        final hoy  = DateTime.now();
        final hoyN = DateTime(hoy.year, hoy.month, hoy.day);
        if (DateTime(fin.year, fin.month, fin.day).isBefore(hoyN)) {
          final tieneImpaga = cuotasList.any(
              (c) => c.estado != 'pagada' && c.estado != 'cancelado');
          if (tieneImpaga) return 'expirado';
        }
      } catch (_) {}
    }
    if (cuotasList.any((c) => c.estado == 'vencida')) return 'vencido';
    return 'al_dia';
  }

  String get estadoPrestamoLabel {
    switch (estadoPrestamo) {
      case 'al_dia':    return 'Al día';
      case 'vencido':   return 'Vencido';
      case 'expirado':  return 'Expirado';
      case 'pagado':    return 'Pagado';
      case 'anulado':   return 'Anulado';
      case 'cancelado': return 'Cancelado';
      default:          return estadoPrestamo;
    }
  }

  @override
  void onInit() {
    super.onInit();
    prestamo = Get.arguments as Prestamo;
    loadCuotas();
  }

  Future<void> loadCuotas() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final list = await _provider.getCuotas(prestamo.id);
      cuotas.assignAll(list);
    } catch (e) {
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  double get montoPendiente =>
      (prestamo.totalCuotas - prestamo.cuotasPagadas) * prestamo.montoCuota;

  Future<void> cancelarPrestamo() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      await _provider.cancelar(prestamo.id);
      try { Get.find<ClientDetailController>().loadPrestamos(); } catch (_) {}
      Get.back();  // cierra diálogo
      Get.back();  // regresa a detalle del cliente
      Get.snackbar(
        'Préstamo cancelado',
        'El préstamo fue cancelado exitosamente',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4A148C),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.block, color: Color(0xFFFFFFFF)),
      );
    } catch (e) {
      errorMsg.value  = e.toString();
      isLoading.value = false;
      Get.back();
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> pagarCuota(int index) async {
    final cuota = cuotas[index];
    if (cuota.estado == 'pagada') return;

    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final now      = DateTime.now();
      final fechaHoy =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await _provider.updateCuota(
        prestamo.id,
        cuota.id,
        {'estado': 'pagada', 'fecha_pago': fechaHoy},
      );
      await loadCuotas();
      try { Get.find<ClientDetailController>().loadPrestamos(); } catch (_) {}
    } catch (e) {
      errorMsg.value  = e.toString();
      isLoading.value = false;
    }
  }
}
