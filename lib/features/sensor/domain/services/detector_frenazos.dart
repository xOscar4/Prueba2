import '../entities/frenazo.dart';
import '../entities/lectura_sensor.dart';

/// Reconoce un frenazo brusco: una desaceleración fuerte (lectura >= [umbral])
/// que dura una fracción de segundo (entre [duracionMinima] y
/// [duracionMaxima]). Tras un frenazo se ignoran picos durante [refractario]
/// para no contar dos veces el rebote del mismo frenazo.
class DetectorFrenazos {
  DetectorFrenazos({
    this.umbral = 8.0,
    this.duracionMinima = const Duration(milliseconds: 30),
    this.duracionMaxima = const Duration(seconds: 1),
    this.refractario = const Duration(seconds: 2),
  });

  final double umbral;
  final Duration duracionMinima;
  final Duration duracionMaxima;
  final Duration refractario;

  DateTime? _inicioPico;
  double _valorPico = 0;
  FuenteSensor _fuentePico = FuenteSensor.real;
  DateTime? _ultimoFrenazo;

  /// Procesa una lectura; devuelve el frenazo cuando termina un pico válido.
  Frenazo? procesar(LecturaSensor lectura) {
    if (lectura.valor >= umbral) {
      _inicioPico ??= lectura.instante;
      if (lectura.valor > _valorPico) _valorPico = lectura.valor;
      _fuentePico = lectura.fuente;
      return null;
    }
    final inicio = _inicioPico;
    if (inicio == null) return null;

    final duracion = lectura.instante.difference(inicio);
    final pico = _valorPico;
    final fuente = _fuentePico;
    _inicioPico = null;
    _valorPico = 0;

    if (duracion < duracionMinima || duracion > duracionMaxima) return null;
    final ultimo = _ultimoFrenazo;
    if (ultimo != null && lectura.instante.difference(ultimo) < refractario) {
      return null;
    }
    _ultimoFrenazo = lectura.instante;
    return Frenazo(instante: inicio, lecturaPico: pico, fuente: fuente);
  }
}
