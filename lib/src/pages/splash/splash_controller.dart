import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../controllers/session_controller.dart';

class SplashController extends GetxController {
  void getInitialScreen() {
    Future.delayed(const Duration(seconds: 3), () {
      final session   = Get.find<SessionController>();
      final hasToken  = GetStorage().read<String>('jwt_token') != null;

      // Si hay sesión pero no hay token JWT (sesión de era mock), limpiar y pedir login
      if (session.hasSession && !hasToken) {
        session.logout();
        return;
      }

      if (session.hasSession) {
        Get.offAllNamed(session.isAdmin ? '/inicio' : '/cobrador/inicio');
      } else {
        Get.offAllNamed('/');
      }
    });
  }
}
