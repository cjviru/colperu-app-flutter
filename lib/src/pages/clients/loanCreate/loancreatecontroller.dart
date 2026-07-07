import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../clientscontroller.dart';
import '../clientDetail/clientdetailcontroller.dart';
import '../../../providers/prestamos_provider.dart';

class LoanCreateController extends GetxController {
  final _provider = PrestamosProvider();

  late Cliente cliente;

  final montoCtrl       = TextEditingController();
  final totalCuotasCtrl = TextEditingController();

  final montoCuota    = 0.0.obs;
  final montoInteres  = 0.0.obs;
  final montoBase     = 0.0.obs;
  final frecuenciaPago = 'mensual'.obs;
  final fechaInicio    = ''.obs;
  final fechaFin       = ''.obs;
  final isLoading      = false.obs;

  final frecuencias = const [
    {'value': 'diario',    'label': 'Diario'},
    {'value': 'semanal',   'label': 'Semanal'},
    {'value': 'quincenal', 'label': 'Quincenal'},
    {'value': 'mensual',   'label': 'Mensual'},
  ];

  final formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    cliente = Get.arguments as Cliente;
    montoCtrl.addListener(_recalcularTodo);
    totalCuotasCtrl.addListener(_recalcularTodo);
    ever(fechaInicio,    (_) => _recalcularFechaFin());
    ever(frecuenciaPago, (_) => _recalcularFechaFin());
  }

  @override
  void onClose() {
    montoCtrl.dispose();
    totalCuotasCtrl.dispose();
    super.onClose();
  }

  void _recalcularTodo() {
    final monto  = double.tryParse(montoCtrl.text.trim())    ?? 0;
    final cuotas = int.tryParse(totalCuotasCtrl.text.trim()) ?? 0;
    montoBase.value    = monto;
    montoInteres.value = monto * 0.20;
    montoCuota.value   = (cuotas > 0) ? (monto * 1.20) / cuotas : 0.0;
    _recalcularFechaFin();
  }

  void _recalcularFechaFin() {
    final cuotas = int.tryParse(totalCuotasCtrl.text.trim()) ?? 0;
    if (fechaInicio.value.isEmpty || cuotas <= 0) {
      fechaFin.value = '';
      return;
    }
    try {
      final inicio = DateTime.parse(fechaInicio.value);
      final fin    = _calcularFecha(inicio, cuotas, frecuenciaPago.value);
      fechaFin.value = _formatDate(fin);
    } catch (_) {
      fechaFin.value = '';
    }
  }

  void setFrecuencia(String v) => frecuenciaPago.value = v;

  Future<void> pickFechaInicio(BuildContext context) async {
    final picked = await _pickDate(context, fechaInicio.value);
    if (picked != null) fechaInicio.value = picked;
  }

  Future<String?> _pickDate(BuildContext context, String current) async {
    DateTime initial;
    try {
      initial = current.isNotEmpty ? DateTime.parse(current) : DateTime.now();
    } catch (_) {
      initial = DateTime.now();
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF0D47A1)),
        ),
        child: child!,
      ),
    );
    if (picked == null) return null;
    return '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    if (montoCuota.value <= 0) {
      Get.snackbar('Error', 'Ingresa el monto y la cantidad de cuotas',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (fechaInicio.value.isEmpty) {
      Get.snackbar('Error', 'Selecciona la fecha de inicio',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (fechaFin.value.isEmpty) {
      Get.snackbar('Error', 'Ingresa la fecha de inicio, cuotas y frecuencia primero',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isLoading.value = true;
    try {
      final totalCuotas = int.parse(totalCuotasCtrl.text.trim());
      final cuotaValor  = montoCuota.value;
      final inicio      = DateTime.parse(fechaInicio.value);
      final frecuencia  = frecuenciaPago.value;

      // 1. Crear el préstamo
      final prestamo = await _provider.create({
        'cliente_id':      int.tryParse(cliente.id) ?? 0,
        'monto':           double.parse(montoCtrl.text.trim()),
        'total_cuotas':    totalCuotas,
        'monto_cuota':     cuotaValor,
        'monto_interes':   montoInteres.value,
        'frecuencia_pago': frecuencia,
        'estado':          'al_dia',
        'fecha_inicio':    fechaInicio.value,
        'fecha_fin':       fechaFin.value,
      });

      // 2. Generar cuotas automáticamente según la frecuencia
      for (int i = 1; i <= totalCuotas; i++) {
        final vencimiento = _calcularFecha(inicio, i, frecuencia);
        await _provider.createCuota(prestamo.id, {
          'numero':            i,
          'fecha_vencimiento': _formatDate(vencimiento),
          'monto':             cuotaValor,
          'estado':            'pendiente',
        });
      }

      isLoading.value = false;
      Get.find<ClientDetailController>().loadPrestamos();
      Get.back();
      Get.snackbar(
        'Éxito',
        'Préstamo registrado con $totalCuotas cuotas de S/ ${cuotaValor.toStringAsFixed(2)}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF3B6D11),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  DateTime _calcularFecha(DateTime inicio, int numero, String frecuencia) {
    switch (frecuencia) {
      case 'diario':    return inicio.add(Duration(days: numero));
      case 'semanal':   return inicio.add(Duration(days: numero * 7));
      case 'quincenal': return inicio.add(Duration(days: numero * 15));
      default:          return _addMonths(inicio, numero);
    }
  }

  DateTime _addMonths(DateTime date, int months) {
    int m = date.month + months;
    int y = date.year + (m - 1) ~/ 12;
    m     = (m - 1) % 12 + 1;
    int d = date.day;
    final max = DateTime(y, m + 1, 0).day;
    if (d > max) d = max;
    return DateTime(y, m, d);
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
