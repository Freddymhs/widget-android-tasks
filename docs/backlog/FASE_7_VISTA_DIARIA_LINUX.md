# FASE 7: Vista diaria en escritorio Linux

**Status**: 🔄 EN PROGRESO (falta instalar)
**Prioridad**: Alta
**Dependencias**: task-hub FASE_8 (la API entrega `section` y `recurring`)

La misma app, compilada para Linux, con la pantalla definida en `task-hub/docs/CONCEPTO_VISTA_DIARIA.md`: ese archivo manda sobre flujo, pantalla y reglas. Todo es código; no hay modelos. Android sigue funcionando igual.

## Hueco (visto en el código el 2026-11-30, sin compilar para Linux)

- Existe `linux/`.
- `home_widget` y `workmanager` son de Android y se llaman sin comprobar plataforma (`lib/main.dart`, `task_bloc.dart`, `task_sync_worker.dart`).
- El modelo de tarea no lee `dueDate`, `section` ni `recurring`, y exige `list` aunque la API la declara opcional.

## Tareas

- [x] Compilar para Linux tal como está y anotar qué falla
- [x] Aislar lo propio de Android
- [x] Modelo: `dueDate`, `section`, `recurring`; `list` opcional
- [x] Fuentes locales: línea de próximo paso de cada carpeta de caso y `vistas/presente.md`; rutas en configuración, no en el código
- [x] Pantalla: Presente, Con fecha, Casos, Listas plegadas
- [x] Configuración editable de listas plegadas u ocultas
- [x] Aviso por fuente sin respuesta y hora del último dato
- [ ] Instalar en el escritorio

## Criterios

- [x] Con una fuente apagada, la pantalla lo dice y no muestra una lista vacía como si no hubiera pendientes
- [x] La app no escribe en ninguna fuente

## Compilado tal como estaba (2026-11-30)

`flutter build linux` terminaba bien; fallaba al ejecutar:

- `Workmanager().initialize` lanzaba `MissingPluginException` y no se llegaba a `runApp`.
- `HydratedStorage` creaba `hydrated_box.hive` en la carpeta Documentos del usuario.

## Configuración

`~/.config/widget-android-tasks/vista.json` (o la ruta de `VISTA_CONFIG`), con la forma de `vista.example.json`.
Se relee en cada actualización. Las listas de `listasOcultas` no aparecen en ninguna parte. El bloque de listas plegadas
se reemplazó en [FASE_9](FASE_9_VISTA_DE_LO_VALIOSO.md).
Ocultar un proyecto oculta sus secciones.

## Límite conocido

task-hub responde 200 aunque Todoist o Reminders fallen. La app avisa cuando uno de los dos no trae ninguna tarea,
pero no distingue «falló» de «no hay pendientes», ni detecta una respuesta parcial.

## Verificado y no verificado (2026-11-30)

- Pruebas: 57 (había 11). `flutter analyze`: 15 avisos `info`, todos anteriores (había 17).
- App Linux release ejecutada contra las fuentes reales: vistos en pantalla «Presente», «Con fecha» y el aviso con
  una fuente apagada (archivo de presente inexistente). Las fuentes locales no cambiaron.
- «Casos», «Listas», API caída y configuración ausente: solo por pruebas, no vistos en pantalla.
- Android: compilan el Dart y el Kotlin de release. No se generó APK ni se probó en un dispositivo.
