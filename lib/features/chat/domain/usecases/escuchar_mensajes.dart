import '../entities/mensaje.dart';
import '../repositories/chat_repository.dart';

class EscucharMensajes {
  EscucharMensajes(this._chat);
  final ChatRepository _chat;

  Stream<List<Mensaje>> call() => _chat.mensajes();
}
