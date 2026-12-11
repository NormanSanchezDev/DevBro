# ``DBDesignSystem``

Compose DevBro interfaces from themed SwiftUI components and their configuration models.

## Overview

Use the model that belongs to a component to supply its content and configuration. For example, initialize a ``DBButtonModel`` with a title and a variant, then pass the model and an action to ``DBButton``. A feature can supply its own resource bundle when the text or image belongs to that feature.

Use ``DBTheme`` to resolve semantic colors and typography for the current appearance. Read the theme from SwiftUI’s environment so a component also respects a parent view’s override.

## Topics

### Building an interface

- <doc:CreatingAButton>
- ``DBButton``
- ``DBButtonModel``
- ``DBButtonType``
- ``DBText``
- ``DBTextModel``
- ``DBImage``
- ``DBImageModel``
- ``DBCard``
- ``DBCardModel``

### Applying the theme

- ``DBTheme``
- ``DBColor``
- ``DBTypography``
- ``DBSpacing``
- ``DBRadius``
- ``DBSize``
- ``DBGradient``
