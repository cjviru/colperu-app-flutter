import 'package:get/get.dart';
import '../models/prestamo_model.dart';
import '../../../providers/prestamos_provider.dart';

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
    if (cuotas.isEmpty) return prestamo.computedEstado;
    if (prestamo.totalCuotas > 0 && cuotasPagadasCount >= prestamo.totalCuotas) {
      return 'cancelado';
    }
    if (cuotas.any((c) => c.estado == 'vencida')) return 'vencido';
    return 'al_dia';
  }

  String get estadoPrestamoLabel {
    switch (estadoPrestamo) {
      case 'al_dia':    return 'Al día';
      case 'vencido':   return 'Vencido';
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
    } catch (e) {
      errorMsg.value  = e.toString();
      isLoading.value = false;
    }
  }
}
