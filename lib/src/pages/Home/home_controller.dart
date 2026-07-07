import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../controllers/network_controller.dart';
import '../../controllers/session_controller.dart';
import '../../providers/api_provider.dart';
import '../../providers/empleados_provider.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  final _dio               = ApiProvider.dio;
  final _empleadosProvider = EmpleadosProvider();

  final selectedIndex = 0.obs;
  final isLoading     = false.obs;
  final errorMsg      = ''.obs;

  static const _adminMenu = [
    {'label': 'Dashboard', 'route': '/inicio'},
    {'label': 'Clientes',  'route': '/clientes'},
    {'label': 'Rutas',     'route': '/rutas'},
    {'label': 'Personal',  'route': '/personal'},
  ];

  static const _cobradorMenu = [
    {'label': 'Clientes', 'route': '/clientes'},
  ];

  List<Map<String, String>> get menuItems {
    final session = Get.find<SessionController>();
    return session.isAdmin ? _adminMenu : _cobradorMenu;
  }

  // ── KPIs ──────────────────────────────────────────────────────────────────
  final totalPrestado   = '—'.obs;
  final clientesMorosos = '—'.obs;
  final vencidos        = '—'.obs;
  final totalClientes   = '—'.obs;

  // ── Últimos préstamos ──────────────────────────────────────────────────────
  final ultimosCobros = <Map<String, String>>[].obs;

  // ── Personal ───────────────────────────────────────────────────────────────
  final personalActivo = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    ever(Get.find<NetworkController>().isConnected, (bool connected) {
      if (connected && !isLoading.value) loadDashboard();
    });
    loadDashboard();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) loadDashboard();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final clientesRes = await _dio.get('/clientes');
      final employees   = await _empleadosProvider.getAll();

      // Extraer lista de la respuesta
      final rawData      = clientesRes.data;
      final List rawList = rawData is Map
          ? (rawData['data'] ?? rawData['clientes'] ?? []) as List
          : (rawData as List? ?? []);

      int    vencidosCount = 0;
      double totalMonto    = 0.0;
      final prestamosRows  = <Map<String, String>>[];
      final clientesConCuotasVencidas = <String>{};

      for (final raw in rawList) {
        final c        = raw as Map<String, dynamic>;
        final clientId = c['id'].toString();
        final emp      = c['empleado'] as Map<String, dynamic>?;
        final cobrador = emp != null
            ? '${emp['nombre'] ?? ''} ${emp['apellido'] ?? ''}'.trim()
            : '';

        for (final p in (c['prestamos'] as List? ?? [])) {
          final pm     = p as Map<String, dynamic>;
          final estado = pm['estado'] as String? ?? '';
          final monto  = _parseDouble(pm['monto']);

          if (estado != 'cancelado' && estado != 'pagado' && estado != 'anulado') totalMonto += monto;
          if (estado == 'expirado')  vencidosCount++;
          if (estado == 'vencido' || estado == 'expirado') {
            clientesConCuotasVencidas.add(clientId);
          }

          prestamosRows.add({
            'cliente':  '${c['nombres'] ?? ''} ${c['apellidos'] ?? ''}'.trim(),
            'cobrador': cobrador,
            'monto':    'S/ ${monto.toStringAsFixed(2)}',
            'estado':   _estadoLabel(estado),
            '_created': pm['created_at'] as String? ?? '',
          });
        }
      }

      // Últimos 5 préstamos por fecha de creación
      prestamosRows.sort((a, b) =>
          (b['_created'] ?? '').compareTo(a['_created'] ?? ''));
      final latest = prestamosRows.take(5).map((r) => {
        'cliente':  r['cliente']!,
        'cobrador': r['cobrador']!,
        'monto':    r['monto']!,
        'estado':   r['estado']!,
      }).toList();

      // Clientes por empleado
      final clientesPorEmp = <int, int>{};
      for (final raw in rawList) {
        final c     = raw as Map<String, dynamic>;
        final empId = _parseInt(c['empleado_id']);
        clientesPorEmp[empId] = (clientesPorEmp[empId] ?? 0) + 1;
      }

      final personal = employees
          .where((e) => e.rol == 'cobrador')
          .map((e) {
            final id    = int.tryParse(e.id) ?? 0;
            final count = clientesPorEmp[id] ?? 0;
            return <String, dynamic>{
              'initials': e.initials,
              'nombre':   e.nombreCompleto,
              'detalle':  '$count cliente${count == 1 ? '' : 's'}',
              'activo':   e.activo,
            };
          })
          .toList();

      // Asignar observables
      totalPrestado.value   = 'S/ ${_formatMonto(totalMonto)}';
      clientesMorosos.value = clientesConCuotasVencidas.length.toString();
      vencidos.value        = vencidosCount.toString();
      totalClientes.value   = rawList.length.toString();
      ultimosCobros.assignAll(latest);
      personalActivo.assignAll(personal);
    } on DioException catch (e) {
      errorMsg.value = ApiProvider.parseError(e);
    } catch (e) {
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  static double _parseDouble(dynamic v) {
    if (v is num)    return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic v) {
    if (v is num)    return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  String _estadoLabel(String estado) {
    switch (estado) {
      case 'al_dia':    return 'Al día';
      case 'vencido':   return 'Vencido';
      case 'expirado':  return 'Expirado';
      case 'pagado':    return 'Pagado';
      case 'anulado':   return 'Anulado';
      case 'cancelado': return 'Cancelado';
      default:          return estado;
    }
  }

  String _formatMonto(double monto) {
    final parts   = monto.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    return '$intPart.${parts[1]}';
  }

  Future<void> selectMenu(int index) async {
    selectedIndex.value = index;
    Get.back();
    final route = menuItems[index]['route']!;
    if (route != Get.currentRoute) {
      await Get.toNamed(route);
      loadDashboard();
    }
  }

  void syncIndexWithRoute() {
    final idx = menuItems.indexWhere((m) => m['route'] == Get.currentRoute);
    selectedIndex.value = idx >= 0 ? idx : 0;
  }

  void logout() => Get.find<SessionController>().logout();
}
