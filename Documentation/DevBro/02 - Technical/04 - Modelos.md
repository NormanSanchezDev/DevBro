# Modelos

Hay cuatro clases de modelo. No se mezclan.

| Modelo | Dónde vive | Para qué | Puede usar |
| --- | --- | --- | --- |
| Entidad de dominio | `DBDomain/<Área>/Entities` | Datos y reglas del negocio | `Foundation` |
| Modelo de pantalla | `DBPresentation/Features/<F>/Model` | Contenido que dibuja una pantalla | SwiftUI y modelos de componente |
| Modelo de componente | `DBDesignSystem/.../Model` | Configurar un componente | SwiftUI |
| DTO o tipo externo | `DBData` | Forma de los datos en el origen | SDK externos |

## Entidad de dominio

`struct` o `enum`, `Sendable`, con las reglas dentro. `AssessmentSession` guarda las respuestas y sabe si la evaluación terminó:

```swift
public struct AssessmentSession: Codable, Sendable, Equatable {
    public let id: UUID
    public let bankVersion: String
    public let seed: UInt64
    public private(set) var answers: [AssessmentAnswer]
}
```

## Modelo de pantalla

`struct <Pantalla>UI` compone modelos de componente y fija el bundle:

```swift
struct TouchPointRegistrationUI {
    let header = DBHeaderModel(title: "registration_title", subtitle: "registration_summary", bundle: .module)
    let button = DBButtonModel(title: "auth_sign_up", bundle: .module)
}
```

El ViewModel lo expone como `uiState`. Puede ser una propiedad `private(set)` (Welcome) o calculada a partir del estado (Quiz).

## Modelo de componente

`public struct DB<Nombre>Model` con propiedades `let`, valores por defecto e inicializador documentado. No conoce entidades de dominio. Cuando un componente necesita datos de la app, Presentation añade una extensión que traduce:

```swift
extension DBFlowFeedbackModel {
    init(busy: Bool) {
        self.init(loadingTitle: "flow_loading", isBusy: busy, bundle: .module)
    }
}
```

## Estados y errores de presentación

`FlowMessage` traduce `AuthenticationError` y los fallos del flujo a un título y un texto. Si añades un caso, añade sus claves al catálogo. La prueba `everyFlowMessageHasATitleAndTextInThePresentationCatalog` falla si faltan.

Para mostrarlo, el ViewModel llama `session.report(_:)`. `AppSessionViewModel.notice` guarda el aviso y `RootView` lo presenta con `DBPopupModel(notice:)`. Las pantallas no tienen propiedades de mensaje propias.

## DTO

Los tipos de Supabase o de Foundation Models no salen de `DBData`. El repositorio los convierte a entidades.
