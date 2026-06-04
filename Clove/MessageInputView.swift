//
//  MessageInputView.swift
//  Clove
//
//  Created by Manan Shukla on 10/29/25.
//


import SwiftUI

struct MessageInputView: View {
    @Binding var messageText: String
    @FocusState.Binding var isTextFieldFocused: Bool
    let onSend: () -> Void
    
    @State private var isRecording = false
    @State private var sendButtonScale: CGFloat = 1.0
    
    var body: some View {
        HStack(spacing: 12) {
            // Input field container
            HStack(spacing: 8) {
                // Emoji button
                Button(action: {
                    insertEmoji()
                }) {
                    Image(systemName: "face.smiling.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color(hex: "FFB6C1"))
                        .scaleEffect(isRecording ? 0.8 : 1.0)
                }
                .buttonStyle(BouncyButtonStyle())
                
                // Text field
                TextField("Share your thoughts... 💭", text: $messageText)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color(hex: "333333"))
                    .focused($isTextFieldFocused)
                    .textFieldStyle(PlainTextFieldStyle())
                    .submitLabel(.send)
                    .onSubmit {
                        onSend()
                    }
                
                // Attachment button
                Button(action: {
                    // Placeholder for attachment functionality
                }) {
                    Image(systemName: "paperclip")
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: "B8B8B8"))
                }
                .buttonStyle(BouncyButtonStyle())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.white)
                    .shadow(
                        color: Color.black.opacity(0.08),
                        radius: 8,
                        x: 0,
                        y: 2
                    )
            )
            
            // Send button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    sendButtonScale = 0.8
                }
                onSend()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        sendButtonScale = 1.0
                    }
                }
            }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: messageText.isEmpty ? 
                                    [Color(hex: "E0E0E0"), Color(hex: "D0D0D0")] :
                                    [Color(hex: "667EEA"), Color(hex: "764BA2")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: "arrow.up")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(messageText.isEmpty ? 0 : 360))
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: messageText.isEmpty)
                }
                .scaleEffect(sendButtonScale)
                .shadow(
                    color: messageText.isEmpty ?
                        Color.clear :
                        Color(hex: "667EEA").opacity(0.3),
                    radius: 8,
                    x: 0,
                    y: 4
                )
            }
            .disabled(messageText.isEmpty)
            .buttonStyle(BouncyButtonStyle())
        }
        .padding(.vertical, 8)
    }
    
    private func insertEmoji() {
        let emojis = ["😊", "😂", "🥰", "😎", "🤗", "😅", "😌", "💕", "✨", "🌟", "🎉", "💫"]
        if let randomEmoji = emojis.randomElement() {
            messageText += randomEmoji
        }
    }
}

struct BouncyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct TypingIndicatorView: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            // Companion's typing bubble
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(Color(hex: "667EEA"))
                        .frame(width: 8, height: 8)
                        .offset(y: animationOffset)
                        .animation(
                            .easeInOut(duration: 0.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.15),
                            value: animationOffset
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(
                        color: Color.black.opacity(0.1),
                        radius: 5,
                        x: 0,
                        y: 3
                    )
            )
            
            Spacer(minLength: 60)
        }
        .padding(.horizontal, 16)
        .onAppear {
            animationOffset = -5
        }
    }
}