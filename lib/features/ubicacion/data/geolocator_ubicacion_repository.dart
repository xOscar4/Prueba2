import 'package:geolocator/geolocator.dart';

import '../domain/entities/posicion.dart';
import '../domain/repositories/ubicacion_repository.dart';

class GeolocatorUbicacionRepository implements UbicacionRepository {
  Posicion? _ultima;

  @override
  Future<Posicion?> ultimaConocida() async {
    if (_ultima != null) return _ultima;
    try {
      final p = await Geolocator.getLastKnownPosition();
      return p == null ? null : _aPosicion(p);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<EstadoPermisoUbicacion> solicitarPermiso() async {
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied ||
        permiso == LocationPermission.deniedForever) {
      return EstadoPermisoUbicacion.denegado;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      return EstadoPermisoUbicacion.servicioDesactivado;
    }
    return EstadoPermisoUbicacion.concedido;
  }

  @override
  Future<Posicion?> posicionActual() async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return _aPosicion(p);
    } catch (_) {
      try {
        final p = await Geolocator.getLastKnownPosition();
        return p == null ? null : _aPosicion(p);
      } catch (_) {
        return null;
      }
    }
  }

  Posicion _aPosicion(Position p) => _ultima = Posicion(
    latitud: p.latitude,
    longitud: p.longitude,
    instante: DateTime.now(),
  );
}
