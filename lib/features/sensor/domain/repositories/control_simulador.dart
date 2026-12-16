/// Controles del simulador del sensor (se usan fuera de la pantalla del
/// conductor: el cambio de fuente no pasa por ella).
abstract class ControlSimulador {
  bool get modoSimulado;
  void usarModoSimulado(bool activo);

  double get lecturaManual;
  void fijarLecturaManual(double valor);

  /// Produce un frenazo completo en la fuente simulada.
  void simularFrenazo();
}
