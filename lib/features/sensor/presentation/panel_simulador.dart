import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/repositories/control_simulador.dart';

/// Panel del simulador del sensor. Vive fuera de la pantalla del conductor
/// (se dibuja debajo del navegador de la app), así la pantalla no cambia
/// según la fuente de las lecturas.
class PanelSimulador extends StatefulWidget {
  const PanelSimulador({super.key, required this.control});

  final ControlSimulador control;

  @override
  State<PanelSimulador> createState() => _PanelSimuladorState();
}

class _PanelSimuladorState extends State<PanelSimulador> {
  late bool _simulado = widget.control.modoSimulado;
  late double _lectura = widget.control.lecturaManual;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B2533),
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.science, color: AppColors.naranja, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Simulador del sensor',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    _simulado ? 'Modo simulado' : 'Sensor real',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Switch(
                    key: const Key('interruptor_simulador'),
                    value: _simulado,
                    activeThumbColor: AppColors.naranja,
                    onChanged: (v) {
                      widget.control.usarModoSimulado(v);
                      setState(() => _simulado = v);
                    },
                  ),
                ],
              ),
              Row(
                children: [
                  const Text(
                    'Lectura',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Expanded(
                    child: Slider(
                      key: const Key('deslizador_simulador'),
                      value: _lectura,
                      min: 0,
                      max: 15,
                      divisions: 30,
                      label: '${_lectura.toStringAsFixed(1)} m/s²',
                      activeColor: AppColors.naranja,
                      onChanged: _simulado
                          ? (v) {
                              widget.control.fijarLecturaManual(v);
                              setState(() => _lectura = v);
                            }
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      '${_lectura.toStringAsFixed(1)} m/s²',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.naranja,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.white24,
                    disabledForegroundColor: Colors.white60,
                  ),
                  onPressed: _simulado ? widget.control.simularFrenazo : null,
                  icon: const Icon(Icons.car_crash),
                  label: const Text('Simular frenazo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
