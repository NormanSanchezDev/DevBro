---
title:
description:
status:
project:
platform:
module:
type:
created_at: 2026-12-11
tags:
---
![[DevBro - User flows.png]]

| View                      | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        | Components                                                                                                                    | Status |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------- | ------ |
| RootView                  | Esta vio realmente lo que hace es manejar la inyección de las dependencias desde la capa de presentación y también maneja los estados de autenticación y la navegación a través de Una navigation Stack                                                                                                                                                                                                                                                                                                                                                                                                                                                            | Solamente aplican navigation Stack hace una instancia de app router y maneja los estados de autenticación. O debería hacerlo. | Done   |
| SplashView                | Splash view sirve para mostrarle al usuario, una interacción de que ha abierto la pantalla o la aplicación inicial y aquí no se debe hacer ninguna lógica ni nada por el estilo. En el Splash solamente se debe demostrar dos elementos manejados a través de un ViewModel.<br> está bien modelos, encargado de proveer el estado de la vista que serán los modelos que se utilizarán para crear los componentes internos previamente definidos en el design system                                                                                                                                                                                                | - DBImageIcon<br>- DBText<br>- DBBackground                                                                                   | Done   |
| WelcomeView               | La pantalla de Welcome View debe mostrar la imagen de la mascota llamada "DevBro"qué actualmente se encuentra en los Ass del proyecto.<br> luego debe demostrar el componente, Heather, que como título debe tener "Aprender a crear aplicaciones y a programar de forma rápida".<br> cómo descripción debería de tener práctica con retos, interactivos y código que puedes usar y correr a la misma vez.<br> también debe tener un placeholder con "Powered by Apple Intelligence"<br> Y debe contener el icono de Apple intelligence<br> al final de la vista debe de contener el botón de comenzar                                                             | - DBImage<br>- DBHeader<br>- DBPlaceHolder<br>- DBButton<br>- DBBackground                                                    | Done   |
| ProgrammingExperienceView | Esa pantalla tiene como objetivo hacerle una pregunta al usuario: Do you know how to code? Entonces el usuario debe interactuar con la vista y debe de tener al menos dos karts. Estas Cars debe ser específicas para esta pantalla y también deben de estar definidas en el sistema de diseño una carta es para que pueda responder que si sabe sobre programación y creación de aplicaciones, y la otra debería decir no que no sea absolutamente nada<br><br> cuándo el usuario presiona la opción que sí, entonces debe continuar a la pantalla QuizTutorialView<br><br> entonces, el usuario presiona que no debería continuar con la pantalla HowItWorksView |                                                                                                                               |        |
| QuizTutorialView          | QuizTutorialView demostrar de forma sencilla y con una animación o usando componentes animados, como es que debería utilizarse el feature para Quiz tutorial                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       |                                                                                                                               |        |
| HowItWorksView            | Esta pantalla mostrará como igual tutorial, pero ya del, digamos todo el el flujo completo ya de de la aplicación, qué es lo que se puede hacer qué filtros tienen, etc. que de forma animada igual con componentes nuevos y esas cosas pero la idea principal de esta pantalla es que ya muestre no Solo cómo va a avanzar, sino cómo va a guardar su progreso este cómo funciona con Apple Inteligence, etc.                                                                                                                                                                                                                                                     |                                                                                                                               |        |
| QuizView                  | La pantalla de QuizView debe entonces responder a digamos mostrar el Background una imagen que haga alusión a la Pregunta. Esto debe de ser digamos como El la mascota en diferentes poses o preguntándose cosas algo así me lo imagino. Eso lo podemos dejar pendiente pero PER tenerlo en cuenta también a que tenga título la Pregunta, la descripción de la pregunta y si la pregunta tiene código tiene cosas de código mostrar el componente de código y que ya existe y con las opciones no entonces estas opciones y estas preguntas siempre deben de ser generadas utilizando bro intelligence que ya está en Core                                        |                                                                                                                               |        |
```swift
//

//  RootView.swift

//  DevBro

//

//  Created by Norman Sánchez on 11/12/26.

//

  

**import** SwiftUI

  

**public** **struct** RootView: View {

    @State **private** **var** router = AppRouter()

    @State **private** **var** isShowingSplash = **true**

    **let** dependencies: AppDependencies

    **public** **init**(dependencies: AppDependencies) {

        **self**.dependencies = dependencies

    }

    **public** **var** body: **some** View {

        NavigationStack(path: $router.path) {

            handleNavigation(for: router.root)

                .navigationDestination(for: AppRoute.**self**) { route **in**

                    handleNavigation(for: route)

                }

        }

        .environment(\.isIntroFinished, !isShowingSplash)

        .overlay {

            **if** isShowingSplash {

                SplashView(

                    icon: dependencies.splashIcon,

                    duration: dependencies.splashDuration

                ) {

                    withAnimation(.easeOut(duration: 0.3)) {

                        isShowingSplash = **false**

                    }

                }

                .transition(.opacity)

                .zIndex(1)

            }

        }

    }

  

    @ViewBuilder

    **private** **func** handleNavigation(for route: AppRoute) -> **some** View {

        **switch** route {

        **case** .welcome:

            WelcomeView(viewModel: .init(router: router))

        **case** .programmingExperience:

            ProgrammingExperienceView(viewModel: .init())

        **case** .tutorial:

            EmptyView()

        **case** .chat:

            EmptyView()

        **case** .quiz:

            EmptyView()

        }

    }

}
```
