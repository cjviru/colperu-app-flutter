import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../clientscontroller.dart';
import '../../../pages/employees/employee_model.dart';
import '../../../providers/empleados_provider.dart';

class ClientEditController extends GetxController {
  final _empProvider = EmpleadosProvider();

  late Cliente original;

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
    original             = Get.arguments as Cliente;
    nombresCtrl.text   = original.nombres;
    apellidosCtrl.text = original.apellidos;
    dniCtrl.text       = original.dni;
    telefonoCtrl.text  = original.telefono;
    direccionCtrl.text = original.direccion;
    cobrador.value     = original.cobrador;
    empleadoId.value   = original.empleadoId;
    _loadEmpleados();
  }

  Future<void> _loadEmpleados() async {
    try {
      final list = await _empProvider.getAll();
      final seen = <String>{};
      final unique = list.where((e) => seen.add(e.nombreCompleto)).toList();
      empleados.assignAll(unique);
      if (list.isNotEmpty &&
          !list.any((e) => e.nombreCompleto == cobrador.value)) {
        cobrador.value   = list.first.nombreCompleto;
        empleadoId.value = int.tryParse(list.first.id) ?? 0;
      }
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

  Future<void> saveChanges() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;

    final updated = original.copyWith(
      nombres:    nombresCtrl.text.trim(),
      apellidos:  apellidosCtrl.text.trim(),
      dni:        dniCtrl.text.trim(),
      telefono:   telefonoCtrl.text.trim(),
      direccion:  direccionCtrl.text.trim(),
      empleadoId: empleadoId.value,
      cobrador:   cobrador.value,
    );

    final clientsCtrl = Get.find<ClientsController>();
    final error       = await clientsCtrl.updateClient(updated);

    if (error == null) {
      await clientsCtrl.loadClients();
      Get.back();
      Get.snackbar(
        'Éxito',
        'Cliente actualizado correctamente',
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
