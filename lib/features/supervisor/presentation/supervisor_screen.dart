import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animacion.dart';
import '../../chat/domain/entities/mensaje.dart';
import '../../chat/presentation/chat_screen.dart';
import '../../ruta/domain/entities/ruta_estimada.dart';
import 'supervisor_controller.dart';

class SupervisorScreen extends StatefulWidget {
  const SupervisorScreen({
    super.key,
    required this.crearController,
    required this.abrirChat,
    required this.entrega,
    this.mostrarMapa = true,
  });

  final SupervisorController Function() crearController;
  final ChatScreen Function(AutorMensaje rol) abrirChat;
  final LatLng entrega;

  /// Solo se desactiva en las pruebas automáticas (no hay red para los mosaicos).
  final bool mostrarMapa;

  @override
  State<SupervisorScreen> createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  late final SupervisorController _c = widget.crearController();
  final _mapa = MapController();
  bool _encuadrado = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(_encuadrarPrimeraVez);
    _c.iniciar();
  }

  void _encuadrarPrimeraVez() {
    final p = _c.posicionVehiculo;
    if (_encuadrado || p == null || !widget.mostrarMapa) return;
    _encuadrado = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _mapa.fitCamera(
        CameraFit.coordinates(
          coordinates: [LatLng(p.latitud, p.longitud), widget.entrega],
          padding: const EdgeInsets.all(60),
          maxZoom: 16,
        ),
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Supervisor'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.logout),
            label: const Text('Salir'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) => Column(
          children: [
            if (_c.alerta != null)
              _AvisoConduccionBrusca(
                hora: formatoHora(_c.alerta!.instante),
                onCerrar: _c.cerrarAlerta,
              ),
            Expanded(
              child: widget.mostrarMapa
                  ? _mapaVehiculo()
                  : const SizedBox.expand(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: _TarjetaLlegada(controller: _c),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => widget.abrirChat(AutorMensaje.supervisor),
                    ),
                  ),
                  icon: const Icon(Icons.chat),
                  label: const Text('Abrir chat'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapaVehiculo() {
    final p = _c.posicionVehiculo;
    return FlutterMap(
      mapController: _mapa,
      options: MapOptions(initialCenter: widget.entrega, initialZoom: 14),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.vasquez.traslado_autos',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: widget.entrega,
              width: 120,
              height: 64,
              alignment: Alignment.topCenter,
              child: const _Pin(
                icono: Icons.flag,
                color: AppColors.rojo,
                texto: 'Punto de entrega',
              ),
            ),
            if (p != null)
              Marker(
                point: LatLng(p.latitud, p.longitud),
                width: 120,
                height: 64,
                alignment: Alignment.topCenter,
                child: _Pin(
                  icono: Icons.directions_car,
                  color: AppColors.azul,
                  texto: 'Vehículo ${formatoHora(p.instante)}',
                ),
              ),
          ],
        ),
        SimpleAttributionLayer(builder: (_) => const Text('© OpenStreetMap')),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.icono, required this.color, required this.texto});
  final IconData icono;
  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [BoxShadow(blurRadius: 2, color: Colors.black26)],
          ),
          child: Text(texto, style: const TextStyle(fontSize: 10)),
        ),
        Icon(icono, color: color, size: 36),
      ],
    );
  }
}

class _AvisoConduccionBrusca extends StatelessWidget {
  const _AvisoConduccionBrusca({required this.hora, required this.onCerrar});
  final String hora;
  final VoidCallback onCerrar;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('aviso_conduccion_brusca'),
      color: AppColors.rojo,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Animacion('alerta', alto: 44),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Conducción brusca ($hora): dos frenazos en menos de un minuto.',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: onCerrar,
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: 'Cerrar aviso',
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaLlegada extends StatelessWidget {
  const _TarjetaLlegada({required this.controller});
  final SupervisorController controller;

  static const textoError = 'No se pudo calcular el tiempo de llegada';

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final Widget contenido;
    switch (c.estadoLlegada) {
      case EstadoLlegada.cargando:
        contenido = const Row(
          children: [
            Animacion('ruta', alto: 44),
            SizedBox(width: 12),
            Text('Calculando la ruta…'),
          ],
        );
      case EstadoLlegada.sinPosicion:
        contenido = const Text('Aún no hay una posición del vehículo.');
      case EstadoLlegada.error:
        contenido = Row(
          children: [
            const Expanded(
              child: Text(textoError, style: TextStyle(color: AppColors.rojo)),
            ),
            FilledButton(
              onPressed: c.actualizarLlegada,
              child: const Text('Reintentar'),
            ),
          ],
        );
      case EstadoLlegada.listo:
        final r = c.ruta!;
        contenido = Row(
          children: [
            Expanded(
              child: _Dato(titulo: 'Distancia', valor: _km(r)),
            ),
            Expanded(
              child: _Dato(titulo: 'Tiempo', valor: _tiempo(r)),
            ),
          ],
        );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EncabezadoTarjeta(
              icono: Icons.timer_outlined,
              titulo: 'Llegada al punto de entrega',
              color: AppColors.naranja,
              accion: TextButton.icon(
                onPressed: c.estadoLlegada == EstadoLlegada.cargando
                    ? null
                    : c.actualizarLlegada,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualizar'),
              ),
            ),
            const SizedBox(height: 8),
            contenido,
          ],
        ),
      ),
    );
  }

  static String _km(RutaEstimada r) =>
      '${(r.distanciaMetros / 1000).toStringAsFixed(1)} km';

  static String _tiempo(RutaEstimada r) {
    final min = (r.duracion.inSeconds / 60).ceil();
    if (min < 60) return '$min min';
    return '${min ~/ 60} h ${(min % 60).toString().padLeft(2, '0')} min';
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.titulo, required this.valor});
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(color: AppColors.textoSuave, fontSize: 13),
        ),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.azul,
          ),
        ),
      ],
    );
  }
}
