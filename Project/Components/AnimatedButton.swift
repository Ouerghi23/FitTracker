//
//  AnimatedButton.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

// MARK: - Bouton Principal Animé
struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    let isLoading: Bool
    let hapticFeedback: Bool
    
    @State private var isPressed = false
    @State private var scale: CGFloat = 1.0
    
    init(
        title: String,
        icon: String? = nil,
        isLoading: Bool = false,
        hapticFeedback: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isLoading = isLoading
        self.hapticFeedback = hapticFeedback
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            if hapticFeedback {
                let impact = UIImpactFeedbackGenerator(style: .medium)
                impact.impactOccurred()
            }
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
                scale = 0.95
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                    scale = 1.0
                }
                action()
            }
        }) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .semibold))
                    }
                    
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: isPressed ? [.blue.opacity(0.8), .purple.opacity(0.8)] : [.blue, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(16)
            .shadow(
                color: .blue.opacity(isPressed ? 0.2 : 0.4),
                radius: isPressed ? 5 : 15,
                x: 0,
                y: isPressed ? 2 : 8
            )
        }
        .scaleEffect(scale)
        .disabled(isLoading)
    }
}

// MARK: - Floating Action Button (FAB)
struct FloatingActionButton: View {
    let icon: String
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var rotation: Double = 0
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed.toggle()
                rotation += 180
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                action()
            }
        }) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(
                        color: .blue.opacity(0.4),
                        radius: isPressed ? 10 : 20,
                        x: 0,
                        y: isPressed ? 5 : 10
                    )
                
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .rotationEffect(.degrees(rotation))
            }
        }
        .scaleEffect(isPressed ? 0.9 : 1.0)
    }
}

// MARK: - Bouton Icon avec effet
struct IconButton: View {
    let icon: String
    let color: Color
    let size: CGFloat
    let action: () -> Void
    
    @State private var isPressed = false
    
    init(
        icon: String,
        color: Color = .blue,
        size: CGFloat = 44,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.color = color
        self.size = size
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                action()
            }
        }) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: size, height: size)
                
                Image(systemName: icon)
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundColor(color)
            }
        }
        .scaleEffect(isPressed ? 0.85 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }
}

// MARK: - Toggle Button avec animation
struct AnimatedToggleButton: View {
    @Binding var isOn: Bool
    let onIcon: String
    let offIcon: String
    let onColor: Color
    let offColor: Color
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isOn.toggle()
            }
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(isOn ? onColor : offColor)
                    .frame(width: 80, height: 44)
                
                HStack(spacing: 0) {
                    if !isOn {
                        Spacer()
                    }
                    
                    Circle()
                        .fill(.white)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: isOn ? onIcon : offIcon)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(isOn ? onColor : offColor)
                        )
                        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
                    
                    if isOn {
                        Spacer()
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        PrimaryButton(
            title: "Se connecter",
            icon: "arrow.right",
            isLoading: false,
            action: {}
        )
        .padding(.horizontal)
        
        FloatingActionButton(icon: "plus", action: {})
        
        HStack(spacing: 20) {
            IconButton(icon: "heart.fill", color: .red, action: {})
            IconButton(icon: "bookmark.fill", color: .blue, action: {})
            IconButton(icon: "paperplane.fill", color: .green, action: {})
        }
        
        AnimatedToggleButton(
            isOn: .constant(true),
            onIcon: "sun.max.fill",
            offIcon: "moon.fill",
            onColor: .orange,
            offColor: .blue
        )
    }
    .padding()
}
