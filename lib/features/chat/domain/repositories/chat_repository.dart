import '../entities/mensaje.dart';

abstract class ChatRepository {
  /// Historial ordenado del más antiguo al más reciente; se vuelve a emitir
  /// cada vez que llega un mensaje nuevo (tiempo real).
  Stream<List<Mensaje>> mensajes();

  Future<void> enviar(AutorMensaje autor, String texto);
}
