# FASE 5: Integración y APK

**Status**: 🔄 EN PROGRESO (5.A y 5.B completadas; 5.C pendiente)
**Prioridad**: Alta
**Dependencias**: FASE_4

## Orden de ejecución

1. Tarea 5.A — bridge Flutter→Widget (escribe datos que FASE_4 ya sabe leer)
2. Tarea 5.B — WorkManager (dispara el refresh periódico)
3. Tarea 5.C — APK final

## Tareas

### Tarea 5.A: Integrar home_widget en el BLoC

- Archivo: `lib/2_application/bloc/task/task_bloc.dart` (modificar)
- Qué hacer: después de emitir `TaskLoaded`, escribir los datos al widget

```dart
// En _onLoadTasks, tras el fold exitoso:
final tasksJson = jsonEncode(tasks.map((t) => {
  'title': t.title,
  'completed': t.completed,
}).toList());
await HomeWidget.saveWidgetData<String>(AppConstants.widgetDataKey, tasksJson);
await HomeWidget.updateWidget(name: AppConstants.widgetName);
```

- Agregar `import 'package:home_widget/home_widget.dart'` y `dart:convert`
- En `main.dart`: agregar `HomeWidget.setAppGroupId('YOUR_APP_GROUP_ID');` antes de `runApp` (necesario para iOS, en Android es opcional)

### Tarea 5.B: Configurar WorkManager para refresh periódico

- Archivos a modificar: `lib/main.dart` y crear `lib/2_application/background/task_sync_worker.dart`
- Qué hacer en `main.dart`:
  1. Inicializar Workmanager: `Workmanager().initialize(callbackDispatcher)`
  2. Registrar tarea periódica cada 15 minutos:
  ```dart
  Workmanager().registerPeriodicTask(
    'task_sync',
    'taskSyncTask',
    frequency: const Duration(minutes: 15),
  );
  ```
- Qué hacer en `task_sync_worker.dart`:
  1. `callbackDispatcher` top-level function (requerido por WorkManager)
  2. Dentro: llamar `GetTasksUseCase` y luego `HomeWidget.saveWidgetData` + `updateWidget`
  3. Re-inicializar `GetIt` si es necesario (el isolate de WorkManager es separado)

### Tarea 5.C: Build APK release y sideload

- Qué hacer:
  1. `flutter build apk --release`
  2. Verificar que el APK esté en `build/app/outputs/flutter-apk/app-release.apk`
  3. Instalar en dispositivo: `adb install build/app/outputs/flutter-apk/app-release.apk`
  4. Verificar en el dispositivo:
     - El widget aparece en el selector
     - Al agregar a home screen y abrir la app, el widget se actualiza
     - WorkManager dispara el sync en background

## Criterios de Aceptación

- [ ] Abrir la app actualiza el widget con las tareas reales
- [ ] El widget muestra la lista de tareas en la home screen
- [ ] WorkManager registrado (se puede verificar con `adb shell dumpsys jobscheduler`)
- [ ] APK release compila y se instala sin errores
