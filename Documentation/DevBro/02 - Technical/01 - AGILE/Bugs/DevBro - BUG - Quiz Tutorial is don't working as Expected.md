---
title: "BUG: Quiz Tutorial is don't working as Expected"
description: Quiz tutorial seems like a Quiz View.
created_at: 2026-12-12
type:
  - Documentation
module: DBPresentation
status:
  - TODO
project:
  - DevBro
platform:
  - iOS
  - SwiftUI
tags:
  - bug
  - technical/agile/bug
  - technical/agile
  - technical
  - swiftui
  - swift
  - iOS
---
# BUG - Quiz Tutorial is don't working as Expected

Reestructuré la vista de `QuizTutorialView` y agregue `QuizTutorialViewModel`.

Siguiendo realmente, como debería haberse desarrollado. Ya que el modelo `DBPresentation` debería manejar así las vistas siguientes para el Boarding y la autenticación.

No debería tener su hijas o vistas Custom, que sean entrelazadas, haciendo una lógica y sobre ingeniería bastante compleja y difícil de seguir.

Las buenas prácticas de código es que sea simple y que el mismo código se explique por si sólo el código anterior no tenía ni Pies ni cabeza. Realmente estaba compartiéndome un Model estaba haciendo cosas que en realidad son difíciles de seguir si no existen la documentación correcta y dado que este proyecto es bastante grande no se va a desarrollar completamente documentación, por lo que se necesita seguir este patrón.

Para cada vista se debe hacer:

## Folders

El folder dentro de feature con el nombre del feature a desarrollar
```text
$PROJECT_PATH/Features/$FLOW_NAME/$FEATURE_NAME
```
en donde:
- `$PROJECT_PATH`: es `/Volumes/MacSSD/2027/DevBro/DBPresentation/Sources/DBPresentation`.
- `$FLOW_NAME`: se refiere al flujo en el que se está trabajando en este caso: `Onboarding`.
- `$FEATURE_NAME`: se refiere a la pantalla en la que se está desarrollando en este caso: `QuizTutorial` Y al final se le agrega la palabra vista en inglés.

Por lo tanto, los folders quedarían de la siguiente manera:

>[!example]

```bash
$PROJECT_PATH/Features/Onboarding/Tutorial/QuizTutorialView.swift
```

## Files
La estructura mínima de archivos debería ser la siguiente

```text
└── Tutorial                               # FEATURE
	├── Model                              # Modelos, tipos, helpers.
	│   ├── Question.swift
	│   ├── QuestionOption.swift 
	│   └── QuizTutorialUI.swift 
	├── QuizTutorialView.swift             # View 
	└── QuizTutorialViewModel.swift        # ViewModel
```

## ViewModel

El mismo del debe proveer la forma de la vista a través de el Estado de la UI, manejar la navegación a través de la inyección de `AppRouter` y aqui es donde se deben llamar los casos de uso o en otras palabras la conexión con `DBDomain`.

```swift
//
//  QuizTutorialViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import Observation
import DBDesignSystem
import SwiftUI

@MainActor
@Observable
public final class QuizTutorialViewModel {

    public private(set) var uiState: QuizTutorialUI = .init()

    let router: AppRouter

    public init(router: AppRouter) {
        self.router = router
    }

    public func finishTutorial() {
        router.push(.quiz)
    }
}
```

Entonces en la vista:
```swift
//
//  QuizTutorialView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import SwiftUI

public struct QuizTutorialView: View {

    @State var viewModel: QuizTutorialViewModel

    // MARK: - Initializer
    public init(viewModel: QuizTutorialViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    public var body: some View {
        DBBackground {
            ScrollView {
                content
            }
        }
        .safeAreaInset(edge: .bottom, content: {
            DBButton(
                model: .init(
                    title: viewModel.uiState.buttonTitle,
                    bundle: .module
                ),
                onAction: {
                    viewModel.finishTutorial()
                }
            )
            .padding(.horizontal, DBSpacing.medium)
        })
    }

    // MARK: - Content
    @ViewBuilder
    public var content: some View {
        let uiState = viewModel.uiState

        VStack(alignment: .leading) {
            DBText(model: viewModel.uiState.title)
                .padding(.top, DBSpacing.space4)

            DBText(model: viewModel.uiState.description)
                .padding(.top, DBSpacing.space8)

            DBQuestionCard(
                model: .init(
                    questionTitle: uiState.questionTitle,
                    questionDescription: uiState.questionDescription,
                    questionCode: uiState.questionCode,
                    disclaimer: uiState.disclaimer,
                    answers: uiState.answers
                )
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, DBSpacing.medium)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    QuizTutorialView(viewModel: QuizTutorialViewModel(router: AppRouter()))
}
#endif
```

De esta forma es más fácil de editar y escalar en el futuro sin tener que recorrer a tanto seguimiento de esto llama a esto. Esto llama a esto otro.
O se hizo algo recursivo para que se reutilizable y se puso un pagador para que se ponga una lista de no sé qué no algo más sencillo simple y que realmente sea útil y escalable

Al final de cada View debe haber un 

```swift
#if DEBUG
#Preview {
	...
}
#endif
```

Usa MARKS para delimitar estructuras importantes:

```swift
// MARK: - Content
```

Todos los archivos deben tener:

```swift
//
//  <FileName>.swift
//  <Module>
//
//  Created by Norman Sánchez on 12/12/26.
//
```
como primeras lineas de codigo
donde `FileName` es el nombre del archivo y `<Module>` es  en donde esta desarrollado.

Entonces tu tarea sera: Reestructurar y corregir "Authentication" y "Onboarding" para que sigan esta estructura.