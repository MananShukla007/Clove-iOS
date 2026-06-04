//
//  Message.swift
//  Clove
//
//  Created by Manan Shukla on 10/29/25.
//


import Foundation

struct Message: Identifiable, Codable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let emotion: CompanionEmotion?
    let timestamp: Date
    
    init(text: String, isUser: Bool, emotion: CompanionEmotion?) {
        self.text = text
        self.isUser = isUser
        self.emotion = emotion
        self.timestamp = Date()
    }
}

enum CompanionEmotion: String, CaseIterable, Codable {
    case happy = "😊"
    case excited = "🤗"
    case sad = "😢"
    case thinking = "🤔"
    case concerned = "😟"
    case loved = "🥰"
    case sleepy = "😴"
    case angry = "😤"
    case worried = "😰"
    case neutral = "😌"
    
    var emoji: String {
        return self.rawValue
    }
    
    var color: String {
        switch self {
        case .happy, .excited:
            return "FFD700" // Gold
        case .sad, .concerned:
            return "87CEEB" // Sky blue
        case .thinking:
            return "DDA0DD" // Plum
        case .loved:
            return "FFB6C1" // Light pink
        case .sleepy:
            return "E6E6FA" // Lavender
        case .angry:
            return "FF6B6B" // Red
        case .worried:
            return "FFA07A" // Light salmon
        case .neutral:
            return "98D8C8" // Mint
        }
    }
    
    var animationName: String {
        switch self {
        case .happy:
            return "bounce"
        case .excited:
            return "wiggle"
        case .sad:
            return "droop"
        case .thinking:
            return "tilt"
        case .concerned:
            return "shake"
        case .loved:
            return "heartPulse"
        case .sleepy:
            return "bobSlow"
        case .angry:
            return "vibrate"
        case .worried:
            return "sway"
        case .neutral:
            return "breathe"
        }
    }
}