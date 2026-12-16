import 'dart:async';

import '../../domain/entities/lectura_sensor.dart';
import '../../domain/repositories/control_simulador.dart';
import '../../domain/repositories/sensor_repository.dart';
import '../datasources/acelerometro_real_datasource.dart';
import '../datasources/simulador_datasource.dart';

/// Une el sensor real y el simulador en un solo flujo de lecturas. El cambio
/// de fuente se hace aquí, no en la pantalla.
class SensorRepositoryImpl implements SensorRepository, ControlSimulador {
  SensorRepositoryImpl(this._real, this._simulador) {
    _salida = StreamController<LecturaSensor>.broadcast(
      onListen: _conectar,
      onCancel: _desconectar,
    );
  }

  final AcelerometroRealDataSource _real;
  final SimuladorDataSource _simulador;
  late final StreamController<LecturaSensor> _salida;
  StreamSubscription<LecturaSensor>? _suscripcion;
  bool _modoSimulado = false;

  @override
  Stream<LecturaSensor> get lecturas => _salida.stream;

  void _conectar() {
    _suscripcion?.cancel();
    final origen = _modoSimulado ? _simulador.lecturas() : _real.lecturas();
    _suscripcion = origen.listen(_salida.add, onError: (_) {});
  }

  void _desconectar() {
    _suscripcion?.cancel();
    _suscripcion = null;
  }

  @override
  bool get modoSimulado => _modoSimulado;

  @override
  void usarModoSimulado(bool activo) {
    if (activo == _modoSimulado) return;
    _modoSimulado = activo;
    if (_salida.hasListener) _conectar();
  }

  @override
  double get lecturaManual => _simulador.lecturaManual;

  @override
  void fijarLecturaManual(double valor) => _simulador.lecturaManual = valor;

  @override
  void simularFrenazo() => _simulador.simularFrenazo();
}
