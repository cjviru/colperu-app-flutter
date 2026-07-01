class UserSession {
  final String id;
  final String nombre;
  final String rol; // 'admin' | 'cobrador'
  final String workerName;
  final String email;
  final String telefono;
  final String dni;
  final String cargo;

  UserSession({
    required this.id,
    required this.nombre,
    required this.rol,
    required this.workerName,
    this.email    = '',
    this.telefono = '',
    this.dni      = '',
    this.cargo    = '',
  });

  bool get isAdmin => rol == 'admin';

  factory UserSession.fromJson(Map<dynamic, dynamic> json) {
    if (json.isEmpty) return UserSession.empty();
    return UserSession(
      id:         json['id']?.toString()         ?? '',
      nombre:     json['nombre']?.toString()     ?? '',
      rol:        json['rol']?.toString()        ?? '',
      workerName: json['workerName']?.toString() ?? '',
      email:      json['email']?.toString()      ?? '',
      telefono:   json['telefono']?.toString()   ?? '',
      dni:        json['dni']?.toString()        ?? '',
      cargo:      json['cargo']?.toString()      ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id':         id,
    'nombre':     nombre,
    'rol':        rol,
    'workerName': workerName,
    'email':      email,
    'telefono':   telefono,
    'dni':        dni,
    'cargo':      cargo,
  };

  factory UserSession.empty() => UserSession(
    id: '', nombre: '', rol: '', workerName: '',
  );

  bool get isEmpty => id.isEmpty;
}
