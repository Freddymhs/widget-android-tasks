# Flutter Starter - Clean Architecture

Un starter/template profesional de Flutter con **Clean Architecture**, **BLoC**, **Supabase** y **go_router**.

## Quick Start

```bash
# 1. Clonar y entrar al proyecto
cd Desarrollador-Flutter-CleanArch

# 2. Instalar dependencias
flutter pub get

# 3. Copiar y configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales de Supabase

# 4. Ejecutar
flutter run
```

---

## Arquitectura

Este proyecto usa **Clean Architecture** con capas numeradas para maxima claridad:

```
lib/
  |
  +-- 0_data/            # CAPA DE DATOS
  |     +-- datasources/    # Fuentes de datos (API, DB, Cache)
  |     +-- models/         # Modelos de datos (JSON serialization)
  |     +-- repositories/   # Implementacion de repositories
  |
  +-- 1_domain/          # CAPA DE DOMINIO (Logica de negocio pura)
  |     +-- entities/       # Entidades de negocio
  |     +-- repositories/   # Interfaces de repositories
  |     +-- usecases/       # Casos de uso
  |
  +-- 2_application/     # CAPA DE PRESENTACION
  |     +-- bloc/           # BLoCs y Cubits
  |     +-- screens/        # Pantallas
  |     +-- widgets/        # Widgets reutilizables
  |
  +-- 3_utils/           # UTILIDADES COMPARTIDAS
  |     +-- config/         # Configuraciones (tema, router, env)
  |     +-- errors/         # Excepciones y Failures
  |     +-- extensions/     # Extension methods
  |
  +-- app.dart           # Widget raiz
  +-- injection_container.dart  # Dependency Injection
  +-- main.dart          # Entry point
```

### Flujo de Datos

```
┌─────────────────────────────────────────────────────────────────┐
│                         UI (Screens)                             │
│                              │                                   │
│                         dispatches                               │
│                              ▼                                   │
│                      BLoC / Cubit                                │
│                              │                                   │
│                          calls                                   │
│                              ▼                                   │
│                        UseCase                                   │
│                              │                                   │
│                          uses                                    │
│                              ▼                                   │
│                 Repository (Interface)                           │
│                              │                                   │
│                     implemented by                               │
│                              ▼                                   │
│               Repository Implementation                          │
│                              │                                   │
│                          uses                                    │
│                              ▼                                   │
│              DataSources (Remote / Local)                        │
└─────────────────────────────────────────────────────────────────┘
```

---

## Stack Tecnologico

| Categoria | Tecnologia | Proposito |
|-----------|-----------|-----------|
| State Management | `flutter_bloc` | Manejo de estado predecible |
| Persistencia | `hydrated_bloc` | Persistir estado automaticamente |
| Backend | `supabase_flutter` | Base de datos y autenticacion |
| Navegacion | `go_router` | Routing declarativo |
| DI | `get_it` | Inyeccion de dependencias |
| Errores | `dartz` | Manejo funcional con Either<L,R> |
| Storage | `hive`, `shared_preferences` | Cache local |

---

## Como Crear un Nuevo Feature

### Paso 1: Entidad (1_domain/entities/)

```dart
// lib/1_domain/entities/user_entity.dart
class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;

  const UserEntity({...});

  @override
  List<Object?> get props => [id, name, email];
}
```

### Paso 2: Repository Interface (1_domain/repositories/)

```dart
// lib/1_domain/repositories/user_repository.dart
abstract class UserRepository {
  Future<Either<Failure, UserEntity>> getUser(String id);
  Future<Either<Failure, List<UserEntity>>> getUsers();
}
```

### Paso 3: UseCases (1_domain/usecases/)

```dart
// lib/1_domain/usecases/user/get_user_usecase.dart
class GetUserUseCase extends UseCase<UserEntity, GetUserParams> {
  final UserRepository repository;

  GetUserUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(GetUserParams params) {
    return repository.getUser(params.id);
  }
}
```

### Paso 4: Model (0_data/models/)

```dart
// lib/0_data/models/user_model.dart
class UserModel {
  // ... campos

  factory UserModel.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() { ... }
  UserEntity toEntity() { ... }
  factory UserModel.fromEntity(UserEntity entity) { ... }
}
```

### Paso 5: DataSources (0_data/datasources/)

