import 'package:get/get.dart';
import '../employee_model.dart';
import '../../../providers/empleados_provider.dart';

class EmployeeReadDeleteController extends GetxController {
  final _provider = EmpleadosProvider();

  // ── Estado ─────────────────────────────────────────────────────────────────
  final isLoading   = false.obs;
  final isDeleting  = false.obs;
  final errorMsg    = ''.obs;

  // ── Datos reactivos ────────────────────────────────────────────────────────
  final employees   = <Employee>[].obs;
  final search      = ''.obs;
  final filterCargo = 'todos'.obs;

  @override
  void onInit() {
    super.onInit();
    loadEmployees();
  }

  Future<void> loadEmployees() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final list = await _provider.getAll();
      employees.assignAll(list);
    } catch (e) {
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // ── Lista filtrada ─────────────────────────────────────────────────────────
  List<Employee> get filtered {
    final q     = search.value.toLowerCase();
    final cargo = filterCargo.value;
    return employees.where((e) {
      final matchCargo = cargo == 'todos' ||
          e.cargo.toLowerCase() == cargo.toLowerCase();
      final matchSearch = q.isEmpty ||
          e.nombreCompleto.toLowerCase().contains(q) ||
          e.dni.contains(q) ||
          e.telefono.contains(q) ||
          e.cargo.toLowerCase().contains(q);
      return matchCargo && matchSearch;
    }).toList();
  }

  void setSearch(String value) => search.value = value;
  void setCargoFilter(String value) => filterCargo.value = value;

  // ── CRUD ───────────────────────────────────────────────────────────────────
  Future<String?> delete(String id) async {
    try {
      await _provider.delete(id);
      employees.removeWhere((e) => e.id == id);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> addEmployee(Map<String, dynamic> data) async {
    try {
      final emp = await _provider.create(data);
      employees.add(emp);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateEmployee(String id, Map<String, dynamic> data) async {
    try {
      final updated = await _provider.update(id, data);
      final idx = employees.indexWhere((e) => e.id == id);
      if (idx >= 0) employees[idx] = updated;
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
