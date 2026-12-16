import 'package:clock/clock.dart';

import '../../domain/entities/lectura_sensor.dart';

/// Simulador del acelerómetro: emite la lectura fijada con el control
/// deslizante y, al simular un frenazo, un pico corto igual al de un frenazo
/// real (12 m/s² durante 300 ms).
class SimuladorDataSource {
  SimuladorDataSource({DateTime Function()? reloj})
    : _reloj = reloj ?? clock.now;

  static const periodo = Duration(milliseconds: 50);
  static const valorFrenazo = 12.0;
  static const duracionFrenazo = Duration(milliseconds: 300);

  final DateTime Function() _reloj;
  double lecturaManual = 0;
  DateTime? _finFrenazo;

  void simularFrenazo() => _finFrenazo = _reloj().add(duracionFrenazo);

  LecturaSensor lecturaActual() {
    final ahora = _reloj();
    final fin = _finFrenazo;
    final enFrenazo = fin != null && ahora.isBefore(fin);
    return LecturaSensor(
      valor: enFrenazo ? valorFrenazo : lecturaManual,
      fuente: FuenteSensor.simulada,
      instante: ahora,
    );
  }

  Stream<LecturaSensor> lecturas() =>
      Stream.periodic(periodo, (_) => lecturaActual());
}
