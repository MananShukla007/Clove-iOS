//
//  EmotionAnalyzer.swift
//  Clove
//
//  Created by Manan Shukla on 10/29/25.
//


import Foundation
import NaturalLanguage

class EmotionAnalyzer {
    
    func analyzeEmotion(from text: String) -> CompanionEmotion {
        let lowercased = text.lowercased()
        
        // Check for explicit emotion keywords first
        if containsSadWords(lowercased) {
            return .sad
        }
        
        if containsHappyWords(lowercased) {
            return .happy
        }
        
        if containsAngryWords(lowercased) {
            return .angry
        }
        
        if containsWorriedWords(lowercased) {
            return .worried
        }
        
        if containsLoveWords(lowercased) {
            return .loved
        }
        
        if containsExcitedWords(lowercased) {
            return .excited
        }
        
        if containsTiredWords(lowercased) {
            return .sleepy
        }
        
        // Use sentiment analysis as fallback
        return analyzeSentiment(text)
    }
    
    private func containsSadWords(_ text: String) -> Bool {
        let sadWords = [
            "sad", "depressed", "unhappy", "miserable", "crying", "tears",
            "heartbroken", "lonely", "alone", "hopeless", "despair",
            "grief", "mourning", "sorrow", "melancholy", "blue",
            "down", "low", "upset", "hurt", "pain", "suffer",
            "unfortunate", "terrible", "awful", "horrible"
        ]
        
        return sadWords.contains { text.contains($0) }
    }
    
    private func containsHappyWords(_ text: String) -> Bool {
        let happyWords = [
            "happy", "joy", "glad", "pleased", "delighted", "cheerful",
            "content", "satisfied", "good", "great", "awesome", "amazing",
            "wonderful", "fantastic", "excellent", "perfect", "beautiful",
            "blessed", "grateful", "thankful", "appreciate", "smile",
            "laugh", "fun", "enjoy", "nice"
        ]
        
        return happyWords.contains { text.contains($0) }
    }
    
    private func containsAngryWords(_ text: String) -> Bool {
        let angryWords = [
            "angry", "mad", "furious", "annoyed", "irritated", "frustrated",
            "pissed", "rage", "hate", "disgusted", "fed up", "livid",
            "outraged", "infuriated", "aggravated", "bitter", "hostile",
            "resentful", "indignant"
        ]
        
        return angryWords.contains { text.contains($0) }
    }
    
    private func containsWorriedWords(_ text: String) -> Bool {
        let worriedWords = [
            "worried", "anxious", "nervous", "stressed", "concerned",
            "afraid", "scared", "frightened", "fearful", "uneasy",
            "tense", "panic", "overwhelmed", "distressed", "troubled",
            "apprehensive", "uncertain", "confused", "lost"
        ]
        
        return worriedWords.contains { text.contains($0) }
    }
    
    private func containsLoveWords(_ text: String) -> Bool {
        let loveWords = [
            "love", "adore", "cherish", "affection", "romantic",
            "crush", "attracted", "soulmate", "passion", "intimate",
            "caring", "tender", "warm", "heart", "valentine",
            "relationship", "partner", "boyfriend", "girlfriend",
            "husband", "wife", "marriage", "wedding"
        ]
        
        return loveWords.contains { text.contains($0) }
    }
    
    private func containsExcitedWords(_ text: String) -> Bool {
        let excitedWords = [
            "excited", "thrilled", "enthusiastic", "pumped", "psyched",
            "energetic", "hyped", "ecstatic", "elated", "overjoyed",
            "celebration", "party", "amazing news", "can't wait",
            "looking forward", "anticipation", "eager", "fired up"
        ]
        
        return excitedWords.contains { text.contains($0) }
    }
    
    private func containsTiredWords(_ text: String) -> Bool {
        let tiredWords = [
            "tired", "exhausted", "sleepy", "fatigue", "drained",
            "worn out", "weary", "drowsy", "beat", "spent",
            "sleep", "rest", "nap", "bed", "yawn", "zzz"
        ]
        
        return tiredWords.contains { text.contains($0) }
    }
    
    private func analyzeSentiment(_ text: String) -> CompanionEmotion {
        // Use Apple's Natural Language framework for sentiment analysis
        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = text
        
        let sentiment = tagger.tag(at: text.startIndex, unit: .paragraph, scheme: .sentimentScore).0
        
        if let sentimentScore = sentiment?.rawValue,
           let score = Double(sentimentScore) {
            switch score {
            case ..<(-0.5):
                return .sad
            case -0.5..<(-0.1):
                return .concerned
            case -0.1..<0.1:
                return .neutral
            case 0.1..<0.5:
                return .happy
            default:
                return .excited
            }
        }
        
        return .neutral
    }
    
    // Analyze emotion intensity for more nuanced responses
    func analyzeEmotionIntensity(from text: String) -> (emotion: CompanionEmotion, intensity: Double) {
        let emotion = analyzeEmotion(from: text)
        
        // Count exclamation marks and caps for intensity
        let exclamationCount = text.filter { $0 == "!" }.count
        let capsRatio = Double(text.filter { $0.isUppercase }.count) / Double(max(text.count, 1))
        let emojiCount = text.unicodeScalars.filter { $0.properties.isEmoji }.count
        
        let baseIntensity = 0.5
        let exclamationBonus = min(Double(exclamationCount) * 0.1, 0.3)
        let capsBonus = min(capsRatio * 0.2, 0.2)
        let emojiBonus = min(Double(emojiCount) * 0.05, 0.15)
        
        let totalIntensity = min(baseIntensity + exclamationBonus + capsBonus + emojiBonus, 1.0)
        
        return (emotion, totalIntensity)
    }
}