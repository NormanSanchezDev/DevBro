# Design System y DBText

## Anatomía de un componente

```text
Components/<Nombre>/
├── DB<Nombre>.swift
└── Model/
    ├── DB<Nombre>Model.swift
    └── variantes y estados
```

`DBText`, `DBButton`, `DBImage` y `DBHeaderView` son anteriores a esta regla y tienen el modelo junto a la vista. Los componentes nuevos usan `Model/`.

- La vista es `public struct`, guarda `private let model` y su entrada es `init(model:)`.
- Las acciones pueden ir en el modelo (`onTapClick`) o como argumento (`onAction`).
- El tema se lee con `@Environment(\.dbTheme)`.
- Cada declaración pública lleva documentación `///`.

## Tokens de layout

No se escriben números de layout en las vistas.

| Token | Para qué |
| --- | --- |
| `DBSpacing` | `padding` y `spacing` |
| `DBSize` | anchos, altos, `hairline` y objetivo táctil |
| `DBRadius` | radios de esquina |
| `DBShadow` | radio y desplazamiento de sombras |

Si falta un valor, se añade el token. Las coordenadas que colocan el arte dentro de una ilustración no son spacings: van en un tipo propio de la feature, como `ProgrammingExperienceArtwork`.

## DBText

Tres archivos en `Components/Text/`:

| Archivo | Papel |
| --- | --- |
| `DBTextModel` | Qué se muestra y cómo |
| `DBTextType` | Rol semántico del texto |
| `DBText` | Vista que resuelve tema, tipografía y HTML |

### Parámetros del modelo

| Parámetro | Valor por defecto | Efecto |
| --- | --- | --- |
| `text` | obligatorio | Clave localizable |
| `type` | `.body` | Estilo tipográfico |
| `isBold` | `false` | Negrita |
| `isMultiline` | `nil` | `nil` hereda el límite de líneas del contenedor |
| `isFromHtml` | `nil` | `nil` detecta `<a>`, `<b>` y `<strong>` |
| `customColor` | `nil` | Sin valor usa `theme.colors.primaryText` |
| `textAlignment` | `.leading` | Alineación |
| `bundle` | `nil` | Sin valor busca en el bundle del Design System |
| `onTapClick` | `nil` | Convierte todo el texto en botón |

### Tipos

| `DBTextType` | Estilo |
| --- | --- |
| `largeTitle` | `display` |
| `title` | `title` |
| `title2`, `title3`, `headline` | `subtitle` |
| `body`, `callout` | `body` |
| `footnote`, `caption` | `label` |
| `caption2` | `data` |

### Uso desde Presentation

```swift
DBText(model: .init("intro_practice_summary", isMultiline: true, bundle: .module))
```

Pasa siempre `bundle: .module` con las claves de Presentation. Sin él, se muestra la clave cruda.

Los datos dinámicos (nombres, correos, texto generado) no son claves de traducción. Ver el punto correspondiente en [[08 - Deuda técnica]].

## Cómo se documenta

`DBTextModel` y `DBPlaceholder` son el ejemplo a seguir: una frase que dice qué hace el tipo, un párrafo con lo que no se deduce de la firma (qué significa `nil`, qué gana cuando dos opciones chocan) y, en componentes, un bloque de ejemplo.

```swift
/// Configures text and an optional whole-label button action.
///
/// Pass `nil` for `isMultiline` to inherit the surrounding line limit,
/// or for `isFromHtml` to detect supported markup in localized strings.
/// An explicit action takes precedence over inline link activation.
```

## HTML en DBText

`DBInlineMarkup` interpreta el marcado con `Foundation`: `<a href>`, `<b>`, `<strong>`, `<br>` y referencias como `&amp;`. El resto de etiquetas se descarta y no se carga nada de la red.

## Sin UIKit

No se usa UIKit, ni en producción ni en pruebas.

| Necesidad | Solución en DevBro |
| --- | --- |
| Texto con enlaces y negritas | `AttributedString` con `DBInlineMarkup` |
| Copiar o compartir código | `ShareLink` en `CodeVisualizer`. SwiftUI no ofrece escribir en el portapapeles desde un botón |
| Inicio de sesión en el navegador | `@Environment(\.webAuthenticationSession)` |
| Imágenes en pruebas | `ImageRenderer.cgImage` e `ImageIO` |
| Comprobar fuentes en pruebas | `CoreText` |

`DBInput` usa los modificadores de SwiftUI `keyboardType` y `textContentType`, sin importar UIKit.

## Componentes de flujo

- `DBAnswerOptionCard`: tarjeta de respuesta con letra, texto y estado seleccionado. La usa `DBQuestionCard`.
- `DBPopup` con `showsMascot: true`: la mascota dice el título y el mensaje en un globo.
- `DBFlowPage`: fondo, encabezado, contenido con scroll y acciones fijas abajo.
- `DBActionBar`: márgenes y separación de los botones de una pantalla.
- `DBFlowFeedback`: solo el indicador de progreso. No pinta texto; los avisos y errores van en un popup.

## Componentes de formulario

- `DBInput`: con `DBInputModel.showing(error:)` marca el borde con `theme.colors.error` y escribe el mensaje debajo. Los campos de contraseña tienen un botón para mostrar el texto. `onEditingChange` avisa cuando gana o pierde el teclado.
- `DBRequirementList`: reglas que se marcan solas. Cada fila se anuncia como cumplida o pendiente.
- `DBGoogleButton`: sigue las [guías de marca de Google](https://developers.google.com/identity/branding-guidelines). Sus colores, márgenes, fuente (Google Sans Medium, licencia OFL en `Resources/Fonts`) y la «G» de `Media.xcassets/google_g` no salen de la paleta DevBro y no se modifican.
