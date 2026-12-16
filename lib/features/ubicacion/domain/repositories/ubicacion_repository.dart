import '../entities/posicion.dart';

enum EstadoPermisoUbicacion { concedido, denegado, servicioDesactivado }

/// GPS del teléfono del conductor.
abstract class UbicacionRepository {
  Future<EstadoPermisoUbicacion> solicitarPermiso();

  /// Posición actual del teléfono, o null si no se pudo obtener.
  Future<Posicion?> posicionActual();

  /// Última posición conocida, sin esperar al GPS (o null).
  Future<Posicion?> ultimaConocida();
}
