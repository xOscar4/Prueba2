enum AutorMensaje { conductor, supervisor, sistema }

class Mensaje {
  const Mensaje({
    required this.id,
    required this.autor,
    required this.texto,
    required this.creadoEn,
  });

  final int id;
  final AutorMensaje autor;
  final String texto;
  final DateTime creadoEn;

  bool get esDelSistema => autor == AutorMensaje.sistema;
}
