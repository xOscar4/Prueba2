import '../../../sensor/domain/entities/frenazo.dart';
import '../../../ubicacion/domain/entities/posicion.dart';
import '../entities/alerta_conduccion.dart';

abstract class EventosRepository {
  /// Momento del último frenazo registrado del vehículo, o null.
  Future<DateTime?> ultimoFrenazo();

  Future<void> guardarFrenazo(Frenazo frenazo, Posicion? posicion);

  Future<void> guardarConduccionBrusca(Frenazo frenazo, Posicion? posicion);

  /// Avisos de conducción brusca que se registren a partir de ahora.
  Stream<AlertaConduccion> alertas();
}
