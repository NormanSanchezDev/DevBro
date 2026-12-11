# DBCore y BroIntelligence

`DBCore` contiene el motor local de inteligencia de DevBro. Su API convierte una petición de texto en una respuesta de Foundation Models y mantiene dentro del paquete el análisis, la selección de especialistas y el ciclo de vida de las sesiones. El módulo vive en `DBCore/Sources/DBCore/BroIntelligence/`. [BroIntelligenceCore.swift](../DBCore/Sources/DBCore/BroIntelligence/BroIntelligenceCore.swift)

## Piezas y ubicación

| Pieza | Responsabilidad |
| --- | --- |
| [BroIntelligenceCore](../DBCore/Sources/DBCore/BroIntelligence/BroIntelligenceCore.swift) | Fachada pública `Sendable`. Expone `generate(String)`, `generate(IntelligenceRequest)` y un inicializador con perfil dinámico fijo. |
| [IntelligenceRequest](../DBCore/Sources/DBCore/BroIntelligence/IntelligenceRequest.swift) | Texto original y ruta opcional. La ruta explícita contiene especialista, acción, lenguaje opcional y capacidades requeridas. |
| [BroOrchestrator](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/BroOrchestrator.swift) | Valida entrada y cancelación, decide si analizar, valida la clasificación, pide la configuración al catálogo y coordina la generación. |
| [IntelligenceCatalog](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/IntelligenceCatalog.swift) | Registro de perfiles y compatibilidad de capacidades y herramientas. La descripción que recibe el analizador y la resolución de rutas salen del mismo catálogo. |
| [IntelligenceModelExecution](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/IntelligenceModelExecution.swift) | Contrato interno para comprobar disponibilidad, analizar y generar. Permite sustituir el modelo en pruebas. |
| [FoundationModelsExecution](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/FoundationModelsExecution.swift) | Adaptador a Foundation Models. Traduce la disponibilidad del dispositivo y construye las sesiones y perfiles de ejecución. |
| [FixedProfileSession](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/FixedProfileSession.swift) | Actor que posee una sesión persistente y rechaza solicitudes de texto solapadas mientras la sesión responde. |
| [Profiles](../DBCore/Sources/DBCore/BroIntelligence/Profiles) | Analizador, perfil de desarrollador, perfil de diseño, tipos de especialidad, lenguajes y acciones. También contiene el perfil de entrevistador y su estructura de quiz. |
| [Tools y Mode](../DBCore/Sources/DBCore/BroIntelligence/Tools) | Implementaciones preliminares `CoderTool` y `DesignTool`. El enum `ModelProcessingMode` queda en [Mode](../DBCore/Sources/DBCore/BroIntelligence/Mode). |

## Tres caminos de ejecución

| Entrada | Recorrido | Historial |
| --- | --- | --- |
| `BroIntelligenceCore().generate(texto)` o request con `route: nil` | Valida el texto y la disponibilidad, ejecuta `AnalyzerProfile`, resuelve `RequestAnalysis` y crea la sesión del especialista. | Sesiones locales a la petición. |
| `generate(request)` con `IntelligenceRequest.Route` | Valida el texto, resuelve la ruta directamente en catálogo, comprueba disponibilidad y genera. | Una sesión de especialista por petición. |
| `BroIntelligenceCore(profile: …).generate(texto)` | Envía el texto a `FixedProfileSession` y conserva la conversación. Las peticiones tipadas de esa instancia siguen el orquestador. | Sesión persistente para el overload `String`. El actor devuelve `.concurrentRequests` ante solapamiento. |

En el camino inferido el analizador genera un `RequestAnalysis` estructurado con `@Generable`. Puede declarar `.ready`, `.needsInformation` o `.unsupported`. El orquestador exige una tarea normalizada y los campos apropiados al dominio para `.ready`, o una razón para las otras disposiciones. La sesión del especialista recibe la tarea normalizada y el texto original para conservar código y restricciones. El perfil final compone identidad, instrucciones de acción, lenguaje cuando aplica y herramientas seleccionadas. [AnalyzerProfile.swift](../DBCore/Sources/DBCore/BroIntelligence/Profiles/AnalyzerProfile.swift) · [RequestAnalysis.swift](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/RequestAnalysis.swift)

