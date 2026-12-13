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

## Quizzes y logros

- Un quiz por área, cinco preguntas del banco de evaluación: primero las no vistas y, entre iguales, las de la dificultad del nivel diagnosticado.
- Una respuesta cuenta solo si el conjunto de opciones coincide. Se aprueba con 80 % (`PracticeRules`).
- Los intentos se guardan en `DevBro/quizzes.json` (`QuizRepositoryImpl`).
- Los logros no se guardan: `AchievementRules` los deriva del diagnóstico, los intentos y las conversaciones.

## Sesiones

- Al entrar a Bro con sesiones guardadas se pregunta si se quiere retomar una. **Sí** abre el historial; **No** deja una sesión nueva.
- La conversación se guarda cuando llega la primera respuesta. Si la respuesta falla, no queda nada y el texto vuelve al campo.
- `ChatStore` (SwiftData, `DevBro/chat.store`) guarda conversaciones, mensajes y recuerdos en el dispositivo, separados por cuenta. No se sincronizan con Supabase.
- Si el archivo no se puede abrir, el almacén vive en memoria mientras dura la app; el archivo no se borra.

## Memoria del asistente

Cada turno reconstruye una sesión de Foundation Models con el especialista que elige el orquestador y tres capas de contexto:

1. Los turnos recientes, como `Transcript`.
2. Un resumen de los turnos antiguos (`CompactConversationUseCase`: a partir de 10 mensajes pendientes, conserva 4).
3. Recuerdos de otras conversaciones de la misma cuenta.

`ContextBudget` ajusta las tres a la ventana del modelo. Ante `contextSizeExceeded` se reintenta solo con el resumen.

Después de mostrar la respuesta se extrae un hecho y sus conceptos, se calcula su vector y se compacta. El siguiente envío espera a que termine.

### Recuperación semántica con grafo

`MemoryRanker` puntúa los recuerdos por similitud coseno y por conceptos mencionados, toma las mejores semillas y suma los recuerdos que comparten concepto con ellas. Un concepto raro pesa más que uno común. Las aristas se derivan de los conceptos de cada recuerdo, así que borrar una conversación deja el grafo consistente.

Los vectores salen de `NLContextualEmbedding` (escritura latina). Los assets se piden en segundo plano; mientras no estén, se ordena solo por conceptos.

> [!warning] Pendiente en dispositivo real
> El simulador no carga el modelo de embeddings. El umbral de similitud (0,6) está sin calibrar con vectores reales.

## Borrado

- Deslizar en el historial borra la conversación, sus mensajes y sus recuerdos.
- Ajustes → **Borrar la memoria de Bro** elimina los recuerdos y conserva las conversaciones.
