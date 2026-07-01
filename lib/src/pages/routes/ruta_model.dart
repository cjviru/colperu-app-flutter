class Ruta {
  final String id;
  final String nombre;
  final String zona;
  final String descripcion;
  final List<String> trabajadores;
  final bool activa;

  const Ruta({
    required this.id,
    required this.nombre,
    required this.zona,
    required this.descripcion,
    required this.trabajadores,
    required this.activa,
  });

  String get initials {
    final parts = nombre.trim().split(' ');
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : nombre.isNotEmpty ? nombre[0].toUpperCase() : 'R';
  }

  Ruta copyWith({
    String? nombre,
    String? zona,
    String? descripcion,
    List<String>? trabajadores,
    bool? activa,
  }) {
    return Ruta(
      id:           id,
      nombre:       nombre       ?? this.nombre,
      zona:         zona         ?? this.zona,
      descripcion:  descripcion  ?? this.descripcion,
      trabajadores: trabajadores ?? this.trabajadores,
      activa:       activa       ?? this.activa,
    );
  }
}
