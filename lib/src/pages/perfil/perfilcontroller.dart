import 'package:get/get.dart';
import '../../controllers/session_controller.dart';
import '../../providers/auth_provider.dart';

class PerfilController extends GetxController {
  final _authProvider = AuthProvider();

  final nombre   = ''.obs;
  final rol      = ''.obs;
  final email    = ''.obs;
  final telefono = ''.obs;
  final dni      = ''.obs;
  final cargo    = ''.obs;
  final initials = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final session = Get.find<SessionController>();
    final user    = session.user.value;

    nombre.value   = user.nombre;
    rol.value      = user.isAdmin ? 'Administrador' : 'Cobrador';
    email.value    = user.email;
    telefono.value = user.telefono;
    dni.value      = user.dni;
    cargo.value    = user.cargo;

    final parts = user.nombre.trim().split(' ');
    initials.value = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : parts[0][0].toUpperCase();
  }

  Future<String?> changePassword(String current, String newPass) async {
    try {
      await _authProvider.changePassword(current, newPass);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  void logout() => Get.find<SessionController>().logout();
}
