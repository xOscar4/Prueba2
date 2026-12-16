import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Filas nuevas de [tabla] por Supabase Realtime. Si el canal falla o se
/// corta (p. ej. el teléfono cambia de red), se vuelve a suscribir solo.
Stream<Map<String, dynamic>> insercionesEnTiempoReal(
  SupabaseClient db, {
  required String canal,
  required String tabla,
  PostgresChangeFilter? filtro,
}) {
  late final StreamController<Map<String, dynamic>> salida;
  RealtimeChannel? actual;
  Timer? reintento;
  var cerrado = false;

  void suscribir() {
    if (cerrado) return;
    actual = db
        .channel('$canal-${DateTime.now().microsecondsSinceEpoch}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: tabla,
          filter: filtro,
          callback: (cambio) => salida.add(cambio.newRecord),
        )
        .subscribe((estado, error) {
          if (estado == RealtimeSubscribeStatus.channelError ||
              estado == RealtimeSubscribeStatus.timedOut) {
            debugPrint('Realtime $tabla: $estado $error. Reintentando…');
            final viejo = actual;
            if (viejo != null) db.removeChannel(viejo);
            reintento?.cancel();
            reintento = Timer(const Duration(seconds: 2), suscribir);
          }
        });
  }

  salida = StreamController<Map<String, dynamic>>(
    onListen: suscribir,
    onCancel: () {
      cerrado = true;
      reintento?.cancel();
      final c = actual;
      if (c != null) db.removeChannel(c);
    },
  );
  return salida.stream;
}
