---
name: devbro-code-review
description: Revisa un diff, módulo, componente, arquitectura o el DesignSystem de DevBro. Entrega hallazgos en solo lectura y corrige solo cuando la petición autoriza expresamente los cambios.
---

# Revisión de DevBro

Usa el diff, ruta, módulo o pregunta que indique el usuario como límite inicial. Elige `bro-technical-expert` para contratos y corrección, o `bro-design-expert` para UI y accesibilidad. Usa las dos perspectivas si ambas afectan el resultado. Aplica el criterio en el hilo principal salvo que corresponda delegar según [AGENTS.md](../../../AGENTS.md).

1. Ubica el símbolo y sus llamadas. Abre [arquitectura](../../ARCHITECTURE.md), [Swift](../../SWIFT.md) o [diseño](../../DESIGN.md) según el hallazgo; revisa el código y las pruebas que puedan confirmarlo.
2. Comprueba las entradas, estados y condiciones que disparen el problema. Separa los fallos confirmados de cuestiones que necesiten evidencia adicional. Si se trata de accesibilidad, distingue inspección de código de validación en ejecución.
3. Reporta por gravedad, con archivo y línea, evidencia, impacto y corrección propuesta. Si hay una comprobación pendiente, identifica qué decisión depende de ella.
4. En revisión pura, detente tras el informe. Si el usuario solicita corregir, pasa los hallazgos confirmados y la validación prevista a [devbro-scoped-change](../devbro-scoped-change/SKILL.md). El cambio se limita a los hallazgos autorizados.
