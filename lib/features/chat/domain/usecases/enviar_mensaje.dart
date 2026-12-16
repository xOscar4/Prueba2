import '../entities/mensaje.dart';
import '../repositories/chat_repository.dart';

class EnviarMensaje {
  EnviarMensaje(this._chat);
  final ChatRepository _chat;

  Future<void> call(AutorMensaje autor, String texto) async {
    final limpio = texto.trim();
    if (limpio.isEmpty) return;
    await _chat.enviar(autor, limpio);
  }
}
