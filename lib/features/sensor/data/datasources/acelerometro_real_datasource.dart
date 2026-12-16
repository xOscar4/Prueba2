import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/lectura_sensor.dart';

/// Acelerómetro real del teléfono. Usa la aceleración del usuario (sin la
/// gravedad), por eso con el teléfono quieto sobre la mesa la lectura ronda 0.
class AcelerometroRealDataSource {
  Stream<LecturaSensor> lecturas() {
    return userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).map(
      (e) => LecturaSensor(
        valor: sqrt(e.x * e.x + e.y * e.y + e.z * e.z),
        fuente: FuenteSensor.real,
        instante: DateTime.now(),
      ),
    );
  }
}
