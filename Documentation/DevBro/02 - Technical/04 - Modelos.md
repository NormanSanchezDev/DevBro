# Modelos

Hay cuatro clases de modelo. No se mezclan.

| Modelo | Dónde vive | Para qué | Puede usar |
| --- | --- | --- | --- |
| Entidad de dominio | `DBDomain/<Área>/Entities` | Datos y reglas del negocio | `Foundation` |
| Modelo de pantalla | `DBPresentation/Features/<F>/Model` | Contenido que dibuja una pantalla | SwiftUI y modelos de componente |
| Modelo de componente | `DBDesignSystem/.../Model` | Configurar un componente | SwiftUI |
| DTO o tipo externo | `DBData` | Forma de los datos en el origen | SDK externos |

## Entidad de dominio

`struct` o `enum`, `Sendable`, con las reglas dentro. `QuizAssessment` valida que haya cinco preguntas y calcula el nivel:

```swift
public struct QuizAssessment: Codable, Sendable, Equatable {
    public let questions: [AssessmentQuestion]
    public private(set) var answers: [Int] = []
}
```

## Modelo de pantalla

`struct <Feature>UI` compone modelos de componente y fija el bundle:

```swift
struct OnboardingPageUI {
    let header: DBHeaderModel
    let button: DBButtonModel

    init(title: LocalizedStringKey, summary: LocalizedStringKey, action: LocalizedStringKey = "flow_continue") {
        header = .init(title: title, subtitle: summary, bundle: .module)
        button = .init(title: action, bundle: .module)
    }
}
```

El ViewModel lo expone como `uiState`. Puede ser una propiedad `private(set)` (Welcome) o calculada a partir del estado (Onboarding).

## Modelo de componente

`public struct DB<Nombre>Model` con propiedades `let`, valores por defecto e inicializador documentado. No conoce entidades de dominio. Cuando un componente necesita datos de la app, Presentation añade una extensión que traduce:

```swift
extension DBFlowFeedbackModel {
    init(message: FlowMessage?, busy: Bool) {
        self.init(message: message?.text, loadingTitle: "flow_loading", isBusy: busy, bundle: .module)
    }
}
```

## Estados y errores de presentación

`FlowMessage` traduce `AuthenticationError` y `AssessmentError` a una clave de texto. Si añades un caso, añade su clave al catálogo. La prueba `everyFlowMessageHasTextInThePresentationCatalog` falla si falta.

## DTO

Los tipos de Supabase o de Foundation Models no salen de `DBData`. El repositorio los convierte a entidades.
