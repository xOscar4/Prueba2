# Traslado de autos — Prueba 2

App Flutter para el traslado de autos nuevos: el **conductor** comparte su posición y el teléfono detecta frenazos bruscos; el **supervisor** ve el vehículo en un mapa, el tiempo de llegada al punto de entrega y conversa por chat.

- APK: `Vasquez_Oscar_B.apk` (carpeta `Prueba2`).
- Verificación de escenarios: [VERIFICACION.md](VERIFICACION.md) y capturas en [evidencias/](evidencias/).

## Tecnologías

| Necesidad | Elección | Motivo |
|---|---|---|
| Base de datos y chat en tiempo real | Supabase (Postgres + Realtime), sin Supabase Auth | Roles quemados en la app (`conductor`, `supervisor`) |
| Mapa | `flutter_map` + mosaicos de OpenStreetMap | Sin clave ni facturación |
| Distancia y tiempo por carretera | **OSRM**, servidor público `router.project-osrm.org` | No exige registro, clave ni tarjeta y no tiene período de prueba que venza, así que la demostración no depende de un token. Su servicio `route` devuelve `distance` (m) y `duration` (s) por carretera |
| Acelerómetro | `sensors_plus` (`userAccelerometer`, sin gravedad: quieto ≈ 0) | |
| GPS | `geolocator` | |
| HTTP | `dio` | |

## Arquitectura (Clean Architecture por funcionalidad)

```
lib/
  core/        config (datos quemados), di (composición), theme
  features/
    rol/         pantalla de inicio
    sensor/      domain: LecturaSensor, Frenazo, DetectorFrenazos, SensorRepository, ControlSimulador
                 data:   acelerómetro real, simulador, SensorRepositoryImpl (cambia de fuente)
                 presentation: PanelSimulador
    frenazos/    RegistrarFrenazo (aislado / conducción brusca), EscucharAlertas, repositorio Supabase
    ubicacion/   EnviarPosicion, SeguirVehiculo, geolocator + repositorio Supabase
    ruta/        CalcularTiempoLlegada + repositorio OSRM
    chat/        EscucharMensajes, EnviarMensaje, repositorio Supabase, ChatScreen
    conductor/   ConductorController + ConductorScreen
    supervisor/  SupervisorController + SupervisorScreen
```

La interfaz solo usa casos de uso y controladores: nunca toca el sensor, Supabase ni la API de rutas.

**Simulador del sensor.** Tiene un interruptor real/simulado, un control deslizante para la lectura y el botón "Simular frenazo", que genera un pico de 12 m/s² durante 300 ms. Así recorre el mismo detector que el sensor real. El panel se dibuja en el `builder` de `MaterialApp`, fuera de la pantalla del conductor. El cambio de fuente ocurre en `SensorRepositoryImpl`, de modo que la pantalla no cambia según la fuente: muestra la lectura y la indicación "Lectura real" o "Lectura simulada" que trae cada lectura.

**Frenazo brusco.** Lectura ≥ 8 m/s² que dura entre 30 ms y 1 s. Después de un frenazo se ignoran durante 2 s los picos del rebote del mismo frenazo. Si el frenazo anterior fue hace menos de 1 minuto, se registra la conducción brusca: el supervisor recibe un aviso por Realtime y aparece un mensaje del sistema en el chat.

## Base de datos

El script está en [supabase/schema.sql](supabase/schema.sql) y crea tres tablas:

- `posiciones`
- `eventos`: tipos `frenazo` y `conduccion_brusca`
- `mensajes`: autor `conductor`, `supervisor` o `sistema`

Las tres tienen RLS (el rol `anon` solo puede leer e insertar) y están publicadas en Realtime.

## Compilar

Las claves no están en el repositorio. Crea el archivo `dart_defines.json`:

```json
{ "SUPABASE_URL": "https://<proyecto>.supabase.co", "SUPABASE_KEY": "<clave publishable>" }
```

```
flutter test
flutter build apk --release --dart-define-from-file=dart_defines.json
```

## Animaciones

Las animaciones Lottie de `assets/animaciones/` provienen de LottieFiles (biblioteca pública gratuita) y son solo decorativas: inicio, permiso de ubicación negado, carga de la ruta, aviso de conducción brusca y chat vacío. En las pruebas automáticas se reemplazan por un espacio vacío (`core/widgets/animacion.dart`).
