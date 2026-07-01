import 'package:flutter/cupertino.dart';
import 'dart:math' as math;

class Responsive {
  final double width, height, inch;

  //clase para hacer Responsive las Pantallas
  Responsive({
    required this.width,
    required this.height,
    required this.inch,
  });

  //metodo para obtener el Responsive de la pantalla
  factory Responsive.of(BuildContext context) {
    final MediaQueryData data = MediaQuery.of(context);
    final size = data.size;

    final inch = math.sqrt(math.pow(size.width, 2) + math.pow(size.height, 2));//calcular la diagonal en pilxeles
    return Responsive(width: size.width, height: size.height, inch: inch);//calcular el ancho, alto y diagonal de la pantalla
  }

  //ancho de la pantalla
  double wp(double percent) {
      return this.width * percent / 100;//calcular el ancho de la pantalla en porcentaje
    }

  //alto de la pantalla
  double hp(double percent) {
    return this.height * percent / 100;//calcular el alto de la pantalla en porcentaje
  }

  //inch o diagonal del ratio de pantalla
  double ip(double percent) {
    return this.inch * percent / 100;//calcular la diagonal de la pantalla en porcentaje
  }
}
