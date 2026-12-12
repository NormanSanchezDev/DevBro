# Sistema de diseño de DevBro

`DBDesignSystem` es la fuente de verdad de componentes, tokens y recursos reutilizables. Antes de tomar un color o diseñar una variante, identifica su rol, el fondo sobre el que se dibuja y los estados que debe cubrir en claro y oscuro. Para decisiones de interacción, accesibilidad y validación de pantallas, aplica las [Human Interface Guidelines en DevBro](skills/devbro-design-skill/references/apple-hig.md).

## Dónde buscar

| Directorio | Contenido |
| --- | --- |
| [Foundations](../DBDesignSystem/Sources/DBDesignSystem/Foundations) | `DBTheme`, `DBColor`, `DBTypography`, `DBSpacing`, `DBRadius`, `DBSize`, `DBShadow` y `DBGradient`. |
| [Components](../DBDesignSystem/Sources/DBDesignSystem/Components) | Botón, texto, imagen, tarjetas, fondo, carga y visualizador de código. |
| [ComplexComponents](../DBDesignSystem/Sources/DBDesignSystem/ComplexComponents) | Composiciones reutilizables como el encabezado y los elementos de chat. |
| [Resources](../DBDesignSystem/Sources/DBDesignSystem/Resources) | `DBColors.xcassets`, `Media.xcassets`, fuentes con licencias y catálogo de textos del paquete. |
| [DBDesignSystemTests](../DBDesignSystem/Tests/DBDesignSystemTests) | Pruebas de colores semánticos, cambio de apariencia, override de tema, fuentes, Dynamic Type y texto HTML. |

## Modelo obligatorio para cada componente

Declara los componentes de UI en `DBDesignSystem`, con la vista en `DB<Nombre>.swift` y sus modelos, variantes, estados y demás tipos propios en la carpeta `Model/` del componente. El modelo describe el contenido, la variante, la configuración y los recursos con los que se crea la vista. Usa `init(model:)` como entrada principal. Los callbacks pueden acompañar el modelo como argumentos del inicializador, como ocurre con `DBButton`. Un inicializador de conveniencia puede delegar en el principal al construir el modelo.

- `DBPresentation` compone pantallas con modelos de componentes provistos por el `uiState` del ViewModel. Un modelo de pantalla como `WelcomeUI` prepara las instancias que esa pantalla necesita y les pasa el bundle propietario. El propio componente puede componer modelos de componentes hijos, como `DBHeaderView` con sus `DBTextModel`. [WelcomeUI.swift](../DBPresentation/Sources/DBPresentation/Features/Welcome/Model/WelcomeUI.swift) · [DBHeaderView.swift](../DBDesignSystem/Sources/DBDesignSystem/ComplexComponents/Header/DBHeaderView.swift)
- Para las variantes, usa un `enum` tipado cuando represente estados o apariencias del mismo componente. El modelo admite valores por defecto coherentes con el tema. La vista resuelve los tokens y conserva el estado visual efímero, como una animación interna.
- Para contenedores, el modelo describe la configuración y el contenido SwiftUI puede seguir entrando por `@ViewBuilder`. Para controles de carga, el modelo expresa los datos que el consumidor realmente puede configurar.
- Ejemplos existentes incluyen `DBButtonModel`, `DBTextModel`, `DBImageModel`, `DBCardModel`, `DBProfileCardModel` y `DBHeaderModel`. Aplica la regla al componente en el alcance del cambio y conserva sus llamadas vigentes si adaptas un inicializador público.

```swift
DBButton(model: uiState.buttonModel, onAction: viewModel.didTapContinue)
```

El ejemplo muestra cómo conectar una acción en una feature. El método `didTapContinue` se define en el ViewModel de esa feature.

## Color, tema y apariencias

Lee `@Environment(\.dbTheme)` en componentes que usan el tema. `DBTheme` deriva de `colorScheme` y permite un override explícito con `.environment(\.dbTheme, DBTheme(colorScheme: .dark))`. El catálogo contiene los colores primitivos `DBColor.Violet`, `DBColor.Neutral` y `DBColor.Feedback`. `DBColor` resuelve el rol de UI a partir de esas tres familias.

