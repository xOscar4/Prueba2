import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traslado_autos/app.dart';
import 'package:traslado_autos/features/frenazos/domain/usecases/registrar_frenazo.dart';
import 'package:traslado_autos/features/sensor/data/datasources/simulador_datasource.dart';
import 'package:traslado_autos/features/sensor/domain/entities/frenazo.dart';
import 'package:traslado_autos/features/sensor/domain/entities/lectura_sensor.dart';
import 'package:traslado_autos/features/sensor/domain/services/detector_frenazos.dart';

import 'fakes.dart';

Frenazo _frenazo(DateTime t) =>
    Frenazo(instante: t, lecturaPico: 12, fuente: FuenteSensor.simulada);

LecturaSensor _l(double v, DateTime t) =>
    LecturaSensor(valor: v, fuente: FuenteSensor.real, instante: t);

void main() {
  _simuladorConDeslizadorAlto();
  group('Detección de frenazos', () {
    testWidgets(
      'Esc 1: Lectura del sensor (se actualiza e indica real o simulada)',
      (tester) async {
        final e = Entorno();
        await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
        await tester.tap(find.text('Entrar como conductor'));
        await tester.pumpAndSettle();

        e.real.emitir(0.03);
        await tester.pump();
        await tester.pump();
        expect(find.text('0.03 m/s²'), findsOneWidget);
        expect(find.text('Lectura real'), findsOneWidget);

        e.real.emitir(2.50);
        await tester.pump();
        await tester.pump();
        expect(find.text('2.50 m/s²'), findsOneWidget);

        // Cambio de fuente desde el panel del simulador (fuera de la pantalla).
        await tester.tap(find.byKey(const Key('interruptor_simulador')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Lectura simulada'), findsOneWidget);
        expect(find.text('0.00 m/s²'), findsOneWidget);

        await tester.tap(find.text('Salir'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Esc 2: Frenazo aislado con el botón "Simular frenazo": se guarda con la posición y no se avisa',
      (tester) async {
        final e = Entorno();
        await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
        await tester.tap(find.text('Entrar como conductor'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('interruptor_simulador')));
        await tester.pump();

        await tester.tap(find.text('Simular frenazo'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();

        expect(e.eventos.frenazos.length, 1);
        expect(e.eventos.frenazos.single.posicion, isNotNull);
        expect(e.eventos.alertasGuardadas, isEmpty);
        expect(e.chat.lista, isEmpty);
        expect(find.textContaining('frenazo registrado'), findsOneWidget);

        await tester.tap(find.text('Salir'));
        await tester.pumpAndSettle();
      },
    );

    test(
      'Esc 2: Frenazo aislado (sensor real) se guarda con la posición',
      () async {
        final e = Entorno();
        final registrar = RegistrarFrenazo(e.eventos, e.ubicacion, e.chat);
        final r = await registrar(_frenazo(DateTime(2026, 12, 16, 10)));

        expect(r, ResultadoFrenazo.aislado);
        expect(e.eventos.frenazos.single.posicion!.latitud, -0.1807);
        expect(e.eventos.alertasGuardadas, isEmpty);
        expect(e.chat.lista, isEmpty);
      },
    );

    test(
      'Esc 3: Conducción brusca (segundo frenazo antes de un minuto)',
      () async {
        final e = Entorno();
        final registrar = RegistrarFrenazo(e.eventos, e.ubicacion, e.chat);
        final t0 = DateTime(2026, 12, 16, 10);
        await registrar(_frenazo(t0));
        final r = await registrar(
          _frenazo(t0.add(const Duration(seconds: 15))),
        );

        expect(r, ResultadoFrenazo.conduccionBrusca);
        expect(e.eventos.alertasGuardadas.length, 1);
        expect(e.chat.lista.single.esDelSistema, isTrue);
        expect(e.chat.lista.single.texto, RegistrarFrenazo.textoAlerta);
      },
    );

    testWidgets('Esc 3: el supervisor ve el aviso en su pantalla', (
      tester,
    ) async {
      final e = Entorno();
      await e.posiciones.guardar(e.ubicacion.posicion);
      await tester.pumpWidget(TrasladoApp(deps: e.deps, mostrarMapa: false));
      await tester.tap(find.text('Entrar como supervisor'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aviso_conduccion_brusca')), findsNothing);

      final registrar = RegistrarFrenazo(e.eventos, e.ubicacion, e.chat);
      final t0 = DateTime(2026, 12, 16, 10);
      await registrar(_frenazo(t0));
      await registrar(_frenazo(t0.add(const Duration(seconds: 20))));
      await tester.pump();

      expect(find.byKey(const Key('aviso_conduccion_brusca')), findsOneWidget);
    });

    test('Esc 4: Frenazos separados por más de un minuto no avisan', () async {
      final e = Entorno();
      final registrar = RegistrarFrenazo(e.eventos, e.ubicacion, e.chat);
      final t0 = DateTime(2026, 12, 16, 10);
      await registrar(_frenazo(t0));
      final r = await registrar(_frenazo(t0.add(const Duration(seconds: 61))));

      expect(r, ResultadoFrenazo.aislado);
      expect(e.eventos.frenazos.length, 2);
      expect(e.eventos.alertasGuardadas, isEmpty);
      expect(e.chat.lista, isEmpty);
    });

    test('Detector: un pico corto es un frenazo; quieto o sostenido no', () {
      final t = DateTime(2026, 12, 16, 10);
      ms(int n) => t.add(Duration(milliseconds: n));

      final quieto = DetectorFrenazos();
      for (var i = 0; i < 50; i++) {
        expect(quieto.procesar(_l(0.05, ms(i * 20))), isNull);
      }

      final corto = DetectorFrenazos();
      final resultados = [
        corto.procesar(_l(0.1, ms(0))),
        corto.procesar(_l(11, ms(20))),
        corto.procesar(_l(12, ms(40))),
        corto.procesar(_l(10, ms(60))),
        corto.procesar(_l(0.2, ms(80))),
      ].whereType<Frenazo>().toList();
      expect(resultados.length, 1);
      expect(resultados.single.lecturaPico, 12);

      final sostenido = DetectorFrenazos();
      Frenazo? f;
      for (var i = 0; i <= 100; i++) {
        f ??= sostenido.procesar(_l(10, ms(i * 20)));
      }
      f ??= sostenido.procesar(_l(0, ms(2100)));
      expect(f, isNull);
    });
  });
}

void _simuladorConDeslizadorAlto() {
  test(
    'Simular frenazo se reconoce aunque el deslizador esté sobre el umbral',
    () {
      var ahora = DateTime(2026, 12, 16, 10);
      final sim = SimuladorDataSource(reloj: () => ahora)..lecturaManual = 12;
      final detector = DetectorFrenazos();
      final frenazos = <Frenazo>[];
      void avanzar(int pasos) {
        for (var i = 0; i < pasos; i++) {
          ahora = ahora.add(const Duration(milliseconds: 50));
          final f = detector.procesar(sim.lecturaActual());
          if (f != null) frenazos.add(f);
        }
      }

      avanzar(60); // 3 s con el deslizador en 12: lectura sostenida, no frenazo
      expect(frenazos, isEmpty);
      sim.simularFrenazo();
      avanzar(20);
      expect(frenazos.length, 1);
    },
  );
}
