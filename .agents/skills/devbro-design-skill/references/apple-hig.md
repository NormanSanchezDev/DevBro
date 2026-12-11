# Aplicar y validar las Human Interface Guidelines en DevBro

Empieza por el patrón de Apple apropiado para la tarea. Ajusta contenido, jerarquía y expresión de marca con los modelos y tokens de DevBro. Usa esta referencia en cambios de UI y auditorías.

## Consultar una guía con Sosumi

Usa `fetchAppleDocumentation` del MCP `sosumi` con la ruta de Apple. Abre las secciones que afecten al cambio y traduce sus recomendaciones a comprobaciones de la pantalla.

| Cambio | Ruta que conviene consultar |
| --- | --- |
| Dynamic Type, contraste, áreas táctiles o señales de estado | `/design/human-interface-guidelines/accessibility` |
| Etiquetas accesibles, acciones, agrupación o foco | `/design/human-interface-guidelines/voiceover` |
| Liquid Glass, transparencias y separación entre navegación y contenido | `/design/human-interface-guidelines/materials` |
| Rol, jerarquía y feedback de botones | `/design/human-interface-guidelines/buttons` |

Por ejemplo, al revisar una barra flotante, cruza `materials` con `accessibility` y comprueba la legibilidad sobre el contenido que pasa por debajo, con las dos apariencias y los ajustes pertinentes. En la revisión enlaza las páginas originales de Apple. [Sosumi](../../../TOOLS.md#sosumi-para-documentación-de-apple)

## Jerarquía, controles y navegación

- Ordena la pantalla alrededor de la tarea actual. Usa títulos y texto de apoyo para orientar, y un estilo prominente para la acción que más ayuda a avanzar. Elige etiquetas breves que expliquen la acción. Si un símbolo es suficiente visualmente, proporciona un nombre accesible localizado. Usa el rol de sistema para acciones destructivas o de cancelación cuando corresponda. [Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons)
- Usa un destino del stack para profundizar en el flujo, una sheet para una tarea contextual acotada y una alerta o diálogo cuando proceda presentar una decisión inmediata. En un modal comprueba cómo cerrar, el retorno del foco y qué ocurre con cambios sin guardar. Usa controles nativos y conserva los gestos de sistema. [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets) · [Alerts](https://developer.apple.com/design/human-interface-guidelines/alerts) · [Modality](https://developer.apple.com/design/human-interface-guidelines/modality)
- Define estados inequívocos. Durante una operación larga muestra progreso adecuado, conserva el contexto y ofrece cancelación si es posible. Para un error recuperable, explica qué pasó y ofrece una acción que ayude a continuar. Comprueba que una pulsación repetida no provoque duplicados cuando hay trabajo pendiente. [Progress indicators](https://developer.apple.com/design/human-interface-guidelines/progress-indicators) · [Feedback](https://developer.apple.com/design/human-interface-guidelines/feedback)
- Reserva Liquid Glass para los elementos funcionales, como navegación o controles flotantes. Mantén legibles el contenido y los controles durante el scroll. Prueba los fondos reales con imágenes, gradientes u otras superficies. [Materials](https://developer.apple.com/design/human-interface-guidelines/materials)

## Apariencia, layout y tecnologías de asistencia

| Qué validar | Cómo comprobarlo |
| --- | --- |
| Contraste y significado | Mide el primer plano sobre la superficie compuesta en claro y oscuro, incluida cualquier opacidad o material. Como referencia del Accessibility Inspector, usa 4.5:1 para texto habitual de hasta 17 pt y comprueba si aplica el umbral de 3:1 según el tamaño y peso de la tabla de Apple. Prueba Increase Contrast y Reduce Transparency en componentes personalizados. En colores de marca nuevos, define cómo aumenta el contraste en cada apariencia. Conserva significado y estado con texto, iconos o formas junto al color. Activa Differentiate Without Color para comprobarlo. |
| Tipografía y Dynamic Type | Usa estilos tipográficos semánticos y comprueba el tamaño por defecto y los tamaños de accesibilidad grandes, incluido el mayor si el flujo lo admite. Permite que los controles crezcan, el texto fluya en varias líneas y que una fila cambie a una disposición vertical cuando falte espacio. Verifica que siga siendo posible leer el mensaje y alcanzar el botón principal. Evita encoger el texto para sostener una geometría fija. |
| Área táctil y gestos | DevBro exige un área interactiva de al menos 44 × 44 pt para controles táctiles. Comprueba el área que recibe la acción y la separación entre objetivos adyacentes. Un icono pequeño puede estar dentro de una zona táctil mayor. Da feedback al pulsar un control personalizado y ofrece un control visible para acciones esenciales expuestas mediante gestos. |
| VoiceOver | Activa VoiceOver y completa la tarea con navegación por elementos. Verifica nombres localizados, roles, estados, valores y acciones. Oculta adornos y agrupa información relacionada si mejora la lectura y conserva el acceso a acciones. Revisa el orden, los encabezados relevantes, el foco al entrar o salir de modales y la recuperación del foco tras cambios del contenido. En acciones solo con icono, comprueba qué anuncia el lector y que la acción se ejecute. |
| Movimiento | Activa Reduce Motion. Sustituye desplazamientos o rotaciones decorativas, zooms y animaciones repetitivas por una transición discreta o por un cambio inmediato. Mantén visible el cambio de estado. Comprueba también la configuración habitual y que el timing no impida interactuar. |
| Ventana y localización | Comprueba el ancho de iPhone compacto y ancho regular de iPad cuando apliquen, incluido el redimensionamiento o multitarea que soporte la app. Revisa safe areas, navegación, teclado, foco del formulario y elementos anclados. Prueba cadenas largas, pseudolocalización y lectura de derecha a izquierda cuando el componente deba soportarla. |
| Formas adicionales de entrada | Comprueba que las acciones sean alcanzables con teclado o puntero en iPad cuando apliquen. Para un flujo con interacción personalizada, valida el acceso con Voice Control o Switch Control si estas tecnologías son relevantes. Preserva etiquetas coherentes con lo que una persona puede ver o pronunciar. |

[Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) · [Color](https://developer.apple.com/design/human-interface-guidelines/color) · [Typography](https://developer.apple.com/design/human-interface-guidelines/typography) · [VoiceOver](https://developer.apple.com/design/human-interface-guidelines/voiceover) · [Layout](https://developer.apple.com/design/human-interface-guidelines/layout) · [Motion](https://developer.apple.com/design/human-interface-guidelines/motion)

## Evidencia de la revisión

1. Abre la pantalla real en simulador o dispositivo y reproduce los estados que cambian. Las previews aceleran la revisión de variantes y el simulador permite comprobar el flujo, la interacción y el contexto de navegación.
2. Usa Accessibility Inspector para detectar áreas táctiles, etiquetas, contraste y escalado. Para un recorrido automatizado en `DevBroUITests`, usa `XCUIApplication.performAccessibilityAudit()` una vez visible el estado a inspeccionar, si la prueba cubre esa pantalla. Completa la comprobación manipulando la UI con VoiceOver para validar foco, lectura y comportamiento. [Auditorías de accesibilidad de Apple](https://developer.apple.com/documentation/accessibility/performing-accessibility-audits-for-your-app)
3. Verifica las pruebas de mapeo de `DBTheme` si cambiaste roles o assets. Reporta configuración y estado observados, resultado de la auditoría, mediciones relevantes y comprobaciones faltantes. Para cada defecto incluye el componente y la forma de reproducirlo. [Pruebas de tema](../../../../DBDesignSystem/Tests/DBDesignSystemTests/DBThemeTests.swift)
