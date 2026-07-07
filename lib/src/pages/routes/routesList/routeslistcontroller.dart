import 'package:get/get.dart';
import '../ruta_model.dart';
import '../../employees/employee_model.dart';
import '../../../providers/empleados_provider.dart';
import '../../../providers/rutas_provider.dart';

class RoutesListController extends GetxController {
  final _rutasProvider     = RutasProvider();
  final _empleadosProvider = EmpleadosProvider();

  final routes             = <Ruta>[].obs;
  final employees          = <Employee>[].obs;
  final search             = ''.obs;
  final filterStatus       = 'todas'.obs;
  final isLoading          = false.obs;
  final isDeleting         = false.obs;
  final errorMsg           = ''.obs;
  final isLoadingEmployees = false.obs;

  List<String> get availableWorkers => employees
      .where((e) => e.activo && e.rol == 'cobrador')
      .map((e) => e.nombreCompleto)
      .toList();

  @override
  void onInit() {
    super.onInit();
    loadRoutes();
    loadEmployees();
  }

  Future<void> loadRoutes() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final list = await _rutasProvider.getAll();
      routes.assignAll(list);
    } catch (e) {
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadEmployees() async {
    isLoadingEmployees.value = true;
    try {
      final list = await _empleadosProvider.getAll();
      employees.assignAll(list);
    } catch (_) {
      // lista vacía si falla; el usuario puede reintentar
    } finally {
      isLoadingEmployees.value = false;
    }
  }

  List<Ruta> get filtered {
    final q = search.value.toLowerCase();
    final f = filterStatus.value;
    return routes.where((r) {
      final matchStatus = f == 'todas' ||
          (f == 'activa' && r.activa) ||
          (f == 'inactiva' && !r.activa);
      if (!matchStatus) return false;
      if (q.isEmpty) return true;
      return r.ruta.toLowerCase().contains(q) ||
          r.direccion.toLowerCase().contains(q) ||
          r.trabajadores.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  void setSearch(String value) => search.value = value;
  void setFilter(String value) => filterStatus.value = value;

  String? workerRoute(String worker, {String? excludeId}) {
    for (final r in routes) {
      if (r.id == excludeId) continue;
      if (r.trabajadores.contains(worker)) return r.ruta;
    }
    return null;
  }

  Map<String, String> conflictingWorkers(List<String> candidates, {String? excludeId}) {
    final result = <String, String>{};
    for (final r in routes) {
      if (r.id == excludeId) continue;
      for (final w in r.trabajadores) {
        if (candidates.contains(w)) result[w] = r.ruta;
      }
    }
    return result;
  }

  int? workerIdByName(String nombre) {
    try {
      return int.tryParse(
        employees.firstWhere((e) => e.nombreCompleto == nombre).id,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteRuta(String id) async {
    isDeleting.value = true;
    try {
      await _rutasProvider.delete(id);
      routes.removeWhere((r) => r.id == id);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isDeleting.value = false;
    }
  }

  void addRuta(Ruta ruta) => routes.add(ruta);

  void updateRuta(Ruta updated) {
    final idx = routes.indexWhere((r) => r.id == updated.id);
    if (idx >= 0) routes[idx] = updated;
  }
}
