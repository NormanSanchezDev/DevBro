---
name: devbro-swift-engineering-skill
description: Implementa, refactoriza y revisa Swift y SwiftUI en DevBro con SOLID, Clean Architecture, concurrencia de Swift y Swift Testing con un mínimo obligatorio de 80 % de cobertura unitaria por target de producción modificado.
---

# Ingeniería Swift de DevBro

Abre [SWIFT.md](../../SWIFT.md) antes de implementar o revisar código Swift. Para cambios que atraviesan módulos, confirma sus límites en [ARCHITECTURE.md](../../ARCHITECTURE.md). En cambios visuales aplica también la [skill de diseño](../devbro-design-skill/SKILL.md).

## Implementar

1. Identifica el punto de entrada real, la responsabilidad que cambia, sus consumidores y los comportamientos que deben conservarse. Ubica las reglas de negocio en dominio, la conversión de datos en su adaptador y el estado de pantalla en el ViewModel.
2. Aplica SOLID para mantener responsabilidades y contratos pequeños. Usa valores inmutables por defecto y enums para estados mutuamente excluyentes. Inyecta los colaboradores desde la composición donde haya una dependencia real que sustituir.
3. En SwiftUI, conserva el patrón de Welcome, el ownership del estado y la instancia de `AppRouter`. Usa IDs estables, composición de vistas y callbacks de intención. Mantén `body` libre de E/S y trabajo repetido costoso.
4. Revisa aislamiento, cancelación y reentrada en cada `await` que separe una lectura de una mutación. Modela los errores recuperables y valida resultados observables, incluidos los estados de fallo.

## Pruebas y requisito de cobertura

- Usa Swift Testing para las pruebas unitarias nuevas. Cubre éxito, fallos, límites y condiciones de concurrencia que cambien el resultado. Para un bug, reproduce la regresión con una prueba y confirma que pasa con la corrección.
- Mide **al menos 80 % de cobertura de líneas con pruebas unitarias** de forma individual en cada target de producción modificado. Ejecuta el scheme con cobertura activada y comprueba la cifra con `xccov`. Usa los comandos y el criterio de [SWIFT.md](../../SWIFT.md#cobertura-unitaria-obligatoria).
- Por debajo de 80 %, agrega pruebas con aserciones sobre comportamiento y vuelve a medir. Si una limitación del entorno impide medir, informa el bloqueo y deja la validación pendiente. En el reporte incluye pruebas, destino y cobertura por target.
- En una revisión, vincula cada hallazgo con su archivo y línea, desencadenante e impacto. Propón la corrección más pequeña que preserve el contrato. Señala por separado la cobertura medida y los escenarios importantes pendientes.
