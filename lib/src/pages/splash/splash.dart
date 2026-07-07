import 'package:colperu/src/pages/splash/splash_controller.dart';
import 'package:colperu/src/config/themes/colors.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScrenn extends StatefulWidget {
  const SplashScrenn({super.key});

  @override
  State<SplashScrenn> createState() => _SplashState();
}

class _SplashState extends State<SplashScrenn> with TickerProviderStateMixin {
  final SplashController controller = Get.put(SplashController());

  late final AnimationController _logoCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _progressCtrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _subtitleFade;

  @override
  void initState() {
    super.initState();
    controller.getInitialScreen();

    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOutBack),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: const Interval(0.0, 0.5)),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _textCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textCtrl, curve: const Interval(0.0, 0.6)),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _textCtrl,
        curve: const Interval(0.2, 0.9, curve: Curves.easeOut),
      ),
    );
    _subtitleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textCtrl, curve: const Interval(0.3, 1.0)),
    );

    _logoCtrl.forward().then((_) {
      _textCtrl.forward();
      _progressCtrl.forward();
    });
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _pulseCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ColorsApp.blueNavy, ColorsApp.depBlue],
            stops: const [0.0, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Círculo decorativo superior derecho
            Positioned(
              top: -r.ip(14),
              right: -r.ip(14),
              child: _circle(r.ip(36), Colors.white.withValues(alpha: 0.04)),
            ),
            Positioned(
              top: -r.ip(6),
              right: -r.ip(6),
              child: _circle(r.ip(20), Colors.white.withValues(alpha: 0.03)),
            ),
            // Círculo decorativo inferior izquierdo
            Positioned(
              bottom: -r.ip(16),
              left: -r.ip(16),
              child: _circle(r.ip(40), Colors.white.withValues(alpha: 0.03)),
            ),
            Positioned(
              bottom: -r.ip(6),
              left: -r.ip(6),
              child: _circle(r.ip(22), Colors.white.withValues(alpha: 0.04)),
            ),

            // Contenido central
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo con anillo pulsante
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, child) {
                      final t = _pulseCtrl.value;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          Opacity(
                            opacity: (1 - t).clamp(0.0, 1.0),
                            child: Container(
                              width: r.ip(15) + r.ip(5) * t,
                              height: r.ip(15) + r.ip(5) * t,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          child!,
                        ],
                      );
                    },
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: FadeTransition(
                        opacity: _logoFade,
                        child: Container(
                          width: r.ip(13.5),
                          height: r.ip(13.5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: r.ip(3),
                                spreadRadius: r.ip(0.3),
                              ),
                              BoxShadow(
                                color: ColorsApp.blueNavy.withValues(alpha: 0.4),
                                blurRadius: r.ip(5),
                                spreadRadius: r.ip(0.5),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(r.ip(1.8)),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/img/logoSF.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: r.hp(4.5)),

                  // Nombre de la empresa
                  SlideTransition(
                    position: _titleSlide,
                    child: FadeTransition(
                      opacity: _titleFade,
                      child: Text(
                        'COLPERU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: r.ip(3.4),
                          fontWeight: FontWeight.w900,
                          letterSpacing: r.ip(0.9),
                          fontFamily: 'TitilliumWeb',
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: r.hp(1.2)),

                  // Línea divisora
                  SlideTransition(
                    position: _titleSlide,
                    child: FadeTransition(
                      opacity: _titleFade,
                      child: Container(
                        width: r.wp(14),
                        height: 1.5,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: r.hp(1.2)),

                  // Subtítulo
                  SlideTransition(
                    position: _subtitleSlide,
                    child: FadeTransition(
                      opacity: _subtitleFade,
                      child: Text(
                        'Sistema de Gestión de Cobros',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: r.ip(1.4),
                          fontWeight: FontWeight.w300,
                          letterSpacing: r.ip(0.06),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Barra de progreso inferior
            Positioned(
              bottom: r.hp(7),
              left: r.wp(14),
              right: r.wp(14),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _progressCtrl,
                    builder: (_, __) => Align(
                      alignment: Alignment(_progressCtrl.value * 2 - 1, 0),
                      child: Image.asset(
                        'assets/img/capibara 1.png',
                        width: r.wp(8),
                      ),
                    ),
                  ),
                  SizedBox(height: r.hp(0.5)),
                  AnimatedBuilder(
                    animation: _progressCtrl,
                    builder: (_, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(r.ip(0.5)),
                      child: LinearProgressIndicator(
                        value: _progressCtrl.value,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withValues(alpha: 0.75),
                        ),
                        minHeight: r.ip(0.25),
                      ),
                    ),
                  ),
                  SizedBox(height: r.hp(1.2)),
                  FadeTransition(
                    opacity: _subtitleFade,
                    child: Text(
                      'Cargando...',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: r.ip(1.0),
                        letterSpacing: r.ip(0.05),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