Usa `theme.colors.<rol>` o un alias de componente existente en la UI. Reserva los colores primitivos para definir roles y gradientes dentro del sistema. Si falta un rol, define su propósito y sus dos apariencias en `DBColor`, reutiliza los primitivos existentes cuando cuadren y registra un nuevo color de marca en `DBColors.xcassets` si hace falta. Los valores hexadecimales de la tabla sirven para verificar el catálogo. [DBTheme.swift](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBTheme.swift) · [DBColor.swift](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBColor.swift) · [Catálogo de colores](../DBDesignSystem/Sources/DBDesignSystem/Resources/DBColors.xcassets)

| Rol | Uso | Claro | Oscuro |
| --- | --- | --- | --- |
| `background` | Fondo general | `#F7F7FA` | `#0C0B0F` |
| `surface` | Superficie de contenido | `#FFFFFF` | `#151319` |
| `elevatedSurface` | Superficie elevada | `#F8F5FA` | `#201D25` |
| `border` | Borde semántico | `#DBD6E2` | `#302C35` |
| `primaryText` | Texto de jerarquía principal sobre superficies neutras | `#151319` | `#F8F5FA` |
| `secondaryText` | Texto de apoyo sobre superficies neutras | `#5E4C6D` | `#AAA4B1` |
| `primary` / `onPrimary` | Superficie de marca principal y contenido sobre ella | `#5B00CD` / `#FFFFFF` | `#4820AE` / `#FFFFFF` |
| `secondary` / `onSecondary` | Superficie de marca de apoyo y contenido sobre ella | `#4820AE` / `#FFFFFF` | `#9230E8` / `#FFFFFF` |
| `tertiary` / `onTertiary` | Tinte de menor énfasis y rol de contenido terciario | `#5B00CD` / `#110522` | `#B76BFF` / `#F8F5FA` |
| `accent` | Acento sobre otra superficie, como el título de Welcome | `#5B00CD` | `#B76BFF` |
| `action` / `onAction` | Superficie de acción destacada y contenido sobre ella | `#5B00CD` / `#FFFFFF` | `#DC8DFF` / `#2B073F` |
| `selection` | Superficie seleccionada | `#EEE5F5` | `#2D1B3E` |
| `successBackground` / `successText` | Feedback de éxito | `#65D3A8` / `#123228` | `#123228` / `#65D3A8` |
| `warningBackground` / `warningText` | Feedback de advertencia | `#FF9389` / `#3A1C1C` | `#3A1C1C` / `#FF9389` |

Verifica el contraste en el fondo final, incluidas opacidad, materiales, imágenes y gradientes. La pareja opaca `onTertiary` sobre `tertiary` da aproximadamente **2.18:1 en claro y 2.96:1 en oscuro** al calcular la luminancia sRGB a partir del catálogo. Evita usarla para texto sobre ese relleno. La variante `.tertiary` de `DBButton` usa un botón `.plain` con un tinte terciario. La variante `.primary` usa `.glassProminent` con el tinte primario. `theme.primaryButton` expone colores, radio y altura mínima como alias del sistema, mientras que el botón actual tiene su propia geometría de cápsula y un mínimo de 50 pt. [DBButton.swift](../DBDesignSystem/Sources/DBDesignSystem/Components/Button/DBButton.swift) · [DBTheme.swift](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBTheme.swift)

## Tipografía, geometría y recursos

