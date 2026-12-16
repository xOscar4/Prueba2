import 'package:dio/dio.dart';

import '../domain/entities/ruta_estimada.dart';
import '../domain/repositories/ruta_repository.dart';

/// Rutas por carretera con OSRM (servidor público, sin clave).
class OsrmRutaRepository implements RutaRepository {
  OsrmRutaRepository(this._dio);
  final Dio _dio;

  @override
  Future<RutaEstimada> calcular({
    required double latOrigen,
    required double lonOrigen,
    required double latDestino,
    required double lonDestino,
  }) async {
    // OSRM recibe las coordenadas como longitud,latitud.
    final respuesta = await _dio.get<Map<String, dynamic>>(
      '/route/v1/driving/$lonOrigen,$latOrigen;$lonDestino,$latDestino',
      queryParameters: {'overview': 'false'},
    );
    final datos = respuesta.data;
    final rutas = datos?['routes'] as List?;
    if (datos == null ||
        datos['code'] != 'Ok' ||
        rutas == null ||
        rutas.isEmpty) {
      throw Exception('OSRM no devolvió una ruta');
    }
    final ruta = rutas.first as Map<String, dynamic>;
    return RutaEstimada(
      distanciaMetros: (ruta['distance'] as num).toDouble(),
      duracion: Duration(seconds: (ruta['duration'] as num).round()),
    );
  }
}
