---
name: devbro-implement-feature
description: Implementa una feature de DevBro a partir de un plan aprobado, con alcance trazable y validación incremental.
---

# Implementar una feature aprobada

Empieza por el plan y la aprobación explícita del alcance, que puede estar en el hilo. Si falta alguno, pídelo antes de editar. Aplica [el flujo de DevBro](../../../AGENTS.md#flujo-de-desarrollo-con-codex).

1. Lee el plan y las decisiones relacionadas. Resuelve solo los bloqueos pendientes. Pide aprobación si una decisión cambia el comportamiento, los contratos o el alcance aprobado de manera importante.
2. Implementa en etapas que correspondan a criterios de aceptación. Consulta las guías de los módulos que cambies y conserva un solo responsable de escrituras.
3. Comprueba los criterios y las regresiones con las pruebas más cercanas al cambio. Para código Swift aplica el [requisito unitario y de cobertura](../../SWIFT.md#cobertura-unitaria-obligatoria).
4. Actualiza los documentos afectados por decisiones reales. Usa [Swift-DocC](../devbro-swift-docc-skill/SKILL.md) al cambiar contratos documentados. Entrega resultados por criterio, validación y bloqueos pendientes.
