import '../entities/lectura_sensor.dart';

/// Fuente de lecturas del acelerómetro. Quien la consume no sabe si es el
/// sensor real o el simulador: cada lectura trae su [FuenteSensor].
abstract class SensorRepository {
  Stream<LecturaSensor> get lecturas;
}
