![[Pasted image 20261211164400.png]]
## Main Flow
El main flow consiste, en que despues que el usuario haga inicio de sesion o abra la app (depsues de pasar por User Authentication Flow), debera comenzar con este.

---
## Main Container View
### Overview Main Container
Es el contenedor "principal" de la view quien maneja la navegacion y deberia poder controlar `DBButtonNavigationBar` (liquid glass).

Y el componente, debera mostrar
1. Home
2. Learn
3. Bros
4. More

En donde: 
### 01 - HomeView
Debe contener:
- Greeting
- ShortcutsView
- NewsView

### 02 - Learn

El objetivo es mostrar aqui los avances del usuario

- HeaderView:
Actualmente ya existe, solo hay que usarlo para mostrar:
Titulo
Description

- LearnmingProcessView
Debera ser un conjunto de cardViews para mostrar los tipos de PAths que va llevando, It meands, si comenzo aprendiendo Swif, iOS y SwiftUI

Entonces mostraria 3 cards con el avance de los paths de carrera ya validados.
- AchievementsView
Mostrar las cards de los reconozimientos que se le han dado por su pogreso, medallas yo que se

### 03 - Bros
Esta vista comunicativo tener en pocas palabras o darle al usuario chats con agentes especializados en su requerimiento, por ejemplo

Yo puse BroListView pero en realidad debería ser una una lista de Cars con al menos tres tipos de Bros 
- Developer bro
Este libro tiene objetivo obtener por ejemplo las Tools y profile de desarrollador de analista y de diseñador, ya que ponga más que no salió en el Chat. Le pide que crea un componente a partir de una imagen que vio entonces va a utilizar primero el analista está en la lista, le va a pasar la información del Designer Designer al desarrollador para poder responderle de forma óptima con el mejor resultado posible.
- Thinking bro
El Thinking Broke sirve como para analizar crear aplicaciones en aterriza ideas. Aquí no tiene nada que ver con código. No debe tener ningún perfil de desarrollador y tampoco debería tener un Tour de desarrollador que lo único que debería hacer es conocer Isaac y utilizar el técnica Spirit utilizará el diseñador al al Business, pero jamás bueno de esos de sus perfiles, pero jamás debe usar el desarrollador, porque aquí nada más es Esa, aterrizaje de creación de documentos, creación de Mac Downs de requeri
- Analyzing bro
Y, analyzing bro, le sirve como para ya sabes como Brainstorming como del rebote rebote rebote de cualquier cosa de código de lo que sea siempre y cuando esté dentro de el Marco de programacion 

Y pues te puse así como que Heather en el que se muestra la imagen del perfil de usuario, luego ya este settings y todas las otras configuraciones que se van a hacer y hasta el último puse una cosa de mala sub menú Views y al final el botón de

