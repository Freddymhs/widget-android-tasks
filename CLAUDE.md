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

Los UseCases retornan `Either<Failure, T>` (dartz). El BLoC hace `.fold()` para emitir estado de error o éxito. Excepción: la vista diaria (ver §Vista diaria).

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
android/app/src/main/kotlin/.../TaskRefreshReceiver.kt  — tap en item: abre link + alarm de refresh a 2min
android/app/src/main/res/layout/task_widget.xml         — layout del widget
android/app/src/main/res/layout/task_widget_item.xml    — layout de cada item
android/app/src/main/res/xml/task_widget_info.xml       — metadata del widget
```

El bridge Flutter ↔ widget usa `home_widget`. Refresco periódico: `workmanager` (15min) + `AlarmManager` (2min tras tap en item). Tap en item abre Todoist (`todoist://`) o iCloud Reminders.

**Un solo camino a la API**: todo refresh corre `_syncTasks()` en Dart (`task_sync_worker.dart`). WorkManager lo llama cada 15 min; el tap en el título y el alarm de 2 min lo llaman vía `HomeWidgetBackgroundIntent` → `widgetRefreshCallback` (registrado en `main.dart`, requiere abrir la app una vez tras instalar). Kotlin no hace HTTP: no tiene la API key ni escribe en el archivo de prefs que lee el widget (`HomeWidgetPlugin.getData`).

## Build release y dependencias dinámicas

`home_widget` declara dependencias con `+` (`work-runtime-ktx:2.+`, `glance-appwidget:1.+`) y Gradle resuelve hasta alphas: el build se rompe solo con el tiempo, sin tocar el repo. `android/build.gradle.kts` las fija con `resolutionStrategy.force`. Si el release vuelve a fallar en un `:plugin:compile…` o en `checkReleaseAarMetadata`, buscar ahí primero (`./gradlew :app:dependencies --configuration releaseRuntimeClasspath`).

`flutter build` con stdout redirigido a archivo (`> log`) sale con 255 sin escribir nada; usar `| cat > log`. Y `| tail` oculta el exit code: mirar `${pipestatus[1]}`.

## Vista diaria (escritorio Linux)

`main.dart` arranca `DesktopApp` en Linux, sin plugins de Android ni HydratedStorage. Pantalla de solo lectura (`daily_view*`): API de task-hub y archivos locales. Rutas y qué hacer con cada lista (ocultas, completas, solo conteo, de a una) en `~/.config/widget-android-tasks/vista.json` (ver `vista.example.json`); el repo es público, ninguna ruta ni dato personal en el código o las pruebas. Flujo y reglas: `task-hub/docs/CONCEPTO_VISTA_DIARIA.md`. Sus fallas son parciales: `DailyViewRepository` no retorna `Either`, entrega avisos por fuente, y `buildDailyView` es una función pura. Sus dependencias van en `setupDesktopServiceLocator()`.

Nada de `home_widget` ni `workmanager` corre en Linux: `main.dart` sale antes de registrarlos, y las publicaciones al widget pasan por `android_home_widget.dart`, que no hace nada fuera de Android.

```bash
flutter build linux --release   # build/linux/x64/release/bundle/
```

### Widget de GNOME

`gnome-extension/` solo pinta el JSON de dos ejecutables: `bin/vista_json.dart` (la vista diaria) y `bin/ahora_json.dart` (la tarjeta «Ahora», debajo). Las reglas viven en Dart (`1_domain/usecases/`, `2_application/presenters/`). Ambos se compilan sin Flutter: nada que alcance `desktop_widget.dart` o `routine_widget.dart` puede importar Flutter ni sus plugins. La rueda no usa `rotation_angle_x`: rompe el texto de las filas sobre el centro. El widget no se desplaza: al tocar un tope, probar con datos que lo desborden qué queda fuera, no solo que quepa. Detalle en `docs/backlog/FASE_8_WIDGET_GNOME.md`.

```bash
tool/install_gnome_widget.sh                  # compila e instala para el usuario
gjs -m gnome-extension/test/model_test.js
```

## Variables de entorno

Archivo `.env` en la raíz (ver `.env.example`). Cargado por `EnvConfig.init()` en `main` y otra vez en el worker de WorkManager (isolate aparte). Variable activa: `TASKS_API_KEY` (header `x-api-key`; task-hub responde 401 sin ella). El widget de GNOME no usa el asset: lee ese mismo archivo por el enlace `~/.config/widget-android-tasks/task-hub.env`, y ahí `TASKS_API_URL` sí manda. El `.env` va empaquetado como asset: la key viaja dentro del APK, aceptable solo porque la distribución es sideload personal.

## Renombrado de paquete Flutter

Al cambiar `name` en `pubspec.yaml`, actualizar en cascada:
- Imports `package:<old_name>/` en todos los archivos `test/`
- `web/manifest.json` → campos `name` y `short_name`
- Cualquier artefacto de plataforma que embeba el nombre del paquete
