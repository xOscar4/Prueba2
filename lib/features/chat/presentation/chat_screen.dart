import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animacion.dart';
import '../domain/entities/mensaje.dart';
import '../domain/usecases/enviar_mensaje.dart';
import '../domain/usecases/escuchar_mensajes.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.rol,
    required this.escucharMensajes,
    required this.enviarMensaje,
  });

  final AutorMensaje rol;
  final EscucharMensajes escucharMensajes;
  final EnviarMensaje enviarMensaje;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final Stream<List<Mensaje>> _mensajes = widget.escucharMensajes();
  final _texto = TextEditingController();
  bool _enviando = false;

  Future<void> _enviar() async {
    final texto = _texto.text;
    if (texto.trim().isEmpty || _enviando) return;
    setState(() => _enviando = true);
    try {
      await widget.enviarMensaje(widget.rol, texto);
      _texto.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo enviar el mensaje.')),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final otro = widget.rol == AutorMensaje.conductor
        ? 'supervisor'
        : 'conductor';
    return Scaffold(
      appBar: AppBar(title: Text('Chat con el $otro')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Mensaje>>(
              stream: _mensajes,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(
                    child: Text('No se pudieron cargar los mensajes.'),
                  );
                }
                final lista = snap.data;
                if (lista == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (lista.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Animacion('chat', alto: 160),
                        SizedBox(height: 8),
                        Text(
                          'Todavía no hay mensajes.',
                          style: TextStyle(color: AppColors.textoSuave),
                        ),
                      ],
                    ),
                  );
                }
                // reverse: el más reciente queda abajo y visible.
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: lista.length,
                  itemBuilder: (context, i) {
                    final m = lista[lista.length - 1 - i];
                    return m.esDelSistema
                        ? _MensajeSistema(mensaje: m)
                        : _Burbuja(mensaje: m, propio: m.autor == widget.rol);
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _texto,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _enviar(),
                      decoration: const InputDecoration(
                        hintText: 'Escribe un mensaje',
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: _enviando ? null : _enviar,
                    icon: const Icon(Icons.send),
                    tooltip: 'Enviar',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja({required this.mensaje, required this.propio});
  final Mensaje mensaje;
  final bool propio;

  @override
  Widget build(BuildContext context) {
    final autor = mensaje.autor == AutorMensaje.conductor
        ? 'Conductor'
        : 'Supervisor';
    return Align(
      alignment: propio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: propio ? AppColors.azul : const Color(0xFFE8ECF1),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$autor · ${formatoHora(mensaje.creadoEn)}',
              style: TextStyle(
                fontSize: 11,
                color: propio ? Colors.white70 : Colors.black54,
              ),
            ),
            Text(
              mensaje.texto,
              style: TextStyle(color: propio ? Colors.white : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

/// Los mensajes del sistema se distinguen: centrados, en ámbar y con icono.
class _MensajeSistema extends StatelessWidget {
  const _MensajeSistema({required this.mensaje});
  final Mensaje mensaje;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('mensaje_sistema_${mensaje.id}'),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.ambar,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.ambarTexto),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: AppColors.ambarTexto),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SISTEMA · ${formatoHora(mensaje.creadoEn)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ambarTexto,
                  ),
                ),
                Text(
                  mensaje.texto,
                  style: const TextStyle(color: AppColors.ambarTexto),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
