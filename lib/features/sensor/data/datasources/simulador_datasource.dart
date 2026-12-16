import 'package:clock/clock.dart';

import '../../domain/entities/lectura_sensor.dart';

/// Simulador del acelerómetro: emite la lectura fijada con el control
/// deslizante y, al simular un frenazo, un pico aislado igual al de un frenazo
/// real: 0 m/s² (100 ms), 12 m/s² (300 ms) y 0 m/s² (100 ms). Así el frenazo
/// se reconoce siempre, aunque el deslizador esté por encima del umbral.
class SimuladorDataSource {
  SimuladorDataSource({DateTime Function()? reloj})
    : _reloj = reloj ?? clock.now;

  static const periodo = Duration(milliseconds: 50);
  static const valorFrenazo = 12.0;
  static const _antes = Duration(milliseconds: 100);
  static const duracionFrenazo = Duration(milliseconds: 300);
  static const _despues = Duration(milliseconds: 100);

  final DateTime Function() _reloj;
  double lecturaManual = 0;
  DateTime? _inicioFrenazo;

  void simularFrenazo() => _inicioFrenazo = _reloj();

  LecturaSensor lecturaActual() {
    final ahora = _reloj();
    return LecturaSensor(
      valor: _valor(ahora),
      fuente: FuenteSensor.simulada,
      instante: ahora,
    );
  }

  double _valor(DateTime ahora) {
    final inicio = _inicioFrenazo;
    if (inicio == null) return lecturaManual;
    final t = ahora.difference(inicio);
    if (t < _antes) return 0;
    if (t < _antes + duracionFrenazo) return valorFrenazo;
    if (t < _antes + duracionFrenazo + _despues) return 0;
    _inicioFrenazo = null;
    return lecturaManual;
  }

  Stream<LecturaSensor> lecturas() =>
      Stream.periodic(periodo, (_) => lecturaActual());
}
