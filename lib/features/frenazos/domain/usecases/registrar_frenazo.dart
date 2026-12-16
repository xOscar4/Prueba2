import 'dart:async';

import '../../../chat/domain/entities/mensaje.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../sensor/domain/entities/frenazo.dart';
import '../../../ubicacion/domain/entities/posicion.dart';
import '../../../ubicacion/domain/repositories/ubicacion_repository.dart';
import '../repositories/eventos_repository.dart';

enum ResultadoFrenazo { aislado, conduccionBrusca }

/// Guarda el frenazo con la posición. Si hubo otro frenazo hace menos de
/// [ventana], además registra la conducción brusca (aviso al supervisor) y
/// publica un mensaje del sistema en el chat.
class RegistrarFrenazo {
  RegistrarFrenazo(
    this._eventos,
    this._ubicacion,
    this._chat, {
    this.ventana = const Duration(minutes: 1),
  });

  final EventosRepository _eventos;
  final UbicacionRepository _ubicacion;
  final ChatRepository _chat;
  final Duration ventana;

  /// Ningún paso puede quedarse esperando para siempre: si uno se cuelga, los
  /// frenazos siguientes quedarían bloqueados detrás de él.
  static const _limitePosicion = Duration(seconds: 3);
  static const _limiteRed = Duration(seconds: 10);

  static const textoAlerta =
      'Alerta: conducción brusca. Se detectaron dos frenazos en menos de un minuto.';

  Future<ResultadoFrenazo> call(Frenazo frenazo) async {
    final anterior = await _eventos.ultimoFrenazo().timeout(_limiteRed);
    final posicion = await _posicion();
    await _eventos.guardarFrenazo(frenazo, posicion).timeout(_limiteRed);

    final esBrusca =
        anterior != null && frenazo.instante.difference(anterior) < ventana;
    if (!esBrusca) return ResultadoFrenazo.aislado;

    await _eventos
        .guardarConduccionBrusca(frenazo, posicion)
        .timeout(_limiteRed);
    await _chat.enviar(AutorMensaje.sistema, textoAlerta).timeout(_limiteRed);
    return ResultadoFrenazo.conduccionBrusca;
  }

  /// Posición inmediata (la última enviada); si no hay, se pide al GPS.
  Future<Posicion?> _posicion() async {
    try {
      return await _ubicacion.ultimaConocida().timeout(_limitePosicion) ??
          await _ubicacion.posicionActual().timeout(_limitePosicion);
    } catch (_) {
      return null;
    }
  }
}
