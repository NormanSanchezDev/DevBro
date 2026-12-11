# Creating a button

Supply a localized label and select a button variant that fits the action's prominence.

## Overview

Use ``DBButton`` for an action in a DevBro interface. The ``DBButtonModel`` supplies the title, variant, optional SF Symbol and optional localization bundle. Pass the action to the view separately so the feature decides what happens when someone activates the button.

```swift
import DBDesignSystem
import SwiftUI

struct ContinueAction: View {
    let onContinue: () -> Void

    var body: some View {
        DBButton(
            model: .init(title: "Continue", type: .primary),
            onAction: onContinue
        )
    }
}
```

Use the primary variant for a prominent action and the secondary or tertiary variant for supporting actions. Use the disabled variant when activation is unavailable. When the localized title belongs to a feature package, pass that package's bundle to the model. The title remains visible when you add a symbol.

## See Also

- ``DBButtonType``
- ``DBTheme``
