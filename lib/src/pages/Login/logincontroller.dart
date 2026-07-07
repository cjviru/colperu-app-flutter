import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/session_controller.dart';
import '../../models/user_session.dart';
import '../../providers/auth_provider.dart';

class LoginController extends GetxController {
  final emailCtrl = TextEditingController();
  final passCtrl  = TextEditingController();

  final _auth = AuthProvider();

  @override
  void onClose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.onClose();
  }

  // Retorna null si ok, o mensaje de error
  Future<String?> login() async {
    final email    = emailCtrl.text.trim();
    final password = passCtrl.text.trim();

    if (email.isEmpty)    return 'Ingresa tu correo';
    if (password.isEmpty) return 'Ingresa tu contraseña';

    try {
      final data     = await _auth.login(email, password);
      final token    = data['token'] as String;
      final empJson  = data['empleado'] as Map<String, dynamic>;

      final session = UserSession(
        id:         empJson['id'].toString(),
        nombre:     '${empJson['nombre']} ${empJson['apellido']}',
        rol:        empJson['rol'] ?? 'cobrador',
        workerName: '${empJson['nombre']} ${empJson['apellido']}',
        email:      empJson['email']?.toString()    ?? '',
        telefono:   empJson['telefono']?.toString() ?? '',
        dni:        empJson['dni']?.toString()      ?? '',
        cargo:      empJson['cargo']?.toString()    ?? '',
      );

      Get.find<SessionController>().initSession(session, token);
      Get.offAllNamed(session.isAdmin ? '/inicio' : '/cobrador/inicio');
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
