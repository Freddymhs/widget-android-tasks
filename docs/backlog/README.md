# Backlog — widget-android-tasks

App Android (Flutter) que muestra tareas pendientes en un **widget de pantalla de inicio**.
Consume `https://tasks.fmarcos.dev/api/v1/tasks`. Distribución por APK sideload.

## Fases

| Fase | Nombre | Status | Tareas |
|------|--------|--------|--------|
| FASE_0 | Limpieza del Template | ✅ COMPLETADA | 4 |
| FASE_1 | Dominio | ✅ COMPLETADA | 5 |
| FASE_2 | Capa Data | ✅ COMPLETADA | 3 |
| FASE_3 | Aplicación Flutter | ✅ COMPLETADA | 4 |
| FASE_4 | Widget Android Nativo | ✅ COMPLETADA | 4 |
| FASE_5 | Integración y APK | ✅ COMPLETADA | 3 |
| FASE_6 | [Auth por API key](FASE_6_AUTH_API_KEY.md) | 🔄 EN PROGRESO | 5 |

**Total: ~28 tareas**

## Estado

FASE_0–5 completas: APK instalado y funcionando en Redmi Note 11S 5G (Android 13).
FASE_6 abierta: task-hub pasa a exigir `x-api-key` y el APK actual no la manda.

## Diagramas de Referencia

| Archivo | Tipo | Contenido |
|---------|------|-----------|
| `../diagrams/DIAGRAMAS_COMPONENTES.md` | Flowcharts | Topología del sistema |

Referencia estructural estable. Actualizar solo si cambia la topología.

## Decisiones Técnicas

Carpeta `../decisions/` — documentar decisiones arquitectónicas cuando surjan.
Formato: `DECISION_[TEMA].md` — explica el POR QUÉ, no el QUÉ.
