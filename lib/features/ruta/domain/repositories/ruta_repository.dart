import '../entities/ruta_estimada.dart';

abstract class RutaRepository {
  /// Distancia y tiempo por carretera. Lanza una excepción si la API falla.
  Future<RutaEstimada> calcular({
    required double latOrigen,
    required double lonOrigen,
    required double latDestino,
    required double lonDestino,
  });
}
