# Arquitectura de DevBro

DevBro implementa MVVM en la presentación y organiza el código en módulos con límites de Clean Architecture. Repository Pattern y Data Sources son el diseño previsto para features con acceso a datos. La app actual arranca desde `DBPresentation`, muestra Welcome y dispone de un motor de inteligencia independiente en `DBCore`.

## Mapa del repositorio

```text
DevBro.xcworkspace/
DevBro/
├── DevBro/                    # @main y Assets.xcassets de la app
├── DevBro.xcodeproj/          # Proyecto y scheme compartido DevBro
├── DevBroTests/
└── DevBroUITests/
DBCore/
├── Sources/DBCore/BroIntelligence/
│   ├── Mode/
│   ├── Orchestration/
│   ├── Profiles/
│   └── Tools/
└── Tests/DBCoreTests/
DBData/
├── Sources/DBData/
└── Tests/DBDataTests/
DBDomain/
├── Sources/DBDomain/
└── Tests/DBDomainTests/
DBDesignSystem/
├── Sources/DBDesignSystem/
│   ├── Components/
│   ├── ComplexComponents/
│   ├── Foundations/
│   └── Resources/
└── Tests/DBDesignSystemTests/
DBPresentation/
├── Sources/DBPresentation/
│   ├── DI/
│   ├── Extension/
│   ├── Features/
│   │   ├── Splash/
│   │   └── Welcome/
│   ├── Navigation/
│   ├── Resources/
│   └── Root/
└── Tests/DBPresentationTests/
Dumentation/DevBro/            # Vault de Obsidian y notas de producto
graphify-out/                  # Grafo y artefactos locales ignorados por Git
.agents/                       # Guías técnicas y skills del repositorio
README.md
```

Cada paquete tiene su propio `Package.swift`, un target de biblioteca y un target de pruebas. Los manifiestos usan Swift Tools 6.4, iOS 27 y `ApproachableConcurrency`. Abre el workspace para trabajar con la app y los paquetes juntos. La carpeta del vault se llama literalmente `Dumentation`. [Workspace](../DevBro.xcworkspace/contents.xcworkspacedata) · [Proyecto de la app](../DevBro/DevBro.xcodeproj/project.xcproj)

## Dependencias y responsabilidades

| Módulo | Responsabilidad | Dependencias locales declaradas |
| --- | --- | --- |
| [DevBro](../DevBro/DevBro/DevBroApp.swift) | Punto de entrada. Prepara `AppDependencies` y monta `RootView`. | `DBPresentation` |
| [DBPresentation](../DBPresentation/Package.swift) | Pantallas, estado observable, composición de destinos, dependencias de UI y recursos de features. | `DBDesignSystem`, `DBCore` |
| [DBDesignSystem](../DBDesignSystem/Package.swift) | Tokens, tema, componentes reutilizables y recursos propios. | Ninguna |
| [DBCore](../DBCore/Package.swift) | Fachada de inteligencia, perfiles, rutas de ejecución, catálogo y sesiones con Foundation Models. | Ninguna |
| [DBDomain](../DBDomain/Package.swift) | Lugar previsto para entidades, casos de uso y contratos de repositorio. Actualmente contiene un `hello()` de plantilla. | Ninguna |
| [DBData](../DBData/Package.swift) | Lugar previsto para repositorios concretos, fuentes de datos y mapeo. Actualmente contiene un `hello()` de plantilla. | `DBDomain`, con ruta declarada como `DBDomain` |

El workspace resuelve `DBData` y `DBDomain` como paquetes hermanos. En cambio, al abrir `DBData` de forma aislada, Xcode busca `DBData/DBDomain` por la ruta literal `DBDomain` y falla al resolverla. Revisa los dos puntos de entrada cuando toques ese manifiesto. El manifiesto de `DBPresentation` declara `DBCore`, pero las pantallas actuales todavía no llaman a `BroIntelligenceCore`. [Manifiesto de DBData](../DBData/Package.swift) · [Fuentes de DBData](../DBData/Sources/DBData/DBData.swift) · [Fuentes de DBDomain](../DBDomain/Sources/DBDomain/DBDomain.swift)

