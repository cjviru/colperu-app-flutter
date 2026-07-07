class Ruta {
  final String id;
  final String ruta;
  final String direccion;
  final String descripcionReferencias;
  final List<int> empleadoIds;
  final List<String> trabajadores;
  final bool activa;

  const Ruta({
    required this.id,
    required this.ruta,
    required this.direccion,
    required this.descripcionReferencias,
    required this.empleadoIds,
    required this.trabajadores,
    required this.activa,
  });

  String get initials {
    final parts = ruta.trim().split(' ');
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : ruta.isNotEmpty ? ruta[0].toUpperCase() : 'R';
  }

  factory Ruta.fromJson(Map<String, dynamic> json) {
    final empleadosList = (json['empleados'] as List? ?? [])
        .cast<Map<String, dynamic>>();

    return Ruta(
      id:                     json['id'].toString(),
      ruta:                   json['ruta'] as String? ?? '',
      direccion:              json['direccion'] as String? ?? '',
      descripcionReferencias: json['descripcion_referencias'] as String? ?? '',
      empleadoIds:            empleadosList.map((e) => (e['id'] as num).toInt()).toList(),
      trabajadores:           empleadosList
          .map((e) => '${e['nombre'] ?? ''} ${e['apellido'] ?? ''}'.trim())
          .toList(),
      activa: json['activa'] == true || json['activa'] == 1,
    );
  }

  Ruta copyWith({
    String? ruta,
    String? direccion,
    String? descripcionReferencias,
    List<int>? empleadoIds,
    List<String>? trabajadores,
    bool? activa,
  }) {
    return Ruta(
      id:                     id,
      ruta:                   ruta                   ?? this.ruta,
      direccion:              direccion              ?? this.direccion,
      descripcionReferencias: descripcionReferencias ?? this.descripcionReferencias,
      empleadoIds:            empleadoIds            ?? this.empleadoIds,
      trabajadores:           trabajadores           ?? this.trabajadores,
      activa:                 activa                 ?? this.activa,
    );
  }
}
