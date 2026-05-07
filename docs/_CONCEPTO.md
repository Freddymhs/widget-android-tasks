# Concepto Inicial del Proyecto

> Documento de origen — no editar. Refleja la idea original con la que se generó el backlog.
> Fecha: 2026-05-07

---

# concepto — widget-android-tasks

## Qué queremos hacer

App Android que consume un endpoint de tareas y las muestra en un **widget de pantalla de inicio**.
Al desbloquear el teléfono la primera pantalla muestra el widget con la lista de tareas pendientes, sin abrir la app.

No se sube a Play Store — se instala por APK sideload.

---

## Endpoint

```
GET https://tasks.fmarcos.dev/api/v1/tasks
```

### Estructura de respuesta

```json
[
  {
    "id": "rem-FE749362-3666-4B6D-8E83-23446491F3BF",
    "title": "revisar la tele de mama que no enciende",
    "source": "reminders",
    "priority": "none",
    "list": "10:33 pm",
    "completed": false
  }
]
```

| campo       | tipo    | descripción                          |
|-------------|---------|--------------------------------------|
| `id`        | string  | ID único de la tarea                 |
| `title`     | string  | Texto de la tarea                    |
| `source`    | string  | Origen (ej: "reminders")             |
| `priority`  | string  | Prioridad ("none", "low", "high"...) |
| `list`      | string  | Grupo/lista al que pertenece         |
| `completed` | boolean | Si está completada                   |

---

## Cómo lo hacemos

### Stack

| paquete          | rol                                              |
|------------------|--------------------------------------------------|
| `home_widget`    | bridge Flutter ↔ Android App Widget (RemoteViews)|
| `workmanager`    | tarea background periódica para refrescar datos  |
| `http`           | fetch del endpoint REST                          |
| `flutter_bloc`   | estado (ya en template)                          |
| `get_it`         | DI (ya en template)                              |
| `dartz`          | Either<Failure, T> (ya en template)              |

> Supabase se elimina del pubspec — no se usa. El datasource remoto es HTTP puro.

### Flujo de datos

```
WorkManager (cada 15 min)
  → TaskRemoteDataSource.getTasks()   [HTTP GET]
  → TaskRepositoryImpl                [Either<Failure, List<TaskEntity>>]
  → HomeWidget.saveWidgetData()       [escribe JSON en shared storage]
  → Android Widget (XML layout)       [lee shared storage y renderiza]
```

---

## Dónde va cada pieza

### Capa `0_data`

- `task_model.dart` — adaptar al schema real del endpoint:
  campos: `id`, `title`, `source`, `priority`, `list`, `completed`
- `task_remote_datasource.dart` — `http.get` al endpoint, sin Supabase
- `task_local_datasource.dart` — caché en `shared_preferences` (lista serializada)
- `task_repository_impl.dart` — sin cambios estructurales, solo adaptar tipos

### Capa `1_domain`

- `task_entity.dart` — reemplazar campos del template por los del endpoint real
- `get_tasks_usecase.dart` — se mantiene, solo retorna `List<TaskEntity>`
- Eliminar: `create_task_usecase`, `delete_task_usecase`, `update_task_usecase`
  (app es solo lectura)

### Capa `2_application`

- `task_bloc.dart` — evento `LoadTasks`, estados: `TaskInitial`, `TaskLoading`, `TaskLoaded`, `TaskError`
- `task_home_screen.dart` — vista de lista dentro de la app (secondary, debug)
- Widget propio de Flutter: no aplica para el widget nativo Android

### Capa `3_utils`

- `app_constants.dart` — agregar `tasksEndpoint`, `widgetName`, `widgetDataKey`
- Eliminar `supabase_config.dart` — no se usa

### Android nativo (fuera de `lib/`)

```
android/app/src/main/
  ├── kotlin/.../
  │   ├── MainActivity.kt          (ya existe)
  │   └── TaskWidgetProvider.kt    (nuevo — AppWidgetProvider)
  └── res/
      ├── layout/
      │   └── task_widget.xml      (nuevo — layout RemoteViews)
      └── xml/
          └── task_widget_info.xml (nuevo — metadata del widget)
```

- `TaskWidgetProvider.kt` lee los datos guardados por `home_widget` y los pinta en `RemoteViews`
- `task_widget.xml` es un `LinearLayout` con `ListView` o varias `TextView` apiladas
- `task_widget_info.xml` define tamaño mínimo y período de actualización

### `AndroidManifest.xml`

Agregar:
- `<receiver>` para `TaskWidgetProvider` con `android.appwidget.action.APPWIDGET_UPDATE`
- `<meta-data>` apuntando a `task_widget_info.xml`
- Permiso `INTERNET` (probablemente ya está)

---

## Qué NO hacemos

- No subimos a Play Store
- No hay autenticación
- No hay escritura — solo lectura del endpoint
- No usamos Supabase
- No hay pantalla de detalle
