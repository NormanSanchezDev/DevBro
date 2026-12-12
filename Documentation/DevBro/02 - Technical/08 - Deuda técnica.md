# Deuda técnica

Pendientes conocidos a 11/12/2026, por prioridad.

## Errores visibles

1. **El quiz ignora el idioma.** `FoundationModelsExecution.generateOnboardingQuestions` escribe `(language)` en el prompt en lugar de `\(language)`. El modelo responde en inglés y repite el literal en las preguntas.
2. **Datos dinámicos tratados como claves.** Nombre, correo, preguntas y opciones del quiz llegan a `DBText` o `DBButtonCard` como `LocalizedStringKey`. `DBText` además detecta HTML, así que una pregunta sobre `<a href>` o un nombre con etiquetas puede renderizarse como enlace. Conviene una entrada `verbatim` en los modelos de componente.
3. **Preguntas largas como título.** El enunciado del quiz usa el estilo de título y ocupa buena parte de la pantalla.

## Diseño

- `WelcomeViewModel` y `ProgrammingExperienceViewModel` aceptan una sesión opcional solo por las previews.
- `WelcomeViewModel.start()` crea un `Task` interno en lugar de exponer un método `async`.
- `AppSessionViewModel` concentra sesión, progreso de onboarding y callbacks OAuth.
- `AuthenticationRepository` agrupa muchas operaciones y podría dividirse.
- Varias vistas declaran `@State var viewModel` sin `private`.
- `dismissKeyboardOnTap` no hace nada porque su `FocusState` no está enlazado, y nadie lo usa.
- `DBChatBubble`, `DBProgress`, `DBImageLoader`, `DBBackground` y `CodeVisualizer` no tienen modelo de configuración.
- La escala de `DBSpacing` tiene pasos sueltos (5, 19, 27) heredados de las pantallas. Conviene confirmarlos en Figma y unificarlos.
- `CodeVisualizer` usa una fuente de 13 pt fija, fuera de `DBTypography`, así que no crece con Dynamic Type.

## Proyecto

- El target de la app sigue en modo Swift 5.
- `DBShared` está vacío. Si no llega a usarse, se puede eliminar.
- `DBDesignSystem` declara la dependencia Lottie en su paquete de pruebas y nadie la importa. Lottie se apoya en UIKit; conviene quitarla.
- El prompt de `DeveloperExpert` en `DBCore` presenta UIKit como parte de la experiencia del asistente, así que puede proponerlo al usuario.
