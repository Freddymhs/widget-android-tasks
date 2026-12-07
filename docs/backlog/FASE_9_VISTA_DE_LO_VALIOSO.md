# FASE 9: La vista muestra lo valioso

**Status**: 🔄 EN PROGRESO (falta instalar y verlo en la sesión real)
**Prioridad**: Alta
**Dependencias**: FASE_8

Reemplaza el bloque «Listas» (solo conteos) por lo que importa. Reglas: `task-hub/docs/CONCEPTO_VISTA_DIARIA.md`.

## Decisiones (2026-12-07)

- **D-1** Cada tarea va a un solo lugar (`build_daily_view.dart`). Lo no configurado se muestra.
- **D-2** El ítem de «Por decidir» y «Para algún día» sale de la hora, sin guardar estado; ordenado por id.
- **D-3** Tres columnas y 0,7 del ancho: con dos, «Por decidir» quedaba fuera con la tarjeta «Ahora» alta. La tarjeta
  «Ahora» conserva media pantalla.
- **D-4** El orden de columnas lo decide Dart (`newColumn`); la extensión solo pinta.
- **D-5** Lo que rota va al final de su columna, para que nada se mueva debajo.
- **D-6** La app de ventana usa las mismas partes (`viewSections`), en una columna.

## Tareas

- [x] Reglas nuevas en Dart y sus pruebas
- [x] Claves `listasCompletas`, `listasResumidas` y `listasPorDecidir` en la configuración
- [x] Tres columnas y títulos de lista cortados en dos líneas
- [x] Spec actualizada
- [ ] Instalar (`tool/install_gnome_widget.sh`) y volver a iniciar sesión

## Medido (2026-12-07, Shell sin pantalla a 1920x1200)

| Caso | Alto disponible | Alto que pide |
|------|-----------------|---------------|
| Datos reales, tarjeta «Ahora» simple | 870 | 529 |
| Ítems rotativos más largos, «Ahora» de tres entradas | 764 | 614 |
| Además 8 filas con fecha y 12 títulos falsos | 764 | 854 |

Cuando no cabe, primero se cortan a una línea los títulos de lista y después se recorta el final de cada columna, sin
aviso: las fechas más lejanas en la primera y «Para algún día» en la tercera.
