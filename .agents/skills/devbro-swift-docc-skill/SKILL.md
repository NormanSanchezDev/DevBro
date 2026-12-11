---
name: devbro-swift-docc-skill
description: Escribe documentación Swift-DocC de componentes, APIs y módulos de DevBro al estilo de Apple, valida enlaces y ejemplos y exporta archivos DocC o sitios estáticos por módulo o para todo el proyecto.
---

# Documentación Swift-DocC de DevBro

Usa [la guía de autoría](references/authoring.md) para documentar contratos y patrones de integración. Abre [la guía de exportación](references/export.md) al compilar, auditar enlaces o entregar un archivo o sitio.

1. Identifica el lector, la tarea que quiere completar y el punto de entrada de la API. Usa graphify para ubicar el símbolo y confirma su firma, implementación, llamadas y pruebas. Consulta Context7 para sintaxis o configuración de DocC y usa Sosumi para leer las referencias específicas de Apple. [Herramientas](../../TOOLS.md)
2. Escribe documentación de referencia junto a la declaración con `///`. Empieza con un resumen breve de lo que hace el símbolo. Describe parámetros, valores por defecto, efectos, retorno, errores, disponibilidad o aislamiento según el contrato. Para un flujo que cruza varios símbolos, escribe un artículo de tarea en el catálogo `.docc` del target.
3. En DesignSystem, explica cuándo elegir el componente, su modelo, variantes, estados, acción, localización, tema y accesibilidad según lo que realmente hace. Para Core, explica entrada y salida, errores recuperables, disponibilidad del sistema, concurrencia y ciclo de vida. Usa ejemplos que compilen con las APIs del proyecto.
4. Organiza la página de módulo por intención con `## Topics`. Enlaza símbolos con dobles backticks y artículos con `<doc:NombreDelArtículo>`. Agrega ejemplos o imágenes cuando ayuden a integrar la API.
5. Compila DocC para los módulos editados. Revisa diagnósticos, enlaces y la página resultante. Valida los snippets con el SDK y reporta el alcance de la exportación y los diagnósticos pendientes. Usa `all` para compilar, verificar y reunir la app y sus cinco paquetes.

Empieza por los catálogos de [DBDesignSystem](../../../DBDesignSystem/Sources/DBDesignSystem/DBDesignSystem.docc/DBDesignSystem.md) y [DBCore](../../../DBCore/Sources/DBCore/DBCore.docc/DBCore.md). Para orientar el contenido de UI, consulta las convenciones de [diseño](../../DESIGN.md). Para explicar comportamiento del motor, consulta la [guía de Core](../../CORE.md).
