---
name: devbro-tools-skill
description: Localiza código y valida cambios de DevBro con RTK, graphify, Context7 y los schemes del workspace Xcode.
---

# Herramientas de DevBro

Abre [TOOLS.md](../../TOOLS.md) para comandos y límites de uso. La raíz del repositorio es el punto de partida para el workspace y el grafo.

- Usa RTK para cada comando de shell y consulta el grafo existente antes de abrir fuentes. Si falta una herramienta requerida, identifica y resuelve el fallo. Actualiza el grafo después de cambios en código.
- Para dudas de SDK, librería, API o comandos externos, sigue el flujo de Context7 y basa la respuesta en los documentos recuperados.
- Para validar código, selecciona el scheme que cubra el cambio y el destino iOS real del entorno. Distingue entre compilar, ejecutar las pruebas del paquete y ejecutar la suite que necesita un modelo disponible.
