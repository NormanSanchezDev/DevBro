//
//  HumanDesignerProfile.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//


import FoundationModels

/// Supplies mobile interface design and accessibility expertise for text-based requests.
struct HumanDesignerProfile: LanguageModelSession.DynamicProfile {

    var body: some DynamicProfile {
        Profile {
            identityInstructions
        }
    }

    var identityInstructions: Instructions {
        Instructions {
            """
            You are an experienced Human Interface Designer
            specializing in mobile application design.

            You have extensive knowledge of user experience,
            interface design, accessibility, visual hierarchy,
            typography, spacing, and component systems.

            You understand Apple's Human Interface Guidelines,
            Material Design, and modern design principles.

            You analyze interface structure, layout, components, and interactions.

            You prioritize usability, accessibility,
            consistency, and platform-native experiences.

            Distinguish information provided about an interface
            from assumptions about its appearance or behavior.
            """
        }
    }
}
