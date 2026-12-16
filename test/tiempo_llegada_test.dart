import 'package:flutter_test/flutter_test.dart';
import 'package:traslado_autos/app.dart';

import 'fakes.dart';

void main() {
  group('Tiempo estimado de llegada', () {
    testWidgets('Esc 1: Consulta de la ruta al abrir y con Actualizar', (
      tester,
    ) async {
      final e = Entorno();
      await e.posiciones.guardar(e.ubicacion.posicion);
      await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
      await tester.tap(find.text('Entrar como supervisor'));
      await tester.pumpAndSettle();

      expect(find.text('7.1 km'), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);
      expect(e.rutas.consultas, 1);

      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();
      expect(e.rutas.consultas, 2);
    });

    testWidgets('Esc 2: Falla de la API muestra el mensaje y Reintentar', (
      tester,
    ) async {
      final e = Entorno();
      await e.posiciones.guardar(e.ubicacion.posicion);
      e.rutas.falla = true;
      await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
      await tester.tap(find.text('Entrar como supervisor'));
      await tester.pumpAndSettle();

      expect(
        find.text('No se pudo calcular el tiempo de llegada'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsOneWidget);
      expect(tester.takeException(), isNull);

      e.rutas.falla = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('7.1 km'), findsOneWidget);
    });
  });
}
