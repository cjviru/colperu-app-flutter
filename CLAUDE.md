# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run the app
flutter run

# Build APK
flutter build apk

# Analyze / lint
flutter analyze

# Run tests
flutter test

# Run a single test file
flutter test test/path/to/file_test.dart

# Get dependencies
flutter pub get
```

## Architecture

**GetX MVC** — state, navigation, and dependency injection all go through GetX. Persistence uses `get_storage`.

- `lib/main.dart` — entry point; initializes `GetStorage`, registers `SessionController` as a permanent singleton, starts at `/splash`.
- `lib/src/config/routes/routes.dart` — central route table (`appRoutes`). Add every new page here.
- `lib/src/config/themes/colors.dart` — single source of truth for colors. Two classes: `ColorsApp` (static fields) and `ColorsGrid` (color lists for dynamic grids). Never hardcode `Color(0xFFxxxxxx)` in a widget; always reference `ColorsApp.xxx`.
- `lib/src/config/themes/barril_themes.dart` — barrel export for theme and colors; import this instead of the individual files.

### Session and roles

`SessionController` (`lib/src/controllers/session_controller.dart`) is a permanent GetX controller (registered in `main.dart`, never disposed). It persists the logged-in user via `get_storage` under the key `'session'` and stores the JWT token under `'jwt_token'`.

Two roles exist: `'admin'` and `'cobrador'`. Access forks at login and at splash:
- **admin** → lands on `/inicio` (dashboard), can access all routes.
- **cobrador** → lands on `/clientes`, `workerLocked` in `ClientsController` is set to `true` so the worker filter is pinned to their own name.

Splash auto-routes based on persisted session. If a session exists but no JWT token is present (legacy mock session), it clears the session and redirects to login.

### Page structure

Each page lives in its own folder under `lib/src/pages/<PageName>/` and follows this pattern:

```
pages/
  PageName/
    page_screen.dart      # StatelessWidget or StatefulWidget — only UI
    page_controller.dart  # GetxController — all state and logic
```

Controllers are injected with `Get.put(Controller())` at the top of the widget class. Reactive variables use `.obs` and are read inside `Obx(() => ...)` in the view.

### Models

Models live close to their feature, not in a shared folder:

| Model | Location |
|---|---|
| `UserSession` | `lib/src/models/user_session.dart` |
| `Cliente` | `lib/src/pages/clients/clientscontroller.dart` (co-located) |
| `Prestamo`, `Cuota` | `lib/src/pages/clients/models/prestamo_model.dart` |
| `Employee` | `lib/src/pages/employees/employee_model.dart` |
| `Ruta` | `lib/src/pages/routes/ruta_model.dart` |

All models are immutable with a `copyWith` method. `Ruta` has no `fromJson` — it is still mocked in-memory.

### Responsive sizing

Every size value goes through the `Responsive` utility — never use hardcoded pixel values:

```dart
final r = Responsive.of(context);
r.wp(4)   // 4% of screen width
r.hp(2)   // 2% of screen height
r.ip(1.5) // 1.5% of screen diagonal (good for font sizes and icon sizes)
```

### Navigation

Use GetX named routes exclusively:

```dart
Get.toNamed('/route')          // push
Get.offNamed('/route')         // replace
Get.offAllNamed('/route')      // clear stack and push
Get.back()                     // pop
```

All active routes: `/splash` → `/` (login) → `/inicio` (dashboard), `/perfil`, `/clientes`, `/clientes/crear`, `/clientes/editar`, `/clientes/detalle`, `/clientes/prestamo`, `/clientes/prestamo/crear`, `/personal`, `/personal/crear`, `/personal/editar`, `/rutas`, `/rutas/crear`, `/rutas/editar`.

Arguments between pages are passed with `Get.toNamed('/route', arguments: obj)` and read in the receiving controller's `onInit` via `Get.arguments`.

### Data layer

`lib/src/providers/` contains real HTTP clients built on **Dio** talking to the REST API at `https://colperu-api.up.railway.app/api`.

| Provider | File | Responsibility |
|---|---|---|
| `ApiProvider` | `providers/api_provider.dart` | Singleton Dio instance with JWT interceptor and `parseError()` |
| `AuthProvider` | `providers/auth_provider.dart` | `POST /login`, `POST /logout` |
| `ClientesProvider` | `providers/clientes_provider.dart` | CRUD on `/clientes` |
| `EmpleadosProvider` | `providers/empleados_provider.dart` | CRUD on `/empleados` |
| `PrestamosProvider` | `providers/prestamos_provider.dart` | CRUD on `/prestamos` and `/prestamos/:id/cuotas` |

`ApiProvider` attaches `Authorization: Bearer <token>` on every request using the `jwt_token` stored in `get_storage`. Errors are normalised through `ApiProvider.parseError(DioException)` — always call this in providers and re-throw the resulting `String` so controllers can surface it as a user-facing message.

**Mocked sections (not yet connected to the API):**
- `RoutesListController` — rutas are hardcoded in-memory; `Ruta` model has no `fromJson`.
- `HomeController` — dashboard KPIs and recent-payment lists are hardcoded strings.

`lib/src/widgets/` is an empty placeholder directory.
