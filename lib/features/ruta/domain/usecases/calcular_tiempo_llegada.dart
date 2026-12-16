import '../../../ubicacion/domain/repositories/posiciones_repository.dart';
import '../entities/ruta_estimada.dart';
import '../repositories/ruta_repository.dart';

class SinPosicionException implements Exception {}

/// Distancia y tiempo desde la última posición del vehículo al punto de entrega.
class CalcularTiempoLlegada {
  CalcularTiempoLlegada(
    this._posiciones,
    this._rutas, {
    required this.latEntrega,
    required this.lonEntrega,
  });

  final PosicionesRepository _posiciones;
  final RutaRepository _rutas;
  final double latEntrega;
  final double lonEntrega;

  Future<RutaEstimada> call() async {
    final posicion = await _posiciones.ultima();
    if (posicion == null) throw SinPosicionException();
    return _rutas.calcular(
      latOrigen: posicion.latitud,
      lonOrigen: posicion.longitud,
      latDestino: latEntrega,
      lonDestino: lonEntrega,
    );
  }
}