| Fundamento | Uso |
| --- | --- |
| [DBTypography](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBTypography.swift) | Aplica `.dbTypography(theme.typography.<estilo>)` para usar fuente, altura y tracking con Dynamic Type. `display`, `title` y `subtitle` usan Plus Jakarta Sans SemiBold. `body` usa Inter Regular, `label` usa Inter SemiBold y `data` usa JetBrains Mono Regular. |
| [DBSpacing](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBSpacing.swift) | Escala en puntos: 0 (`none`), 4, 5, 8, 10, 12, 16, 18, 19, 20, 22, 24, 27, 28, 30, 32, 44, 48, 64 y 72. Alias `small` 16, `medium` 24, `large` 32 y `extraLarge` 48. Ningún padding ni spacing se escribe como número. |
| [DBRadius](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBRadius.swift) | 4, 8, 10, 12, 14 y 24 pt, más `pill` de 100 pt. |
| [DBSize](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBSize.swift) | Tamaños de componentes, `hairline` de 1 pt y `minimumTouchTarget` de 44 pt. Las sombras viven en `DBShadow`. |
| [DBGradient](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBGradient.swift) | `brand`, `coverBase` y `coverGlow` encapsulan los gradientes de marca y portada. |

La escala de tipografía se expresa en puntos. Los valores siguientes son los de base y escalan con la categoría de Dynamic Type asignada en el código. [DBTypography.swift](../DBDesignSystem/Sources/DBDesignSystem/Foundations/DBTypography.swift)

| Estilo | Tamaño | Altura de línea | Tracking |
| --- | ---: | ---: | ---: |
| `display` | 69.12 | 68.43 | −3.8 |
| `title` | 26 | 31.2 | −0.91 |
| `subtitle` | 16 | 20 | 0 |
| `body` | 15 | 24.75 | 0 |
| `label` | 12 | 18 | 0 |
| `data` | 10 | 15 | 0 |

Los textos e imágenes de una feature pertenecen al bundle de `DBPresentation`. Los recursos propios de un componente compartido pertenecen al bundle de `DBDesignSystem`. Conserva la distinción al pasar claves de localización y nombres de assets al modelo. [Arquitectura](ARCHITECTURE.md)

## Estado actual y revisión de cambios

- `DBChatBubble`, `DBChatTypingIndicator`, `DBProgress`, `DBImageLoader`, `DBBackground`, `DBCardView` y `CodeVisualizer` aún tienen entradas sin un modelo de configuración dedicado. `DBChatBubbleAction` modela cada acción del chat. [Chat](../DBDesignSystem/Sources/DBDesignSystem/ComplexComponents/Chat) · [Progress](../DBDesignSystem/Sources/DBDesignSystem/Components/Progress) · [Background](../DBDesignSystem/Sources/DBDesignSystem/Components/Background) · [Card](../DBDesignSystem/Sources/DBDesignSystem/Components/Card) · [Code](../DBDesignSystem/Sources/DBDesignSystem/Components/Code)
- `DBBackground` usa `theme.colors.background` para la superficie y mantiene colores propios para las líneas decorativas. `DBProfileCard` usa capas oscuras detrás del texto sobre fotos. `SwiftSyntaxTheme` define su propia paleta de resaltado. El título de `DBHeaderView` usa el color del modelo cuando se especifica, con `theme.colors.accent` como valor por defecto. [DBBackground.swift](../DBDesignSystem/Sources/DBDesignSystem/Components/Background/DBBackground.swift) · [DBProfileCard.swift](../DBDesignSystem/Sources/DBDesignSystem/Components/Card/ProfileCard/DBProfileCard.swift) · [SwiftSyntaxTheme.swift](../DBDesignSystem/Sources/DBDesignSystem/Components/Code/SwiftSyntaxTheme.swift) · [DBHeaderView.swift](../DBDesignSystem/Sources/DBDesignSystem/ComplexComponents/Header/DBHeaderView.swift)
- Revisa el componente y su contexto en claro y oscuro, con texto grande y textos localizados. Comprueba los estados interactivos que apliquen, áreas táctiles, etiquetas de accesibilidad y Reduce Motion cuando haya animación. Si cambian los roles, revisa el catálogo, su mapeo y los valores esperados en las pruebas. [DBThemeTests.swift](../DBDesignSystem/Tests/DBDesignSystemTests/DBThemeTests.swift) · [DBTextTests.swift](../DBDesignSystem/Tests/DBDesignSystemTests/DBTextTests.swift)
