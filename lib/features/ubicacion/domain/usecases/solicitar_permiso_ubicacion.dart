import '../repositories/ubicacion_repository.dart';

class SolicitarPermisoUbicacion {
  SolicitarPermisoUbicacion(this._ubicacion);
  final UbicacionRepository _ubicacion;

  Future<EstadoPermisoUbicacion> call() => _ubicacion.solicitarPermiso();
}
