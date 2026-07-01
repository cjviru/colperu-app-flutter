import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'logincontroller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final LoginController _c = Get.put(LoginController());

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim  = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() { _errorMessage = null; _isLoading = true; });
    final error = await _c.login();
    if (mounted && error != null) {
      setState(() { _isLoading = false; _errorMessage = error; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF42A5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -r.hp(8), right: -r.wp(12),
              child: Container(
                width: r.wp(52), height: r.wp(52),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -r.hp(10), left: -r.wp(14),
              child: Container(
                width: r.wp(66), height: r.wp(66),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: r.wp(7)),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo
                        Container(
                          width: r.ip(10), height: r.ip(10),
                          decoration: BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: r.ip(2), offset: Offset(0, r.hp(1)),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/img/logo.jpeg',
                              width: r.ip(10), height: r.ip(10), fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: r.hp(2.5)),
                        Text('COLPERU', style: TextStyle(
                          color: Colors.white, fontSize: r.ip(3.2),
                          fontWeight: FontWeight.w800, letterSpacing: 4,
                        )),
                        SizedBox(height: r.hp(0.8)),
                        Text('Inicia sesión para continuar', style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75), fontSize: r.ip(1.6),
                        )),
                        SizedBox(height: r.hp(4)),

                        // Tarjeta formulario
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(r.wp(7)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(r.ip(2.5)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: r.ip(3), offset: Offset(0, r.hp(1.5)),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Correo
                              _label(r, 'Correo electrónico'),
                              SizedBox(height: r.hp(1)),
                              _textField(r,
                                controller: _c.emailCtrl,
                                hint: 'Ingresa tu correo',
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              SizedBox(height: r.hp(2.5)),

                              // Contraseña
                              _label(r, 'Contraseña'),
                              SizedBox(height: r.hp(1)),
                              _textField(r,
                                controller: _c.passCtrl,
                                hint: 'Ingresa tu contraseña',
                                icon: Icons.lock_outline_rounded,
                                obscure: _obscurePassword,
                                suffix: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: Colors.grey, size: r.ip(2.4),
                                  ),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),

                              // Error
                              if (_errorMessage != null) ...[
                                SizedBox(height: r.hp(1.5)),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: r.wp(3), vertical: r.hp(1.2)),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(r.ip(1.1)),
                                    border: Border.all(color: Colors.red.shade200),
                                  ),
                                  child: Row(children: [
                                    Icon(Icons.error_outline_rounded,
                                        color: Colors.red.shade600, size: r.ip(2)),
                                    SizedBox(width: r.wp(2)),
                                    Expanded(child: Text(_errorMessage!,
                                        style: TextStyle(
                                          color: Colors.red.shade700, fontSize: r.ip(1.5)))),
                                  ]),
                                ),
                              ],

                              SizedBox(height: r.hp(3.5)),

                              // Botón
                              SizedBox(
                                width: double.infinity, height: r.hp(6.5),
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1565C0),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(r.ip(1.5))),
                                    elevation: 4,
                                  ),
                                  child: _isLoading
                                      ? SizedBox(
                                          width: r.ip(2.5), height: r.ip(2.5),
                                          child: const CircularProgressIndicator(
                                            color: Colors.white, strokeWidth: 2.5))
                                      : Text('Iniciar Sesión', style: TextStyle(
                                          fontSize: r.ip(1.9), fontWeight: FontWeight.w700)),
                                ),
                              ),

                            ],
                          ),
                        ),

                        SizedBox(height: r.hp(3)),
                        Text('v1.0.0', style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4), fontSize: r.ip(1.3))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(Responsive r, String text) => Text(text, style: TextStyle(
    fontSize: r.ip(1.5), fontWeight: FontWeight.w600,
    color: const Color(0xFF37474F), letterSpacing: 0.5,
  ));

  Widget _textField(
    Responsive r, {
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: TextStyle(fontSize: r.ip(1.7)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: r.ip(1.6)),
        prefixIcon: Icon(icon, color: const Color(0xFF1976D2), size: r.ip(2.4)),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF5F7FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r.ip(1.3)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r.ip(1.3)),
          borderSide: const BorderSide(color: Color(0xFF1976D2), width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: r.hp(2), horizontal: r.wp(4)),
      ),
    );
  }
}
