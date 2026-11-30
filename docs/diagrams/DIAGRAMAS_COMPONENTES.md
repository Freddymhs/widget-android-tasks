# Diagramas de Componentes

Propósito: mapa estable del sistema. Actualizar solo si cambia la topología.

## Contexto (alto nivel)

```mermaid
flowchart LR
    User["📱 Usuario\n(home screen)"]
    Widget["🟦 Android Widget\n(RemoteViews)"]
    App["🎯 Flutter App"]
    API["🌐 Tasks API\ntasks.fmarcos.dev"]

    User -->|ve| Widget
    User -->|abre| App
    App -->|fetch| API
    App -->|saveWidgetData| Widget
    Widget -->|dispara update| App
```

## Escritorio Linux (vista diaria, solo lectura)

```mermaid
flowchart LR
    Desktop["🖥️ DesktopApp\nDailyViewScreen"]
    Cubit["DailyViewCubit"]
    Repo["DailyViewRepositoryImpl"]
    API["🌐 Tasks API"]
    Files["📄 Archivos locales\n(carpetas de caso, presente)"]
    Config["⚙️ vista.json"]
    Store["Último dato bueno\n(SharedPreferences en la app,\narchivos en el widget)"]

    Desktop --> Cubit --> Repo
    Repo -->|GET| API
    Repo -->|lee| Files
    Repo -->|lee| Config
    Repo <--> Store
```

## Componentes principales

```mermaid
flowchart TB
    subgraph Android["Android (fuera de lib/)"]
        WP["TaskWidgetProvider.kt\n(AppWidgetProvider)"]
        WL["task_widget.xml\n(RemoteViews layout)"]
        WI["task_widget_info.xml\n(widget metadata)"]
        WP --> WL
        WP --> WI
    end

    subgraph Flutter["Flutter (lib/)"]
        subgraph App2["2_application"]
            Bloc["TaskBloc\n(LoadTasksEvent)"]
            Screen["TaskHomeScreen\n(debug view)"]
            Worker["TaskSyncWorker\n(WorkManager callback)"]
        end

        subgraph Domain["1_domain"]
            UC["GetTasksUseCase\n(Either<Failure, List<TaskEntity>>)"]
            Entity["TaskEntity\n(id, title, source, priority, list?, section?,\ndueDate?, recurring, completed)"]
        end

        subgraph Data["0_data"]
            Remote["TaskRemoteDataSource\n(http.get)"]
            Local["TaskLocalDataSource\n(SharedPreferences cache)"]
            Repo["TaskRepositoryImpl\n(remote-first + fallback)"]
        end

        subgraph Bridge["home_widget bridge"]
            HW["HomeWidget.saveWidgetData()\nHomeWidget.updateWidget()"]
        end
    end

    subgraph External["Externos"]
        API2["Tasks REST API\nhttps://tasks.fmarcos.dev/api/v1/tasks"]
        WM["WorkManager\n(cada 15 min)"]
    end

    Screen --> Bloc
    Worker --> UC
    Bloc --> UC
    UC --> Repo
    Repo --> Remote
    Repo --> Local
    Remote --> API2
    Bloc --> HW
    Worker --> HW
    HW --> WP
    WM --> Worker
```

## Flujo de datos en tiempo de ejecución

```mermaid
sequenceDiagram
    participant WM as WorkManager
    participant Worker as TaskSyncWorker
    participant Repo as Repository
    participant API as Tasks API
    participant HW as home_widget
    participant Widget as Android Widget

    WM->>Worker: dispara cada 15 min
    Worker->>Repo: getTasks()
    Repo->>API: GET /api/v1/tasks
    API-->>Repo: JSON array
    Repo-->>Worker: List<TaskEntity>
    Worker->>HW: saveWidgetData(tasksJson)
    Worker->>HW: updateWidget()
    HW->>Widget: onUpdate()
    Widget->>Widget: renderiza lista
```

## Widget de escritorio (GNOME)

```mermaid
flowchart LR
    Ext["Extensión de GNOME\n(capa de fondo, solo pinta)"] -->|lanza cada pocos minutos| Exe["vista-json\n(Dart sin Flutter)"]
    Exe -->|JSON por stdout| Ext
    Exe --> API["task-hub (solo GET)"]
    Exe --> Files["casos y presente.md\n(solo lectura)"]
    Exe <--> Cache["último dato\n(~/.cache)"]
```