## Welcome como referencia de MVVM

```text
DBPresentation/Sources/DBPresentation/Features/Welcome/
├── Model/
│   └── WelcomeUI.swift
├── WelcomeView.swift
└── WelcomeViewModel.swift
```

| Archivo | Responsabilidad que hay que conservar |
| --- | --- |
| [WelcomeUI.swift](../DBPresentation/Sources/DBPresentation/Features/Welcome/Model/WelcomeUI.swift) | Describe lo que dibuja la pantalla. Crea `DBHeaderModel`, `DBImageModel` y `DBButtonModel` con sus claves, recursos y el bundle de Presentation. |
| [WelcomeView.swift](../DBPresentation/Sources/DBPresentation/Features/Welcome/WelcomeView.swift) | Recibe el ViewModel por inicializador, lo conserva con `@State` y compone `DBBackground`, `DBImage`, `DBHeaderView` y `DBButton`. El layout y la interacción visual pertenecen aquí. |
| [WelcomeViewModel.swift](../DBPresentation/Sources/DBPresentation/Features/Welcome/WelcomeViewModel.swift) | Clase `@MainActor` y `@Observable`. Expone `public private(set) var uiState` y recibe `AppRouter` por inicializador. Es el lugar donde coordinar eventos, estado y dependencias de la pantalla. |

Para una pantalla nueva crea los tres archivos. Agrupa en `Model/` los `struct`, `enum` y demás tipos que describen estado o contenido de esa pantalla. Los modelos reutilizables de botones, tarjetas o encabezados viven junto a sus componentes en `DBDesignSystem`. Reserva `@State` local para estado visual cuya vida corresponde a la vista. El ViewModel interpreta los eventos y coordina casos de uso o servicios cuando la pantalla los requiere.

Al conectar una acción, pasa el método del ViewModel como callback del componente. La vista y su modelo aportan contenido, disposición y configuración. El ViewModel recibe las dependencias desde el punto que crea la pantalla. Las reglas de negocio reutilizables pasan a dominio cuando existe un caso de uso que las necesita. [Navegación](NAVIGATION.md) · [Diseño](DESIGN.md)

### Recursos de una feature

Pon el texto de la pantalla en `DBPresentation/Resources/Localizable.xcstrings` y sus imágenes en `DBPresentation/Resources/Media.xcassets`. Pasa `bundle: .module` desde el paquete dueño del recurso, tal como hace `WelcomeUI`. El sistema de diseño tiene su propio catálogo y resuelve sus recursos en su propio bundle. `DevBroApp` obtiene el ícono del splash del bundle de la app. [Catálogo de Presentation](../DBPresentation/Sources/DBPresentation/Resources/Localizable.xcstrings) · [Catálogo de DesignSystem](../DBDesignSystem/Sources/DBDesignSystem/Resources/Localizable.xcstrings)

## Cuando una feature necesite datos

El recorrido previsto es `View → ViewModel → caso de uso → contrato de repositorio`. La implementación de `DBData` cumple ese contrato, decide qué Data Source consultar y traduce sus representaciones a entidades de dominio. Una fuente de datos encapsula el detalle del origen, como almacenamiento local o un servicio remoto.

- Define en `DBDomain` las entidades, los contratos y los casos de uso que requiera la feature. Mantén sus firmas libres de SwiftUI, modelos de componentes y DTO de infraestructura.
- Implementa el repositorio, los Data Sources y el mapeo en `DBData`. El repositorio adapta datos a dominio y coordina el acceso a sus orígenes.
- Inyecta la implementación desde la composición y entrega al ViewModel el caso de uso o contrato que consume. `AppDependencies` hoy contiene el ícono y la duración del splash, así que cualquier dependencia nueva se cablea como parte de la feature que la usa.
- Integra inteligencia por la fachada de `DBCore`. Las rutas de navegación y la presentación de estados o errores siguen siendo responsabilidad de Presentation. [DBCore](CORE.md)
