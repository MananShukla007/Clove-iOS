//
//  MemoryManager.swift
//  Clove
//
//  Created by Manan Shukla on 10/29/25.
//


import Foundation

class MemoryManager {
    private let userDefaults = UserDefaults.standard
    private let messagesKey = "CloveChatMessages"
    private let lastChatKey = "CloveLastChatDate"
    private let userContextKey = "CloveUserContext"
    private let conversationSummaryKey = "CloveConversationSummary"
    
    // Save individual message
    func saveMessage(_ message: Message) {
        var messages = loadMessages()
        messages.append(message)
        
        // Keep only last 50 messages to manage storage
        if messages.count > 50 {
            messages = Array(messages.suffix(50))
        }
        
        saveMessages(messages)
        updateLastChatDate()
        
        // Update context if it's a significant message
        if message.text.count > 20 {
            updateUserContext(from: message)
        }
    }
    
    // Load all messages
    func loadMessages() -> [Message] {
        guard let data = userDefaults.data(forKey: messagesKey),
              let messages = try? JSONDecoder().decode([Message].self, from: data) else {
            return []
        }
        return messages
    }
    
    // Save messages array
    private func saveMessages(_ messages: [Message]) {
        if let data = try? JSONEncoder().encode(messages) {
            userDefaults.set(data, forKey: messagesKey)
        }
    }
    
    // Get last chat date
    func getLastChatDate() -> Date? {
        return userDefaults.object(forKey: lastChatKey) as? Date
    }
    
    // Update last chat date
    private func updateLastChatDate() {
        userDefaults.set(Date(), forKey: lastChatKey)
    }
    
    // Get conversation context for API
    func getConversationContext() -> String {
        let recentMessages = loadMessages().suffix(10)
        var context = ""
        
        // Add user context if available
        if let userContext = loadUserContext() {
            context += "User Context: \(userContext.summary)\n"
            if !userContext.interests.isEmpty {
                context += "Interests: \(userContext.interests.joined(separator: ", "))\n"
            }
            if !userContext.recentTopics.isEmpty {
                context += "Recent Topics: \(userContext.recentTopics.joined(separator: ", "))\n"
            }
            context += "\n"
        }
        
        // Add recent conversation
        context += "Recent Conversation:\n"
        for message in recentMessages {
            let role = message.isUser ? "User" : "Clove"
            context += "\(role): \(message.text)\n"
        }
        
        return context
    }
    
    // Update user context from messages
    private func updateUserContext(from message: Message) {
        var userContext = loadUserContext() ?? UserContext()
        
        if message.isUser {
            // Extract potential interests and topics
            let words = message.text.lowercased().components(separatedBy: .whitespacesAndNewlines)
            
            // Add to recent topics
            userContext.recentTopics.append(contentsOf: extractTopics(from: message.text))
            userContext.recentTopics = Array(userContext.recentTopics.suffix(10)) // Keep last 10 topics
            
            // Update mood tracking
            if let emotion = message.emotion {
                userContext.recentMoods.append(emotion.rawValue)
                userContext.recentMoods = Array(userContext.recentMoods.suffix(5)) // Keep last 5 moods
            }
            
            // Update interests based on keywords
            let interestKeywords = [
                "music", "movie", "book", "sport", "game", "cook", "travel",
                "art", "photo", "tech", "science", "nature", "pet", "food",
                "fitness", "yoga", "meditation", "work", "study", "hobby"
            ]
            
            for keyword in interestKeywords {
                if words.contains(keyword) && !userContext.interests.contains(keyword) {
                    userContext.interests.append(keyword)
                    userContext.interests = Array(userContext.interests.suffix(10)) // Keep last 10 interests
                }
            }
            
            // Create a brief summary
            userContext.summary = generateUserSummary(from: userContext)
            
            saveUserContext(userContext)
        }
    }
    
    // Extract topics from text
    private func extractTopics(from text: String) -> [String] {
        var topics: [String] = []
        
        // Simple topic extraction based on keywords
        let topicPatterns: [String: [String]] = [
            "work": ["work", "job", "boss", "colleague", "meeting", "project", "deadline"],
            "relationships": ["friend", "family", "partner", "boyfriend", "girlfriend", "love", "relationship"],
            "health": ["health", "sick", "doctor", "medicine", "pain", "tired", "sleep"],
            "emotions": ["happy", "sad", "angry", "worried", "stressed", "anxious", "excited"],
            "hobbies": ["hobby", "fun", "play", "watch", "read", "listen", "create", "make"],
            "school": ["school", "study", "exam", "test", "homework", "class", "teacher", "grade"]
        ]
        
        let lowercasedText = text.lowercased()
        
        for (topic, keywords) in topicPatterns {
            for keyword in keywords {
                if lowercasedText.contains(keyword) && !topics.contains(topic) {
                    topics.append(topic)
                    break
                }
            }
        }
        
        return topics
    }
    
    // Generate user summary
    private func generateUserSummary(from context: UserContext) -> String {
        var summary = "Regular user who"
        
        if !context.interests.isEmpty {
            summary += " enjoys \(context.interests.prefix(3).joined(separator: ", "))"
        }
        
        if !context.recentTopics.isEmpty {
            summary += ", often discusses \(context.recentTopics.prefix(2).joined(separator: " and "))"
        }
        
        if !context.recentMoods.isEmpty {
            let dominantMood = mostFrequent(in: context.recentMoods) ?? "😌"
            summary += ". Recent emotional state: \(dominantMood)"
        }
        
        return summary
    }
    
    // Helper function to find most frequent element
    private func mostFrequent<T: Hashable>(in array: [T]) -> T? {
        let counts = array.reduce(into: [:]) { counts, element in
            counts[element, default: 0] += 1
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }
    
    // Save user context
    private func saveUserContext(_ context: UserContext) {
        if let data = try? JSONEncoder().encode(context) {
            userDefaults.set(data, forKey: userContextKey)
        }
    }
    
    // Load user context
    private func loadUserContext() -> UserContext? {
        guard let data = userDefaults.data(forKey: userContextKey),
              let context = try? JSONDecoder().decode(UserContext.self, from: data) else {
            return nil
        }
        return context
    }
    
    // Clear all data (for settings/privacy)
    func clearAllData() {
        userDefaults.removeObject(forKey: messagesKey)
        userDefaults.removeObject(forKey: lastChatKey)
        userDefaults.removeObject(forKey: userContextKey)
        userDefaults.removeObject(forKey: conversationSummaryKey)
    }
}

// User context model
struct UserContext: Codable {
    var summary: String = ""
    var interests: [String] = []
    var recentTopics: [String] = []
    var recentMoods: [String] = []
    var personalInfo: [String: String] = [:] // For storing things like name, location, etc.
}
