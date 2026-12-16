import '../entities/posicion.dart';
import '../repositories/posiciones_repository.dart';

/// Para el supervisor: última posición conocida y las que van llegando.
class SeguirVehiculo {
  SeguirVehiculo(this._posiciones);
  final PosicionesRepository _posiciones;

  Future<Posicion?> ultima() => _posiciones.ultima();
  Stream<Posicion> nuevas() => _posiciones.nuevas();
}
