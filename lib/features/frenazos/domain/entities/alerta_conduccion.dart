/// Aviso de conducción brusca: dos frenazos en menos de un minuto.
class AlertaConduccion {
  const AlertaConduccion({required this.instante, this.latitud, this.longitud});

  final DateTime instante;
  final double? latitud;
  final double? longitud;
}
