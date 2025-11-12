//
//  GlassCard.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct GlassCard<Content: View>: View {
    let content: Content
    let cornerRadius: CGFloat
    
    init(cornerRadius: CGFloat = 20, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.5),
                                        Color.white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Gradient Card
struct GradientCard<Content: View>: View {
    let colors: [Color]
    let content: Content
    
    init(colors: [Color] = [.blue, .purple], @ViewBuilder content: () -> Content) {
        self.colors = colors
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(
                        LinearGradient(
                            colors: colors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(
                        color: colors.first?.opacity(0.5) ?? .blue.opacity(0.5),
                        radius: 20,
                        x: 0,
                        y: 10
                    )
            )
    }
}

// MARK: - Neumorphic Card
struct NeumorphicCard<Content: View>: View {
    let content: Content
    let isPressed: Bool
    
    init(isPressed: Bool = false, @ViewBuilder content: () -> Content) {
        self.isPressed = isPressed
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemGray6))
                    .shadow(
                        color: isPressed ? .clear : .white,
                        radius: isPressed ? 0 : 5,
                        x: isPressed ? 0 : -5,
                        y: isPressed ? 0 : -5
                    )
                    .shadow(
                        color: isPressed ? .clear : .black.opacity(0.2),
                        radius: isPressed ? 0 : 5,
                        x: isPressed ? 0 : 5,
                        y: isPressed ? 0 : 5
                    )
            )
    }
}

#Preview {
    VStack(spacing: 30) {
        GlassCard {
            VStack(spacing: 10) {
                Text("Glass Card")
                    .font(.headline)
                Text("Effet Glassmorphism")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        
        GradientCard(colors: [.pink, .orange]) {
            VStack(spacing: 10) {
                Text("Gradient Card")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("Effet Dégradé")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding()
        }
        
        NeumorphicCard {
            VStack(spacing: 10) {
                Text("Neumorphic Card")
                    .font(.headline)
                Text("Effet 3D")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }
    .padding()
    .background(Color(.systemBackground))
}
