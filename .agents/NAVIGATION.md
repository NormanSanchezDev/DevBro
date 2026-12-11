# Navegación con AppRouter

La app usa una sola `NavigationStack` gestionada en `RootView`. Un `AppRouter` observable posee la pantalla raíz y el historial de destinos tipados. La misma función construye la raíz y las pantallas que se apilan.

## Flujo de arranque

1. `DevBroApp` construye `AppDependencies` con el ícono de la app y monta `RootView`. La duración del splash tiene un valor por defecto de dos segundos. [DevBroApp.swift](../DevBro/DevBro/DevBroApp.swift) · [AppDependencies.swift](../DBPresentation/Sources/DBPresentation/DI/AppDependencies.swift)
2. `RootView` conserva `AppRouter()` en `@State`, enlaza `$router.path` a `NavigationStack(path:)` y renderiza `router.root`. Registra `.navigationDestination(for: AppRoute.self)` y usa `handleNavigation(for:)` en ambos casos. [RootView.swift](../DBPresentation/Sources/DBPresentation/Root/RootView.swift)
3. El `switch` crea `WelcomeView(viewModel: .init(router: router))` para la única ruta actual, `.welcome`. El inicializador del ViewModel recibe la misma instancia que controla el stack. El `#Preview` de Welcome crea su propio router para aislar la vista. [AppRoute.swift](../DBPresentation/Sources/DBPresentation/Navigation/AppRoute.swift) · [WelcomeView.swift](../DBPresentation/Sources/DBPresentation/Features/Welcome/WelcomeView.swift)
4. `SplashView` se presenta en un overlay sobre la navegación. Al terminar la espera, llama `onFinish` y `RootView` oculta el overlay con un fade. `RootView` publica `isIntroFinished`, que sirve para disparar animaciones de entrada cuando Welcome queda visible. `SplashView` reduce el movimiento cuando el entorno lo pide. [SplashView.swift](../DBPresentation/Sources/DBPresentation/Features/Splash/SplashView.swift) · [EnvironmentValues+Intro.swift](../DBPresentation/Sources/DBPresentation/Root/EnvironmentValues+Intro.swift)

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

Welcome ya tiene un `DBButtonModel`, pero `WelcomeView` instancia el botón sin callback y `DBButton` usa una acción vacía por defecto. Conectar ese botón requiere un destino y un evento de ViewModel. La ruta de pantalla `AppRoute` y la ruta de ejecución `IntelligenceRequest.Route` tienen propietarios y ciclos de vida separados. [DBButton.swift](../DBDesignSystem/Sources/DBDesignSystem/Components/Button/DBButton.swift) · [DBCore](CORE.md)
