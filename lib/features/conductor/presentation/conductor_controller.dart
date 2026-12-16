import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../frenazos/domain/usecases/registrar_frenazo.dart';
import '../../sensor/domain/entities/frenazo.dart';
import '../../sensor/domain/entities/lectura_sensor.dart';
import '../../sensor/domain/usecases/detectar_frenazos.dart';
import '../../ubicacion/domain/entities/posicion.dart';
import '../../ubicacion/domain/repositories/ubicacion_repository.dart';
import '../../ubicacion/domain/usecases/enviar_posicion.dart';
import '../../ubicacion/domain/usecases/solicitar_permiso_ubicacion.dart';

class EventoFrenazo {
  const EventoFrenazo(this.frenazo, this.resultado, {this.guardando = false});
  final Frenazo frenazo;
  final ResultadoFrenazo? resultado; // null = no se pudo guardar
  final bool guardando;
}

class ConductorController extends ChangeNotifier {
  ConductorController({
    required DetectarFrenazos detectarFrenazos,
    required RegistrarFrenazo registrarFrenazo,
    required this._solicitarPermiso,
    required this._enviarPosicion,
    required this.intervalo,
  }) : _detectar = detectarFrenazos,
       _registrar = registrarFrenazo;

  final DetectarFrenazos _detectar;
  final RegistrarFrenazo _registrar;
  final SolicitarPermisoUbicacion _solicitarPermiso;
  final EnviarPosicion _enviarPosicion;
  final Duration intervalo;

  late final Stream<LecturaSensor> lecturas = _detectar.lecturas();

  EstadoPermisoUbicacion? estadoPermiso;
  Posicion? ultimaPosicionEnviada;
  bool errorAlEnviar = false;
  EventoFrenazo? ultimoFrenazo;

  Timer? _temporizador;
  StreamSubscription<Frenazo>? _frenazos;
  Future<void> _cola = Future.value();
  bool _detenido = false;

  bool get enviandoPosiciones => _temporizador != null;

  Future<void> iniciar() async {
    _frenazos = _detectar().listen((f) {
      ultimoFrenazo = EventoFrenazo(f, null, guardando: true);
      notifyListeners();
      _cola = _cola.then((_) => _registrarFrenazo(f));
    });
    final estado = await _solicitarPermiso();
    if (_detenido) return;
    estadoPermiso = estado;
    notifyListeners();
    if (estado != EstadoPermisoUbicacion.concedido) return;

    _temporizador = Timer.periodic(intervalo, (_) => _enviar());
    await _enviar();
  }

  Future<void> _enviar() async {
    try {
      final posicion = await _enviarPosicion();
      if (_detenido) return;
      if (posicion != null) ultimaPosicionEnviada = posicion;
      errorAlEnviar = posicion == null;
    } catch (_) {
      if (_detenido) return;
      errorAlEnviar = true;
    }
    notifyListeners();
  }

  Future<void> _registrarFrenazo(Frenazo frenazo) async {
    ResultadoFrenazo? resultado;
    try {
      resultado = await _registrar(frenazo);
    } catch (e) {
      debugPrint('No se pudo guardar el frenazo: $e');
      resultado = null;
    }
    if (_detenido) return;
    ultimoFrenazo = EventoFrenazo(frenazo, resultado);
    notifyListeners();
  }

  /// Deja de enviar posiciones y de escuchar el sensor.
  void detener() {
    _detenido = true;
    _temporizador?.cancel();
    _temporizador = null;
    _frenazos?.cancel();
    _frenazos = null;
  }

  @override
  void dispose() {
    detener();
    super.dispose();
  }
}
