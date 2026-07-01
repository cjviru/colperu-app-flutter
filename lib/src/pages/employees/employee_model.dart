class Employee {
  final String id;
  final String nombre;
  final String apellido;
  final String dni;
  final String telefono;
  final String cargo;
  final String salario;
  final String email;
  final String rol; // 'admin' | 'cobrador'
  final bool   activo;

  Employee({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.dni,
    required this.telefono,
    required this.cargo,
    required this.salario,
    required this.email,
    this.rol    = 'cobrador',
    this.activo = true,
  });

  String get nombreCompleto => '$nombre $apellido';

  String get initials {
    final n = nombre.isNotEmpty   ? nombre[0]   : '';
    final a = apellido.isNotEmpty ? apellido[0] : '';
    return '$n$a'.toUpperCase();
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id:       json['id'].toString(),
      nombre:   json['nombre']   ?? '',
      apellido: json['apellido'] ?? '',
      dni:      json['dni']      ?? '',
      telefono: json['telefono'] ?? '',
      cargo:    json['cargo']    ?? '',
      salario:  json['salario']?.toString() ?? '',
      email:    json['email']    ?? '',
      rol:      json['rol']      ?? 'cobrador',
      activo:   json['activo'] == true || json['activo'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'nombre':   nombre,
    'apellido': apellido,
    'dni':      dni,
    'telefono': telefono,
    'cargo':    cargo,
    'salario':  salario,
    'email':    email,
    'rol':      rol,
    'activo':   activo,
  };

  Employee copyWith({
    String? nombre,
    String? apellido,
    String? dni,
    String? telefono,
    String? cargo,
    String? salario,
    String? email,
    String? rol,
    bool?   activo,
  }) {
    return Employee(
      id:       id,
      nombre:   nombre   ?? this.nombre,
      apellido: apellido ?? this.apellido,
      dni:      dni      ?? this.dni,
      telefono: telefono ?? this.telefono,
      cargo:    cargo    ?? this.cargo,
      salario:  salario  ?? this.salario,
      email:    email    ?? this.email,
      rol:      rol      ?? this.rol,
      activo:   activo   ?? this.activo,
    );
  }
}
