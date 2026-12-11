---
name: devbro-core-skill
description: Trabaja en BroIntelligenceCore, análisis de peticiones, perfiles, catálogo, herramientas y la ejecución o concurrencia de Foundation Models en DevBro.
---

# BroIntelligence de DevBro

Abre [CORE.md](../../CORE.md). Identifica si el caso afecta a una ruta explícita, al análisis inferido o al overload de texto con sesión fija.

- Conserva la fachada como punto de entrada de las features. La configuración del especialista, disponibilidad del modelo y sesiones viven dentro de Core.
- Al agregar una capacidad, revisa lo que ve el analizador y lo que puede resolver el catálogo. Distingue qué herramienta se registra, cuál se entrega a la sesión y cuál llega a invocar el modelo.
- Mantén el historial por petición o por sesión fija según el contrato del overload, incluida la cancelación y el rechazo del solapamiento en la sesión fija.
- Comprueba la orquestación con la suite determinista. Ejecuta la suite de integración cuando el destino tenga modelo disponible. [Comandos](../../TOOLS.md)
- Para documentar un contrato público o un patrón de integración, usa la [skill Swift-DocC](../devbro-swift-docc-skill/SKILL.md) y valida la documentación exportada de DBCore.
