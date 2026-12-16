import 'package:flutter_test/flutter_test.dart';
import 'package:traslado_autos/app.dart';

import 'fakes.dart';

void main() {
  group('Selección de rol', () {
    testWidgets('Esc 1: Entrar con un rol', (tester) async {
      final e = Entorno();
      await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));

      expect(find.text('Entrar como conductor'), findsOneWidget);
      expect(find.text('Entrar como supervisor'), findsOneWidget);

      await tester.tap(find.text('Entrar como conductor'));
      await tester.pumpAndSettle();
      expect(find.text('Conductor'), findsOneWidget);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrar como supervisor'));
      await tester.pumpAndSettle();
      expect(find.text('Supervisor'), findsOneWidget);
    });

    testWidgets('Esc 2: Salir del rol deja de enviar posiciones', (
      tester,
    ) async {
      final e = Entorno();
      await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
      await tester.tap(find.text('Entrar como conductor'));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 15));
      expect(e.posiciones.guardadas.length, 2); // al entrar + a los 15 s

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(find.text('Entrar como conductor'), findsOneWidget);

      final enviadas = e.posiciones.guardadas.length;
      await tester.pump(const Duration(seconds: 60));
      expect(e.posiciones.guardadas.length, enviadas);
    });
  });
}