## Capacidades y alcance actual

- El catálogo estándar registra al diseñador y a los desarrolladores iOS, Android, backend, frontend, AI y data science. En su estado actual admite generación y revisión de código a partir de texto y razonamiento sobre diseño. [IntelligenceCatalog.swift](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/IntelligenceCatalog.swift) · [DeveloperExpert.swift](../DBCore/Sources/DBCore/BroIntelligence/Profiles/Developer/DeveloperExpert.swift)
- Para una capacidad que necesita herramienta, el catálogo busca una asociación por capacidad, especialista y acción. Debe existir una herramienta registrada con ese nombre. El catálogo deduplica las herramientas al construir la sesión. El registro, la selección, la invocación y la respuesta de la herramienta son eventos distintos. El adaptador registra nombres e IDs de llamada y el modelo decide si usa una herramienta disponible. [IntelligenceCatalog.swift](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/IntelligenceCatalog.swift) · [FoundationModelsExecution.swift](../DBCore/Sources/DBCore/BroIntelligence/Orchestration/FoundationModelsExecution.swift)
- El catálogo estándar tiene vacíos `registeredTools` y `toolBindings`. `CoderTool` y `DesignTool` devuelven instrucciones y ejemplos de formato. El soporte activo es textual. La validación independiente de código y la recuperación externa requieren una implementación y una asociación compatibles. El catálogo actual descarta `.imageAnalysis` y `.other`. `InterviewerProfile`, `QuizQuestion` y los casos de `ModelProcessingMode` quedan fuera de las rutas estándar. [Tools](../DBCore/Sources/DBCore/BroIntelligence/Tools) · [IntelligenceCapability.swift](../DBCore/Sources/DBCore/BroIntelligence/IntelligenceCapability.swift)
- La UI actual aún carece de una pantalla que consuma la fachada. Para integrar una feature, inyecta la dependencia desde su composición y traduce resultados o errores a estado de presentación en su ViewModel. `IntelligenceRequest.Route` selecciona la ejecución del motor. [Arquitectura](ARCHITECTURE.md) · [Navegación](NAVIGATION.md)

## Cambios y verificación

- Usa una ruta explícita cuando la feature ya determina el especialista y la acción. Usa una ruta inferida para consultas libres. Reserva el perfil fijo para cuando la feature necesite continuidad de conversación.
- Al agregar un especialista, acción o capacidad, comprueba que el esquema estructurado, el catálogo que ve el analizador y la resolución acepten el mismo contrato. Registra herramientas por su capacidad efectiva. Conserva el comportamiento de cancelación y las garantías de historial de cada overload.
- Distingue `IntelligenceError`, los errores propios de Foundation Models y `CancellationError` al integrar la operación. Entre los errores tipados están entrada vacía, disponibilidad, falta de información, clasificación inválida y capacidad sin soporte. [IntelligenceError.swift](../DBCore/Sources/DBCore/BroIntelligence/IntelligenceError.swift)
- `BroOrchestratorTests` usa un sustituto de `IntelligenceModelExecution` para cubrir clasificación, configuración, errores y concurrencia. `FoundationModelsIntegrationTests` prueba generación, uso de una herramienta real de prueba y continuidad. La suite de integración es serial y se habilita cuando está disponible `SystemLanguageModel.default`. [BroOrchestratorTests.swift](../DBCore/Tests/DBCoreTests/BroOrchestratorTests.swift) · [FoundationModelsIntegrationTests.swift](../DBCore/Tests/DBCoreTests/FoundationModelsIntegrationTests.swift)
- En el simulador iOS 27.2 se ejecutó la suite real, pero `structuredAnalysisAndEndToEndGeneration` recibió `operationNotAllowed::Simulator is not supported`. El chequeo de disponibilidad permitió iniciar la suite. Para verificar el análisis de punta a punta, usa un destino que admita la inferencia real. [Comandos de validación](TOOLS.md)
