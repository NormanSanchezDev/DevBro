# Flujo principal, chat y memoria

Lo que ocurre después del login y del onboarding.

## Navegación

`RootView` muestra `MainContainerView` cuando la raíz es `.main`, fuera de la `NavigationStack` de acceso. `MainRouter` guarda el tab visible y un historial de `MainRoute` por tab.

| Tab | Vista | Destinos |
| --- | --- | --- |
| Inicio | `HomeView` | |
| Logros | `AchievementsView` | |
| Quizzes | `QuizesView` | `quiz(area)` → `PracticeQuizView` |
| Ajustes | `SettingsView` | |
| Bro | `ChatView` | `chatHistory` → `ChatHistoryView` |

El chat ocupa toda la pantalla: oculta la barra de tabs y su botón de atrás (`MainRouter.leaveChat`) vuelve a la sección desde la que se entró.

## Quizzes y logros

- Un quiz por área, cinco preguntas del banco de evaluación: primero las no vistas y, entre iguales, las de la dificultad del nivel diagnosticado.
- Una respuesta cuenta solo si el conjunto de opciones coincide. Se aprueba con 80 % (`PracticeRules`).
- Los intentos se guardan en `DevBro/quizzes.json` (`QuizRepositoryImpl`).
- Los logros no se guardan: `AchievementRules` los deriva del diagnóstico, los intentos y las conversaciones.

## Sesiones

- Al entrar a Bro con sesiones guardadas se pregunta si se quiere retomar una. **Sí** abre el historial; **No** deja una sesión nueva.
- La conversación se guarda cuando llega la primera respuesta. Si la respuesta falla, no queda nada y el texto vuelve al campo.
- Cada sesión conserva su texto sin enviar. Si una respuesta llega cuando hay otra sesión en pantalla, se guarda en la suya.
- `ChatStore` (SwiftData, `DevBro/chat.store`) guarda conversaciones, mensajes y recuerdos en el dispositivo, separados por cuenta. No se sincronizan con Supabase.
- Si el archivo no se puede abrir, el almacén vive en memoria mientras dura la app; el archivo no se borra.

## Memoria del asistente

Cada turno reconstruye una sesión de Foundation Models con el especialista que elige el orquestador y cuatro capas de contexto:

1. Los turnos recientes, como `Transcript`.
2. Un resumen de los turnos antiguos (`CompactConversationUseCase`: a partir de 10 mensajes pendientes, conserva 4).
3. Fragmentos de la parte ya resumida de la conversación que tienen que ver con el mensaje (`ConversationRecall`, hasta 2).
4. Recuerdos de otras conversaciones de la misma cuenta.

`ContextBudget` reparte la ventana: un cuarto para la respuesta (`maximumResponseTokens`), un octavo para instrucciones y herramientas, y el resto para el contexto. Un texto demasiado largo se recorta en vez de descartarse. Ante `contextSizeExceeded` se reintenta solo con el resumen. La compactación procesa como máximo 8 mensajes por vez.

Después de mostrar la respuesta se extrae un hecho y sus conceptos, se calcula su vector y se compacta. El siguiente envío espera a que termine.

### Recuperación semántica con grafo

`MemoryRanker` es híbrido: elige semillas por conceptos nombrados como palabra completa o por similitud coseno, y suma los recuerdos que comparten concepto con ellas. Un concepto raro pesa más que uno común. Las aristas se derivan de los conceptos de cada recuerdo, así que borrar una conversación deja el grafo consistente.

Los vectores de `NLContextualEmbedding` puntúan entre 0,77 y 0,95 incluso en textos sin relación (medido en macOS con 11 pares). Por eso la similitud solo cuenta si supera 0,8 y destaca sobre la media más una desviación; con menos de 5 recuerdos se exige 0,9. No hay una base de datos vectorial: los vectores viven en SwiftData y se comparan uno a uno.

Los vectores salen de `NLContextualEmbedding` (escritura latina). Los assets se piden en segundo plano; mientras no estén, se ordena solo por conceptos.

> [!warning] Pendiente en dispositivo real
> El simulador no carga el modelo de embeddings. La búsqueda semántica y las respuestas del modelo están sin comprobar en un iPhone.

## Borrado

- Deslizar en el historial borra la conversación, sus mensajes y sus recuerdos.
- Ajustes → **Borrar la memoria de Bro** elimina los recuerdos y conserva las conversaciones.
