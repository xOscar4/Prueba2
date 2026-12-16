import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class InicioScreen extends StatelessWidget {
  const InicioScreen({
    super.key,
    required this.pantallaConductor,
    required this.pantallaSupervisor,
  });

  final WidgetBuilder pantallaConductor;
  final WidgetBuilder pantallaSupervisor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.azul,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.local_shipping,
                size: 96,
                color: AppColors.naranja,
              ),
              const SizedBox(height: 16),
              const Text(
                'Traslado de autos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vehículo AUTO-001 · del patio del concesionario al punto de entrega',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const Spacer(),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.naranja,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: pantallaConductor)),
                icon: const Icon(Icons.drive_eta),
                label: const Text('Entrar como conductor'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.azul,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: pantallaSupervisor)),
                icon: const Icon(Icons.map),
                label: const Text('Entrar como supervisor'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
