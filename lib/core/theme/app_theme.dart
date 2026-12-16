import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();
  static const azul = Color(0xFF0B1F3A);
  static const azulMedio = Color(0xFF16365F);
  static const naranja = Color(0xFFF28C28);
  static const rojo = Color(0xFFD32F2F);
  static const verde = Color(0xFF2E7D32);
  static const fondo = Color(0xFFF3F5F9);
  static const borde = Color(0xFFE3E8F0);
  static const textoSuave = Color(0xFF5B6B82);
  static const ambar = Color(0xFFFFF3CD);
  static const ambarTexto = Color(0xFF7A5A00);
}

class AppTheme {
  AppTheme._();

  static ThemeData get claro {
    final esquema = ColorScheme.fromSeed(
      seedColor: AppColors.azul,
      primary: AppColors.azul,
      secondary: AppColors.naranja,
      surface: Colors.white,
    );
    final redondeado = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return ThemeData(
      colorScheme: esquema,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.azul,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borde),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: redondeado,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: redondeado,
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: const BorderSide(color: AppColors.azul, width: 1.4),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
      ),
    );
  }
}

/// Encabezado de tarjeta: icono en un recuadro de color + título.
class EncabezadoTarjeta extends StatelessWidget {
  const EncabezadoTarjeta({
    super.key,
    required this.icono,
    required this.titulo,
    this.color = AppColors.azul,
    this.accion,
  });

  final IconData icono;
  final String titulo;
  final Color color;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icono, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.azul,
            ),
          ),
        ),
        ?accion,
      ],
    );
  }
}

String formatoHora(DateTime t) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(t.hour)}:${dos(t.minute)}:${dos(t.second)}';
}
