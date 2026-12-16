import '../entities/frenazo.dart';
import '../entities/lectura_sensor.dart';
import '../repositories/sensor_repository.dart';
import '../services/detector_frenazos.dart';

class DetectarFrenazos {
  DetectarFrenazos(this._sensor);
  final SensorRepository _sensor;

  Stream<LecturaSensor> lecturas() => _sensor.lecturas;

  Stream<Frenazo> call() {
    final detector = DetectorFrenazos();
    return _sensor.lecturas
        .map(detector.procesar)
        .where((f) => f != null)
        .cast<Frenazo>();
  }
}
