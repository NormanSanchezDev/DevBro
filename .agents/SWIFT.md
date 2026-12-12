# Ingeniería Swift de DevBro

La app usa SwiftUI y los paquetes declaran Swift Tools 6.4, iOS 27 y `ApproachableConcurrency`. Verifica el manifiesto, el target y el SDK efectivo antes de cambiar una API, una configuración de concurrencia o un punto de entrada.

## SOLID y Clean Architecture en DevBro

| Principio | Decisión y comprobación |
| --- | --- |
| **S · Responsabilidad única** | La vista compone UI y delega eventos. El ViewModel coordina estado y acciones. Un caso de uso contiene una regla o flujo del negocio. Separa responsabilidades cuando tengan clientes o motivos de cambio distintos. |
| **O · Abierto/cerrado** | Usa el punto de extensión existente cuando haya variantes reales, como una estrategia de ejecución o una fuente de datos. Mantén los enums cerrados con `switch` exhaustivo si una variante nueva requiere decisiones del flujo. |
| **L · Sustitución de Liskov** | Una implementación concreta y su sustituto de prueba respetan el mismo contrato de entradas, salidas, errores y efectos observables. Si hay más de una implementación, verifica las expectativas comunes con casos equivalentes. |
| **I · Segregación de interfaces** | Define protocolos del tamaño que el consumidor necesita. Agrupa operaciones cuando compartan una responsabilidad. Expón un tipo concreto si un protocolo no añade un límite útil. |
| **D · Inversión de dependencias** | Los contratos de repositorio viven en `DBDomain`. `DBData` los implementa e integra los Data Sources. El punto de composición inyecta la implementación. Mantén los detalles de SwiftUI, almacenamiento, red y DTO fuera de los contratos de dominio. |

Usa [ARCHITECTURE.md](ARCHITECTURE.md) para decidir la ubicación. El flujo de datos previsto es `Vista → ViewModel → caso de uso → contrato de repositorio`. El adaptador de datos cumple el contrato y decide cómo usar su origen. Para inteligencia usa la fachada de `DBCore` y sus puntos de sustitución internos cuando pruebes el motor. [DBCore](CORE.md)

## Swift y concurrencia

- Prefiere `let`, `struct` para modelos con semántica de valor y enums con valores asociados para estados y errores con datos. Reserva clases para identidad, referencias compartidas u observación. Restringe visibilidad al mínimo necesario y usa nombres claros en el punto de llamada. [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/)
- Inyecta por inicializador protocolos pequeños, closures o tipos concretos según el consumidor. Monta los adaptadores productivos en el punto de composición. Para red, reloj, persistencia y servicios externos usa sustitutos deterministas y un estado independiente por prueba.
- Aísla el estado de UI en `@MainActor` donde el contrato lo requiera. Comprueba los ajustes de cada target. Usa actores cuando exista estado mutable compartido que deba protegerse y valores `Sendable` al cruzar límites de aislamiento. Evita ocultar problemas de aislamiento con `@unchecked Sendable` o con saltos innecesarios a tareas separadas.
- Usa `async/await`, `async let` o grupos de tareas según el trabajo. Vincula tareas de pantalla al ciclo de vida apropiado y respeta la cancelación. Antes de publicar un resultado después de `await`, comprueba si el estado cambió o una petición más nueva lo reemplazó. Mantén la E/S bloqueante y el cómputo costoso fuera del aislamiento de UI según el contrato y el SDK.
- Propaga o traduce los errores en el límite que pueda darles contexto. Usa `throws` o errores tipados cuando aporte claridad al contrato. Maneja de forma explícita las condiciones recuperables y conserva cancelación, errores de dependencia y diagnósticos relevantes.

## SwiftUI

- **JAMÁS usar UIKit**, ni en producción ni en pruebas. Sin `import UIKit`, tipos `UI*`, representables ni `UIHostingController`. Si SwiftUI no lo permite, cambia el diseño o pregunta.

- Usa `@State` para el estado privado que la vista posee, `@Binding` para editar estado que posee su padre, `@Bindable` para obtener bindings de un modelo observable y el entorno para dependencias ambientales compartidas. Conserva `@Observable` en ViewModels como Welcome y evita duplicar estado derivado que pueda quedar desactualizado.
- Compón vistas por responsabilidad. El `body` describe layout y bindings, y los eventos llaman métodos con nombre. No hagas E/S en `body` ni en el inicializador de la vista. Mueve transformaciones costosas fuera de renderizados repetidos y mide las rutas con problemas de rendimiento antes de especializarlas.
- Usa identidad estable en listas, contenedores lazy cuando el tamaño de la colección lo justifique y APIs del SDK apropiadas para el comportamiento. Preserva la navegación tipada por `AppRoute` y la composición central en `RootView`. Comprueba el estado inicial, el regreso y el efecto de cancelar un flujo. [Navegación](NAVIGATION.md)
- Mantén previews representativas de estados relevantes y usa componentes del sistema con sus modelos. Aplica las HIG a cambios de layout, accesibilidad, interacción o apariencia. [Diseño de DevBro](DESIGN.md)

## Swift Testing

