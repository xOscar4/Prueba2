import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traslado_autos/app.dart';
import 'package:traslado_autos/features/ubicacion/domain/entities/posicion.dart';
import 'package:traslado_autos/features/ubicacion/domain/repositories/ubicacion_repository.dart';

import 'fakes.dart';

void main() {
  group('Posición en el mapa', () {
    testWidgets(
      'Esc 1: Seguimiento (cada 15 s se guarda y el supervisor la recibe sin recargar)',
      (tester) async {
        final e = Entorno();
        final supervisor = e.deps.crearSupervisorController();
        await supervisor.iniciar();
        expect(supervisor.posicionVehiculo, isNull);

        await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
        await tester.tap(find.text('Entrar como conductor'));
        await tester.pumpAndSettle();
        expect(e.posiciones.guardadas.length, 1);

        e.ubicacion.posicion = Posicion(
          latitud: -0.1900,
          longitud: -78.4800,
          instante: DateTime(2026, 12, 16, 10, 0, 15),
        );
        await tester.pump(const Duration(seconds: 15));
        expect(e.posiciones.guardadas.length, 2);
        expect(supervisor.posicionVehiculo!.latitud, -0.1900);

        await tester.tap(find.text('Salir'));
        await tester.pumpAndSettle();
        supervisor.dispose();
      },
    );

    testWidgets('Esc 2: Permiso negado muestra el motivo y la app sigue', (
      tester,
    ) async {
      final e = Entorno(permiso: EstadoPermisoUbicacion.denegado);
      await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
      await tester.tap(find.text('Entrar como conductor'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('mensaje_permiso_negado')), findsOneWidget);
      expect(
        find.textContaining('para enviar la posición del vehículo'),
        findsOneWidget,
      );
      expect(find.text('Conductor'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(e.posiciones.guardadas, isEmpty);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
    });
  });
}
