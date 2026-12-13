# Convención de vistas

`Onboarding/Tutorial` es la referencia de estructura. El ejemplo detallado de abajo usa `Welcome`.

```text
Features/Onboarding/Welcome/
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

En Auth y onboarding los botones van fijos abajo, en `.safeAreaInset(edge: .bottom)`, nunca dentro del contenido con scroll. `DBActionBar` pone los márgenes y la separación, así que los botones no llevan padding propio. El orden es: indicador de progreso, acción principal y acciones secundarias. Ningún error ni aviso se pinta en la pantalla: se reporta con `session.report(_:)` y `RootView` lo muestra en un diálogo.

```swift
DBFlowPage(header: header) {
    contenido
} actions: {
    DBFlowFeedback(model: .init(busy: viewModel.busy))
    DBButton(model: .init(title: "flow_continue", bundle: .module)) { ... }
}
```

`Welcome` no usa `DBFlowPage`, pero aplica la misma regla con `safeAreaInset` y `DBActionBar`. Las tarjetas de selección son contenido, no acciones.

## Una pantalla, una carpeta

Cada pantalla tiene su View, su ViewModel y su modelo, aunque se parezca a otra (`SignIn` y `SignUp`). No hay vistas envoltorio ni ViewModels multipantalla. Solo se comparten componentes `DB*` y, cuando la lógica es idéntica, un tipo en `<Flujo>/Model` (`ProviderAuthentication`).

Cada archivo empieza con su cabecera, las secciones usan `// MARK: -` y toda View termina con `#Preview` dentro de `#if DEBUG`. Las dependencias de los previews salen de `DI/PreviewRepository.swift`.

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
