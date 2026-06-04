//
//  ChatViewModel.swift
//  Clove
//
//  Created by Manan Shukla on 10/29/25.
//


import SwiftUI
import Combine

class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var currentEmotion: CompanionEmotion = .happy
    @Published var isCompanionTyping = false
    
    private let apiService = APIService()
    private let emotionAnalyzer = EmotionAnalyzer()
    private let memoryManager = MemoryManager()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadInitialMessage()
        loadPreviousMessages()
    }
    
    private func loadInitialMessage() {
        if messages.isEmpty {
            let welcomeMessage = getPersonalizedWelcome()
            let message = Message(
                text: welcomeMessage,
                isUser: false,
                emotion: .happy
            )
            messages.append(message)
        }
    }
    
    private func loadPreviousMessages() {
        messages = memoryManager.loadMessages()
        if !messages.isEmpty {
            // Add a welcome back message
            let lastChatDate = memoryManager.getLastChatDate()
            let welcomeBack = getWelcomeBackMessage(lastDate: lastChatDate)
            if let welcomeBack = welcomeBack {
                messages.append(Message(
                    text: welcomeBack,
                    isUser: false,
                    emotion: .happy
                ))
            }
        }
    }
    
    func sendMessage(_ text: String) {
        // Add user message
        let userMessage = Message(text: text, isUser: true, emotion: nil)
        messages.append(userMessage)
        
        // Save to memory
        memoryManager.saveMessage(userMessage)
        
        // Analyze emotion
        let detectedEmotion = emotionAnalyzer.analyzeEmotion(from: text)
        
        // Show typing indicator
        isCompanionTyping = true
        
        // Simulate typing delay then get response
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.getAIResponse(for: text, userEmotion: detectedEmotion)
        }
    }
    
    private func getAIResponse(for text: String, userEmotion: CompanionEmotion) {
        // Get conversation context
        let context = memoryManager.getConversationContext()
        
        apiService.getResponse(
            message: text,
            context: context,
            userEmotion: userEmotion
        ) { [weak self] response in
            DispatchQueue.main.async {
                self?.isCompanionTyping = false
                
                // Determine companion emotion based on response
                let companionEmotion = self?.determineCompanionEmotion(
                    userEmotion: userEmotion,
                    response: response
                ) ?? .happy
                
                self?.currentEmotion = companionEmotion
                
                let aiMessage = Message(
                    text: response,
                    isUser: false,
                    emotion: companionEmotion
                )
                
                self?.messages.append(aiMessage)
                self?.memoryManager.saveMessage(aiMessage)
            }
        }
    }
    
    private func determineCompanionEmotion(userEmotion: CompanionEmotion, response: String) -> CompanionEmotion {
        // Mirror emotions appropriately
        switch userEmotion {
        case .sad:
            return .concerned
        case .angry:
            return .concerned
        case .happy:
            return .excited
        case .worried:
            return .thinking
        case .loved:
            return .loved
        default:
            return .happy
        }
    }
    
    private func getPersonalizedWelcome() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let timeGreeting: String
        
        switch hour {
        case 5..<12:
            timeGreeting = "Good morning! ☀️"
        case 12..<17:
            timeGreeting = "Good afternoon! 🌤"
        case 17..<22:
            timeGreeting = "Good evening! 🌅"
        default:
            timeGreeting = "Hey there, night owl! 🌙"
        }
        
        let welcomes = [
            "\(timeGreeting) I'm Clove, your friendly companion! I'm here to listen, chat, and keep you company whenever you need me. How are you feeling today? 💗",
            "\(timeGreeting) I'm Clove! Think of me as your pocket friend who's always here to listen. Whether you want to share something exciting, vent, or just chat - I'm all ears! What's on your mind? 🌸",
            "\(timeGreeting) I'm Clove, your digital buddy! I'm here to brighten your day and be someone you can always talk to. Tell me, how has your day been treating you? ✨"
        ]
        
        return welcomes.randomElement() ?? welcomes[0]
    }
    
    private func getWelcomeBackMessage(lastDate: Date?) -> String? {
        guard let lastDate = lastDate else { return nil }
        
        let timeInterval = Date().timeIntervalSince(lastDate)
        let hours = Int(timeInterval / 3600)
        let days = Int(timeInterval / 86400)
        
        if hours < 24 {
            return "Welcome back! I've been thinking about our last chat. How are things going? 🌟"
        } else if days == 1 {
            return "Hey! It's so nice to see you again! I missed you yesterday. What's new? 💫"
        } else if days < 7 {
            return "Welcome back! It's been \(days) days - I've been wondering how you're doing! 🌈"
        } else {
            return "Wow, it's been a while! I'm so happy you're back! Fill me in on everything! 🎉"
        }
    }
}
