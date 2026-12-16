enum FuenteSensor { real, simulada }

/// Una lectura del acelerómetro (m/s², sin gravedad: quieto ≈ 0).
class LecturaSensor {
  const LecturaSensor({
    required this.valor,
    required this.fuente,
    required this.instante,
  });

  final double valor;
  final FuenteSensor fuente;
  final DateTime instante;
}
