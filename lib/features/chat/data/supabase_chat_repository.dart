import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/entities/mensaje.dart';
import '../domain/repositories/chat_repository.dart';

class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._db);
  final SupabaseClient _db;

  /// Historial + tiempo real. Si la conexión en tiempo real se corta, se
  /// vuelve a conectar sola y recarga el historial.
  @override
  Stream<List<Mensaje>> mensajes() async* {
    while (true) {
      try {
        await for (final filas
            in _db
                .from('mensajes')
                .stream(primaryKey: ['id'])
                .order('creado_en', ascending: true)) {
          yield filas.map(_desdeFila).toList();
        }
        return;
      } catch (e) {
        debugPrint('Chat: $e. Reintentando…');
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
  }

  @override
  Future<void> enviar(AutorMensaje autor, String texto) =>
      _db.from('mensajes').insert({'autor': autor.name, 'texto': texto});

  Mensaje _desdeFila(Map<String, dynamic> fila) => Mensaje(
    id: fila['id'] as int,
    autor: AutorMensaje.values.byName(fila['autor'] as String),
    texto: fila['texto'] as String,
    creadoEn: DateTime.parse(fila['creado_en'] as String).toLocal(),
  );
}
