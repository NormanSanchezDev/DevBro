---
name: devbro-design-skill
description: Diseña, implementa y audita interfaces SwiftUI de DevBro con las Human Interface Guidelines de Apple, incluidos componentes tipados, diseño adaptativo, Liquid Glass, contraste, Dynamic Type y VoiceOver.
---

# Diseño de DevBro

Actúa como especialista en las **Human Interface Guidelines (HIG) de Apple para iOS y iPadOS**. Aplica las convenciones de interacción de la plataforma y el sistema visual de DevBro. Usa criterios observables para justificar las decisiones y validar el resultado. [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

## Antes de diseñar o revisar

1. Identifica la tarea de la persona, la acción principal, los estados de la interfaz y los tamaños de ventana que cubre el cambio. Incluye los estados de carga, vacío, error, éxito o deshabilitado que existan en el flujo.
2. Abre [DESIGN.md](../../DESIGN.md) y [la guía de aplicación y validación HIG](references/apple-hig.md). Localiza primero el componente compartido, su modelo, los roles semánticos y sus variantes.
3. Si cambia un patrón de plataforma, lee la sección pertinente de las HIG con el MCP `sosumi` y `fetchAppleDocumentation`. Para dudas de SDK o API, empieza en Context7 y usa Sosumi para abrir la página exacta del símbolo o la transcripción de WWDC. Localiza rutas desconocidas con `searchAppleDocumentation`. Cita la página original de Apple y comprueba la disponibilidad en el SDK del proyecto. [Sosumi en DevBro](../../TOOLS.md#sosumi-para-documentación-de-apple) · [Flujo Context7](../../TOOLS.md#context7)

## Implementación

- Declara los componentes de UI en `DBDesignSystem`. Coloca la vista en `DB<Nombre>.swift` y sus modelos, variantes, estados y demás tipos propios en `Model/` dentro del componente. Las pantallas de `DBPresentation` los componen con los modelos que reciben del `uiState` de su ViewModel.
- Usa controles SwiftUI con semántica nativa como `Button`, `Toggle`, `Picker` y `NavigationLink` cuando correspondan. El modelo de componente expresa contenido, variante y configuración. Construye el componente con `init(model:)` y deja que el modelo de pantalla prepare sus instancias.
- Distingue la acción primaria, las secundarias y las destructivas por jerarquía, etiqueta y rol. Conserva los controles de regreso y cierre del sistema cuando el flujo los requiera. [Navegación de DevBro](../../NAVIGATION.md)
- Resuelve color y tipografía con `@Environment(\.dbTheme)`. Si falta un rol, define su propósito, su pareja de contenido y fondo y su resolución en claro y oscuro en el sistema de diseño. Para colores de marca nuevos, contempla variantes de contraste aumentado en ambas apariencias. Revisa la legibilidad sobre el material final. [Color de Apple](https://developer.apple.com/design/human-interface-guidelines/color)
- Usa Liquid Glass en la capa funcional para navegación y controles. Usa las superficies y materiales definidos para el contenido. Para contenido interactivo, conserva la semántica y usa el comportamiento nativo de los controles. [Materiales de Apple](https://developer.apple.com/design/human-interface-guidelines/materials)

## Verificación

- Ejecuta el flujo afectado, incluidas la acción principal, la salida y la recuperación de errores cuando apliquen. Comprueba hit regions de 44 × 44 pt según el estándar de DevBro y feedback visible para controles personalizados.
- Verifica apariencia clara y oscura, Dynamic Type hasta tamaños de accesibilidad, layouts compactos y regulares según soporte, y cadenas localizadas. Si hay transparencia, animaciones o señales de estado, verifica también los ajustes de accesibilidad relacionados.
- Recorre con VoiceOver los estados que cambien. Comprueba nombres, roles, valores, orden, foco y activación. Usa Accessibility Inspector o una auditoría de UI cuando esté disponible, y comprueba manualmente la experiencia con las tecnologías de asistencia que apliquen.
- Si cambian tokens o lógica de renderizado, ejecuta las pruebas pertinentes de `DBDesignSystem`. Para cada hallazgo registra pantalla o componente, configuración, problema observable y corrección. Indica las comprobaciones pendientes si falta un dispositivo, herramienta o estado reproducible. [Comandos](../../TOOLS.md)
- Para documentar un componente o token destinado a otras features, usa la [skill Swift-DocC](../devbro-swift-docc-skill/SKILL.md) y su flujo de exportación por módulo.
