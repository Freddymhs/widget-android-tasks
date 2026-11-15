# FASE 6: Auth por API key

**Status**: 🔄 EN PROGRESO
**Prioridad**: Alta
**Dependencias**: FASE_5 · task-hub FASE_7 (la API pasa a exigir `x-api-key`)

task-hub deja de responder sin key. El widget tiene que mandarla en cada llamada. Decisión y rotación: `task-hub/docs/decisions/DECISION_AUTH_API_KEY.md`.

## Orden de ejecución

1. Tareas 6.A–6.D — hecho
2. Tarea 6.E — instalar el APK y **abrir la app una vez** (registra el callback del refresh), **antes** del deploy de task-hub

## Tareas

### Tarea 6.A: Header en el datasource ✅

- `lib/0_data/datasources/remote/task_remote_datasource.dart` → `x-api-key: EnvConfig.tasksApiKey`.
- Test: `test/unit/datasources/task_remote_datasource_test.dart` (header enviado + 401 → `ServerException`).

### Tarea 6.B: `.env` en el worker ✅

- `lib/2_application/background/task_sync_worker.dart` → `EnvConfig.init()` primero: WorkManager corre en un isolate aparte, sin el `.env` de `main`.

### Tarea 6.C: Key en el `.env` local ✅ (2026-10-31)

- `TASKS_API_KEY` = mismo valor que `API_KEY` del Mac Mini (verificado por hash), permisos `600`, ignorado por git.

### Tarea 6.D: TaskRefreshReceiver.kt ✅ (2026-11-01)

- Antes: refresco manual y el de 2 min llamaban a la API desde Kotlin **sin la key** (401 tras el deploy). Además ya estaba roto: escribía en `getSharedPreferences(packageName)`, que el widget no lee, y tragaba el error en un `catch` vacío.
- Ahora: el título y el alarm usan `HomeWidgetBackgroundIntent` → `widgetRefreshCallback` (Dart) → `_syncTasks()`, el mismo sync de WorkManager. Kotlin ya no hace HTTP.
- Manifest: `HomeWidgetBackgroundReceiver` declarado (`exported=false`); fuera la action `WIDGET_REFRESH`.

### Tarea 6.E: Build + instalar APK ⏸️ (build ✅ 2026-11-01, falta instalar)

- El build release estaba roto antes de esta fase: `home_widget` 0.9.1 declara `work-runtime-ktx:2.+` y `glance-appwidget:1.+`, que hoy resuelven a versiones que este build no compila. Fijadas en `android/build.gradle.kts` (work 2.9.0, glance 1.1.1).
- APK: `build/app/outputs/flutter-apk/app-release.apk` — verificado: key = la del Mac Mini (hash), manifest con `HomeWidgetBackgroundReceiver`.
- Falta: instalarlo en el Redmi y abrir la app una vez.

## Criterios de Aceptación

- [x] El datasource manda `x-api-key` (test).
- [x] El worker carga el `.env` antes de llamar a la API.
- [ ] Tras el deploy de task-hub, el widget sigue mostrando tareas (sync de 15 min).
- [ ] Tap en el título del widget refresca la lista (6.D, probar en el Redmi).
