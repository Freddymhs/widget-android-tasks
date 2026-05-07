# FASE 0: Limpieza del Template

**Status**: ⏸️ PENDIENTE
**Prioridad**: Alta
**Dependencias**: ninguna — ejecutar primero

## Tareas

### Tarea 0.A: Actualizar pubspec.yaml

- Archivo: `pubspec.yaml` (modificar)
- Qué hacer:
  1. Eliminar `supabase_flutter` y `supabase` de dependencies
  2. Agregar `http: ^1.2.0`
  3. Agregar `home_widget: ^0.4.1`
  4. Agregar `workmanager: ^0.5.2`
  5. Cambiar `name` de `template_flutter_clean_arch` a `widget_android_tasks`
  6. Ejecutar `flutter pub get`

### Tarea 0.B: Eliminar supabase_config.dart

- Archivo: `lib/3_utils/config/supabase_config.dart` (eliminar)
- Qué hacer:
  1. Eliminar el archivo
  2. Eliminar su import en `lib/injection_container.dart`

### Tarea 0.C: Limpiar EnvConfig

- Archivo: `lib/3_utils/config/env_config.dart` (modificar)
- Qué hacer:
  1. Eliminar las propiedades `supabaseUrl` y `supabaseAnonKey`
  2. Agregar `static String get tasksApiUrl => dotenv.env['TASKS_API_URL'] ?? 'https://tasks.fmarcos.dev/api/v1/tasks';`

### Tarea 0.D: Actualizar .env.example

- Archivo: `.env.example` (modificar)
- Qué hacer:
  1. Eliminar variables de Supabase
  2. Agregar `TASKS_API_URL=https://tasks.fmarcos.dev/api/v1/tasks`
  2. Actualizar `.env` con el mismo cambio

## Criterios de Aceptación

- [ ] `flutter pub get` sin errores
- [ ] `flutter analyze` sin referencias a Supabase
- [ ] `.env.example` refleja las variables reales del proyecto
