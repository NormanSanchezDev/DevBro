# Herramientas de DevBro

Trabaja desde la raíz del repositorio. RTK y graphify son herramientas requeridas. Usa el estado de Git, el grafo y las búsquedas enfocadas para reducir el contexto necesario.

## RTK y graphify

```sh
rtk git status --short
rtk proxy graphify query "WelcomeViewModel AppRouter RootView" --budget 1500
rtk proxy graphify explain 'DBCore/Sources/DBCore/BroIntelligence/BroIntelligenceCore.swift::BroIntelligenceCore'
rtk proxy rg --files DBPresentation/Sources/DBPresentation
```

- Ejecuta cada comando de shell con `rtk`. Usa el subcomando dedicado cuando exista, como `rtk git`, y `rtk proxy <comando>` para el resto. La referencia local de esta instalación está en `/Users/normansanchez/.codex/RTK.md`.
- Aplica la skill instalada de graphify antes de explorar, explicar, revisar o cambiar el código. Si existe `graphify-out/graph.json`, consulta el grafo primero. Usa nombres de símbolos, un presupuesto acotado y `ruta::símbolo` si hay homónimos. Usa la skill para obtener un grafo cuando falte y se necesite explorar el proyecto.
- Abre los archivos que la consulta identifique y comprueba allí las dependencias, los flujos y los nombres actuales. El grafo sirve para localizar relaciones. El código y la configuración determinan el comportamiento vigente.
- Ejecuta `rtk proxy graphify update .` al terminar cambios de código. `graphify-out/` está ignorado por Git. Si RTK o graphify no está disponible, comunica el error exacto y resuelve el bloqueo antes de seguir por otro camino.

## Context7

Usa el CLI de Context7 para consultas sobre una librería, framework, SDK, API, CLI o servicio, incluidas sintaxis, configuración, migraciones, portabilidad y fallos que dependen de esa API. Los refactors internos, la lectura de arquitectura local y los conceptos generales se resuelven con código y documentación del repositorio.

```sh
rtk proxy npx ctx7@latest library "<nombre oficial>" "<consulta específica>"
rtk proxy npx ctx7@latest docs "<id /org/proyecto>" "<consulta específica>"
```

1. Resuelve primero el ID con el nombre oficial, salvo que la persona usuaria proporcione el ID `/org/proyecto`. Elige por coincidencia de nombre, relevancia, ejemplos, reputación y puntuación. Si hace falta otra consulta de búsqueda, ajusta los términos dentro del presupuesto.
2. Consulta los documentos por concepto y usa el ID versionado de la salida si la pregunta requiere esa versión. Cuando la pregunta trate sobre cómo interactúan dos conceptos, consulta esa interacción en conjunto. Usa un máximo de tres comandos de Context7 por pregunta y basa la respuesta en la documentación recuperada.
3. Ejecuta Context7 fuera del sandbox por defecto. Tras un error de red o DNS, comprueba que la ejecución sea fuera del sandbox y reintenta allí. Mantén claves, contraseñas y credenciales fuera de las consultas.
4. Si falla por cuota, explica el error y sugiere `rtk proxy npx ctx7@latest login` o la variable `CONTEXT7_API_KEY`.

## Sosumi para documentación de Apple

