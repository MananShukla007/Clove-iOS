//
//  CompanionHeaderView.swift
//  Clove
//
//  Created by Manan Shukla on 10/29/25.
//


import SwiftUI

struct CompanionHeaderView: View {
    let currentEmotion: CompanionEmotion
    let isTyping: Bool
    @State private var isAnimating = false
    @State private var floatOffset: CGFloat = 0
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // Soft glow background
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: currentEmotion.color).opacity(0.3),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 40,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .blur(radius: 20)
                    .scaleEffect(isAnimating ? 1.2 : 1.0)
                
                // Companion character
                ZStack {
                    // Main body
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white,
                                    Color(hex: "FFF0F5")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .overlay(
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: currentEmotion.color),
                                            Color(hex: currentEmotion.color).opacity(0.5)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 3
                                )
                        )
                        .shadow(color: Color(hex: currentEmotion.color).opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    // Face
                    VStack(spacing: 20) {
                        // Eyes
                        HStack(spacing: 25) {
                            EyeView(emotion: currentEmotion, isLeft: true, isTyping: isTyping)
                            EyeView(emotion: currentEmotion, isLeft: false, isTyping: isTyping)
                        }
                        
                        // Mouth
                        MouthView(emotion: currentEmotion, isTyping: isTyping)
                    }
                    
                    // Emotion indicator (floating hearts, stars, etc.)
                    EmotionParticlesView(emotion: currentEmotion)
                }
                .offset(y: floatOffset)
                .rotationEffect(.degrees(rotationAngle))
                .scaleEffect(isAnimating ? 1.05 : 1.0)
            }
            
            // Status text
            HStack(spacing: 4) {
                if isTyping {
                    Text("Clove is typing")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color(hex: "666666"))
                    
                    TypingDotsView()
                } else {
                    Text("Clove")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "333333"))
                    
                    Text(currentEmotion.emoji)
                        .font(.system(size: 18))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.9))
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
            )
        }
        .onAppear {
            startAnimations()
        }
        .onChange(of: currentEmotion) { _ in
            triggerEmotionChange()
        }
    }
    
    private func startAnimations() {
        // Floating animation
        withAnimation(
            .easeInOut(duration: 3)
            .repeatForever(autoreverses: true)
        ) {
            floatOffset = 10
        }
        
        // Subtle rotation
        withAnimation(
            .easeInOut(duration: 5)
            .repeatForever(autoreverses: true)
        ) {
            rotationAngle = 3
        }
    }
    
    private func triggerEmotionChange() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            isAnimating = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                isAnimating = false
            }
        }
    }
}

struct EyeView: View {
    let emotion: CompanionEmotion
    let isLeft: Bool
    let isTyping: Bool
    @State private var isBlinking = false
    
    var body: some View {
        ZStack {
            // Eye shape
            Capsule()
                .fill(Color(hex: "333333"))
                .frame(width: eyeWidth, height: eyeHeight)
                .scaleEffect(y: isBlinking ? 0.1 : 1.0)
            
            // Eye shine
            if !isBlinking {
                Circle()
                    .fill(Color.white)
                    .frame(width: 4, height: 4)
                    .offset(x: isLeft ? -3 : 3, y: -3)
            }
        }
        .onAppear {
            startBlinking()
        }
    }
    
    private var eyeWidth: CGFloat {
        switch emotion {
        case .happy, .excited, .loved:
            return 8
        case .sad, .worried:
            return 10
        case .sleepy:
            return 12
        default:
            return 10
        }
    }
    
    private var eyeHeight: CGFloat {
        switch emotion {
        case .happy, .excited:
            return 15
        case .sleepy:
            return 6
        case .sad:
            return 12
        default:
            return 12
        }
    }
    
    private func startBlinking() {
        Timer.scheduledTimer(withTimeInterval: Double.random(in: 3...5), repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.15)) {
                isBlinking = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isBlinking = false
                }
            }
        }
    }
}

struct MouthView: View {
    let emotion: CompanionEmotion
    let isTyping: Bool
    
    var body: some View {
        Group {
            switch emotion {
            case .happy, .excited, .loved:
                // Smile
                Path { path in
                    path.move(to: CGPoint(x: 0, y: 0))
                    path.addQuadCurve(
                        to: CGPoint(x: 30, y: 0),
                        control: CGPoint(x: 15, y: 10)
                    )
                }
                .stroke(Color(hex: "333333"), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 30, height: 15)
                
            case .sad, .worried:
                // Frown
                Path { path in
                    path.move(to: CGPoint(x: 0, y: 10))
                    path.addQuadCurve(
                        to: CGPoint(x: 30, y: 10),
                        control: CGPoint(x: 15, y: 0)
                    )
                }
                .stroke(Color(hex: "333333"), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 30, height: 15)
                
            case .thinking, .concerned:
                // Wavy line
                Rectangle()
                    .fill(Color(hex: "333333"))
                    .frame(width: 20, height: 3)
                    .cornerRadius(1.5)
                
            default:
                // Neutral
                Capsule()
                    .fill(Color(hex: "333333"))
                    .frame(width: 25, height: 8)
            }
        }
    }
}

struct EmotionParticlesView: View {
    let emotion: CompanionEmotion
    @State private var particleOffset: CGFloat = 0
    @State private var particleOpacity: Double = 0
    
    var body: some View {
        ZStack {
            if emotion == .loved || emotion == .excited {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "FF69B4"))
                        .offset(
                            x: CGFloat(index - 1) * 40,
                            y: -60 - particleOffset
                        )
                        .opacity(particleOpacity)
                        .animation(
                            .easeOut(duration: 2)
                            .repeatForever(autoreverses: false)
                            .delay(Double(index) * 0.3),
                            value: particleOffset
                        )
                }
            }
        }
        .onAppear {
            withAnimation {
                particleOffset = 30
                particleOpacity = 0.8
            }
        }
    }
}

struct TypingDotsView: View {
    @State private var animationAmount = 0.0
    
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(Color(hex: "666666"))
                    .frame(width: 4, height: 4)
                    .scaleEffect(animationAmount)
                    .opacity(animationAmount)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.2),
                        value: animationAmount
                    )
            }
        }
        .onAppear {
            animationAmount = 1.0
        }
    }
}
