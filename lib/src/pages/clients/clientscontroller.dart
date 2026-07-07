import 'package:get/get.dart';
import '../../controllers/network_controller.dart';
import '../../controllers/session_controller.dart';
import '../../providers/clientes_provider.dart';

class Cliente {
  final String id;
  final String nombres;
  final String apellidos;
  final String dni;
  final String telefono;
  final String direccion;
  final int empleadoId;
  final String cobrador;
  final String totalPrestado;
  final String cuotaMensual;
  final String estado;
  final int prestamosCount;

  const Cliente({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.dni,
    required this.telefono,
    required this.direccion,
    this.empleadoId = 0,
    required this.cobrador,
    this.totalPrestado  = '',
    this.cuotaMensual   = '',
    this.estado         = '',
    this.prestamosCount = 0,
  });

  String get nombre => '$nombres $apellidos'.trim();

  String get initials {
    final parts = nombre.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : parts[0][0].toUpperCase();
  }

  String get estadoLabel {
    switch (estado) {
      case 'expirado': return 'Expirado';
      case 'moroso':   return 'Moroso';
      case 'solvente': return 'Solvente';
      case 'al_dia':   return 'Al día';
      default:         return estado;
    }
  }

  factory Cliente.fromJson(Map<String, dynamic> json) {
    final emp = json['empleado'] as Map<String, dynamic>?;
    final cobrador = emp != null
        ? '${emp['nombre'] ?? ''} ${emp['apellido'] ?? ''}'.trim()
        : '';
    return Cliente(
      id:         json['id'].toString(),
      nombres:    json['nombres']   ?? '',
      apellidos:  json['apellidos'] ?? '',
      dni:        json['dni']       ?? '',
      telefono:   json['telefono']  ?? '',
      direccion:  json['direccion'] ?? '',
      empleadoId:      (json['empleado_id'] as num?)?.toInt() ?? 0,
      cobrador:        cobrador,
      estado:          json['estado']    ?? '',
      prestamosCount:  (json['prestamos'] as List?)?.length ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'nombres':     nombres,
    'apellidos':   apellidos,
    'dni':         dni,
    'telefono':    telefono,
    'direccion':   direccion,
    'empleado_id': empleadoId,
  };

  Cliente copyWith({
    String? nombres,
    String? apellidos,
    String? dni,
    String? telefono,
    String? direccion,
    int?    empleadoId,
    String? cobrador,
    String? totalPrestado,
    String? cuotaMensual,
    String? estado,
    int?    prestamosCount,
  }) {
    return Cliente(
      id:             id,
      nombres:        nombres        ?? this.nombres,
      apellidos:      apellidos      ?? this.apellidos,
      dni:            dni            ?? this.dni,
      telefono:       telefono       ?? this.telefono,
      direccion:      direccion      ?? this.direccion,
      empleadoId:     empleadoId     ?? this.empleadoId,
      cobrador:       cobrador       ?? this.cobrador,
      totalPrestado:  totalPrestado  ?? this.totalPrestado,
      cuotaMensual:   cuotaMensual   ?? this.cuotaMensual,
      estado:         estado         ?? this.estado,
      prestamosCount: prestamosCount ?? this.prestamosCount,
    );
  }
}

class ClientsController extends GetxController {
  final _provider = ClientesProvider();

  // ── Estado ─────────────────────────────────────────────────────────────────
  final isLoading  = false.obs;
  final isDeleting = false.obs;
  final errorMsg   = ''.obs;

  // ── Filtros ────────────────────────────────────────────────────────────────
  final selectedWorker = 'Todos'.obs;
  final searchQuery    = ''.obs;
  final workerLocked   = false.obs;
  final filterEstado   = 'todos'.obs;

  // ── Datos reactivos ────────────────────────────────────────────────────────
  final clients = <Cliente>[].obs;

  // Lista dinámica de cobradores derivada de los clientes cargados
  List<String> get workers {
    final names = clients
        .map((c) => c.cobrador)
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['Todos', ...names];
  }

  @override
  void onInit() {
    super.onInit();
    final session = Get.find<SessionController>();
    if (!session.isAdmin) {
      selectedWorker.value = session.workerName;
      workerLocked.value   = true;
    }
    ever(Get.find<NetworkController>().isConnected, (bool connected) {
      if (connected && !isLoading.value) loadClients();
    });
    loadClients();
  }

  Future<void> loadClients() async {
    isLoading.value = true;
    errorMsg.value  = '';
    try {
      final list = await _provider.getAll();
      clients.assignAll(list);
    } catch (e) {
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // ── Lista filtrada ─────────────────────────────────────────────────────────
  List<Cliente> get filtered {
    final worker = selectedWorker.value;
    final q      = searchQuery.value.toLowerCase();
    final estado = filterEstado.value;
    return clients.where((c) {
      final matchWorker = worker == 'Todos' || c.cobrador == worker;
      final matchEstado = estado == 'todos' || c.estado == estado;
      final matchSearch = q.isEmpty ||
          c.nombre.toLowerCase().contains(q) ||
          c.dni.contains(q) ||
          c.telefono.contains(q);
      return matchWorker && matchEstado && matchSearch;
    }).toList();
  }

  void setWorker(String w) {
    if (!workerLocked.value) selectedWorker.value = w;
  }

  void setSearch(String q) => searchQuery.value = q;
  void setEstadoFilter(String e) => filterEstado.value = e;

  // ── CRUD ───────────────────────────────────────────────────────────────────
  Future<String?> addClient(Cliente c) async {
    try {
      final nuevo = await _provider.create(c.toJson());
      clients.add(nuevo);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateClient(Cliente c) async {
    try {
      final updated = await _provider.update(c.id, c.toJson());
      final idx = clients.indexWhere((x) => x.id == c.id);
      if (idx >= 0) clients[idx] = updated;
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteClient(String id) async {
    try {
      await _provider.delete(id);
      clients.removeWhere((c) => c.id == id);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // empleadoId del usuario logueado (para asignarlo al crear como cobrador)
  int get currentEmpleadoId {
    final session = Get.find<SessionController>();
    return int.tryParse(session.user.value.id) ?? 0;
  }
}
