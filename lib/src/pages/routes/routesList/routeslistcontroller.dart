import 'package:get/get.dart';
import '../ruta_model.dart';
import '../../employees/employee_model.dart';
import '../../../providers/empleados_provider.dart';

class RoutesListController extends GetxController {
  final _empleadosProvider = EmpleadosProvider();

  final routes             = <Ruta>[].obs;
  final employees          = <Employee>[].obs;
  final search             = ''.obs;
  final isDeleting         = false.obs;
  final isLoadingEmployees = false.obs;

  List<String> get availableWorkers => employees
      .where((e) => e.activo && e.rol == 'cobrador')
      .map((e) => e.nombreCompleto)
      .toList();

  @override
  void onInit() {
    super.onInit();
    loadEmployees();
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
    if (q.isEmpty) return routes;
    return routes.where((r) =>
      r.nombre.toLowerCase().contains(q) ||
      r.zona.toLowerCase().contains(q) ||
      r.trabajadores.any((t) => t.toLowerCase().contains(q)),
    ).toList();
  }

  void setSearch(String value) => search.value = value;

  String? workerRoute(String worker, {String? excludeId}) {
    for (final ruta in routes) {
      if (ruta.id == excludeId) continue;
      if (ruta.trabajadores.contains(worker)) return ruta.nombre;
    }
    return null;
  }

  Map<String, String> conflictingWorkers(List<String> candidates, {String? excludeId}) {
    final result = <String, String>{};
    for (final ruta in routes) {
      if (ruta.id == excludeId) continue;
      for (final w in ruta.trabajadores) {
        if (candidates.contains(w)) result[w] = ruta.nombre;
      }
    }
    return result;
  }

  Future<void> deleteRuta(String id) async {
    isDeleting.value = true;
    await Future.delayed(const Duration(milliseconds: 500));
    routes.removeWhere((r) => r.id == id);
    isDeleting.value = false;
  }

  void addRuta(Ruta ruta) => routes.add(ruta);

  void updateRuta(Ruta updated) {
    final idx = routes.indexWhere((r) => r.id == updated.id);
    if (idx >= 0) routes[idx] = updated;
  }

  String nextId() => (routes.length + 1).toString();
}
