---
name: devbro-navigation-skill
description: Agrega destinos o revisa AppRouter, NavigationStack, cambios de raíz, navegación hacia atrás y transición del splash en DevBro.
---

# Navegación de DevBro

Abre [NAVIGATION.md](../../NAVIGATION.md) y localiza la ruta, la composición del destino y el evento de entrada.

- Define el destino tipado en `AppRoute` y construye la pantalla en `RootView.handleNavigation(for:)` usando el router de ese root.
- Conecta el callback de la vista a un método del ViewModel. Usa `push` para apilar y `setRoot` al iniciar otro flujo con la pila vacía.
- Comprueba el regreso, el estado de la pila y la salida del splash según el cambio. Usa `isIntroFinished` para la animación de entrada que deba esperar a que se quite el overlay.
