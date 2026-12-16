import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traslado_autos/features/chat/domain/entities/mensaje.dart';
import 'package:traslado_autos/features/chat/domain/usecases/enviar_mensaje.dart';
import 'package:traslado_autos/features/chat/domain/usecases/escuchar_mensajes.dart';
import 'package:traslado_autos/features/chat/presentation/chat_screen.dart';

import 'fakes.dart';

Widget _chat(FakeChat repo, AutorMensaje rol) => MaterialApp(
  home: ChatScreen(
    rol: rol,
    escucharMensajes: EscucharMensajes(repo),
    enviarMensaje: EnviarMensaje(repo),
  ),
);

void main() {
  group('Chat', () {
    testWidgets('Esc 1: Mensajes en tiempo real entre los dos roles', (
      tester,
    ) async {
      final repo = FakeChat();
      // Dos "dispositivos": dos apps con el mismo backend.
      await tester.pumpWidget(
        Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(child: _chat(repo, AutorMensaje.conductor)),
            Expanded(child: _chat(repo, AutorMensaje.supervisor)),
          ],
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField).first, 'Voy en camino');
      await tester.tap(find.byTooltip('Enviar').first);
      await tester.pump();
      await tester.pump();

      expect(find.text('Voy en camino'), findsNWidgets(2));
    });

    testWidgets(
      'Esc 2: Historial en orden y mensajes del sistema distinguidos',
      (tester) async {
        final t = DateTime(2026, 12, 16, 10);
        final repo = FakeChat([
          Mensaje(
            id: 1,
            autor: AutorMensaje.conductor,
            texto: 'Primero',
            creadoEn: t,
          ),
          Mensaje(
            id: 2,
            autor: AutorMensaje.sistema,
            texto: 'Alerta: conducción brusca',
            creadoEn: t.add(const Duration(minutes: 1)),
          ),
          Mensaje(
            id: 3,
            autor: AutorMensaje.supervisor,
            texto: 'Tercero',
            creadoEn: t.add(const Duration(minutes: 2)),
          ),
        ]);
        await tester.pumpWidget(_chat(repo, AutorMensaje.supervisor));
        await tester.pump();

        final y1 = tester.getTopLeft(find.text('Primero')).dy;
        final y2 = tester.getTopLeft(find.text('Alerta: conducción brusca')).dy;
        final y3 = tester.getTopLeft(find.text('Tercero')).dy;
        expect(y1 < y2 && y2 < y3, isTrue);

        expect(find.byKey(const ValueKey('mensaje_sistema_2')), findsOneWidget);
        expect(find.textContaining('SISTEMA'), findsOneWidget);
        expect(find.textContaining('Conductor ·'), findsOneWidget);
      },
    );
  });
}
