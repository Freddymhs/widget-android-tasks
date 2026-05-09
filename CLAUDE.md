# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Objetivo del proyecto

App Android que consume `https://tasks.fmarcos.dev/api/v1/tasks` y muestra las tareas en un **Android App Widget** visible en la home screen. No se sube a Play Store — distribución por APK sideload. Ver `concepto.md` para la arquitectura completa y los archivos Android nativos pendientes.

## Comandos

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en dispositivo/emulador
flutter run

# Build APK para sideload
flutter build apk --release

# Tests
flutter test
flutter test test/unit/bloc/task_bloc_test.dart  # test individual

# Lint
flutter analyze

# Generar código (json_serializable, build_runner)
dart run build_runner build --delete-conflicting-outputs
```

## Arquitectura — 4 capas numeradas

```
lib/
  0_data/        ← datasources, models, repository impl
  1_domain/      ← entities, repository interfaces, usecases
  2_application/ ← BLoC, cubits, screens, widgets Flutter
  3_utils/       ← constantes, config, errores, extensiones
```

La dependencia fluye hacia adentro: `0_data` implementa interfaces de `1_domain`; `2_application` consume `1_domain`; `3_utils` no depende de ninguna otra capa.

### Flujo de datos

```
UI Event → BLoC → UseCase → Repository (interface) → RepositoryImpl → DataSource → HTTP/Cache
```

Los UseCases retornan `Either<Failure, T>` (dartz). El BLoC hace `.fold()` para emitir estado de error o éxito.

### DI con GetIt

Todas las dependencias se registran en `lib/injection_container.dart` → `setupServiceLocator()`. Se llama en `main.dart` antes de `runApp`. Para acceder: `getIt<TaskBloc>()`.

## Estado del template

Los marcadores `//! DELETE` en código son placeholders para fases posteriores (FASE_3+). Los archivos de la capa `0_data` y `1_domain` ya están implementados con el schema real.

## Widget Android nativo

Implementado en:

```
android/app/src/main/kotlin/.../TaskWidgetProvider.kt   — AppWidgetProvider principal
android/app/src/main/kotlin/.../TaskWidgetFactory.kt    — RemoteViewsFactory (items de la lista)
android/app/src/main/kotlin/.../TaskWidgetService.kt    — RemoteViewsService
android/app/src/main/kotlin/.../TaskRefreshReceiver.kt  — refresh manual + auto (AlarmManager 2min)
android/app/src/main/res/layout/task_widget.xml         — layout del widget
android/app/src/main/res/layout/task_widget_item.xml    — layout de cada item
android/app/src/main/res/xml/task_widget_info.xml       — metadata del widget
```

El bridge Flutter ↔ widget usa `home_widget`. Refresco periódico: `workmanager` (15min) + `AlarmManager` (2min tras tap en item). Tap en item abre Todoist (`todoist://`) o iCloud Reminders.

## Variables de entorno

Archivo `.env` en la raíz (ver `.env.example`). Cargado por `EnvConfig.init()`. Variable activa: `TASKS_API_URL`.

## Renombrado de paquete Flutter

Al cambiar `name` en `pubspec.yaml`, actualizar en cascada:
- Imports `package:<old_name>/` en todos los archivos `test/`
- `web/manifest.json` → campos `name` y `short_name`
- Cualquier artefacto de plataforma que embeba el nombre del paquete