- Usa `import Testing` y `@Test` en pruebas unitarias nuevas. Agrupa con `@Suite` cuando el conjunto comparta contexto. Usa `#expect` para resultados y `try #require` para prerrequisitos o valores sin los que la prueba no puede continuar. Usa `#expect(throws:)` para el error esperado. [Expectativas y confirmaciones](https://developer.apple.com/documentation/testing/expectations)
- Usa `@Test(arguments:)` para datos de entrada que comparten el mismo contrato, como valores límite, variantes y tablas de mapeo. Prefiere casos con significado observable y nombres que indiquen la condición y el resultado. [Pruebas parametrizadas](https://developer.apple.com/documentation/testing/parameterizedtesting)
- Escribe pruebas asíncronas con `async` y `await`. Usa `confirmation` para eventos sin resultado directamente retornado y espera dentro de su closure el trabajo que emite el evento. La cantidad esperada se verifica al terminar la closure. Usa fakes, relojes controlados o sincronización explícita para coordinar las pruebas. [Pruebas asíncronas](https://developer.apple.com/documentation/testing/testing-asynchronous-code)
- Aísla fixtures por prueba para que puedan correr en paralelo. Si un recurso realmente no puede compartirse, acota `.serialized` al grupo que lo usa y controla cualquier uso del mismo recurso fuera de ese grupo. Usa XCTest/XCUIAutomation para los recorridos de interfaz existentes. [Ejecución en paralelo](https://developer.apple.com/documentation/testing/parallelization) · [Migración desde XCTest](https://developer.apple.com/documentation/testing/migratingfromxctest)
- Prueba contratos públicos o internos que produzcan cambios de estado, resultados, errores y efectos observables. Incluye éxito, datos inválidos, casos límite, errores de colaboradores y, cuando aplique, reintentos, cancelación y solicitudes solapadas. Usa los casos de DevBro como referencia. [BroOrchestratorTests.swift](../DBCore/Tests/DBCoreTests/BroOrchestratorTests.swift) · [DBThemeTests.swift](../DBDesignSystem/Tests/DBDesignSystemTests/DBThemeTests.swift)

## Cobertura unitaria obligatoria

**Cada target de producción modificado debe alcanzar al menos 80 % de cobertura de líneas con pruebas unitarias.** Mide las líneas ejecutadas sobre las líneas ejecutables del target con un conjunto unitario en verde. Aplica el mínimo a cada target. Usa el límite por archivo o función para diagnosticar huecos y verifica las ramas de riesgo con aserciones específicas, aunque el target supere el mínimo.

1. Elige el scheme y ejecuta sus pruebas unitarias con cobertura habilitada. Para un resultado comparable, deja las pruebas de interfaz e integración real fuera de la ejecución que mide este requisito. Ejecútalas como verificación adicional cuando corresponda.
2. Abre el reporte `xccov`, localiza el target de producción y toma sus datos de líneas ejecutadas y ejecutables. La métrica del target de pruebas no interviene. Si hay varios targets de producción modificados, mide cada uno.
3. Si un target queda por debajo del mínimo, usa el desglose por archivo para agregar pruebas significativas y repite la medición. Un reporte ausente, una suite fallida o un target no instrumentado dejan el requisito pendiente.
4. Registra target, porcentaje, líneas ejecutadas y ejecutables, scheme, destino y ruta del `.xcresult`. Explica los escenarios pendientes con el bloqueo concreto, si lo hay.

Ejemplo comprobado para DBCore desde la raíz. Cambia el UDID por uno disponible en tu entorno. La selección conserva sus pruebas unitarias y deja fuera la suite que invoca el modelo real.

```sh
devbro_coverage_dir=$(rtk proxy mktemp -d -t devbro-coverage)
rtk proxy xcodebuild test -workspace DevBro.xcworkspace -scheme DBCore \
  -destination 'platform=iOS Simulator,id=<UDID>' \
  -only-testing:DBCoreTests \
  -skip-testing:DBCoreTests/FoundationModelsIntegrationTests \
  -enableCodeCoverage YES -resultBundlePath "$devbro_coverage_dir/DBCore.xcresult"
rtk proxy xcrun xccov view --report --only-targets "$devbro_coverage_dir/DBCore.xcresult"
rtk proxy xcrun xccov view --report --files-for-target DBCore "$devbro_coverage_dir/DBCore.xcresult"
```

Para `DBDesignSystem`, usa el scheme desde el directorio del paquete y agrega las opciones de cobertura. Para otros targets, confirma el scheme, la acción de pruebas y el destino según [TOOLS.md](TOOLS.md#xcode-sdk-y-validación). [Cobertura de código en Xcode](https://developer.apple.com/documentation/xcode/determining-how-much-code-your-tests-cover)

## Referencias de la síntesis

El flujo combina revisión de SwiftUI y gestión de estado de Paul Hudson con los patrones Swift de ECC, sus recomendaciones de concurrencia e inyección y la documentación vigente de Apple para pruebas. [swiftui-pro](https://github.com/twostraws/SwiftUI-Agent-Skill) · [ECC Swift Patterns](https://github.com/affaan-m/ecc/blob/main/rules/swift/patterns.md) · [ECC SwiftUI Patterns](https://github.com/affaan-m/ecc/tree/main/skills/swiftui-patterns) · [ECC Swift Protocol DI Testing](https://github.com/affaan-m/ecc/tree/main/skills/swift-protocol-di-testing) · [Swift Testing](https://developer.apple.com/documentation/testing)
