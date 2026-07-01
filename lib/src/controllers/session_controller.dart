import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/user_session.dart';

class SessionController extends GetxController {
  static const _sessionKey = 'session';
  static const _tokenKey   = 'jwt_token';
  final _box = GetStorage();

  final user = UserSession.empty().obs;

  @override
  void onInit() {
    super.onInit();
    _loadFromStorage();
  }

  void _loadFromStorage() {
    final data = _box.read<Map>(_sessionKey);
    if (data != null && data.isNotEmpty) {
      user.value = UserSession.fromJson(data);
    }
  }

  void initSession(UserSession session, String token) {
    user.value = session;
    _box.write(_sessionKey, session.toJson());
    _box.write(_tokenKey, token);
  }

  void logout() {
    user.value = UserSession.empty();
    _box.remove(_sessionKey);
    _box.remove(_tokenKey);
    Get.offAllNamed('/');
  }

  bool   get isAdmin    => user.value.isAdmin;
  String get nombre     => user.value.nombre;
  String get workerName => user.value.workerName;
  bool   get hasSession => !user.value.isEmpty;
}
