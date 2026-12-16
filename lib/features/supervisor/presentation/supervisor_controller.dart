import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../frenazos/domain/entities/alerta_conduccion.dart';
import '../../frenazos/domain/usecases/escuchar_alertas.dart';
import '../../ruta/domain/entities/ruta_estimada.dart';
import '../../ruta/domain/usecases/calcular_tiempo_llegada.dart';
import '../../ubicacion/domain/entities/posicion.dart';
import '../../ubicacion/domain/usecases/seguir_vehiculo.dart';

enum EstadoLlegada { cargando, sinPosicion, listo, error }

class SupervisorController extends ChangeNotifier {
  SupervisorController({
    required SeguirVehiculo seguirVehiculo,
    required CalcularTiempoLlegada calcularTiempoLlegada,
    required EscucharAlertas escucharAlertas,
  }) : _seguir = seguirVehiculo,
       _calcular = calcularTiempoLlegada,
       _alertas = escucharAlertas;

  final SeguirVehiculo _seguir;
  final CalcularTiempoLlegada _calcular;
  final EscucharAlertas _alertas;

  Posicion? posicionVehiculo;
  EstadoLlegada estadoLlegada = EstadoLlegada.cargando;
  RutaEstimada? ruta;
  AlertaConduccion? alerta;

  StreamSubscription<Posicion>? _subPosiciones;
  StreamSubscription<AlertaConduccion>? _subAlertas;
  bool _cerrado = false;

  Future<void> iniciar() async {
    _subPosiciones = _seguir.nuevas().listen((p) {
      posicionVehiculo = p;
      _notificar();
    });
    _subAlertas = _alertas().listen((a) {
      alerta = a;
      _notificar();
    });
    try {
      final ultima = await _seguir.ultima();
      if (ultima != null &&
          (posicionVehiculo == null ||
              ultima.instante.isAfter(posicionVehiculo!.instante))) {
        posicionVehiculo = ultima;
      }
    } catch (_) {}
    _notificar();
    await actualizarLlegada();
  }

  /// Consulta la ruta (al abrir la pantalla y con Actualizar / Reintentar).
  Future<void> actualizarLlegada() async {
    estadoLlegada = EstadoLlegada.cargando;
    _notificar();
    try {
      ruta = await _calcular();
      estadoLlegada = EstadoLlegada.listo;
    } on SinPosicionException {
      ruta = null;
      estadoLlegada = EstadoLlegada.sinPosicion;
    } catch (_) {
      ruta = null;
      estadoLlegada = EstadoLlegada.error;
    }
    _notificar();
  }

  void cerrarAlerta() {
    alerta = null;
    _notificar();
  }

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    _subPosiciones?.cancel();
    _subAlertas?.cancel();
    super.dispose();
  }
}
