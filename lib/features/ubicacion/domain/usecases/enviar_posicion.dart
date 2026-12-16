import '../entities/posicion.dart';
import '../repositories/posiciones_repository.dart';
import '../repositories/ubicacion_repository.dart';

/// Toma la posición del teléfono y la guarda. Devuelve la posición enviada.
class EnviarPosicion {
  EnviarPosicion(this._ubicacion, this._posiciones);
  final UbicacionRepository _ubicacion;
  final PosicionesRepository _posiciones;

  Future<Posicion?> call() async {
    final posicion = await _ubicacion.posicionActual();
    if (posicion == null) return null;
    await _posiciones.guardar(posicion);
    return posicion;
  }
}
