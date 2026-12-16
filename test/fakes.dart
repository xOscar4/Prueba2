import 'dart:async';

import 'package:traslado_autos/core/di/dependencias.dart';
import 'package:traslado_autos/features/chat/domain/entities/mensaje.dart';
import 'package:traslado_autos/features/chat/domain/repositories/chat_repository.dart';
import 'package:traslado_autos/features/frenazos/domain/entities/alerta_conduccion.dart';
import 'package:traslado_autos/features/frenazos/domain/repositories/eventos_repository.dart';
import 'package:traslado_autos/features/ruta/domain/entities/ruta_estimada.dart';
import 'package:traslado_autos/features/ruta/domain/repositories/ruta_repository.dart';
import 'package:traslado_autos/features/sensor/data/datasources/acelerometro_real_datasource.dart';
import 'package:traslado_autos/features/sensor/data/datasources/simulador_datasource.dart';
import 'package:traslado_autos/features/sensor/data/repositories/sensor_repository_impl.dart';
import 'package:traslado_autos/features/sensor/domain/entities/frenazo.dart';
import 'package:traslado_autos/features/sensor/domain/entities/lectura_sensor.dart';
import 'package:traslado_autos/features/ubicacion/domain/entities/posicion.dart';
import 'package:traslado_autos/features/ubicacion/domain/repositories/posiciones_repository.dart';
import 'package:traslado_autos/features/ubicacion/domain/repositories/ubicacion_repository.dart';

/// Acelerómetro "real" controlado por la prueba.
class FakeAcelerometroReal extends AcelerometroRealDataSource {
  final controlador = StreamController<LecturaSensor>.broadcast();

  void emitir(double valor) => controlador.add(
    LecturaSensor(
      valor: valor,
      fuente: FuenteSensor.real,
      instante: DateTime.now(),
    ),
  );

  @override
  Stream<LecturaSensor> lecturas() => controlador.stream;
}

class FakeUbicacion implements UbicacionRepository {
  FakeUbicacion({this.permiso = EstadoPermisoUbicacion.concedido});

  EstadoPermisoUbicacion permiso;
  Posicion posicion = Posicion(
    latitud: -0.1807,
    longitud: -78.4678,
    instante: DateTime(2026, 12, 16, 10),
  );

  @override
  Future<EstadoPermisoUbicacion> solicitarPermiso() async => permiso;

  @override
  Future<Posicion?> posicionActual() async =>
      permiso == EstadoPermisoUbicacion.concedido ? posicion : null;

  @override
  Future<Posicion?> ultimaConocida() => posicionActual();
}

class FakePosiciones implements PosicionesRepository {
  final guardadas = <Posicion>[];
  final _nuevas = StreamController<Posicion>.broadcast();

  @override
  Future<void> guardar(Posicion posicion) async {
    guardadas.add(posicion);
    _nuevas.add(posicion);
  }

  @override
  Future<Posicion?> ultima() async => guardadas.isEmpty ? null : guardadas.last;

  @override
  Stream<Posicion> nuevas() => _nuevas.stream;
}

class EventoGuardado {
  EventoGuardado(this.tipo, this.frenazo, this.posicion);
  final String tipo;
  final Frenazo frenazo;
  final Posicion? posicion;
}

class FakeEventos implements EventosRepository {
  final guardados = <EventoGuardado>[];
  final _alertas = StreamController<AlertaConduccion>.broadcast();

  List<EventoGuardado> get frenazos =>
      guardados.where((e) => e.tipo == 'frenazo').toList();
  List<EventoGuardado> get alertasGuardadas =>
      guardados.where((e) => e.tipo == 'conduccion_brusca').toList();

  @override
  Future<DateTime?> ultimoFrenazo() async =>
      frenazos.isEmpty ? null : frenazos.last.frenazo.instante;

  @override
  Future<void> guardarFrenazo(Frenazo frenazo, Posicion? posicion) async =>
      guardados.add(EventoGuardado('frenazo', frenazo, posicion));

  @override
  Future<void> guardarConduccionBrusca(Frenazo f, Posicion? posicion) async {
    guardados.add(EventoGuardado('conduccion_brusca', f, posicion));
    // Simula el aviso que llega por Realtime al supervisor.
    _alertas.add(
      AlertaConduccion(
        instante: f.instante,
        latitud: posicion?.latitud,
        longitud: posicion?.longitud,
      ),
    );
  }

  @override
  Stream<AlertaConduccion> alertas() => _alertas.stream;
}

class FakeChat implements ChatRepository {
  FakeChat([List<Mensaje>? iniciales]) : _lista = [...?iniciales];

  final List<Mensaje> _lista;
  final _cambios = StreamController<List<Mensaje>>.broadcast();

  List<Mensaje> get lista => List.unmodifiable(_lista);

  @override
  Stream<List<Mensaje>> mensajes() async* {
    yield List.of(_lista);
    yield* _cambios.stream;
  }

  @override
  Future<void> enviar(AutorMensaje autor, String texto) async {
    _lista.add(
      Mensaje(
        id: _lista.length + 1,
        autor: autor,
        texto: texto,
        creadoEn: DateTime.now(),
      ),
    );
    _cambios.add(List.of(_lista));
  }
}

class FakeRutas implements RutaRepository {
  bool falla = false;
  int consultas = 0;

  @override
  Future<RutaEstimada> calcular({
    required double latOrigen,
    required double lonOrigen,
    required double latDestino,
    required double lonDestino,
  }) async {
    consultas++;
    if (falla) throw Exception('API caída');
    return const RutaEstimada(
      distanciaMetros: 7066,
      duracion: Duration(seconds: 1146),
    );
  }
}

class Entorno {
  Entorno({EstadoPermisoUbicacion permiso = EstadoPermisoUbicacion.concedido})
    : ubicacion = FakeUbicacion(permiso: permiso) {
    sensor = SensorRepositoryImpl(real, SimuladorDataSource());
    deps = Dependencias(
      sensor: sensor,
      controlSimulador: sensor,
      ubicacion: ubicacion,
      posiciones: posiciones,
      eventos: eventos,
      chat: chat,
      rutas: rutas,
    );
  }

  final real = FakeAcelerometroReal();
  late final SensorRepositoryImpl sensor;
  final FakeUbicacion ubicacion;
  final posiciones = FakePosiciones();
  final eventos = FakeEventos();
  final chat = FakeChat();
  final rutas = FakeRutas();
  late final Dependencias deps;
}
