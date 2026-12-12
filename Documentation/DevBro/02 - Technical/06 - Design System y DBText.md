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
DBText(model: .init("intro_progress_example", isMultiline: true, bundle: .module))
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

## Componentes de flujo

- `DBFlowPage`: fondo, encabezado y contenido con scroll.
- `DBFlowFeedback`: progreso y mensaje. Recibe claves y bundle, no errores de la app.
