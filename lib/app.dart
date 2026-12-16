import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/di/dependencias.dart';
import 'core/theme/app_theme.dart';
import 'features/conductor/presentation/conductor_screen.dart';
import 'features/rol/presentation/inicio_screen.dart';
import 'features/sensor/presentation/panel_simulador.dart';
import 'features/supervisor/presentation/supervisor_screen.dart';

class TrasladoApp extends StatelessWidget {
  const TrasladoApp({super.key, required this.deps, this.mostrarMapa = true});

  final Dependencias deps;
  final bool mostrarMapa;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Traslado de autos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      // El panel del simulador se dibuja aquí, fuera de la pantalla del
      // conductor, y solo mientras esa pantalla está abierta.
      builder: (context, navegador) =>
          _ConPanelSimulador(deps: deps, navegador: navegador!),
      home: InicioScreen(
        pantallaConductor: (_) => ConductorScreen(
          crearController: deps.crearConductorController,
          abrirChat: deps.pantallaChat,
          alEntrar: () => deps.conductorActivo.value = true,
          alSalir: () => deps.conductorActivo.value = false,
        ),
        pantallaSupervisor: (_) => SupervisorScreen(
          crearController: deps.crearSupervisorController,
          abrirChat: deps.pantallaChat,
          entrega: const LatLng(
            AppConfig.latitudEntrega,
            AppConfig.longitudEntrega,
          ),
          mostrarMapa: mostrarMapa,
        ),
      ),
    );
  }
}

/// Coloca el panel del simulador debajo del navegador. Tiene su propio
/// [Overlay] porque está fuera del navegador (el Slider lo necesita).
class _ConPanelSimulador extends StatefulWidget {
  const _ConPanelSimulador({required this.deps, required this.navegador});

  final Dependencias deps;
  final Widget navegador;

  @override
  State<_ConPanelSimulador> createState() => _ConPanelSimuladorState();
}

class _ConPanelSimuladorState extends State<_ConPanelSimulador> {
  late final OverlayEntry _entrada = OverlayEntry(builder: _contenido);

  @override
  void didUpdateWidget(covariant _ConPanelSimulador oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entrada.markNeedsBuild();
  }

  Widget _contenido(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.deps.conductorActivo,
      builder: (context, activo, _) {
        final tecladoAbierto = MediaQuery.viewInsetsOf(context).bottom > 0;
        if (!activo || tecladoAbierto) return widget.navegador;
        return Column(
          children: [
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: widget.navegador,
              ),
            ),
            PanelSimulador(control: widget.deps.controlSimulador),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entrada]);
}
