class Prestamo {
  final String id;
  final String clienteId;
  final double monto;
  final int    totalCuotas;
  final int    cuotasPagadas;
  final double montoCuota;
  final double montoInteres;
  final String frecuenciaPago; // 'diario' | 'semanal' | 'quincenal' | 'mensual'
  final String estado;         // 'al_dia' | 'vencido' | 'cancelado'
  final String fechaInicio;
  final String fechaFin;

  const Prestamo({
    required this.id,
    required this.clienteId,
    required this.monto,
    required this.totalCuotas,
    required this.cuotasPagadas,
    required this.montoCuota,
    required this.montoInteres,
    required this.frecuenciaPago,
    required this.estado,
    required this.fechaInicio,
    required this.fechaFin,
  });

  double get progreso         => totalCuotas > 0 ? cuotasPagadas / totalCuotas : 0;
  int    get cuotasPendientes => totalCuotas - cuotasPagadas;

  // Estado calculado en el frontend porque el backend no actualiza el campo.
  // Usa cuotasPagadas/totalCuotas y el calendario de pagos para determinarlo.
  String get computedEstado {
    if (estado == 'anulado' || estado == 'pagado' || estado == 'cancelado') return estado;
    if (totalCuotas > 0 && cuotasPagadas >= totalCuotas) return 'pagado';
    if (cuotasPagadas < totalCuotas) {
      final hoy  = DateTime.now();
      final hoyN = DateTime(hoy.year, hoy.month, hoy.day);
      if (fechaFin.isNotEmpty) {
        try {
          final fin = DateTime.parse(fechaFin);
          if (DateTime(fin.year, fin.month, fin.day).isBefore(hoyN)) {
            return 'expirado';
          }
        } catch (_) {}
      }
      if (fechaInicio.isNotEmpty) {
        try {
          final inicio = DateTime.parse(fechaInicio);
          final venc   = _vencCuota(inicio, cuotasPagadas + 1, frecuenciaPago);
          if (DateTime(venc.year, venc.month, venc.day).isBefore(hoyN)) {
            return 'vencido';
          }
        } catch (_) {}
      }
    }
    return estado.isEmpty ? 'al_dia' : estado;
  }

  static DateTime _vencCuota(DateTime inicio, int n, String frecuencia) {
    switch (frecuencia) {
      case 'diario':    return inicio.add(Duration(days: n));
      case 'semanal':   return inicio.add(Duration(days: n * 7));
      case 'quincenal': return inicio.add(Duration(days: n * 15));
      default:          return _addMonths(inicio, n);
    }
  }

  static DateTime _addMonths(DateTime d, int months) {
    int m   = d.month + months;
    int y   = d.year + (m - 1) ~/ 12;
    m       = (m - 1) % 12 + 1;
    int day = d.day;
    final maxDay = DateTime(y, m + 1, 0).day;
    if (day > maxDay) day = maxDay;
    return DateTime(y, m, day);
  }

  String get estadoLabel {
    switch (computedEstado) {
      case 'al_dia':    return 'Al día';
      case 'vencido':   return 'Vencido';
      case 'expirado':  return 'Expirado';
      case 'pagado':    return 'Pagado';
      case 'anulado':   return 'Anulado';
      case 'cancelado': return 'Cancelado';
      default:          return computedEstado;
    }
  }

  String get frecuenciaLabel {
    switch (frecuenciaPago) {
      case 'diario':    return 'Diario';
      case 'semanal':   return 'Semanal';
      case 'quincenal': return 'Quincenal';
      default:          return 'Mensual';
    }
  }

  factory Prestamo.fromJson(Map<String, dynamic> json) {
    return Prestamo(
      id:             json['id'].toString(),
      clienteId:      json['cliente_id'].toString(),
      monto:          double.tryParse(json['monto'].toString())       ?? 0,
      totalCuotas:    (json['total_cuotas']   as num?)?.toInt()       ?? 0,
      cuotasPagadas:  (json['cuotas_pagadas'] as num?)?.toInt()       ?? 0,
      montoCuota:     double.tryParse(json['monto_cuota'].toString())    ?? 0,
      montoInteres:   double.tryParse(json['monto_interes']?.toString() ?? '0') ?? 0,
      frecuenciaPago: json['frecuencia_pago'] ?? 'mensual',
      estado:         json['estado']          ?? '',
      fechaInicio:    json['fecha_inicio']    ?? '',
      fechaFin:       json['fecha_fin']       ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'cliente_id':      clienteId,
    'monto':           monto,
    'total_cuotas':    totalCuotas,
    'monto_cuota':     montoCuota,
    'monto_interes':   montoInteres,
    'frecuencia_pago': frecuenciaPago,
    'estado':          estado,
    'fecha_inicio':    fechaInicio,
    'fecha_fin':       fechaFin,
  };
}

class Cuota {
  final int    id;
  final int    prestamoId;
  final int    numero;
  final String fechaVencimiento;
  final String? fechaPago;
  final double monto;
  final String estado; // 'pagada' | 'pendiente' | 'vencida'

  const Cuota({
    required this.id,
    required this.prestamoId,
    required this.numero,
    required this.fechaVencimiento,
    this.fechaPago,
    required this.monto,
    required this.estado,
  });

  factory Cuota.fromJson(Map<String, dynamic> json) {
    return Cuota(
      id:               (json['id']          as num?)?.toInt() ?? 0,
      prestamoId:       (json['prestamo_id'] as num?)?.toInt() ?? 0,
      numero:           (json['numero']      as num?)?.toInt() ?? 0,
      fechaVencimiento: json['fecha_vencimiento'] ?? '',
      fechaPago:        json['fecha_pago'],
      monto:            double.tryParse(json['monto'].toString()) ?? 0,
      estado:           json['estado'] ?? '',
    );
  }

  Cuota copyWith({
    int?    id,
    int?    prestamoId,
    int?    numero,
    String? fechaVencimiento,
    String? fechaPago,
    double? monto,
    String? estado,
  }) {
    return Cuota(
      id:               id               ?? this.id,
      prestamoId:       prestamoId       ?? this.prestamoId,
      numero:           numero           ?? this.numero,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      fechaPago:        fechaPago        ?? this.fechaPago,
      monto:            monto            ?? this.monto,
      estado:           estado           ?? this.estado,
    );
  }
}
