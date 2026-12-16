import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../chat/domain/entities/mensaje.dart';
import '../../chat/presentation/chat_screen.dart';
import '../../frenazos/domain/usecases/registrar_frenazo.dart';
import '../../sensor/domain/entities/lectura_sensor.dart';
import '../../ubicacion/domain/repositories/ubicacion_repository.dart';
import 'conductor_controller.dart';

class ConductorScreen extends StatefulWidget {
  const ConductorScreen({
    super.key,
    required this.crearController,
    required this.abrirChat,
    this.alEntrar,
    this.alSalir,
  });

  final ConductorController Function() crearController;
  final ChatScreen Function(AutorMensaje rol) abrirChat;
  final VoidCallback? alEntrar;
  final VoidCallback? alSalir;

  @override
  State<ConductorScreen> createState() => _ConductorScreenState();
}

class _ConductorScreenState extends State<ConductorScreen> {
  late final ConductorController _c = widget.crearController();

  @override
  void initState() {
    super.initState();
    // Fuera del build: muestra el panel del simulador (vive fuera de esta pantalla).
    final alEntrar = widget.alEntrar;
    if (alEntrar != null) Future.microtask(alEntrar);
    _c.iniciar();
  }

  @override
  void dispose() {
    _c.dispose();
    final alSalir = widget.alSalir;
    if (alSalir != null) Future.microtask(alSalir);
    super.dispose();
  }

  void _salir() {
    _c.detener();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Conductor'),
        actions: [
          TextButton.icon(
            onPressed: _salir,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.logout),
            label: const Text('Salir'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _TarjetaSensor(lecturas: _c.lecturas),
            const SizedBox(height: 12),
            _TarjetaUbicacion(controller: _c),
            const SizedBox(height: 12),
            _TarjetaFrenazo(evento: _c.ultimoFrenazo),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => widget.abrirChat(AutorMensaje.conductor),
                ),
              ),
              icon: const Icon(Icons.chat),
              label: const Text('Abrir chat'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaSensor extends StatelessWidget {
  const _TarjetaSensor({required this.lecturas});
  final Stream<LecturaSensor> lecturas;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<LecturaSensor>(
          stream: lecturas,
          builder: (context, snap) {
            final lectura = snap.data;
            final simulada = lectura?.fuente == FuenteSensor.simulada;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.speed),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Acelerómetro',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (lectura != null)
                      Chip(
                        key: const Key('indicador_fuente'),
                        backgroundColor: simulada
                            ? AppColors.naranja
                            : AppColors.verde,
                        labelStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        label: Text(
                          simulada ? 'Lectura simulada' : 'Lectura real',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  lectura == null
                      ? 'Esperando lecturas…'
                      : '${lectura.valor.toStringAsFixed(2)} m/s²',
                  key: const Key('valor_lectura'),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                if (snap.hasError)
                  const Text(
                    'No se pudo leer el acelerómetro de este teléfono.',
                    style: TextStyle(color: AppColors.rojo),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TarjetaUbicacion extends StatelessWidget {
  const _TarjetaUbicacion({required this.controller});
  final ConductorController controller;

  static const mensajePermisoNegado =
      'Sin permiso de ubicación. La app necesita tu ubicación para enviar la '
      'posición del vehículo cada 15 segundos: así el supervisor lo ve en el '
      'mapa y sabe cuánto falta para llegar al punto de entrega. Puedes '
      'concederlo desde los ajustes del teléfono.';

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final Widget contenido;
    switch (c.estadoPermiso) {
      case null:
        contenido = const Text('Solicitando permiso de ubicación…');
      case EstadoPermisoUbicacion.denegado:
        contenido = const Text(
          mensajePermisoNegado,
          key: Key('mensaje_permiso_negado'),
          style: TextStyle(color: AppColors.rojo),
        );
      case EstadoPermisoUbicacion.servicioDesactivado:
        contenido = const Text(
          'La ubicación (GPS) del teléfono está desactivada. Actívala para '
          'que el supervisor vea el vehículo en el mapa.',
          style: TextStyle(color: AppColors.rojo),
        );
      case EstadoPermisoUbicacion.concedido:
        final p = c.ultimaPosicionEnviada;
        contenido = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              c.enviandoPosiciones
                  ? 'Enviando la posición cada 15 segundos.'
                  : 'Envío de posiciones detenido.',
            ),
            const SizedBox(height: 4),
            Text(
              p == null
                  ? 'Obteniendo la primera posición…'
                  : 'Última enviada: ${formatoHora(p.instante)} '
                        '(${p.latitud.toStringAsFixed(5)}, '
                        '${p.longitud.toStringAsFixed(5)})',
            ),
            if (c.errorAlEnviar)
              const Text(
                'No se pudo enviar la última posición.',
                style: TextStyle(color: AppColors.rojo),
              ),
          ],
        );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.location_on),
                SizedBox(width: 8),
                Text(
                  'Ubicación',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            contenido,
          ],
        ),
      ),
    );
  }
}

class _TarjetaFrenazo extends StatelessWidget {
  const _TarjetaFrenazo({required this.evento});
  final EventoFrenazo? evento;

  @override
  Widget build(BuildContext context) {
    final e = evento;
    final String texto;
    if (e == null) {
      texto = 'Sin frenazos detectados.';
    } else {
      final hora = formatoHora(e.frenazo.instante);
      texto = switch (e.resultado) {
        ResultadoFrenazo.aislado => '$hora · frenazo registrado.',
        ResultadoFrenazo.conduccionBrusca =>
          '$hora · segundo frenazo en menos de un minuto: '
              'se avisó al supervisor.',
        null => '$hora · no se pudo guardar el frenazo.',
      };
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.car_crash),
                SizedBox(width: 8),
                Text(
                  'Último frenazo',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(texto, key: const Key('ultimo_frenazo')),
          ],
        ),
      ),
    );
  }
}
