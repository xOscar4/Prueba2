import 'lectura_sensor.dart';

class Frenazo {
  const Frenazo({
    required this.instante,
    required this.lecturaPico,
    required this.fuente,
  });

  final DateTime instante;
  final double lecturaPico;
  final FuenteSensor fuente;
}
