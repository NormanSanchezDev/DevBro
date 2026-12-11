# AGENTS.md

DevBro es una app iOS para que las personas que desarrollan software aprendan y resuelvan dudas técnicas desde un mismo lugar. El workspace reúne una app SwiftUI y cinco paquetes Swift locales.

## Antes de trabajar

1. Ejecuta `rtk git status --short` y conserva los cambios que ya estén en el árbol de trabajo.
2. Aplica la skill instalada de graphify antes de explorar, explicar, revisar o modificar el código. Si existe `graphify-out/graph.json`, empieza con una consulta como `rtk proxy graphify query "WelcomeViewModel AppRouter" --budget 1500`. Abre después los archivos relevantes para confirmar sus contratos.
3. Ejecuta todos los comandos de shell a través de RTK. Si RTK o graphify falla, identifica el bloqueo exacto y resuélvelo. Después de cambios de código, ejecuta `rtk proxy graphify update .`.
4. Para preguntas de librerías, frameworks, SDK, API, CLI o servicios, usa primero el CLI de Context7 según [TOOLS.md](.agents/TOOLS.md).

## Convenciones del proyecto

- Toma Welcome como referencia para pantallas nuevas en `DBPresentation/Features/<Feature>/`. Empieza con `Model/<Feature>UI.swift`, `<Feature>View.swift` y `<Feature>ViewModel.swift`. El modelo de pantalla compone modelos de componentes, la vista renderiza y delega eventos y el ViewModel coordina estado y acciones.
- Pasa el `AppRouter` de `RootView` al ViewModel que requiere navegación. Registra los destinos en `AppRoute` y en el mapeo de `RootView`.
- Todo componente reutilizable de `DBDesignSystem` se construye a partir de su propio modelo tipado, incluidas las variantes y configuraciones aplicables. Usa el tema semántico y sus roles de color por apariencia.
- Mantén las entidades, casos de uso y contratos de repositorio en `DBDomain` cuando una feature los necesite. Coloca las implementaciones y fuentes de datos en `DBData`. Hoy ambos paquetes son esqueletos y Welcome funciona con modelos de presentación.
- Usa la fachada `BroIntelligenceCore` para integrar inteligencia. Conserva en `DBCore` el análisis, las rutas de inteligencia, la selección de capacidades y las sesiones.
- Aplica las Human Interface Guidelines de Apple en cambios de UI. Valida la interacción y accesibilidad en el contexto real de la pantalla. [Skill de diseño](.agents/skills/devbro-design-skill/SKILL.md)
- Los cambios de código Swift requieren pruebas unitarias con al menos **80 % de cobertura de líneas por cada target de producción modificado**. Usa Swift Testing para pruebas nuevas y verifica la cobertura con Xcode. [Criterio de cobertura](.agents/SWIFT.md#cobertura-unitaria-obligatoria)

## Qué abrir según el cambio

| Trabajo | Guía | Skill |
| --- | --- | --- |
| Estructura, dependencias, pantalla nueva o límites de capas | [ARCHITECTURE.md](.agents/ARCHITECTURE.md) | [devbro-architecture-skill](.agents/skills/devbro-architecture-skill/SKILL.md) |
| Rutas, pila, raíz, splash o composición de destinos | [NAVIGATION.md](.agents/NAVIGATION.md) | [devbro-navigation-skill](.agents/skills/devbro-navigation-skill/SKILL.md) |
| Componentes, modelos, color, tipografía o accesibilidad visual | [DESIGN.md](.agents/DESIGN.md) | [devbro-design-skill](.agents/skills/devbro-design-skill/SKILL.md) |
| BroIntelligence, perfiles, herramientas o sesiones | [CORE.md](.agents/CORE.md) | [devbro-core-skill](.agents/skills/devbro-core-skill/SKILL.md) |
| Implementación o revisión Swift/SwiftUI, SOLID, concurrencia y pruebas unitarias | [SWIFT.md](.agents/SWIFT.md) | [devbro-swift-engineering-skill](.agents/skills/devbro-swift-engineering-skill/SKILL.md) |
| Documentación de componentes o APIs y exportación DocC | [Autoría DocC](.agents/skills/devbro-swift-docc-skill/references/authoring.md) · [Exportación](.agents/skills/devbro-swift-docc-skill/references/export.md) | [devbro-swift-docc-skill](.agents/skills/devbro-swift-docc-skill/SKILL.md) |
| Graphify, RTK, Context7, schemes o validación | [TOOLS.md](.agents/TOOLS.md) | [devbro-tools-skill](.agents/skills/devbro-tools-skill/SKILL.md) |