El MCP `sosumi` sirve como lector de las Human Interface Guidelines, las páginas de Apple Developer y las transcripciones de WWDC. Para registrar o comprobar el servidor Streamable HTTP en una instalación de Codex, usa los siguientes comandos. [Documentación de Sosumi](https://sosumi.ai/#mcp-usage) · [Configuración MCP de Codex](https://developers.openai.com/codex/mcp)

```sh
rtk proxy codex mcp add sosumi --url https://sosumi.ai/mcp
rtk proxy codex mcp get sosumi
```

- Con una página conocida, pasa su ruta a `fetchAppleDocumentation`, por ejemplo `/design/human-interface-guidelines/accessibility`. Busca símbolos con `searchAppleDocumentation` si te falta la ruta exacta. Usa `fetchAppleVideoTranscript` cuando una sesión de WWDC aclare la implementación.
- Cita la página original de Apple. Para dudas sobre APIs y SDK, usa primero Context7 según el flujo anterior y cruza la información con el SDK que usa el proyecto.
- Si Sosumi no está disponible en la sesión, abre la página oficial de Apple. Consulta la [guía de aplicación HIG](skills/devbro-design-skill/references/apple-hig.md#consultar-una-guía-con-sosumi) para ejemplos de diseño.

## Xcode, SDK y validación

El punto de entrada es `DevBro.xcworkspace`. La versión de Xcode disponible debe admitir Swift Tools 6.4 y el SDK de iOS declarado por los paquetes. El workspace enumera los schemes `DevBro`, `DBCore`, `DBData`, `DBDomain`, `DBDesignSystem` y `DBPresentation`. Confirma el destino instalado antes de fijar un dispositivo en un comando.

```sh
rtk proxy xcodebuild -version
rtk proxy swift --version
rtk proxy xcodebuild -list -workspace DevBro.xcworkspace
rtk proxy xcodebuild -showdestinations -workspace DevBro.xcworkspace -scheme DevBro
rtk proxy xcrun simctl list devices booted
```

Sustituye `<UDID>` por el identificador del simulador disponible.

```sh
rtk proxy xcodebuild build -workspace DevBro.xcworkspace -scheme DevBro \
  -destination 'platform=iOS Simulator,id=<UDID>'
rtk proxy xcodebuild test -workspace DevBro.xcworkspace -scheme DBCore \
  -destination 'platform=iOS Simulator,id=<UDID>' \
  -only-testing:DBCoreTests/BroOrchestratorTests
rtk proxy sh -c 'cd DBDesignSystem && exec rtk proxy xcodebuild test -scheme DBDesignSystem -destination "platform=iOS Simulator,id=$1"' sh '<UDID>'
```

- `DevBro` tiene un scheme compartido con `DevBroTests` y `DevBroUITests`. `DBCore` tiene un scheme de paquete compartido con `DBCoreTests`. Su suite real de Foundation Models depende de que el modelo esté disponible en el destino. [Scheme DevBro](../DevBro/DevBro.xcodeproj/xcshareddata/xcschemes/DevBro.xcscheme) · [Scheme DBCore](../DBCore/.swiftpm/xcode/xcshareddata/xcschemes/DBCore.xcscheme)
- Ejecuta las pruebas de `DBDesignSystem` desde el directorio del paquete, como en el tercer comando. En el workspace, el scheme se enumera pero actualmente carece de la acción Test.
- Para un paquete iOS con SwiftUI o UIKit, elige un destino iOS. La presencia de un scheme en `-list` confirma que Xcode lo conoce. Su acción de pruebas se configura aparte.
- Para cambios de documentación, valida enlaces y frontmatter de skills y revisa el diff. Para código, ejecuta la comprobación más cercana al cambio y registra el destino, el comando y las comprobaciones pendientes. Mide la cobertura unitaria de cada target de producción modificado con [el flujo de cobertura de DevBro](SWIFT.md#cobertura-unitaria-obligatoria).

## Invocar los flujos de desarrollo

Menciona `$devbro-code-review`, `$devbro-scoped-change`, `$devbro-feature-planning` o `$devbro-implement-feature` en la petición y precisa el alcance. Para autorizar una corrección durante una revisión, pide explícitamente que se corrijan los defectos confirmados. [Flujo de DevBro](../AGENTS.md#flujo-de-desarrollo-con-codex)

En la CLI local, solicita una delegación por nombre para usar `bro-technical-expert` o `bro-design-expert`. Los TOML de `.codex/agents/` describen roles nativos y heredan los permisos de la sesión. Para una revisión de solo lectura usa el modo Read Only o el sandbox de la CLI. El ejemplo siguiente ejecuta una revisión secuencial. Al delegar en Codex CLI 0.175.0 con el backend V1, usa una sesión persistente. La ejecución con `--ephemeral` falló al buscar el historial del hilo padre.

```sh
rtk proxy codex exec --ephemeral --sandbox read-only \
  'Usa $devbro-code-review para revisar DBImage. Reporta hallazgos con ubicación y evidencia.'
```
