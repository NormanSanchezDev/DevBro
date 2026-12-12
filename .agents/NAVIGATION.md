# Navegación con AppRouter

La app usa una sola `NavigationStack` gestionada en `RootView`. Un `AppRouter` observable posee la pantalla raíz y el historial de destinos tipados. La misma función construye la raíz y las pantallas que se apilan.

## Flujo de arranque

1. `DevBroApp` construye `AppDependencies` y monta `RootView`. Root conserva un solo `AppRouter`, enlaza su pila al `NavigationStack` y construye los destinos a través de `handleNavigation(for:)`.
2. `AppSessionViewModel` carga el progreso, restaura y observa la sesión y procesa los callbacks de autenticación. Decide la raíz y recupera las rutas del onboarding desde los datos guardados. Los formularios y las pantallas educativas coordinan sus acciones mediante el mismo router.
3. `SplashView` avisa que terminó su presentación. Si la sesión sigue sin resolverse, Root muestra carga. `isIntroFinished` activa las animaciones cuando el overlay ya salió y el destino está listo.
4. Al entrar a Main, cerrar sesión o detectar que expiró, usa `setRoot` para vaciar la pila anterior.

## Operaciones y estado

| Operación | Efecto |
| --- | --- |
| `root` | Ruta inicial, `.welcome` por defecto. Su escritura queda dentro del router. |
| `path: [AppRoute]` | Historial enlazado en dos sentidos con el stack. Sus cambios también reflejan las acciones de regreso de SwiftUI. |
| `push(route)` | Agrega un destino al historial. |
| `pop()` | Retira el último destino cuando existe. |
| `popToRoot()` | Vacía el historial y conserva la raíz. |
| `setRoot(route)` | Vacía el historial y cambia a una nueva raíz para empezar otro flujo. |

`AppRoute` conforma a `Hashable` y `Sendable`. `AppRouter` está marcado con `@Observable` y las acciones que se originan en un ViewModel como el de Welcome ocurren en el actor principal. Las operaciones expresan la intención de navegación. Reserva el binding de `path` para la integración con el stack. [AppRouter.swift](../DBPresentation/Sources/DBPresentation/Navigation/AppRouter.swift) · [WelcomeViewModel.swift](../DBPresentation/Sources/DBPresentation/Features/Welcome/WelcomeViewModel.swift)

## Agregar un destino

1. Declara el caso en `AppRoute`. Si hace falta información para construir el destino, usa un valor o ID que conserve las conformidades de la ruta.
2. Agrega la rama en `RootView.handleNavigation(for:)`. Crea la pantalla allí e inyecta el router existente y las dependencias que necesite su ViewModel.
3. Haz que la vista delegue el evento al ViewModel. El ViewModel usa `push` para permitir volver a la pantalla anterior o `setRoot` para iniciar otro flujo con la pila vacía. En producción, la pantalla recibe el router por inicializador.
4. Verifica el recorrido completo y el regreso. Cuando cambias la raíz, comprueba también que se vació la pila. Si interviene el splash, verifica que el primer estado visible aparezca después de quitar el overlay.

La ruta de pantalla `AppRoute` y la ruta de ejecución `IntelligenceRequest.Route` tienen propietarios y ciclos de vida separados. [WelcomeUI.swift](../DBPresentation/Sources/DBPresentation/Features/Welcome/Model/WelcomeUI.swift) · [DBCore](CORE.md)
