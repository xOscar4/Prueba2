import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();
  static const azul = Color(0xFF0F2A4A);
  static const naranja = Color(0xFFF28C28);
  static const rojo = Color(0xFFC62828);
  static const verde = Color(0xFF2E7D32);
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
    );
    return ThemeData(
      colorScheme: esquema,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.azul,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    );
  }
}

String formatoHora(DateTime t) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(t.hour)}:${dos(t.minute)}:${dos(t.second)}';
}
