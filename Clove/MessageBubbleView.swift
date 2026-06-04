import SwiftUI

struct MessageBubbleView: View {
    let message: Message
    @State private var showTime = false
    @State private var animateIn = false
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.isUser {
                Spacer(minLength: 60)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                // Message bubble
                Text(message.text)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(message.isUser ? .white : Color(hex: "333333"))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Group {
                            if message.isUser {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(hex: "667EEA"),
                                                Color(hex: "764BA2")
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            } else {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white)
                            }
                        }
                        .shadow(
                            color: message.isUser ? Color(hex: "667EEA").opacity(0.3) : Color.black.opacity(0.1),
                            radius: 5,
                            x: 0,
                            y: 3
                        )
                    )
                    .overlay(
                        // Tail for the bubble
                        Group {
                            if message.isUser {
                                BubbleTail(isUser: true)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(hex: "667EEA"),
                                                Color(hex: "764BA2")
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 15, height: 15)
                                    .offset(x: 10, y: 15)
                            } else {
                                BubbleTail(isUser: false)
                                    .fill(Color.white)
                                    .frame(width: 15, height: 15)
                                    .offset(x: -10, y: 15)
                            }
                        },
                        alignment: message.isUser ? .bottomTrailing : .bottomLeading
                    )
                    .scaleEffect(animateIn ? 1 : 0.5)
                    .opacity(animateIn ? 1 : 0)
                
                // Timestamp (shown on tap)
                if showTime {
                    Text(formatTime(message.timestamp))
                        .font(.system(size: 11, design: .rounded))
                        .foregroundColor(Color(hex: "999999"))
                        .transition(.opacity)
                }
                
                // Emotion indicator for companion messages
                if !message.isUser, let emotion = message.emotion {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color(hex: emotion.color))
                            .frame(width: 6, height: 6)
                        Text("Feeling \(emotionText(emotion))")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(Color(hex: emotion.color))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(Color(hex: emotion.color).opacity(0.1))
                    )
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showTime.toggle()
                }
            }
            
            if !message.isUser {
                Spacer(minLength: 60)
            }
        }
        .padding(.horizontal, 16)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                animateIn = true
            }
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func emotionText(_ emotion: CompanionEmotion) -> String {
        switch emotion {
        case .happy: return "happy"
        case .excited: return "excited"
        case .sad: return "sad"
        case .thinking: return "thoughtful"
        case .concerned: return "concerned"
        case .loved: return "loved"
        case .sleepy: return "sleepy"
        case .angry: return "upset"
        case .worried: return "worried"
        case .neutral: return "calm"
        }
    }
}

struct BubbleTail: Shape {
    let isUser: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        if isUser {
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: rect.width, y: 0))
            path.addCurve(
                to: CGPoint(x: 0, y: rect.height),
                control1: CGPoint(x: rect.width, y: rect.height/2),
                control2: CGPoint(x: rect.width/2, y: rect.height)
            )
        } else {
            path.move(to: CGPoint(x: rect.width, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addCurve(
                to: CGPoint(x: rect.width, y: rect.height),
                control1: CGPoint(x: 0, y: rect.height/2),
                control2: CGPoint(x: rect.width/2, y: rect.height)
            )
        }
        
        return path
    }
}
