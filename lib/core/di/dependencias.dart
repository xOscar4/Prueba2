import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/chat/data/supabase_chat_repository.dart';
import '../../features/chat/domain/entities/mensaje.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/enviar_mensaje.dart';
import '../../features/chat/domain/usecases/escuchar_mensajes.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/conductor/presentation/conductor_controller.dart';
import '../../features/frenazos/data/supabase_eventos_repository.dart';
import '../../features/frenazos/domain/repositories/eventos_repository.dart';
import '../../features/frenazos/domain/usecases/escuchar_alertas.dart';
import '../../features/frenazos/domain/usecases/registrar_frenazo.dart';
import '../../features/ruta/data/osrm_ruta_repository.dart';
import '../../features/ruta/domain/repositories/ruta_repository.dart';
import '../../features/ruta/domain/usecases/calcular_tiempo_llegada.dart';
import '../../features/sensor/data/datasources/acelerometro_real_datasource.dart';
import '../../features/sensor/data/datasources/simulador_datasource.dart';
import '../../features/sensor/data/repositories/sensor_repository_impl.dart';
import '../../features/sensor/domain/repositories/control_simulador.dart';
import '../../features/sensor/domain/repositories/sensor_repository.dart';
import '../../features/sensor/domain/usecases/detectar_frenazos.dart';
import '../../features/supervisor/presentation/supervisor_controller.dart';
import '../../features/ubicacion/data/geolocator_ubicacion_repository.dart';
import '../../features/ubicacion/data/supabase_posiciones_repository.dart';
import '../../features/ubicacion/domain/repositories/posiciones_repository.dart';
import '../../features/ubicacion/domain/repositories/ubicacion_repository.dart';
import '../../features/ubicacion/domain/usecases/enviar_posicion.dart';
import '../../features/ubicacion/domain/usecases/seguir_vehiculo.dart';
import '../../features/ubicacion/domain/usecases/solicitar_permiso_ubicacion.dart';
import '../config/app_config.dart';

/// Composición de dependencias: data -> domain -> presentation.
/// La interfaz solo recibe casos de uso/controladores, nunca el sensor,
/// Supabase ni la API de rutas.
class Dependencias {
  Dependencias({
    required this.sensor,
    required this.controlSimulador,
    required this.ubicacion,
    required this.posiciones,
    required this.eventos,
    required this.chat,
    required this.rutas,
    this.intervaloPosiciones = AppConfig.intervaloPosiciones,
  });

  factory Dependencias.produccion(SupabaseClient db) {
    final sensor = SensorRepositoryImpl(
      AcelerometroRealDataSource(),
      SimuladorDataSource(),
    );
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.osrmBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    return Dependencias(
      sensor: sensor,
      controlSimulador: sensor,
      ubicacion: GeolocatorUbicacionRepository(),
      posiciones: SupabasePosicionesRepository(db, AppConfig.vehiculoId),
      eventos: SupabaseEventosRepository(db, AppConfig.vehiculoId),
      chat: SupabaseChatRepository(db),
      rutas: OsrmRutaRepository(dio),
    );
  }

  final SensorRepository sensor;
  final ControlSimulador controlSimulador;
  final UbicacionRepository ubicacion;
  final PosicionesRepository posiciones;
  final EventosRepository eventos;
  final ChatRepository chat;
  final RutaRepository rutas;
  final Duration intervaloPosiciones;

  /// true mientras la pantalla del conductor está abierta: muestra el panel
  /// del simulador (fuera de esa pantalla).
  final conductorActivo = ValueNotifier<bool>(false);

  ConductorController crearConductorController() => ConductorController(
    detectarFrenazos: DetectarFrenazos(sensor),
    registrarFrenazo: RegistrarFrenazo(
      eventos,
      ubicacion,
      chat,
      ventana: AppConfig.ventanaConduccionBrusca,
    ),
    solicitarPermiso: SolicitarPermisoUbicacion(ubicacion),
    enviarPosicion: EnviarPosicion(ubicacion, posiciones),
    intervalo: intervaloPosiciones,
  );

  SupervisorController crearSupervisorController() => SupervisorController(
    seguirVehiculo: SeguirVehiculo(posiciones),
    calcularTiempoLlegada: CalcularTiempoLlegada(
      posiciones,
      rutas,
      latEntrega: AppConfig.latitudEntrega,
      lonEntrega: AppConfig.longitudEntrega,
    ),
    escucharAlertas: EscucharAlertas(eventos),
  );

  ChatScreen pantallaChat(AutorMensaje rol) => ChatScreen(
    rol: rol,
    escucharMensajes: EscucharMensajes(chat),
    enviarMensaje: EnviarMensaje(chat),
  );
}
