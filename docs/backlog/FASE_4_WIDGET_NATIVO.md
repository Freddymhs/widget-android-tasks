# FASE 4: Widget Android Nativo

**Status**: ⏸️ PENDIENTE
**Prioridad**: Alta
**Dependencias**: FASE_3

## Orden de ejecución

1. Tarea 4.A — info XML primero (define el widget ante el sistema)
2. Tarea 4.B — layout XML (lo usa el provider)
3. Tarea 4.C — provider Kotlin (usa layout + lee datos)
4. Tarea 4.D — AndroidManifest (registra el receiver)

## Tareas

### Tarea 4.A: Crear task_widget_info.xml

- Archivo: `android/app/src/main/res/xml/task_widget_info.xml` (crear)
- Qué hacer: definir metadata del widget

```xml
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="250dp"
    android:minHeight="180dp"
    android:updatePeriodMillis="0"
    android:initialLayout="@layout/task_widget"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen" />
```

> `updatePeriodMillis="0"` — el refresco lo maneja WorkManager, no el sistema.

### Tarea 4.B: Crear task_widget.xml

- Archivo: `android/app/src/main/res/layout/task_widget.xml` (crear)
- Qué hacer: layout `RemoteViews` con scroll de tareas

```xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:background="@android:color/background_dark"
    android:padding="8dp">

    <TextView
        android:id="@+id/widget_title"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:text="Tareas"
        android:textColor="@android:color/white"
        android:textSize="14sp"
        android:textStyle="bold"
        android:paddingBottom="4dp" />

    <ListView
        android:id="@+id/widget_list"
        android:layout_width="match_parent"
        android:layout_height="match_parent" />
</LinearLayout>
```

> También crear `android/app/src/main/res/layout/task_widget_item.xml` — item de la lista con un solo `TextView`.

### Tarea 4.C: Crear TaskWidgetProvider.kt

- Archivo: `android/app/src/main/kotlin/com/desarrollador/flutter_starter_clean_arch/TaskWidgetProvider.kt` (crear)
- Qué hacer:
  1. Extender `AppWidgetProvider`
  2. En `onUpdate`: leer JSON guardado por `home_widget` desde `SharedPreferences`
  3. Parsear lista de tareas y poblar `RemoteViews` con `ListView` usando `RemoteViewsService`
  4. Si no hay datos: mostrar "Cargando tareas..."
  5. La clave de SharedPreferences es `AppConstants.widgetDataKey` = `"tasks_data"`

> Referencia de cómo `home_widget` guarda datos: usa `HomeWidgetPlugin.getData()` del lado Kotlin para leer lo que Flutter escribió con `HomeWidget.saveWidgetData()`.

### Tarea 4.D: Actualizar AndroidManifest.xml

- Archivo: `android/app/src/main/AndroidManifest.xml` (modificar)
- Qué hacer: agregar dentro de `<application>`:

```xml
<receiver android:name=".TaskWidgetProvider" android:exported="true">
    <intent-filter>
        <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
    </intent-filter>
    <meta-data
        android:name="android.appwidget.provider"
        android:resource="@xml/task_widget_info" />
</receiver>
```

- Verificar que `<uses-permission android:name="android.permission.INTERNET" />` esté presente

## Criterios de Aceptación

- [ ] El widget aparece disponible en el selector de widgets de Android
- [ ] El widget se puede agregar a la home screen
- [ ] Muestra "Cargando tareas..." cuando no hay datos aún
- [ ] `flutter build apk --debug` compila sin errores
