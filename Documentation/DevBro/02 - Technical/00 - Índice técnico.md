# Índice técnico de DevBro

DevBro es una app iOS con seis paquetes Swift locales, MVVM en la presentación y límites de Clean Architecture entre módulos.

## Orden de lectura

1. [[01 - Arquitectura y módulos]]
2. [[02 - Carpetas y nombres]]
3. [[03 - Convención de vistas]]
4. [[04 - Modelos]]
5. [[05 - Inyección de dependencias]]
6. [[06 - Design System y DBText]]
7. [[07 - Concurrencia y pruebas]]
8. [[08 - Deuda técnica]]
9. [[09 - Evaluación de habilidades]]
10. [[10 - Registro e inicio de sesión]]
11. [[11 - Flujo principal, chat y memoria]]
12. [[12 - Escuela de programación]]

## Reglas que no se negocian

- **JAMÁS usar UIKit**, ni en producción ni en pruebas. Ver [[06 - Design System y DBText#Sin UIKit]].
- Las dependencias apuntan hacia `DBDomain`, nunca al revés.
- Una vista no contiene reglas de negocio ni crea repositorios.
- Todo componente visual reutilizable vive en `DBDesignSystem`.
- Las dependencias entran por el inicializador. No hay singletons.
- La documentación del código va en comentarios `///` sobre la declaración. No se usan comentarios `//` ni `/* */`.
- Cada target de producción modificado mantiene al menos 80 % de cobertura de líneas.