```dart
// Remote
abstract class UserRemoteDataSource {
  Future<UserModel> getUser(String id);
}

// Local
abstract class UserLocalDataSource {
  Future<UserModel?> getCachedUser(String id);
  Future<void> cacheUser(UserModel user);
}
```

### Paso 6: Repository Implementation (0_data/repositories/)

```dart
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remote;
  final UserLocalDataSource local;

  @override
  Future<Either<Failure, UserEntity>> getUser(String id) async {
    try {
      final user = await remote.getUser(id);
      await local.cacheUser(user);
      return Right(user.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
```

### Paso 7: BLoC (2_application/bloc/)

```dart
// Events
sealed class UserEvent extends Equatable { ... }
class LoadUserEvent extends UserEvent { ... }

// States
sealed class UserState extends Equatable { ... }
class UserLoaded extends UserState { ... }

// BLoC
class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUserUseCase getUserUseCase;

  UserBloc({required this.getUserUseCase}) : super(UserInitial()) {
    on<LoadUserEvent>(_onLoadUser);
  }
}
```

### Paso 8: Registrar en DI (injection_container.dart)

```dart
// DataSources
getIt.registerSingleton<UserRemoteDataSource>(UserRemoteDataSourceImpl());
getIt.registerSingleton<UserLocalDataSource>(UserLocalDataSourceImpl());

// Repository
getIt.registerSingleton<UserRepository>(
  UserRepositoryImpl(remote: getIt(), local: getIt()),
);

// UseCases
getIt.registerSingleton(GetUserUseCase(getIt()));

// BLoC
getIt.registerSingleton(UserBloc(getUserUseCase: getIt()));
```

---

## Archivos de Ejemplo (DELETE)

Los archivos marcados con `//! DELETE` son ejemplos que puedes eliminar o reemplazar:

```
lib/
  +-- 0_data/
  |     +-- datasources/local/task_local_datasource.dart   //! DELETE
  |     +-- datasources/remote/task_remote_datasource.dart //! DELETE
  |     +-- models/task_model.dart                         //! DELETE
  |     +-- repositories/task_repository_impl.dart         //! DELETE
  |
  +-- 1_domain/
  |     +-- entities/task_entity.dart                      //! DELETE
  |     +-- repositories/task_repository.dart              //! DELETE
  |     +-- usecases/task/                                 //! DELETE (carpeta)
  |
  +-- 2_application/
        +-- bloc/task/                                     //! DELETE (carpeta)
        +-- screens/task_home_screen.dart                  //! DELETE
        +-- screens/task_detail_screen.dart                //! DELETE
        +-- widgets/task_card.dart                         //! DELETE
```

---

## Comandos Utiles

```bash
# Instalar dependencias
flutter pub get

# Analizar codigo
flutter analyze

# Ejecutar tests
flutter test

# Generar codigo (json_serializable, freezed, etc)
dart run build_runner build --delete-conflicting-outputs

# Build APK
flutter build apk

# Build iOS
flutter build ios
```

---

## Configuracion de Supabase

1. Crea un proyecto en [supabase.com](https://supabase.com)
2. Copia la URL y Anon Key desde Settings > API
3. Edita `.env`:

```env
SUPABASE_URL=https://tu-proyecto.supabase.co
SUPABASE_ANON_KEY=tu-anon-key
```

---

## Estructura de Archivos que se MANTIENEN

Estos archivos son utiles para cualquier proyecto y no necesitas borrarlos:

- `lib/3_utils/` - Todo el contenido (config, errors, extensions)
- `lib/2_application/bloc/theme/` - ThemeCubit para dark/light mode
- `lib/2_application/widgets/loading_widget.dart` - Widget de carga
- `lib/2_application/widgets/error_widget.dart` - Widget de error
- `lib/1_domain/usecases/base_usecase.dart` - Clases base
- `lib/main.dart`, `lib/app.dart`, `lib/injection_container.dart`

---

## Tips

1. **Siempre** usa `Either<Failure, T>` en repositories y usecases
2. **Nunca** accedas a DataSources directamente desde UI
3. **Siempre** registra dependencias en `injection_container.dart`
4. **Usa** `context.read<Bloc>()` para acciones, `context.watch<Bloc>()` para rebuild
5. **Nombra** los archivos con snake_case: `user_entity.dart`, `get_users_usecase.dart`

---

## Licencia

MIT - Usa este starter libremente para cualquier proyecto.
