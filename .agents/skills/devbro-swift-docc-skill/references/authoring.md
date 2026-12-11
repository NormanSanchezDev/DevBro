# Escribir documentación Swift-DocC

Organiza el material por la decisión que el lector necesita tomar. La declaración contiene la referencia de un símbolo. El catálogo `.docc` del target contiene su página de módulo, guías de tarea, recursos y extensiones de documentación. [Writing documentation](https://developer.apple.com/documentation/xcode/writing-documentation) · [Documenting apps, frameworks, and packages](https://developer.apple.com/documentation/xcode/documenting-apps-frameworks-and-packages)

## Elige el tipo de página

| El lector necesita | Usa |
| --- | --- |
| Saber qué hace un símbolo, qué acepta o qué devuelve | Comentarios `///` junto a su declaración. |
| Elegir entre APIs o completar una tarea con varias de ellas | Artículo en el catálogo, con título de tarea, resumen, pasos o alternativas y ejemplo. |
| Encontrar los puntos de entrada de un módulo | Página de módulo con resumen, `## Overview` y grupos `## Topics` con encabezados `###`. |
| Ampliar un símbolo con explicación extensa, diagramas o grupos de temas | Extensión de documentación en el catálogo. Titula la página con el enlace DocC al símbolo y elige la estrategia de combinación si necesitas cambiar el comportamiento por defecto. |
| Aprender un flujo largo, progresivo y reproducible | Tutorial cuando los pasos y recursos justifiquen el formato interactivo. |

[Adding structure to your documentation pages](https://developer.apple.com/documentation/xcode/adding-structure-to-your-documentation-pages) · [Elevate your DocC documentation](https://developer.apple.com/videos/play/wwdc2021/10166/)

## Referencia de símbolos

- Empieza con una oración breve en presente sobre lo que hace el símbolo. Separa el resumen del resto con una línea en blanco. Usa nombres exactos de la API y vocabulario consistente con el resto del módulo.
- Usa `- Parameter nombre:` o `- Parameters:` con los nombres internos de Swift. Explica comportamiento, unidades, valores por defecto y condiciones que afecten al uso. Usa `- Returns:` para el resultado y `- Throws:` para las condiciones que el consumidor pueda manejar. Presenta el contrato de concurrencia junto a sus consecuencias para quien llama.
- Agrega un ejemplo pequeño con los imports y el contexto necesarios. Usa sintaxis real de Swift y especifica prerrequisitos, como Foundation Models disponible, cuando el ejemplo dependa del entorno. Usa una nota o advertencia para una condición que cambie la forma de usar la API.
- Enlaza símbolos con dobles backticks, como ``DBButtonModel``. Si hay sobrecargas o símbolos ambiguos, comprueba la ruta o el nombre desambiguado que resolvió DocC. Usa `<doc:CreatingAButton>` para el artículo correspondiente. Pon los puntos de entrada en `## Topics` y las alternativas relacionadas en `## See Also`.
- Sigue el idioma del catálogo existente. Los catálogos iniciales de DevBro usan inglés, igual que sus comentarios de API.

## Qué documentar en DevBro

| Superficie | Aspectos de la documentación |
| --- | --- |
| Componentes de DesignSystem | Propósito, modelo requerido, inicializador, variantes y estados, eventos, tema, bundle de textos o imágenes y experiencia con accesibilidad. Distingue el contrato del componente de los estados que debe representar la feature. |
| Foundations de DesignSystem | Roles semánticos, cómo se resuelven por apariencia, cómo aplicar el tema y qué combinaciones de contenido y superficie se esperan. Remite a los tokens vigentes para sus valores. |
| Core | Cómo elegir entre rutas inferidas, explícitas y sesiones fijas. Cubre límites de capacidades, disponibilidad, errores y cancelación según el overload. Distingue qué puede pedir el consumidor, qué resuelve el catálogo y qué puede ejecutar el sistema. |
| Presentation y navegación | Puntos de integración públicos, ownership de estado, dependencias por inicializador y semántica de las acciones del router cuando formen parte del contrato. |
| Domain y Data | Contratos, errores, responsabilidades y mapeos que ya existan. Documenta las limitaciones de APIs preliminares según su alcance actual. |

## Antes de entregar

1. Compara lo escrito con la firma y con los caminos de éxito, error y cancelación del código. Para ejemplos compilables, construye un target pequeño o verifica el snippet contra el Swift module y SDK del proyecto. Una compilación DocC comprueba la documentación y sus enlaces.
2. Exporta el módulo, inspecciona la página raíz y abre al menos un artículo y el símbolo editado. Revisa firma, resumen, enlaces, encabezados, código, navegación, recursos y sus alternativas textuales.
3. Compara cada diagnóstico con el cambio. Corrige enlaces o recursos rotos e indica las advertencias preexistentes que sigan abiertas. [Exportación y revisión](export.md)
