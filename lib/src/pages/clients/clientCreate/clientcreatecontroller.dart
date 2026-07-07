import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../clientscontroller.dart';
import '../../../controllers/session_controller.dart';
import '../../../pages/employees/employee_model.dart';
import '../../../providers/empleados_provider.dart';

class ClientCreateController extends GetxController {
  final _empProvider = EmpleadosProvider();

  final nombresCtrl   = TextEditingController();
  final apellidosCtrl = TextEditingController();
  final dniCtrl       = TextEditingController();
  final telefonoCtrl  = TextEditingController();
  final direccionCtrl = TextEditingController();

  final empleados  = <Employee>[].obs;
  final empleadoId = 0.obs;
  final cobrador   = ''.obs;
  final isLoading  = false.obs;

  List<String> get cobradores =>
      empleados.map((e) => e.nombreCompleto).toList();

  final formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    _loadEmpleados();
  }

  Future<void> _loadEmpleados() async {
    try {
      final list = await _empProvider.getAll();
      final seen = <String>{};
      final unique = list.where((e) => seen.add(e.nombreCompleto)).toList();
      empleados.assignAll(unique);
      if (list.isEmpty) return;

      final session = Get.find<SessionController>();
      final match = !session.isAdmin
          ? list.firstWhereOrNull((e) => e.nombreCompleto == session.workerName)
          : null;
      final emp = match ?? list.first;
      cobrador.value   = emp.nombreCompleto;
      empleadoId.value = int.tryParse(emp.id) ?? 0;
    } catch (_) {}
  }

  @override
  void onClose() {
    nombresCtrl.dispose();
    apellidosCtrl.dispose();
    dniCtrl.dispose();
    telefonoCtrl.dispose();
    direccionCtrl.dispose();
    super.onClose();
  }

  void setCobrador(String nombre) {
    cobrador.value = nombre;
    final emp = empleados.firstWhereOrNull((e) => e.nombreCompleto == nombre);
    if (emp != null) empleadoId.value = int.tryParse(emp.id) ?? 0;
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;

    final cliente = Cliente(
      id:         '',
      nombres:    nombresCtrl.text.trim(),
      apellidos:  apellidosCtrl.text.trim(),
      dni:        dniCtrl.text.trim(),
      telefono:   telefonoCtrl.text.trim(),
      direccion:  direccionCtrl.text.trim(),
      empleadoId: empleadoId.value,
      cobrador:   cobrador.value,
    );

    final clientsCtrl = Get.find<ClientsController>();
    final error       = await clientsCtrl.addClient(cliente);

    if (error == null) {
      await clientsCtrl.loadClients();
      Get.back();
      Get.snackbar(
        'Éxito',
        'Cliente registrado correctamente',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF3B6D11),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      );
    } else {
      isLoading.value = false;
      Get.snackbar('Error', error, snackPosition: SnackPosition.BOTTOM);
    }
  }
}
