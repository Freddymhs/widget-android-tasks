# FASE 9: La vista muestra lo valioso

**Status**: 🔄 EN PROGRESO (falta instalar y verlo en la sesión real)
**Prioridad**: Alta
**Dependencias**: FASE_8

Grupos que se entienden de un vistazo. Reglas: `task-hub/docs/CONCEPTO_VISTA_DIARIA.md`.

## Decisiones (2026-12-07)

La primera disposición (foco, listas completas y dos grupos que rotaban) mezclaba criterios y se reemplazó el mismo día.

- **D-1** Cada tarea va a un solo grupo (`build_daily_view.dart`). Lo no configurado se cuenta en «DESPUÉS».
- **D-2** «HOY» a lo ancho, en letra grande y con el plazo delante; debajo tres columnas y un pie en chico. La tarjeta
  usa 0,7 del ancho; la tarjeta «Ahora» conserva media pantalla.
- **D-3** El reparto lo decide Dart (`newColumn`, `startsFooter`, `lines`, `large`); la extensión solo pinta.
- **D-4** Los arranques de relleno se quitan solo en «POR DECIDIR» y solo en pantalla (`withoutFiller`).
- **D-5** La app de ventana usa los mismos grupos (`viewSections`), en una columna.
- **D-6** Sin tope en la prioridad alta ni rotación de ítems.

## Tareas

- [x] Grupos nuevos en Dart y sus pruebas
- [x] Claves `listasEmpleo`, `listasCasa`, `listasPorDecidir`, `listasIdeas` y `listasResumidas`
- [x] Disposición en la extensión
- [x] Spec actualizada
- [ ] Instalar (`tool/install_gnome_widget.sh`), volver a iniciar sesión y verlo

## Medido (2026-12-07, Shell sin pantalla a 1920x1200)

| Caso | Alto disponible | Alto que pide |
|------|-----------------|---------------|
| Datos reales, tarjeta «Ahora» simple | 870 | 661 |
| Datos reales, «Ahora» de tres entradas | 764 | 661 |
| Además 8 filas falsas en «HOY» | 764 | 861 |

Cuando no cabe, primero «HOY» baja a una línea por ítem y después se recorta el pie, sin aviso.
