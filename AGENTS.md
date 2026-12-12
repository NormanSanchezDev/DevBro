# AGENTS.md

DevBro es una app iOS para que las personas que desarrollan software aprendan y resuelvan dudas técnicas desde un mismo lugar. El workspace reúne una app SwiftUI y cinco paquetes Swift locales.

## Antes de trabajar

1. Ejecuta `rtk git status --short` y conserva los cambios que ya estén en el árbol de trabajo.
2. Aplica la skill instalada de graphify antes de explorar, explicar, revisar o modificar el código. Si existe `graphify-out/graph.json`, aplica su flujo de consulta al grafo existente, por ejemplo `rtk proxy graphify query "WelcomeViewModel AppRouter" --budget 1500`. Carga solo la sección de la skill que corresponda y abre los archivos que confirmen el hallazgo. En una revisión de solo lectura, conserva los resultados en el hilo.
3. Ejecuta todos los comandos de shell a través de RTK. Si RTK o graphify falla, identifica el bloqueo exacto y resuélvelo. Después de cambios de código, ejecuta `rtk proxy graphify update .`.
4. Para preguntas de librerías, frameworks, SDK, API, CLI o servicios, usa primero el CLI de Context7 según [TOOLS.md](.agents/TOOLS.md).

## Convenciones del proyecto

