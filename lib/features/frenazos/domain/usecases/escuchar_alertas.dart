import '../entities/alerta_conduccion.dart';
import '../repositories/eventos_repository.dart';

class EscucharAlertas {
  EscucharAlertas(this._eventos);
  final EventosRepository _eventos;

  Stream<AlertaConduccion> call() => _eventos.alertas();
}
