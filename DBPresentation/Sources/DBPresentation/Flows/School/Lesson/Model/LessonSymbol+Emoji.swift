//
//  LessonSymbol+Emoji.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain

extension LessonSymbol {
    /// The drawing shown for the symbol in a lesson scene.
    var emoji: String {
        switch self {
        case .robot: "🤖"
        case .computer: "💻"
        case .phone: "📱"
        case .server: "🗄️"
        case .database: "🛢️"
        case .box: "📦"
        case .recipe: "📝"
        case .house: "🏠"
        case .school: "🏫"
        case .book: "📖"
        case .lightbulb: "💡"
        case .key: "🔑"
        case .lock: "🔒"
        case .map: "🗺️"
        case .road: "🛣️"
        case .toy: "🧸"
        case .ball: "⚽️"
        case .apple: "🍎"
        case .cake: "🎂"
        case .car: "🚗"
        case .letter: "✉️"
        case .chart: "📊"
        case .magnifier: "🔍"
        case .brain: "🧠"
        case .star: "⭐️"
        case .friend: "🧒"
        case .clock: "⏰"
        case .pipe: "🚰"
        case .shop: "🏪"
        case .broom: "🧹"
        }
    }
}
