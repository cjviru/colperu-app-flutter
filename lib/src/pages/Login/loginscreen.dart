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
    with TickerProviderStateMixin {
  final LoginController _c = Get.put(LoginController());

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  late AnimationController _loadingAnimController;
  late Animation<double> _loadingAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();

    _loadingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _loadingAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
          parent: _loadingAnimController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _loadingAnimController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });
    _loadingAnimController.repeat(reverse: true);
    final error = await _c.login();
    if (mounted) {
      _loadingAnimController.stop();
      _loadingAnimController.reset();
      if (error != null) {
        setState(() {
          _isLoading = false;
          _errorMessage = error;
        });
      }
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
              top: -r.hp(8),
              right: -r.wp(12),
              child: Container(
                width: r.wp(52),
                height: r.wp(52),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -r.hp(10),
              left: -r.wp(14),
              child: Container(
                width: r.wp(66),
                height: r.wp(66),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: r.wp(7), vertical: r.hp(4)),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Card con logo flotante en el borde superior
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            // Tarjeta flotante
                            Container(
                              width: double.infinity,
                              margin: EdgeInsets.only(top: r.hp(6)),
                              clipBehavior: Clip.antiAlias,
                              padding: EdgeInsets.only(
                                left: r.wp(7),
                                right: r.wp(7),
                                top: r.hp(6),
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(r.ip(2.5)),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.15),
                                    blurRadius: r.ip(3),
                                    offset: Offset(0, r.hp(1.5)),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(height: r.hp(4)),
                                  Text(
                                    'BIENVENIDO',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: r.ip(3.2),
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'TitilliumWeb',
                                    ),
                                  ),
                                  SizedBox(height: r.hp(3.5)),

                                  _label(r, 'Correo electrónico'),
                                  SizedBox(height: r.hp(1)),
                                  _textField(
                                    r,
                                    controller: _c.emailCtrl,
                                    hint: 'Ingresa tu correo',
                                    icon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  SizedBox(height: r.hp(2.5)),

                                  _label(r, 'Contraseña'),
                                  SizedBox(height: r.hp(1)),
                                  _textField(
                                    r,
                                    controller: _c.passCtrl,
                                    hint: 'Ingresa tu contraseña',
                                    icon: Icons.lock_outline_rounded,
                                    obscure: _obscurePassword,
                                    suffix: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: Colors.grey,
                                        size: r.ip(2.4),
                                      ),
                                      onPressed: () => setState(() =>
                                          _obscurePassword = !_obscurePassword),
                                    ),
                                  ),

                                  if (_errorMessage != null) ...[
                                    SizedBox(height: r.hp(1.5)),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: r.wp(3),
                                          vertical: r.hp(1.2)),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius:
                                            BorderRadius.circular(r.ip(1.1)),
                                        border: Border.all(
                                            color: Colors.red.shade200),
                                      ),
                                      child: Row(children: [
                                        Icon(Icons.error_outline_rounded,
                                            color: Colors.red.shade600,
                                            size: r.ip(2)),
                                        SizedBox(width: r.wp(2)),
                                        Expanded(
                                            child: Text(_errorMessage!,
                                                style: TextStyle(
                                                  color: Colors.red.shade700,
                                                  fontSize: r.ip(1.5),
                                                  fontFamily: 'TitilliumWeb',
                                                ))),
                                      ]),
                                    ),
                                  ],

                                  SizedBox(height: r.hp(3.5)),

                                  SizedBox(
                                    width: double.infinity,
                                    height: r.hp(6.5),
                                    child: ElevatedButton(
                                      onPressed: _isLoading ? null : _login,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF1565C0),
                                        foregroundColor: Colors.white,
                                        disabledBackgroundColor:
                                            const Color(0xFF1565C0)
                                                .withValues(alpha: 0.6),
                                        disabledForegroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(
                                                    r.ip(4))),
                                        elevation: 4,
                                      ),
                                      child: Text(
                                        'Iniciar Sesión',
                                        style: TextStyle(
                                          fontSize: r.ip(1.9),
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'TitilliumWeb',
                                        ),
                                      ),
                                    ),
                                  ),

                                  SizedBox(height: r.hp(2)),
                                  Image.asset(
                                    'assets/img/capirabara 2.png',
                                    width: r.wp(20),
                                  ),
                                ],
                              ),
                            ),

                            // Logo montado sobre el borde superior de la tarjeta
                            Image.asset(
                              'assets/img/logoSF.png',
                              width: r.wp(60),
                            ),
                          ],
                        ),

                        // Capibara caminando — visible solo durante el login
                        if (_isLoading) ...[
                          SizedBox(height: r.hp(2)),
                          AnimatedBuilder(
                            animation: _loadingAnim,
                            builder: (ctx, _) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Align(
                                    alignment: Alignment(
                                        _loadingAnim.value * 2 - 1, 0),
                                    child: Image.asset(
                                      'assets/img/capibara 1.png',
                                      width: r.wp(8),
                                    ),
                                  ),
                                  SizedBox(height: r.hp(0.5)),
                                  Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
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

  Widget _label(Responsive r, String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontSize: r.ip(1.5),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF37474F),
            letterSpacing: 0.5,
            fontFamily: 'TitilliumWeb',
          ),
        ),
      );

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
      style: TextStyle(fontSize: r.ip(1.7), fontFamily: 'TitilliumWeb'),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            TextStyle(fontSize: r.ip(1.6), fontFamily: 'TitilliumWeb'),
        prefixIcon: Icon(icon,
            color: const Color(0xFF1976D2), size: r.ip(2.4)),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF5F7FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r.ip(1.3)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(r.ip(1.3)),
          borderSide:
              const BorderSide(color: Color(0xFF1976D2), width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
            vertical: r.hp(2), horizontal: r.wp(4)),
      ),
    );
  }
}
