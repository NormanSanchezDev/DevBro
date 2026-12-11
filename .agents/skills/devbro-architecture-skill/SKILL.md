---
name: devbro-architecture-skill
description: Diseña o revisa la estructura de paquetes y pantallas de DevBro, sus dependencias y la separación entre MVVM, dominio, repositorios y fuentes de datos.
---

# Arquitectura de DevBro

Abre [ARCHITECTURE.md](../../ARCHITECTURE.md) y usa Welcome como referencia de una pantalla. Para cambios de módulo, confirma el grafo en los manifiestos y en el workspace.

- Crea la carpeta de la feature con `Model/<Feature>UI.swift`, `<Feature>View.swift` y `<Feature>ViewModel.swift`. La vista renderiza el estado y envía eventos. El ViewModel observable coordina la pantalla e integra sus dependencias.
- Construye los modelos de componentes en el modelo de pantalla y pasa el bundle dueño del recurso. Los tipos reutilizables de componentes pertenecen a DesignSystem.
- Si la feature requiere datos, ubica entidades, casos de uso y contratos en Domain. Implementa repositorios, mapeo y Data Sources en Data. Introduce el cableado que use la feature desde su composición.
- Lee [NAVIGATION.md](../../NAVIGATION.md) si agregas un destino o cambias el flujo raíz. Lee [DESIGN.md](../../DESIGN.md) si agregas configuración visual o componentes.