- Toma Welcome como referencia para pantallas nuevas en `DBPresentation/Features/<Feature>/`. Empieza con `Model/<Feature>UI.swift`, `<Feature>View.swift` y `<Feature>ViewModel.swift`. El modelo de pantalla compone modelos de componentes, la vista renderiza y delega eventos y el ViewModel coordina estado y acciones.
- Pasa el `AppRouter` de `RootView` al ViewModel que requiere navegación. Registra los destinos en `AppRoute` y en el mapeo de `RootView`.
- Declara los componentes de UI en `DBDesignSystem`. `DBPresentation` compone pantallas con esos componentes y recibe sus modelos desde el `uiState` del ViewModel. Cada componente tiene un archivo `DB<Nombre>.swift` para su vista y una carpeta `Model/` con su modelo tipado, variantes, estados y demás tipos propios. Usa el tema semántico y sus roles de color por apariencia.
- **JAMÁS usar UIKit**, ni en producción ni en pruebas. [Detalle](.agents/SWIFT.md#swiftui)
- Mantén las entidades, errores, casos de uso y contratos de repositorio en `DBDomain`. Coloca las implementaciones y fuentes de datos en `DBData`. `DBShared` no lleva entidades, texto ni UI.
- La documentación técnica vigente está en [Documentation/DevBro/02 - Technical](Documentation/DevBro/02%20-%20Technical). Actualízala cuando cambie una convención.
- Usa la fachada `BroIntelligenceCore` para integrar inteligencia. Conserva en `DBCore` el análisis, las rutas de inteligencia, la selección de capacidades y las sesiones.
- Aplica las Human Interface Guidelines de Apple en cambios de UI. Valida la interacción y accesibilidad en el contexto real de la pantalla. [Skill de diseño](.agents/skills/devbro-design-skill/SKILL.md)
- Los cambios de código Swift requieren pruebas unitarias con al menos **80 % de cobertura de líneas por cada target de producción modificado**. Usa Swift Testing para pruebas nuevas y verifica la cobertura con Xcode. [Criterio de cobertura](.agents/SWIFT.md#cobertura-unitaria-obligatoria)

## Flujo de desarrollo con Codex

Aplica este flujo al trabajo de desarrollo. La arquitectura de ejecución de la app se documenta en [CORE.md](.agents/CORE.md). Si la petición o la skill ya determina el flujo, empieza directamente.

| Modo | Cuándo | Ejecución |
| --- | --- | --- |
| FAST | Cambio local y reversible, pregunta concreta o documentación acotada. | Un responsable en el hilo principal. Búsqueda y validación enfocadas. |
| STANDARD | Revisión, mejora de componente, refactor moderado o feature pequeña. | Uno o dos roles, normalmente en secuencia. Un plan breve si hay dependencias. |
| DEEP | Feature nueva con incertidumbre, cambio entre módulos o evolución de arquitectura. | Plan por etapas. Investiga en paralelo solo con autorización y con encargos independientes. |

- El hilo principal asume `bro-orchestrator` cuando deba elegir el flujo, `bro-senior-developer` al implementar y `bro-delivery` al comprobar la entrega. Aplica `bro-business-analyst` cuando cambien reglas o flujos de producto. Reserva `bro-design-expert` y `bro-technical-expert` para las decisiones que requieren ese criterio.
- Solo el hilo principal delega, con un máximo de dos subagentes concurrentes y cuando el usuario o una instrucción aplicable pida delegación. Si el cliente carece de roles nativos, ejecuta los roles necesarios en secuencia y reporta lo que realmente se ejecutó. El hilo principal conserva las escrituras autorizadas.
- Una revisión es de solo lectura. Corrige únicamente cuando el usuario lo pida. La planificación mantiene intacto el código de la app y puede escribir el plan en el vault si la petición lo incluye. Solicita aprobación antes de editar código para un cambio ambiguo, destructivo o de alto impacto, o para implementar una feature que todavía está en planificación. Usa el plan y alcance ya aprobados al continuar.
- Comparte objetivo, archivos, evidencia, restricciones y validación pendiente en el hilo. Reutiliza las conclusiones. Haz una segunda revisión solo si hay un punto concreto sin resolver. Amplía equipo, búsqueda o pruebas cuando un hallazgo cambie el riesgo o alcance. Cierra cuando puedas sostener la conclusión y distingas las comprobaciones pendientes.

## Qué abrir según el cambio

| Trabajo | Guía | Skill |
| --- | --- | --- |
| Revisión de código, arquitectura o DesignSystem | Referencia del área afectada | [devbro-code-review](.agents/skills/devbro-code-review/SKILL.md) |
| Bug, solicitud de cambio o refactor acotado | [SWIFT.md](.agents/SWIFT.md) cuando cambie Swift | [devbro-scoped-change](.agents/skills/devbro-scoped-change/SKILL.md) |
| Plan de feature, historia de usuario o diseño técnico | [Vault de producto](Documentation/DevBro) | [devbro-feature-planning](.agents/skills/devbro-feature-planning/SKILL.md) |
| Implementación de una feature aprobada | Plan aprobado y guías de los módulos afectados | [devbro-implement-feature](.agents/skills/devbro-implement-feature/SKILL.md) |
| Estructura, dependencias, pantalla nueva o límites de capas | [ARCHITECTURE.md](.agents/ARCHITECTURE.md) | [devbro-architecture-skill](.agents/skills/devbro-architecture-skill/SKILL.md) |
| Rutas, pila, raíz, splash o composición de destinos | [NAVIGATION.md](.agents/NAVIGATION.md) | [devbro-navigation-skill](.agents/skills/devbro-navigation-skill/SKILL.md) |
| Componentes, modelos, color, tipografía o accesibilidad visual | [DESIGN.md](.agents/DESIGN.md) | [devbro-design-skill](.agents/skills/devbro-design-skill/SKILL.md) |
| BroIntelligence, perfiles, herramientas o sesiones | [CORE.md](.agents/CORE.md) | [devbro-core-skill](.agents/skills/devbro-core-skill/SKILL.md) |
| Implementación o revisión Swift/SwiftUI, SOLID, concurrencia y pruebas unitarias | [SWIFT.md](.agents/SWIFT.md) | [devbro-swift-engineering-skill](.agents/skills/devbro-swift-engineering-skill/SKILL.md) |
| Documentación de componentes o APIs y exportación DocC | [Autoría DocC](.agents/skills/devbro-swift-docc-skill/references/authoring.md) · [Exportación](.agents/skills/devbro-swift-docc-skill/references/export.md) | [devbro-swift-docc-skill](.agents/skills/devbro-swift-docc-skill/SKILL.md) |
| Graphify, RTK, Context7, schemes o validación | [TOOLS.md](.agents/TOOLS.md) | [devbro-tools-skill](.agents/skills/devbro-tools-skill/SKILL.md) |
