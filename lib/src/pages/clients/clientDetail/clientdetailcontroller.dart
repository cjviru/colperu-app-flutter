import 'package:get/get.dart';
import '../clientscontroller.dart';
import '../models/prestamo_model.dart';
import '../../../providers/prestamos_provider.dart';

class ClientDetailController extends GetxController {
  final _provider = PrestamosProvider();

  late Cliente cliente;

  final prestamos = <Prestamo>[].obs;
  final isLoading = false.obs;
  final errorMsg  = ''.obs;

  @override
  void onInit() {
    super.onInit();
    cliente = Get.arguments as Cliente;
    loadPrestamos();
  }

  String get estadoCliente {
    if (prestamos.any((p) => p.computedEstado == 'vencido')) return 'moroso';
    if (prestamos.any((p) => p.computedEstado == 'al_dia'))  return 'al_dia';
    return 'solvente';
  }

  String get estadoClienteLabel {
    switch (estadoCliente) {
      case 'moroso':   return 'Moroso';
      case 'solvente': return 'Solvente';
      default:         return 'Al día';
    }
  }

  Future<void> loadPrestamos() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final list = await _provider.getByCliente(cliente.id);
      prestamos.assignAll(list);
    } catch (e) {
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
