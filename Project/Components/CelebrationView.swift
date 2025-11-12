//
//  CelebrationView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct CelebrationView: View {
    @State private var animate = false
    @State private var confetti: [ConfettiPiece] = []
    
    var body: some View {
        ZStack {
            // Fond semi-transparent
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
                .opacity(animate ? 1 : 0)
            
            VStack(spacing: 30) {
                // Trophée animé
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.yellow.opacity(0.3), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 100
                            )
                        )
                        .frame(width: 200, height: 200)
                        .scaleEffect(animate ? 1.5 : 0)
                        .opacity(animate ? 0 : 1)
                    
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .rotationEffect(.degrees(animate ? 0 : -180))
                        .scaleEffect(animate ? 1.0 : 0.5)
                }
                
                // Texte de célébration
                VStack(spacing: 10) {
                    Text("🎉 Félicitations! 🎉")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .scaleEffect(animate ? 1.0 : 0.5)
                    
                    Text("Objectif atteint!")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(animate ? 1 : 0)
                }
                
                // Bouton de fermeture
                PrimaryButton(
                    title: "Continuer",
                    icon: "checkmark",
                    action: {}
                )
                .padding(.horizontal, 50)
                .opacity(animate ? 1 : 0)
            }
            
            // Confettis
            ForEach(confetti) { piece in
                ConfettiPieceView(piece: piece)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                animate = true
            }
            
            // Générer des confettis
            generateConfetti()
        }
    }
    
    private func generateConfetti() {
        for _ in 0..<50 {
            let piece = ConfettiPiece(
                x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                y: -50,
                color: [.red, .blue, .green, .yellow, .purple, .pink].randomElement()!,
                rotation: Double.random(in: 0...360)
            )
            confetti.append(piece)
        }
    }
}

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    let color: Color
    var rotation: Double
}

struct ConfettiPieceView: View {
    let piece: ConfettiPiece
    @State private var yOffset: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1
    
    var body: some View {
        Rectangle()
            .fill(piece.color)
            .frame(width: 10, height: 10)
            .rotationEffect(.degrees(rotation))
            .position(x: piece.x, y: piece.y + yOffset)
            .opacity(opacity)
            .onAppear {
                withAnimation(
                    .linear(duration: Double.random(in: 2...4))
                ) {
                    yOffset = UIScreen.main.bounds.height + 100
                    rotation = Double.random(in: 360...720)
                    opacity = 0
                }
            }
    }
}

#Preview {
    CelebrationView()
}
