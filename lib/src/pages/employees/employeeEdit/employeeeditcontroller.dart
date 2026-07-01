import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../employee_model.dart';
import '../employeeReadDeelete/employeereaddeletecontroller.dart';

class EmployeeEditController extends GetxController {
  late Employee original;

  final nombreCtrl   = TextEditingController();
  final apellidoCtrl = TextEditingController();
  final dniCtrl      = TextEditingController();
  final telefonoCtrl = TextEditingController();
  final salarioCtrl  = TextEditingController();
  final emailCtrl    = TextEditingController();
  final passwordCtrl = TextEditingController();

  final cargo           = 'Cobrador'.obs;
  final rol             = 'cobrador'.obs;
  final activo          = true.obs;
  final isLoading       = false.obs;
  final passwordVisible = false.obs;

  final cargos = const ['Cobrador', 'Administrador'];
  final roles  = const ['cobrador', 'admin'];

  final formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    original           = Get.arguments as Employee;
    nombreCtrl.text    = original.nombre;
    apellidoCtrl.text  = original.apellido;
    dniCtrl.text       = original.dni;
    telefonoCtrl.text  = original.telefono;
    salarioCtrl.text   = original.salario;
    emailCtrl.text     = original.email;
    cargo.value        = original.cargo;
    rol.value          = roles.contains(original.rol) ? original.rol : roles.first;
    activo.value       = original.activo;
  }

  @override
  void onClose() {
    nombreCtrl.dispose();
    apellidoCtrl.dispose();
    dniCtrl.dispose();
    telefonoCtrl.dispose();
    salarioCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }

  void setRol(String value) {
    rol.value   = value;
    cargo.value = value == 'admin' ? 'Administrador' : 'Cobrador';
  }

  void setActivo(bool value) => activo.value = value;

  Future<void> saveChanges() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;

    final data = <String, dynamic>{
      'nombre':   nombreCtrl.text.trim(),
      'apellido': apellidoCtrl.text.trim(),
      'dni':      dniCtrl.text.trim(),
      'telefono': telefonoCtrl.text.trim(),
      'cargo':    cargo.value,
      'salario':  salarioCtrl.text.trim().isEmpty ? '0' : salarioCtrl.text.trim(),
      'email':    emailCtrl.text.trim(),
      'rol':      rol.value,
      'activo':   activo.value,
    };
    // Solo enviar password si el usuario ingresó uno nuevo
    if (passwordCtrl.text.trim().isNotEmpty) {
      data['password'] = passwordCtrl.text.trim();
    }

    final readCtrl = Get.find<EmployeeReadDeleteController>();
    final error    = await readCtrl.updateEmployee(original.id, data);
    isLoading.value = false;

    if (error == null) {
      await readCtrl.loadEmployees();
      Get.back();
      Get.snackbar(
        'Éxito',
        'Empleado actualizado correctamente',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF3B6D11),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      );
    } else {
      Get.snackbar('Error', error, snackPosition: SnackPosition.BOTTOM);
    }
  }
}
