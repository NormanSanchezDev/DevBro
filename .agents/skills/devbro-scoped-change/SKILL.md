---
name: devbro-scoped-change
description: Corrige un bug confirmado o implementa una solicitud de cambio o refactor acotado en DevBro, con validación y alcance explícito.
---

# Cambio acotado en DevBro

Parte del síntoma, el cambio solicitado o el comportamiento que debe conservar el refactor. Si recibes una revisión previa, reutiliza sus hallazgos. El hilo principal asume `bro-senior-developer` y `bro-delivery`. Aplica [el flujo y sus aprobaciones](../../../AGENTS.md#flujo-de-desarrollo-con-codex).

1. Confirma el recorrido y la causa o describe el contrato que debe preservar el refactor. Empieza en FAST para cambios locales y expande al encontrar dependencias o riesgo concretos.
2. Aplica el cambio mínimo. Para un bug, reproduce la regresión con una prueba o con evidencia observable y repite la comprobación tras el cambio. Si afecta Swift, sigue la [guía de ingeniería y cobertura](../../SWIFT.md).
3. Ejecuta primero la validación del área afectada. Si cruzas un límite de módulos o alteras un contrato compartido, amplía las pruebas a los consumidores relevantes.
4. Entrega causa, archivos cambiados, pruebas y bloqueos. Cierra al comprobar el comportamiento solicitado o deja explícita la condición que impide verificarlo. Actualiza la documentación solo cuando cambie el contrato que describe.
