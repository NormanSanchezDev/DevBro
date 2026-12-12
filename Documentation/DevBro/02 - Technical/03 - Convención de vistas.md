# Convención de vistas

`Welcome` es la pantalla de referencia.

```text
Features/Welcome/
├── Model/WelcomeUI.swift
├── WelcomeView.swift
└── WelcomeViewModel.swift
```

## Cómo encajan las piezas

**`WelcomeUI`** prepara el contenido: crea `DBHeaderModel`, `DBImageModel`, `DBButtonModel` y `DBPlaceholderModel` con las claves y recursos de Presentation (`bundle: .module`).

**`WelcomeViewModel`** es `@MainActor @Observable`. Expone `uiState` como `private(set)`, deriva `busy`, `feedback` y `showsSignIn` de la sesión, y decide la navegación en `start()` y `signIn()`.

**`WelcomeView`** recibe el ViewModel por inicializador, lo guarda en `@State private`, compone componentes `DB*` y delega cada toque:

```swift
DBButton(model: viewModel.uiState.buttonModel, onAction: viewModel.start)
    .disabled(viewModel.busy)
```

**`RootView`** es quien la construye:

```swift
case .welcome:
    WelcomeView(viewModel: .init(session: session))
```

## Reglas para una vista

- Recibe el ViewModel por inicializador y lo guarda en `@State private var viewModel`.
- El `body` solo describe layout y bindings. Sin E/S, sin reglas y sin crear dependencias.
- Usa componentes `DB*`, tokens `DBSpacing` y `theme.colors`. Sin colores ni tamaños sueltos.
- El trabajo asíncrono de carga va en `.task`, que se cancela al salir de la pantalla.
- Para acciones asíncronas, el ViewModel expone un método `async` y la vista lo llama con `Task { await viewModel.metodo() }`.
- Estado solo visual (una animación, un foco) puede ser `@State` de la vista.
- Para editar propiedades del ViewModel usa `@Bindable`.
- Tipos `internal` salvo que la app los necesite fuera del paquete.
- Verifica Dynamic Type, VoiceOver, Reduce Motion, claro y oscuro.

## Botones de acción

En Auth y onboarding los botones van fijos abajo, en `.safeAreaInset(edge: .bottom)`, nunca dentro del contenido con scroll. `DBActionBar` pone los márgenes y la separación, así que los botones no llevan padding propio. El orden es: feedback, acción principal y acciones secundarias.

```swift
DBFlowPage(header: header) {
    contenido
} actions: {
    DBFlowFeedback(model: .init(message: viewModel.feedback, busy: viewModel.busy))
    DBButton(model: .init(title: "flow_continue", bundle: .module)) { ... }
}
```

`Welcome` no usa `DBFlowPage`, pero aplica la misma regla con `safeAreaInset` y `DBActionBar`. Las tarjetas de selección son contenido, no acciones.

## Varias pantallas con la misma forma

El onboarding comparte `Component/OnboardingPage`: recibe `OnboardingPageViewModel`, un `@ViewBuilder` con el contenido propio y, opcionalmente, `secondaryActions:`. Encabezado, feedback y botón principal salen del ViewModel según `OnboardingPageKind`. Úsalo solo cuando las pantallas compartan de verdad estructura y comportamiento.

## Navegación

`RootView` tiene el único `NavigationStack`. `AppRouter` guarda `root` y `path`.

| Necesidad | Operación |
| --- | --- |
| Avanzar y poder volver | `router.push(.ruta)` |
| Volver | `router.pop()` |
| Empezar otro flujo | `router.setRoot(.ruta)` |

La vista nunca toca el router: lo hace el ViewModel. En el onboarding la navegación pasa por `session.advance(from:to:)`, que guarda el progreso antes de avanzar.

## Checklist de una pantalla nueva

1. Si necesita datos, define entidad, contrato y caso de uso en `DBDomain`.
2. Implementa el repositorio y la fuente de datos en `DBData`.
3. Cablea en `DevBroApp.assemble` y en el contenedor de `DI/Models/`. Ver [[05 - Inyección de dependencias]].
4. Crea `Model/<Feature>UI.swift`, `<Feature>ViewModel.swift` y `<Feature>View.swift`.
5. Añade el caso en `AppRoute` y la rama en `RootView.handleNavigation(for:)`.
6. Añade los textos en inglés y español al `Localizable.xcstrings` de Presentation.
7. Prueba el ViewModel con dobles.
