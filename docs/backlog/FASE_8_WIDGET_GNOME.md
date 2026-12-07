# FASE 8: Widget de escritorio en GNOME

**Status**: 🔄 EN PROGRESO (falta verlo en la sesión real)
**Prioridad**: Alta
**Dependencias**: FASE_7

La misma vista diaria, pero como parte del fondo: fija, debajo de toda ventana. Mismo contenido y reglas
(`task-hub/docs/CONCEPTO_VISTA_DIARIA.md`). Solo lectura, sin modelos.

## Cómo queda

| Pieza | Qué hace |
|-------|----------|
| `gnome-extension/` | Extensión de GNOME Shell 46: pinta en la capa de fondo, arriba a la derecha. No decide nada. |
| `bin/vista_json.dart` | Ejecutable sin Flutter: lee las fuentes y escribe en JSON los bloques a pintar. |
| `tool/install_gnome_widget.sh` | Compila, copia, enlaza el `.env` y habilita. Sin privilegios. |

Extensión propia porque GNOME en Wayland no deja que una ventana normal se fije a nivel de escritorio.
Las reglas quedan en Dart: las comparten la app y el widget (`daily_view_presenter.dart`).

- Configuración: `~/.config/widget-android-tasks/vista.json`; la clave, en `task-hub.env` (enlace al `.env`).
- Último dato: `~/.cache/widget-android-tasks/`.
- Se actualiza cada 5 minutos; con algún aviso, cada minuto.
- Sin desplazamiento ni clics: el texto largo se parte en líneas. Qué se muestra: FASE_9.
- La vista diaria ocupa 0,7 del ancho del monitor, en tres columnas, y la tarjeta «Ahora» la mitad. Solo se ve en el
  primer espacio de trabajo (`WORKSPACE_INDEX` en `extension.js`).
## Tarjeta «Ahora» (2026-12-07)

Segunda tarjeta, abajo a la derecha: un tambor de horas y, al lado, qué toca ahora con su comando. Solo lectura, sin
clics, cambia sola. Plan y decisiones: `~/bin/docs/backlog/FASE_8_AVISOS_EN_UN_JSON_Y_LA_RUEDA.md`.

- Lee `avisosArchivo` (horarios) y `modoArchivo` de `vista.json`. Sin `avisosArchivo` no hay tarjeta. Relee como mucho
  cada minuto.
- La vista diaria cede alto: en 1920x1200 con barra, 870 px con un bloque simple (rueda de 146) y 778 con uno de tres
  entradas (rueda de 238). Lo que no quepa arriba se recorta.
- Visto en Shell anidado (2026-12-07): bloque simple, bloque de tres entradas con marca, archivo roto, apagar y
  encender. No visto en la sesión real.

## Cómo se opera (sin IA)

- **Encendido:** lo deja hecho `tool/install_gnome_widget.sh`; arranca solo en cada inicio de sesión. Comprobar: `gnome-extensions info vista-diaria@widget-android-tasks` debe decir `State: ACTIVE`. Apagar: `gnome-extensions disable vista-diaria@widget-android-tasks`.
- **Qué lee:** carpeta de casos, archivo «presente», qué hacer con cada lista, avisos y modo, en `~/.config/widget-android-tasks/vista.json` (fuera del repo). Si se mueve una carpeta, se cambia ahí.
- **Qué muestra y cómo:** las reglas viven en `lib/` (Dart), compartidas con la app de ventana. El dibujo vive en `gnome-extension/`.
- **Desplegar un cambio:** correr `tool/install_gnome_widget.sh` (único camino; no hay CI para esto). Un cambio en Dart debería verse en el siguiente refresco (≤5 min), porque la extensión vuelve a ejecutar `vista-json`; un cambio en `gnome-extension/*.js` pide cerrar sesión. Ninguno de los dos está probado en la sesión real.
- **Qué versión corre:** comparar `git log -1` del repo con la fecha de `~/.local/share/gnome-shell/extensions/vista-diaria@widget-android-tasks/vista-json` (y `ahora-json`); si el repo es más nuevo, falta correr el instalador. La app de ventana se compila aparte: `flutter build linux --release`.

## Tareas

- [x] Reglas de pantalla compartidas entre la app y el widget
- [x] Ejecutable sin Flutter que entrega el JSON
- [x] Extensión que lo pinta bajo las ventanas
- [x] Instalador e instalación para el usuario
- [ ] Verlo en la sesión real (requiere cerrar sesión y volver a entrar)

## Criterios

- [x] Queda fijo sobre el fondo y una ventana lo tapa
- [x] Con task-hub caído muestra el último dato con su hora
- [x] Se actualiza solo
- [x] No escribe en ninguna fuente

## Verificado y no verificado (2026-11-30)

- Pruebas: 78 de Flutter y 7 de `model.js` (`gjs -m gnome-extension/test/model_test.js`).
- Shell anidado a 1920x1200 con datos falsos, iconos de escritorio y barra de Zorin: dibujo, ventana
  maximizada encima, API caída y recuperación sola, deshabilitar y volver a habilitar, ejecutable que falla.
- Con las fuentes reales: el ejecutable no entregó avisos y la tarjeta cabe en alto (sin captura).
- Peor caso falso (13 vencidas, 9 de hoy y próximas, 7 casos, 12 listas): 1022 px sin avisos y 1037 con
  dos, de 1096 disponibles.
- No visto: la sesión real, cambio de monitores, bloqueo de pantalla, vuelta de suspensión.
- Sin topes: en una pantalla más baja, o con muchísimas filas, el final se recorta (el widget no se desplaza).
- Columnas y ocultar por espacio de trabajo (2026-12-03): sin ver en pantalla.
- Iconos de escritorio puestos bajo la tarjeta quedarían encima de ella.
