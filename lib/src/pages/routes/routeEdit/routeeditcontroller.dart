import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../ruta_model.dart';
import '../routesList/routeslistcontroller.dart';
import '../../../providers/rutas_provider.dart';

class RouteEditController extends GetxController {
  final _rutasProvider = RutasProvider();
  late Ruta original;

  final nombreCtrl      = TextEditingController();
  final zonaCtrl        = TextEditingController();
  final descripcionCtrl = TextEditingController();

  final selectedWorkers = <String>[].obs;
  final activa          = true.obs;
  final workerSearch    = ''.obs;
  final isSaving        = false.obs;

  void setWorkerSearch(String v) => workerSearch.value = v;

  String? assignedRoute(String worker) =>
      Get.find<RoutesListController>().workerRoute(worker, excludeId: original.id);

  List<String> get filteredWorkers {
    final all = Get.find<RoutesListController>().availableWorkers;
    final q   = workerSearch.value.toLowerCase();
    if (q.isEmpty) return all;
    return all.where((w) => w.toLowerCase().contains(q)).toList();
  }

  final formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    original              = Get.arguments as Ruta;
    nombreCtrl.text       = original.ruta;
    zonaCtrl.text         = original.direccion;
    descripcionCtrl.text  = original.descripcionReferencias;
    selectedWorkers.value = List<String>.from(original.trabajadores);
    activa.value          = original.activa;
  }

  @override
  void onClose() {
    nombreCtrl.dispose();
    zonaCtrl.dispose();
    descripcionCtrl.dispose();
    super.onClose();
  }

  void toggleWorker(String worker) {
    if (selectedWorkers.contains(worker)) {
      selectedWorkers.remove(worker);
    } else {
      selectedWorkers.add(worker);
    }
  }

  void setActiva(bool value) => activa.value = value;

  Future<void> saveChanges() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedWorkers.isEmpty) {
      Get.snackbar(
        'Atención',
        'Asigna al menos un trabajador a la ruta',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final listCtrl = Get.find<RoutesListController>();

    final conflicts = listCtrl.conflictingWorkers(
      selectedWorkers.toList(),
      excludeId: original.id,
    );
    if (conflicts.isNotEmpty) {
      final detail = conflicts.entries.map((e) => '• ${e.key} (${e.value})').join('\n');
      Get.snackbar(
        'Cobrador ya asignado',
        'Los siguientes cobradores ya tienen una ruta activa:\n$detail',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    isSaving.value = true;
    try {
      final empleadoIds = selectedWorkers
          .map((name) => listCtrl.workerIdByName(name))
          .whereType<int>()
          .toList();

      final updated = await _rutasProvider.update(original.id, {
        'ruta':                    nombreCtrl.text.trim(),
        'direccion':               zonaCtrl.text.trim(),
        'descripcion_referencias': descripcionCtrl.text.trim(),
        'activa':                  activa.value,
        'empleado_ids':            empleadoIds,
      });

      listCtrl.updateRuta(updated);
      Get.back();
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSaving.value = false;
    }
  }
}
