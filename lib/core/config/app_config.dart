/// Configuración fija de la app (datos quemados del escenario).
class AppConfig {
  AppConfig._();

  /// Se pasan al compilar: --dart-define-from-file=dart_defines.json
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  /// Vehículo que se traslada (no hay gestión de usuarios ni flota).
  static const vehiculoId = 'AUTO-001';

  /// Punto de entrega del escenario.
  static const latitudEntrega = -0.2105;
  static const longitudEntrega = -78.4910;

  /// Cada cuánto el conductor envía su posición.
  static const intervaloPosiciones = Duration(seconds: 15);

  /// Dos frenazos dentro de esta ventana = conducción brusca.
  static const ventanaConduccionBrusca = Duration(minutes: 1);

  /// API de rutas: servidor público de OSRM (sin clave ni registro).
  static const osrmBaseUrl = 'https://router.project-osrm.org';
}
