import 'dart:io';

import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Animaciones decorativas de LottieFiles (assets/animaciones). No cambian
/// textos ni comportamiento. En las pruebas automáticas se dibuja un espacio
/// vacío del mismo tamaño para que las animaciones en bucle no las bloqueen.
class Animacion extends StatelessWidget {
  const Animacion(
    this.nombre, {
    super.key,
    required this.alto,
    this.repetir = true,
  });

  final String nombre;
  final double alto;
  final bool repetir;

  static final bool _enPruebas = Platform.environment.containsKey(
    'FLUTTER_TEST',
  );

  @override
  Widget build(BuildContext context) {
    if (_enPruebas) return SizedBox(height: alto, width: alto);
    return ExcludeSemantics(
      child: Lottie.asset(
        'assets/animaciones/$nombre.json',
        height: alto,
        repeat: repetir,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => SizedBox(height: alto),
      ),
    );
  }
}
