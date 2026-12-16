import '../entities/posicion.dart';

/// Posiciones enviadas por el conductor (persistidas en el servidor).
abstract class PosicionesRepository {
  Future<void> guardar(Posicion posicion);

  /// Última posición guardada del vehículo, o null si no hay ninguna.
  Future<Posicion?> ultima();

  /// Posiciones nuevas a medida que se guardan (tiempo real).
  Stream<Posicion> nuevas();
}
